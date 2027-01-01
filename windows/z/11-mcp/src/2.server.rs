use crate::config::Config;
use crate::tools::fs::{
  self, FsDeleteArgs, FsEditArgs, FsListArgs, FsReadArgs, FsSearchArgs, FsStatArgs, FsWriteArgs,
};
use crate::tools::pwsh::{self, PwshExecArgs};
use rmcp::handler::server::wrapper::Parameters;
use rmcp::model::{
  CallToolResult, Implementation, ProtocolVersion, ServerCapabilities, ServerConfig,
};
use rmcp::{ServerHandler, tool, tool_handler, tool_router};
use std::sync::Arc;
#[derive(Clone)]
pub struct McpServer {
  config: Arc<Config>,
}
#[tool_router]
impl McpServer {
  pub fn new(config: Arc<Config>) -> Self {
    Self { config }
  }
  #[tool(description = "Read UTF-8 text from a file with optional 1-based line offset and limit")]
  async fn fs_read(&self, Parameters(args): Parameters<FsReadArgs>) -> CallToolResult {
    fs::read(&self.config, args).await
  }
  #[tool(description = "Write UTF-8 text to a file, creating parent directories by default")]
  async fn fs_write(&self, Parameters(args): Parameters<FsWriteArgs>) -> CallToolResult {
    fs::write(&self.config, args).await
  }
  #[tool(description = "Replace exact old_text with new_text in a UTF-8 file")]
  async fn fs_edit(&self, Parameters(args): Parameters<FsEditArgs>) -> CallToolResult {
    fs::edit(&self.config, args).await
  }
  #[tool(description = "List directory entries with optional max_depth and max_entries")]
  async fn fs_list(&self, Parameters(args): Parameters<FsListArgs>) -> CallToolResult {
    fs::list(&self.config, args).await
  }
  #[tool(description = "Search filenames and UTF-8 file contents under a directory")]
  async fn fs_search(&self, Parameters(args): Parameters<FsSearchArgs>) -> CallToolResult {
    fs::search(&self.config, args).await
  }
  #[tool(description = "Delete a file or directory (set recursive=true for non-empty directories)")]
  async fn fs_delete(&self, Parameters(args): Parameters<FsDeleteArgs>) -> CallToolResult {
    fs::delete(&self.config, args).await
  }
  #[tool(description = "Inspect metadata for a file or directory")]
  async fn fs_stat(&self, Parameters(args): Parameters<FsStatArgs>) -> CallToolResult {
    fs::stat(&self.config, args).await
  }
  #[tool(description = "Run a PowerShell command via pwsh with optional cwd and timeout_secs")]
  async fn pwsh_exec(&self, Parameters(args): Parameters<PwshExecArgs>) -> CallToolResult {
    pwsh::exec(&self.config, args).await
  }
}
#[tool_handler]
impl ServerHandler for McpServer {
  fn get_info(&self) -> ServerConfig {
    ServerConfig::new(ServerCapabilities::builder().enable_tools().build())
      .with_protocol_version(ProtocolVersion::V_2025_03_26)
      .with_server_info(Implementation::new("mcp-win11", env!("CARGO_PKG_VERSION")))
      .with_instructions("Windows 11 local filesystem and PowerShell MCP server")
  }
}
