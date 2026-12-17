#[path = "1.boot.rs"]
pub mod boot;
#[path = "2.main.rs"]
pub mod main_scene;
use crate::state::GameState;
use bevy::app::AppExit;
use bevy::prelude::*;
pub struct GamePlugin;
impl Plugin for GamePlugin {
  fn build(&self, app: &mut App) {
    app
      .add_systems(Startup, boot::boot_init)
      .add_systems(OnEnter(GameState::Main), main_scene::enter)
      .add_systems(Update, main_scene::update.run_if(in_state(GameState::Main)))
      .add_systems(OnExit(GameState::Main), main_scene::exit)
      .add_systems(OnEnter(GameState::Exit), trigger_exit);
  }
}
fn trigger_exit(mut exit: MessageWriter<AppExit>) {
  tracing::info!("step: exit app");
  exit.write(AppExit::Success);
}
