use crate::config::Config;
use crate::tools::fs::{err_text, ok_text, resolve_path, to_slash, truncate_bytes};
use rmcp::model::CallToolResult;
use schemars::JsonSchema;
use serde::Deserialize;
use std::process::Stdio;
use std::time::Duration;
use tokio::io::{AsyncRead, AsyncReadExt};
use tokio::process::Command;
#[derive(Debug, Deserialize, JsonSchema)]
pub struct PwshExecArgs {
  pub command: String,
  pub cwd: Option<String>,
  pub timeout_secs: Option<u64>,
}
async fn read_capped<R: AsyncRead + Unpin>(
  mut reader: R,
  limit: usize,
) -> std::io::Result<Vec<u8>> {
  let mut out = Vec::new();
  let mut chunk = [0u8; 8192];
  loop {
    let n = reader.read(&mut chunk).await?;
    if n == 0 {
      break;
    }
    if out.len() < limit {
      let take = n.min(limit - out.len());
      out.extend_from_slice(&chunk[..take]);
    }
  }
  Ok(out)
}
fn kill_tree(pid: Option<u32>) {
  let Some(pid) = pid else {
    return;
  };
  let _ = std::process::Command::new("taskkill")
    .args(["/PID", &pid.to_string(), "/T", "/F"])
    .stdout(Stdio::null())
    .stderr(Stdio::null())
    .status();
}
pub async fn exec(config: &Config, args: PwshExecArgs) -> CallToolResult {
  println!("step: pwsh_exec");
  if args.command.trim().is_empty() {
    return err_text("command cannot be empty".to_string());
  }
  let timeout_secs = args
    .timeout_secs
    .unwrap_or(config.default_pwsh_timeout_secs)
    .clamp(1, config.max_pwsh_timeout_secs);
  let mut cmd = Command::new(&config.pwsh_bin);
  cmd
    .args(["-NoLogo", "-NoProfile", "-NonInteractive", "-Command", &args.command])
    .stdout(Stdio::piped())
    .stderr(Stdio::piped())
    .kill_on_drop(true);
  let cwd = match &args.cwd {
    Some(raw) => match resolve_path(config, raw) {
      Ok(p) => Some(p),
      Err(e) => return err_text(format!("invalid cwd: {e}")),
    },
    None => config.root_dir.clone(),
  };
  if let Some(dir) = cwd {
    if !dir.is_dir() {
      return err_text(format!("cwd is not a directory: {}", to_slash(&dir)));
    }
    cmd.current_dir(&dir);
  }
  let mut child = match cmd.spawn() {
    Ok(c) => c,
    Err(e) => return err_text(format!("failed to spawn {}: {e}", config.pwsh_bin)),
  };
  let pid = child.id();
  let cap = config.max_output_bytes.saturating_add(1);
  let out_task = tokio::spawn(read_capped(child.stdout.take().expect("stdout pipe"), cap));
  let err_task = tokio::spawn(read_capped(child.stderr.take().expect("stderr pipe"), cap));
  let status = match tokio::time::timeout(Duration::from_secs(timeout_secs), child.wait()).await {
    Ok(Ok(s)) => s,
    Ok(Err(e)) => return err_text(format!("pwsh wait failed: {e}")),
    Err(_) => {
      kill_tree(pid);
      let _ = child.kill().await;
      return err_text(format!("pwsh timed out after {timeout_secs}s"));
    }
  };
  let stdout_raw = out_task.await.unwrap_or_else(|_| Ok(Vec::new())).unwrap_or_default();
  let stderr_raw = err_task.await.unwrap_or_else(|_| Ok(Vec::new())).unwrap_or_default();
  let code = status.code().unwrap_or(-1);
  let stdout = String::from_utf8_lossy(&stdout_raw);
  let stderr = String::from_utf8_lossy(&stderr_raw);
  let body = format!("exit_code: {code}\n--- stdout ---\n{stdout}\n--- stderr ---\n{stderr}");
  let capped = truncate_bytes(body, config.max_output_bytes);
  if status.success() { ok_text(capped) } else { err_text(capped) }
}
