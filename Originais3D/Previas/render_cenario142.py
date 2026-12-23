"""Preview geometry exported from actual Lua source, using Blender Workbench.
Usage: python Testes/validar_cenario142.py --export /tmp/cenario142.json
blender -b --python Originais3D/Previas/render_cenario142.py -- /tmp/cenario142.json /tmp/cenario142.png
"""
import bpy,sys,json,math
from mathutils import Matrix,Vector
from pathlib import Path
from math import sin,cos,pi
args=sys.argv[sys.argv.index('--')+1:]
data=json.loads(Path(args[0]).read_text())
dest=Path(args[1])
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
def srgb(c):return c/12.92 if c<=.04045 else ((c+.055)/1.055)**2.4
T=Matrix(((1,0,0),(0,0,-1),(0,1,0)))
def coord(p):return T@Vector(p)
mesh_cache={}
def primitive(shape):
 if shape in mesh_cache:return mesh_cache[shape]
 if shape=='Wedge':
  verts=[(-.5,-.5,-.5),(.5,-.5,-.5),(.5,-.5,.5),(-.5,-.5,.5),(-.5,.5,.5),(.5,.5,.5)]
  faces=[(0,3,2,1),(0,4,3),(1,2,5),(3,4,5,2),(0,1,5,4)]
  m=bpy.data.meshes.new("Wedge");m.from_pydata(verts,[],faces);m.update()
 else:
  if shape=='Ball':bpy.ops.mesh.primitive_uv_sphere_add(segments=12,ring_count=8,radius=.5)
  elif shape=='Cylinder':
   bpy.ops.mesh.primitive_cylinder_add(vertices=18,radius=.5,depth=1)
   for v in bpy.context.object.data.vertices:v.co=Vector((v.co.z,v.co.x,v.co.y))
  else:bpy.ops.mesh.primitive_cube_add(size=1)
  obj=bpy.context.object;m=obj.data;bpy.data.objects.remove(obj,do_unlink=True)
 mesh_cache[shape]=m
 return m
def draw(rec):
 name,shape,size,c,clr,material,trans=rec
 if trans>.9:return
 mesh=primitive(shape)
 ob=bpy.data.objects.new(name,mesh);bpy.context.collection.objects.link(ob)
 R=Matrix([c[3:6],c[6:9],c[9:12]])
 r=T@R@Matrix.Diagonal(size)
 mat=r.to_4x4();mat.translation=coord(c[:3]);ob.matrix_world=mat
 # Workbench direct object color; neon is bright instead of bloom.
 cs=tuple(srgb(v) for v in clr)
 if material=='Neon':cs=tuple(min(1,v*1.35+.025) for v in cs)
 ob.color=(*cs,1)
for rec in data['desktop']['geometry']+data['board']:draw(rec)
def text(name,body,loc,size,col):
 curve=bpy.data.curves.new(name,'FONT');curve.body=body;curve.align_x='CENTER';curve.align_y='CENTER';curve.size=size
 ob=bpy.data.objects.new(name,curve);bpy.context.collection.objects.link(ob)
 ob.location=loc;ob.rotation_euler=(pi/2,0,0);ob.color=(*tuple(srgb(x) for x in col),1)
text("Logo","ANIME CARD WARS",(0,69.99,13.65),1.95,(.96,.93,.85))
text("Arena","A R E N A  •  D U E L O",(0,69.98,11.78),.78,(.51,.9,.9))
# Decorative stage in-game has exact same camera and geometry; no fake HUD.
s=bpy.context.scene;s.render.engine='BLENDER_WORKBENCH';s.render.resolution_x=1366;s.render.resolution_y=768;s.render.resolution_percentage=100
sh=s.display.shading;sh.light='STUDIO';sh.studio_light='paint.sl';sh.color_type='OBJECT';sh.show_shadows=False;sh.show_cavity=True
sh.cavity_type='BOTH';sh.curvature_ridge_factor=1.15;sh.curvature_valley_factor=.75;sh.show_specular_highlight=True;sh.show_object_outline=False
sh.background_type='WORLD';s.world.color=(.018,.026,.055)
s.view_settings.view_transform='Standard'
def camera_from(c):
 camd=bpy.data.cameras.new("Câmera estratégica");cam=bpy.data.objects.new("Câmera estratégica",camd);bpy.context.collection.objects.link(cam)
 R=Matrix([c[3:6],c[6:9],c[9:12]])
 m=(T@R).to_4x4();m.translation=coord(c[:3]);cam.matrix_world=m
 camd.type='PERSP';camd.sensor_fit='VERTICAL';camd.sensor_height=24;camd.lens=24/(2*math.tan(math.radians(21)));camd.clip_end=2500
 return cam
if len(args)>2 and args[2]=='close':
 # Enquadramento de ensaio de ataque (não é o shot automático do Studio).
 pos=Vector((16,7,18));look=Vector((0,1.5,-3))
 z=(pos-look).normalized();x=Vector((0,1,0)).cross(z).normalized();y=z.cross(x)
 R=Matrix((x,y,z)).transposed()
 s.camera=camera_from(list(pos)+[v for row in R for v in row])
else:s.camera=camera_from(data['camera'])
s.render.filepath=str(dest);bpy.ops.render.render(write_still=True)
