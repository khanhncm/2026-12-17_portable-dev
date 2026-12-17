use crate::state::GameState;
use bevy::prelude::*;
pub fn boot_init(mut next_state: ResMut<NextState<GameState>>) {
  tracing::info!("step: boot init");
  next_state.set(GameState::Main);
}
