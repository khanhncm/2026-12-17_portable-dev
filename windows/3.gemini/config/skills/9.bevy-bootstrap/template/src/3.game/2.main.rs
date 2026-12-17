use crate::state::GameState;
use bevy::prelude::*;
#[derive(Component)]
pub struct MainSceneEntity;
pub fn enter(mut commands: Commands) {
  tracing::info!("step: enter main scene");
  commands.spawn((
    Camera3d::default(),
    Transform::from_xyz(0.0, 2.0, 6.0).looking_at(Vec3::ZERO, Vec3::Y),
    MainSceneEntity,
  ));
  commands.spawn((
    DirectionalLight::default(),
    Transform::from_xyz(4.0, 8.0, 4.0).looking_at(Vec3::ZERO, Vec3::Y),
    MainSceneEntity,
  ));
}
pub fn update(keys: Res<ButtonInput<KeyCode>>, mut next_state: ResMut<NextState<GameState>>) {
  if keys.just_pressed(KeyCode::Escape) {
    next_state.set(GameState::Exit);
  }
}
pub fn exit(mut commands: Commands, query: Query<Entity, With<MainSceneEntity>>) {
  tracing::info!("step: exit main scene");
  for entity in &query {
    commands.entity(entity).despawn();
  }
}
