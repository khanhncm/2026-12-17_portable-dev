#[path = "1.state.rs"]
mod state;
#[path = "2.engine/mod.rs"]
mod engine;
#[path = "3.game/mod.rs"]
mod game;
use bevy::log::LogPlugin;
use bevy::prelude::*;
use bevy::window::WindowResolution;
use game::GamePlugin;
use state::GameState;
fn main() {
  let mut app = App::new();
  app.add_plugins(
    DefaultPlugins
      .set(LogPlugin {
        custom_layer: engine::logger::custom_layer,
        fmt_layer: engine::logger::fmt_layer,
        ..default()
      })
      .set(WindowPlugin {
        primary_window: Some(Window {
          title: "Game".to_string(),
          resolution: WindowResolution::new(1280, 720),
          ..default()
        }),
        ..default()
      }),
  );
  tracing::info!("step: launch app");
  app.init_state::<GameState>().add_plugins(GamePlugin).run();
}
