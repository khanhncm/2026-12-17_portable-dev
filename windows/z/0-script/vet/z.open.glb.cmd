@echo off
blender --python-expr "import bpy; bpy.ops.import_scene.gltf(filepath=r'%~1')"
