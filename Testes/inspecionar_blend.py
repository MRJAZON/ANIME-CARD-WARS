"""blender -b ModelosTropa/Naruto_Sage_R6.blend --python-exit-code 1 --python Testes/inspecionar_blend.py"""
import bpy
from mathutils.bvhtree import BVHTree
s=bpy.context.scene
objects={o.name:o for o in s.objects if o.type=='MESH'}
assert len(objects)==12 and sum(len(o.data.polygons) for o in objects.values())==8456
assert s.frame_end==181 and s.render.fps==20 and all(o.animation_data.action for o in objects.values())
assert any(i.packed_file for i in bpy.data.images)
def tree(o):
 return BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[p.vertices[:] for p in o.data.polygons],all_triangles=True)
pairs=[('RightArm','LeftArm')]+[(a,b) for a in ['RightArm','LeftArm'] for b in ['Torso','Head','Hair','Scroll','Collar','Cloak']]
counts={p:[] for p in pairs}
for frame in range(1,s.frame_end+1):
 s.frame_set(frame)
 trees={k:tree(objects[k]) for k in set(x for p in pairs for x in p)}
 for p in pairs:
  if trees[p[0]].overlap(trees[p[1]]):counts[p].append(frame)
print('Quadros com contato ou interseção de triângulos em 181 amostras')
for p,hits in counts.items():
 print('/'.join(p),len(hits),('primeiro e último',hits[0],hits[-1]) if hits else '')
assert not any(counts.values()),counts
