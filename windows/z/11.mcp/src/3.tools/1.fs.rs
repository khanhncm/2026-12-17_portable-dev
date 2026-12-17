use crate::config::Config;
use rmcp::model::{CallToolResult, ContentBlock};
use schemars::JsonSchema;
use serde::Deserialize;
use std::env;
use std::ffi::OsString;
use std::path::{Component, Path, PathBuf};
use tokio::fs::File;
use tokio::io::{AsyncBufReadExt, BufReader};
use walkdir::WalkDir;
#[derive(Debug, Deserialize, JsonSchema)]
pub struct FsReadArgs {
  pub path: String,
  pub offset: Option<usize>,
  pub limit: Option<usize>,
}
#[derive(Debug, Deserialize, JsonSchema)]
pub struct FsWriteArgs {
  pub path: String,
  pub content: String,
  pub create_dirs: Option<bool>,
}
#[derive(Debug, Deserialize, JsonSchema)]
pub struct FsEditArgs {
  pub path: String,
  pub old_text: String,
  pub new_text: String,
  pub replace_all: Option<bool>,
}
#[derive(Debug, Deserialize, JsonSchema)]
pub struct FsListArgs {
  pub path: String,
  pub max_depth: Option<usize>,
  pub max_entries: Option<usize>,
}
#[derive(Debug, Deserialize, JsonSchema)]
pub struct FsSearchArgs {
  pub path: String,
  pub pattern: String,
  pub max_results: Option<usize>,
}
#[derive(Debug, Deserialize, JsonSchema)]
pub struct FsDeleteArgs {
  pub path: String,
  pub recursive: Option<bool>,
}
#[derive(Debug, Deserialize, JsonSchema)]
pub struct FsStatArgs {
  pub path: String,
}
pub fn ok_text(text: String) -> CallToolResult {
  CallToolResult::success(vec![ContentBlock::text(text)])
}
pub fn err_text(text: String) -> CallToolResult {
  CallToolResult::error(vec![ContentBlock::text(text)])
}
pub fn to_slash(path: &Path) -> String {
  let s = path.to_string_lossy().replace('\\', "/");
  if let Some(rest) = s.strip_prefix("//?/UNC/") {
    return format!("//{rest}");
  }
  if let Some(rest) = s.strip_prefix("//?/") {
    return rest.to_string();
  }
  s
}
pub fn truncate_bytes(s: String, max_bytes: usize) -> String {
  if s.len() <= max_bytes {
    return s;
  }
  let mut end = max_bytes;
  while end > 0 && !s.is_char_boundary(end) {
    end -= 1;
  }
  format!("{}\n[truncated to {end} bytes]", &s[..end])
}
pub fn expand_tilde(raw: &str) -> PathBuf {
  let trimmed = raw.trim();
  if trimmed == "~" || trimmed.starts_with("~/") || trimmed.starts_with("~\\") {
    let home = env::var("USERPROFILE").or_else(|_| env::var("HOME")).unwrap_or_default();
    if !home.is_empty() {
      let rest = trimmed.strip_prefix('~').unwrap_or("");
      let rest = rest.trim_start_matches(['/', '\\']);
      return if rest.is_empty() { PathBuf::from(home) } else { PathBuf::from(home).join(rest) };
    }
  }
  PathBuf::from(trimmed)
}
fn canonicalize_partial(path: &Path) -> Result<PathBuf, String> {
  if path.exists() {
    return path.canonicalize().map_err(|e| format!("canonicalize failed: {e}"));
  }
  let mut cur = path;
  let mut tail: Vec<OsString> = Vec::new();
  while !cur.exists() {
    let Some(last) = cur.components().next_back() else {
      return Err("no existing ancestor for path".to_string());
    };
    match last {
      Component::Normal(seg) => tail.push(seg.to_os_string()),
      Component::CurDir => {}
      _ => return Err("invalid path component outside existing directory".to_string()),
    }
    cur = cur.parent().ok_or_else(|| "no existing ancestor for path".to_string())?;
  }
  let mut base = cur.canonicalize().map_err(|e| format!("canonicalize failed: {e}"))?;
  for seg in tail.into_iter().rev() {
    base.push(seg);
  }
  Ok(base)
}
pub fn resolve_path(config: &Config, raw: &str) -> Result<PathBuf, String> {
  if raw.trim().is_empty() {
    return Err("path cannot be empty".to_string());
  }
  let mut path = expand_tilde(raw);
  let Some(root) = &config.root_dir else {
    return Ok(path);
  };
  let root_canon = root.canonicalize().map_err(|e| format!("invalid root_dir: {e}"))?;
  if path.is_relative() {
    path = root_canon.join(path);
  }
  let check_target = canonicalize_partial(&path)?;
  if !check_target.starts_with(&root_canon) {
    return Err(format!("path outside allowed root: {}", to_slash(&check_target)));
  }
  Ok(check_target)
}
pub async fn read(config: &Config, args: FsReadArgs) -> CallToolResult {
  println!("step: fs_read {}", args.path);
  let path = match resolve_path(config, &args.path) {
    Ok(p) => p,
    Err(e) => return err_text(e),
  };
  let file = match File::open(&path).await {
    Ok(f) => f,
    Err(e) => return err_text(format!("read failed ({}): {e}", to_slash(&path))),
  };
  let mut lines = BufReader::new(file).lines();
  let start = args.offset.unwrap_or(1).saturating_sub(1);
  let limit = args.limit.filter(|&l| l > 0);
  let mut total = 0usize;
  let mut taken = 0usize;
  let mut out = String::new();
  loop {
    let next = match lines.next_line().await {
      Ok(v) => v,
      Err(e) => return err_text(format!("read failed ({}): {e}", to_slash(&path))),
    };
    let Some(line) = next else {
      break;
    };
    total += 1;
    if total <= start {
      continue;
    }
    out.push_str(&format!("{total}: {line}\n"));
    taken += 1;
    if out.len() > config.max_output_bytes {
      break;
    }
    if limit.is_some_and(|l| taken >= l) {
      break;
    }
  }
  if taken == 0 && start > 0 {
    return ok_text(format!("file has {total} lines; offset {} is past EOF", start + 1));
  }
  ok_text(truncate_bytes(out, config.max_output_bytes))
}
pub async fn write(config: &Config, args: FsWriteArgs) -> CallToolResult {
  println!("step: fs_write {}", args.path);
  let path = match resolve_path(config, &args.path) {
    Ok(p) => p,
    Err(e) => return err_text(e),
  };
  if args.create_dirs.unwrap_or(true)
    && let Some(parent) = path.parent()
    && !parent.as_os_str().is_empty()
    && let Err(e) = tokio::fs::create_dir_all(parent).await {
    return err_text(format!("create_dir_all failed ({}): {e}", to_slash(parent)));
  }
  let bytes = args.content.len();
  match tokio::fs::write(&path, args.content).await {
    Ok(()) => ok_text(format!("wrote {bytes} bytes to {}", to_slash(&path))),
    Err(e) => err_text(format!("write failed ({}): {e}", to_slash(&path))),
  }
}
pub async fn edit(config: &Config, args: FsEditArgs) -> CallToolResult {
  println!("step: fs_edit {}", args.path);
  if args.old_text.is_empty() {
    return err_text("old_text cannot be empty".to_string());
  }
  let path = match resolve_path(config, &args.path) {
    Ok(p) => p,
    Err(e) => return err_text(e),
  };
  let content = match tokio::fs::read_to_string(&path).await {
    Ok(c) => c,
    Err(e) => return err_text(format!("read failed ({}): {e}", to_slash(&path))),
  };
  let count = content.matches(&args.old_text).count();
  if count == 0 {
    return err_text(format!("old_text not found in {}", to_slash(&path)));
  }
  let replace_all = args.replace_all.unwrap_or(false);
  if !replace_all && count > 1 {
    return err_text(format!("old_text matched {count} times; set replace_all=true or narrow it"));
  }
  let updated = if replace_all {
    content.replace(&args.old_text, &args.new_text)
  } else {
    content.replacen(&args.old_text, &args.new_text, 1)
  };
  match tokio::fs::write(&path, updated).await {
    Ok(()) => ok_text(format!("replaced {count} occurrence(s) in {}", to_slash(&path))),
    Err(e) => err_text(format!("write failed ({}): {e}", to_slash(&path))),
  }
}
pub async fn list(config: &Config, args: FsListArgs) -> CallToolResult {
  println!("step: fs_list {}", args.path);
  let path = match resolve_path(config, &args.path) {
    Ok(p) => p,
    Err(e) => return err_text(e),
  };
  let meta = match tokio::fs::metadata(&path).await {
    Ok(m) => m,
    Err(e) => return err_text(format!("list failed ({}): {e}", to_slash(&path))),
  };
  if !meta.is_dir() {
    return err_text(format!("not a directory: {}", to_slash(&path)));
  }
  let max_depth = args.max_depth.unwrap_or(1).max(1);
  let max_entries = args.max_entries.unwrap_or(200).max(1);
  let max_bytes = config.max_output_bytes;
  let res = tokio::task::spawn_blocking(move || {
    let mut rows = Vec::new();
    for entry in WalkDir::new(&path).min_depth(1).max_depth(max_depth).sort_by_file_name() {
      let entry = match entry {
        Ok(e) => e,
        Err(e) => {
          rows.push(format!("err\t0\t{e}"));
          continue;
        }
      };
      let kind = if entry.file_type().is_dir() { "dir" } else { "file" };
      let size = entry.metadata().map(|m| m.len()).unwrap_or(0);
      rows.push(format!("{kind}\t{size}\t{}", to_slash(entry.path())));
      if rows.len() >= max_entries {
        rows.push(format!("[capped at {max_entries} entries]"));
        break;
      }
    }
    truncate_bytes(rows.join("\n"), max_bytes)
  })
  .await;
  match res {
    Ok(text) => ok_text(text),
    Err(e) => err_text(format!("list task failed: {e}")),
  }
}
pub async fn search(config: &Config, args: FsSearchArgs) -> CallToolResult {
  println!("step: fs_search {} pattern={}", args.path, args.pattern);
  if args.pattern.is_empty() {
    return err_text("pattern cannot be empty".to_string());
  }
  let path = match resolve_path(config, &args.path) {
    Ok(p) => p,
    Err(e) => return err_text(e),
  };
  if let Err(e) = tokio::fs::metadata(&path).await {
    return err_text(format!("search failed ({}): {e}", to_slash(&path)));
  }
  let needle = args.pattern.to_lowercase();
  let max_results = args.max_results.unwrap_or(100).max(1);
  let max_bytes = config.max_output_bytes;
  let res = tokio::task::spawn_blocking(move || {
    let mut hits = Vec::new();
    let mut capped = false;
    let walker = WalkDir::new(&path).into_iter().filter_entry(|e| {
      if e.depth() == 0 {
        return true;
      }
      let name = e.file_name().to_string_lossy();
      !matches!(name.as_ref(), ".git" | "target" | "node_modules")
    });
    for entry in walker.flatten() {
      if !entry.file_type().is_file() {
        continue;
      }
      let p = entry.path();
      if p.to_string_lossy().to_lowercase().contains(&needle) {
        hits.push(format!("name: {}", to_slash(p)));
        if hits.len() >= max_results {
          capped = true;
          break;
        }
      }
      let Ok(meta) = entry.metadata() else {
        continue;
      };
      if meta.len() > 2 * 1024 * 1024 {
        continue;
      }
      let Ok(text) = std::fs::read_to_string(p) else {
        continue;
      };
      for (idx, line) in text.lines().enumerate() {
        if line.to_lowercase().contains(&needle) {
          hits.push(format!("{}:{}: {}", to_slash(p), idx + 1, line.trim()));
          if hits.len() >= max_results {
            capped = true;
            break;
          }
        }
      }
      if capped {
        break;
      }
    }
    if capped {
      hits.push(format!("[capped at {max_results} matches]"));
    }
    if hits.is_empty() {
      "no matches".to_string()
    } else {
      truncate_bytes(hits.join("\n"), max_bytes)
    }
  })
  .await;
  match res {
    Ok(text) => ok_text(text),
    Err(e) => err_text(format!("search task failed: {e}")),
  }
}
pub async fn delete(config: &Config, args: FsDeleteArgs) -> CallToolResult {
  println!("step: fs_delete {}", args.path);
  let path = match resolve_path(config, &args.path) {
    Ok(p) => p,
    Err(e) => return err_text(e),
  };
  let meta = match tokio::fs::metadata(&path).await {
    Ok(m) => m,
    Err(e) => return err_text(format!("not found ({}): {e}", to_slash(&path))),
  };
  let result = if meta.is_dir() {
    if args.recursive.unwrap_or(false) {
      tokio::fs::remove_dir_all(&path).await
    } else {
      tokio::fs::remove_dir(&path).await
    }
  } else {
    tokio::fs::remove_file(&path).await
  };
  match result {
    Ok(()) => ok_text(format!("deleted {}", to_slash(&path))),
    Err(e) => err_text(format!("delete failed ({}): {e}", to_slash(&path))),
  }
}
pub async fn stat(config: &Config, args: FsStatArgs) -> CallToolResult {
  println!("step: fs_stat {}", args.path);
  let path = match resolve_path(config, &args.path) {
    Ok(p) => p,
    Err(e) => return err_text(e),
  };
  let meta = match tokio::fs::metadata(&path).await {
    Ok(m) => m,
    Err(e) => return err_text(format!("stat failed ({}): {e}", to_slash(&path))),
  };
  let canon = path.canonicalize().map(|p| to_slash(&p)).unwrap_or_else(|_| to_slash(&path));
  let json = serde_json::json!({
    "path": canon,
    "is_file": meta.is_file(),
    "is_dir": meta.is_dir(),
    "size_bytes": meta.len(),
    "readonly": meta.permissions().readonly(),
  });
  ok_text(json.to_string())
}
