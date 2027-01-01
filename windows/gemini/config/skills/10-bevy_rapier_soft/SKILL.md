---
name: bevy_rapier_soft
description: Bevy 0.20 + bevy_rapier3d 0.37 (Rapier 0.36+) native soft-body physics (cloth, rope, volumetric FEM flesh, cage skinning). Load for any Bevy/Rapier cloth, hair, breast, flesh, skirt, ribbon, or deformable physics task.
---
# bevy-rapier-soft

Use `bevy_rapier3d` `0.37+` (`rapier3d` `0.36+`) native `SoftBody` simulation instead of assuming Rapier is rigid-body only or hand-rolling rigid-body joint chains.

## Ground-Truth Source

Inspect `~/=read/1.dep/rust/2.dimforge.rapier/bindings/bevy_rapier/` before coding:

- API & components: `src/dynamics/soft_body.rs`, `src/plugin/systems/soft_body.rs`
- Examples: `bevy_rapier3d/examples/soft_cloth3.rs`, `soft_fem3.rs`, `soft_meshes3.rs`, `soft_joints3.rs`, `soft_jelly3.rs`, `soft_tearing3.rs`

## Capabilities & Components

- **Cloth / Skirt / Ribbon**: `SoftBody::cloth`, `SoftBody::cloth_tube`, `SoftBody::trimesh` with `SoftBodyMaterial` (`bend_softness`, `SpringCoefficients`), `Friction`, `SoftBodyMeshSync`.
- **Volumetric Flesh / Jelly**: `SoftBody::volumetric`, `SoftBody::volumetric_skinned` (coarse tetrahedral cage deforming a high-poly visual skin), `SoftBodyCellModel::Corotational`, `young_modulus`, `poisson_ratio`, `elastic_damping_ratio`.
- **Hair / Ropes / Chains**: `SoftBody::rope(start, end, n)` with `particle_mass`, `particle_radius`, `pinned_particles`.
- **Solvers**: Default constraint solver (`SoftBodySolver::Constraints`) is built-in; enable Cargo feature `fem` (`bevy_rapier3d = { version = "0.37", features = ["fem"] }`) for `SoftBodySolver::Fem` and `SoftFemParameters`.
- **Character Attachment & Collision**:
  - `SoftBodyAttachments` - bind particles to kinematic/dynamic rigid-body entities (e.g., bone colliders).
  - `SoftBodyKinematicTargets` / `SoftBodyClusterKinematicTarget` - drive pinned particles or clusters from animated transforms.
  - `SoftBodyCluster` - group particles into a proxy rigid body for impulse joints or child colliders.
  - `DeformableCollider` (`SoftMeshBinding::skinned()`, `SoftMeshBinding::direct(...).self_contacts(true)`).

## Rules

1. Load `rs_dev` for all Rust formatting, fail-fast conventions, and `cargo clippy --bins` verification.
2. Never attach `RigidBody::Dynamic` directly to bone entities mutated by Bevy `AnimationPlayer` (transform tug-of-war).
3. For skinned rigs with animated bones, bridge `kinematic parent bone -> SoftBodyAttachments / SoftBodyKinematicTargets -> write particle positions back to child bone rotations after AnimationPlayer`, and mute/blend any pre-baked cloth/hair/breast animation tracks to avoid double-motion.
4. For standalone cloth or volumetric flesh meshes, drive the visual mesh directly with `SoftBodyMeshSync` and pin anchor vertices via `SoftBodyAttachments`.
5. Never modify files inside `~/=read/1.dep/`; treat them strictly as read-only reference.

## Gotchas

- `SoftBody` builder fields are read only on creation; mutate runtime behavior via `SoftBodyMaterial`, `SoftBodyAttachments`, `SoftBodyKinematicTargets`, `SoftBodyPinnedParticles`, `SoftBodyExternalForce`, or `RapierContextMut`.
- `SoftBodyMeshSync` updates vertex positions in the soft body's whole-body proxy frame (non-skinned mesh); split cloth/flesh into child mesh entities if you want direct mesh deformation without skeleton skinning.
- `SoftBodySolver::Fem` requires the `fem` Cargo feature on `bevy_rapier3d`.
