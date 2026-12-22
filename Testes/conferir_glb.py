"""Abrir em processo Blender descartável com --background --factory-startup --python-exit-code 1."""
import bpy,math
from pathlib import Path
paths=sorted((Path(__file__).resolve().parents[1]/'Originais3D'/'Malhas').glob('*.glb'))
assert len(paths)==14
total=0
for file in paths:
 bpy.ops.wm.read_factory_settings(use_empty=True)
 bpy.ops.import_scene.gltf(filepath=str(file))
 meshes=[o for o in bpy.context.scene.objects if o.type=='MESH']
 assert len(meshes)>40 and len(bpy.data.actions)>=2
 assert all(len(o.data.materials)>0 and o.data.polygons for o in meshes)
 for frame in [1,11,21,31,41]:
  bpy.context.scene.frame_set(frame)
  assert all(math.isfinite(x) for o in meshes for row in o.matrix_world for x in row)
 print("ABERTO",file.name,len(meshes),len(bpy.data.actions))
 total+=len(meshes)
assert total==1392
print("CONFIRMADO",total)
