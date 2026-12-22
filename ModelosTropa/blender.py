"""blender --background --factory-startup --python ModelosTropa/blender.py"""
import bpy,json,gzip,math
from pathlib import Path
from mathutils import Matrix, Vector
d=Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.import_scene.gltf(filepath=str(d/'Naruto_Sage_R6_Studio.glb'))
scene=bpy.context.scene
scene.render.fps=20;scene.frame_start=1;scene.frame_end=181
data=json.loads(gzip.decompress((d/'Poses.json.gz').read_bytes()))
joints=json.loads((d/'Sage_Juntas.json').read_text())
R=Matrix.Rotation(math.pi/2,3,'X')
for name,meta in joints.items():
 obj=bpy.data.objects[name]
 assert len(obj.data.polygons)==meta['triangulos']
 assert len(obj.data.uv_layers)>0
 obj['AnimeJoint']=meta['articulacao']
 obj.scale=(data['scale'],)*3
 obj.rotation_mode='QUATERNION'
 previous=None
 for frame,pose in enumerate(data['frames'],1):
  v=pose[name]
  obj.location=R@Vector(v[:3])
  rotation=(R@Matrix([v[3:6],v[6:9],v[9:12]])@R.inverted()).to_quaternion()
  if previous and previous.dot(rotation)<0: rotation.negate()
  previous=rotation
  obj.rotation_quaternion=rotation
  obj.keyframe_insert(data_path='location',frame=frame)
  obj.keyframe_insert(data_path='rotation_quaternion',frame=frame)
palm=bpy.data.objects.new('AnimeRightHand',None)
scene.collection.objects.link(palm)
palm.empty_display_size=.045
for frame,pose in enumerate(data['frames'],1):
 palm.location=R@Vector(pose['Hand'])
 palm.keyframe_insert(data_path='location',frame=frame)
for key,num in [('Repouso',1),('Rasengan',91),('Concentrar',133),('Contato local',155),('Recuperar',164),('Fim',181)]:
 scene.timeline_markers.new(key,frame=num)
for kind,x,y,z,power in [('AREA',3,-4,5,420),('AREA',-4,-1,2,160),('AREA',0,3,4,350)]:
 bpy.ops.object.light_add(type=kind,location=(x,y,z))
 l=bpy.context.object;l.data.energy=power;l.data.size=4
 l.rotation_euler=(Vector((0,0,1.4))-l.location).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.camera_add(location=(1.7,-8,2.25))
cam=bpy.context.object;cam.data.lens=73;scene.camera=cam
cam.rotation_euler=(Vector((0,0,1.35))-cam.location).to_track_quat('-Z','Y').to_euler()
scene.render.resolution_x=960;scene.render.resolution_y=900
scene.render.film_transparent=True
scene.frame_set(1)
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=str(d/'Naruto_Sage_R6.blend'),compress=True)
