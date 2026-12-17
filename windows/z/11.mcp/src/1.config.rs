use serde::{Deserialize, Deserializer};
use std::env;
use std::fs;
use std::io::ErrorKind;
use std::path::{Path, PathBuf};
const DEFAULT_CONFIG_PATH: &str = "data/setting/default/config.ron";
const USER_CONFIG_PATH: &str = "data/setting/config.ron";
fn require_option<'de, D, T>(de: D) -> Result<Option<T>, D::Error>
where
  D: Deserializer<'de>,
  T: Deserialize<'de>,
{
  Option::<T>::deserialize(de)
}
fn deserialize_some<'de, D, T>(de: D) -> Result<Option<T>, D::Error>
where
  D: Deserializer<'de>,
  T: Deserialize<'de>,
{
  T::deserialize(de).map(Some)
}
fn resolve_base_dir() -> PathBuf {
  if Path::new(DEFAULT_CONFIG_PATH).is_file() {
    return PathBuf::from(".");
  }
  if let Ok(exe) = env::current_exe() {
    for dir in exe.ancestors().skip(1).take(4) {
      if dir.join(DEFAULT_CONFIG_PATH).is_file() {
        return dir.to_path_buf();
      }
    }
  }
  panic!("missing {DEFAULT_CONFIG_PATH} in cwd or executable ancestors");
}
#[derive(Clone, Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Config {
  pub bind_addr: String,
  #[serde(deserialize_with = "require_option")]
  pub root_dir: Option<PathBuf>,
  pub max_output_bytes: usize,
  pub default_pwsh_timeout_secs: u64,
  pub max_pwsh_timeout_secs: u64,
  pub pwsh_bin: String,
}
#[derive(Debug, Default, Deserialize)]
#[serde(default, deny_unknown_fields)]
struct ConfigOverride {
  #[serde(deserialize_with = "deserialize_some")]
  bind_addr: Option<String>,
  #[serde(deserialize_with = "deserialize_some")]
  root_dir: Option<Option<PathBuf>>,
  #[serde(deserialize_with = "deserialize_some")]
  max_output_bytes: Option<usize>,
  #[serde(deserialize_with = "deserialize_some")]
  default_pwsh_timeout_secs: Option<u64>,
  #[serde(deserialize_with = "deserialize_some")]
  max_pwsh_timeout_secs: Option<u64>,
  #[serde(deserialize_with = "deserialize_some")]
  pwsh_bin: Option<String>,
}
impl Config {
  pub fn load() -> Self {
    let base = resolve_base_dir();
    let default_path = base.join(DEFAULT_CONFIG_PATH);
    println!("step: read {}", default_path.display());
    let raw = fs::read_to_string(&default_path)
      .unwrap_or_else(|e| panic!("unreadable {}: {e}", default_path.display()));
    println!("step: parse {DEFAULT_CONFIG_PATH}");
    let mut cfg: Self = ron::from_str(&raw)
      .unwrap_or_else(|e| panic!("invalid {DEFAULT_CONFIG_PATH}: {e}"));
    cfg.apply_user_override(&base);
    cfg.apply_env_override();
    cfg.validate();
    cfg
  }
  fn apply_user_override(&mut self, base: &Path) {
    let user_path = base.join(USER_CONFIG_PATH);
    println!("step: check {}", user_path.display());
    let raw = match fs::read_to_string(&user_path) {
      Ok(text) => text,
      Err(e) if e.kind() == ErrorKind::NotFound => {
        println!("step: skip missing {USER_CONFIG_PATH}");
        return;
      }
      Err(e) => panic!("unreadable {}: {e}", user_path.display()),
    };
    if raw.trim().is_empty() {
      println!("step: skip empty {USER_CONFIG_PATH}");
      return;
    }
    println!("step: parse {USER_CONFIG_PATH}");
    let over: ConfigOverride = ron::from_str(&raw)
      .unwrap_or_else(|e| panic!("invalid {USER_CONFIG_PATH}: {e}"));
    if let Some(v) = over.bind_addr {
      self.bind_addr = v;
    }
    if let Some(v) = over.root_dir {
      self.root_dir = v;
    }
    if let Some(v) = over.max_output_bytes {
      self.max_output_bytes = v;
    }
    if let Some(v) = over.default_pwsh_timeout_secs {
      self.default_pwsh_timeout_secs = v;
    }
    if let Some(v) = over.max_pwsh_timeout_secs {
      self.max_pwsh_timeout_secs = v;
    }
    if let Some(v) = over.pwsh_bin {
      self.pwsh_bin = v;
    }
  }
  fn apply_env_override(&mut self) {
    if let Ok(v) = env::var("MCP_BIND_ADDR") {
      self.bind_addr = v;
    }
    if let Ok(v) = env::var("MCP_ROOT_DIR") {
      self.root_dir = if v.trim().is_empty() { None } else { Some(PathBuf::from(v)) };
    }
    if let Ok(v) = env::var("MCP_MAX_OUTPUT_BYTES") {
      self.max_output_bytes = v.parse().expect("invalid MCP_MAX_OUTPUT_BYTES");
    }
    if let Ok(v) = env::var("MCP_PWSH_TIMEOUT_SECS") {
      self.default_pwsh_timeout_secs = v.parse().expect("invalid MCP_PWSH_TIMEOUT_SECS");
    }
    if let Ok(v) = env::var("MCP_PWSH_MAX_TIMEOUT_SECS") {
      self.max_pwsh_timeout_secs = v.parse().expect("invalid MCP_PWSH_MAX_TIMEOUT_SECS");
    }
    if let Ok(v) = env::var("MCP_PWSH_BIN") {
      self.pwsh_bin = v;
    }
  }
  fn validate(&self) {
    assert!(!self.bind_addr.trim().is_empty(), "bind_addr cannot be empty");
    assert!(!self.pwsh_bin.trim().is_empty(), "pwsh_bin cannot be empty");
    assert!(self.max_output_bytes >= 1024, "max_output_bytes must be >= 1024");
    assert!(self.default_pwsh_timeout_secs >= 1, "default_pwsh_timeout_secs must be >= 1");
    assert!(
      self.max_pwsh_timeout_secs >= self.default_pwsh_timeout_secs,
      "max_pwsh_timeout_secs must be >= default_pwsh_timeout_secs"
    );
    if let Some(root) = &self.root_dir {
      assert!(!root.as_os_str().is_empty(), "root_dir cannot be empty");
      assert!(root.is_dir(), "root_dir does not exist or is not a directory");
    }
  }
}
