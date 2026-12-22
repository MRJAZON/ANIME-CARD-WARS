"""Extrai as juntas efetivamente animadas por Figuras para GLB e para o renderizador."""
from pathlib import Path
import sys,json,gzip,struct
import numpy as np,trimesh
from scipy.spatial.transform import Rotation
from esculpir import designs
from cabelos import mesh_for, body_mesh, textured, RAW, KEYS
HAIR_KEYS={k for keys in KEYS.values() for k in keys}
D=Path(__file__).resolve().parent
sys.path.insert(0,str(D.parent/'Testes'))
from bancada import run_luau,init,env,adapt
directory=D/'Malhas'
samples=D/'Amostras'
def slug(name):
 import unicodedata
 return unicodedata.normalize('NFD',name.replace(' • ','-').replace(' ','_')).encode('ascii','ignore').decode()

def record():
 fixture='''local rs=Instance.new("Folder");local pack=Instance.new("Folder");pack.Name="AnimeCarssCabelosV135";pack.Parent=rs
 for _,key in {"SandWave","SandWall","SandSwirl"} do local p=Instance.new("MeshPart");p.Name="Hair_"..key;p.Size=Vector3.one;p.Parent=pack end
 return rs'''
 def prep(name,code):
  code=adapt(name,code)
  if name=='Cabelos':code=code.replace('local RS=game:GetService("ReplicatedStorage")','local RS=require("./FXRS")')
  return code
 script=r'''
local stage=require("./Encenacao")
local fx=require("./Efeitos3D")
local portrait=require("./Retrato3D")
local models={}
local function transform(c) return {c:GetComponents()} end
local function piece(p,c)
 local shape=if p:IsA("MeshPart") then "Mesh:"..tostring(p:GetAttribute("FXMesh")) else p.Shape.Name
 return {p.Name,shape,{p.Size.X,p.Size.Y,p.Size.Z},{p.Color.R,p.Color.G,p.Color.B},transform(c),p.Transparency}
end
for _,v in require("./Elenco") do
 if v.key=="NarutoSage" then continue end
 local r=F.make(target,v.id,1,false)
 F.pose(r,home,0,0,0,0)
 local cam=Instance.new("Camera");portrait.fit(r,cam,Vector2.new(600,510))
 local obj={nodes={},parts={},frames={},key=v.key,name=r.model:GetAttribute("AnimeOriginal"),camera=transform(cam.CFrame)}
 models[v.key]=obj
 local b=r.skeleton
 for _,j in b.order do
  table.insert(obj.nodes,{j.name,j.parent,{j.pivot.X,j.pivot.Y,j.pivot.Z}})
  for _,it in j.items do
   local item=piece(it.part,it.bind)
   item[7]=j.name
   table.insert(obj.parts,item)
  end
 end
 local ground=V(0,0,5.3)
 local targets={ground+V(0,1.38,0)}
 if v.exclusive then table.insert(targets,ground+V(2.7,1.38,-.3)) end
 local kind=if v.atk==0 then "support" else "attack"
 local m=stage.new(v.key,kind,Vector3.zero,ground,Vector3.zAxis,#targets,false)
 local twins=if v.key=="NarutoBase" then stage.twins(target,v.id,1,false) else {}
 local pool=fx.new(target,242)
 local function save(t,action,selecting)
  fx.begin(pool)
  local opacity=0
  local extras={}
  local cloneHair={}
  if action then
   local s=stage.stage(m,t)
   opacity=s.alpha
   F.pose(r,s.base,t,0,0,0,nil,s.act)
   stage.lift(m,s,twins,t)
   local raw={Copa=true,Nuca=true,Ponta=true,["Têmpora"]=true,Mecha=true,Franja=true,["Rabo de cabelo"]=true,Coque=true,Fita=true,["Elástico"]=true}
   for _,twin in twins do
    local fade=twin.model:GetAttribute("AnimeFade") or 0
    local sk=twin.skeleton;local hair=sk and sk.nodes.Hair
    if hair then table.insert(cloneHair,{transform(hair.world),fade}) end
    for _,part in twin.model:GetChildren() do
     if part:IsA("BasePart") then
      local j=part:GetAttribute("AnimeJoint")
      if j=="Hair" and raw[part.Name] then continue end
      local a=piece(part,part.CFrame);a[6]=fade;a[7]="Clone";a[8]=j;table.insert(extras,a)
     end
    end
   end
   fx.draw(pool,m,s,r,t,targets)
  else
   F.pose(r,home,t,if selecting then .68 else 0,0,0)
   fx.ambient(pool,r,t,false)
  end
  fx.finish(pool)
  for i=1,pool.n do local p=pool.parts[i];table.insert(extras,piece(p,p.CFrame)) end
  for i=1,pool.meshN do local p=pool.meshes[i].part;table.insert(extras,piece(p,p.CFrame)) end
  local pose={}
  for _,j in b.order do table.insert(pose,transform(j.world)) end
  local hidden={}
  for _,j in b.order do if j.items[1] and j.items[1].part.Transparency>.98 then hidden[j.name]=true end end
  table.insert(obj.frames,{t,pose,extras,opacity,hidden,cloneHair})
 end
 local period=require("./Gestos").period(v.key)
 for i=0,60 do save(i*period/60,false,false) end
 save(.25,false,true)
 obj.impact=m.plan.contact
 obj.duration=m.plan.duration
 local count=math.ceil(m.plan.duration*30)
 for i=0,count do save(i*m.plan.duration/count,true,false) end
 fx.clear(pool)
 target:ClearAllChildren()
end
print(serde.encode("json",models))
'''
 return json.loads(run_luau(init+script,'lune',env,prep,capture=True,fixtures={'FXRS':fixture}))
def mat(cf):
 m=np.identity(4);m[:3,:3]=np.reshape(cf[3:],(3,3));m[:3,3]=cf[:3];return m
def mesh(kind):
 if kind=="Wedge":return trimesh.convex.convex_hull(np.array([[x,y,z] for x in [-.5,.5] for y,z in [(-.5,-.5),(-.5,.5),(.5,.5)]]))
 if kind=='Ball':return trimesh.creation.icosphere(subdivisions=2,radius=.5)
 if kind=='Cylinder':
  return trimesh.creation.cylinder(radius=.5,height=1,sections=24).apply_transform(trimesh.transformations.rotation_matrix(np.pi/2,[0,1,0]))
 return trimesh.creation.box()
def glb(obj):
 # Esqueleto de nós rígidos. Pai, pivô, orientação e deslocamento locais.
 sc=trimesh.Scene(base_frame='Origem')
 nodes=obj['nodes']
 pose={}
 for name,parent,pivot in nodes:
  pose[name]=trimesh.transformations.translation_matrix(pivot)
  sc.graph.update(frame_to=name,frame_from=parent or 'Origem',matrix=np.linalg.inv(pose.get(parent,np.eye(4)))@pose[name])
 n_meshes=0
 for i,(name,shape,size,rgb,cf,a,joint) in enumerate(obj['parts']):
  if obj['key'] in HAIR_KEYS and joint=='Hair' and name in RAW:continue
  detail=body_mesh(name,shape,size,rgb) if obj['key'] in HAIR_KEYS and joint not in ('Hair','Mask','RightWeapon','LeftWeapon','Bag') and (joint!='Head' or name=='Head') else None
  if detail is not None:
   g=textured(detail)
  else:
   g=mesh(shape).apply_scale(size)
   rgba=np.array([*rgb,1])*255
   g.visual=trimesh.visual.TextureVisuals(material=trimesh.visual.material.PBRMaterial(baseColorFactor=rgba.round().astype('uint8'),metallicFactor=0.,roughnessFactor=.74))
  assert np.isfinite(g.vertex_normals).all() and g.volume>0
  sc.add_geometry(g,parent_node_name=joint,node_name=f'{i:03}-{name}',geom_name=f'{i:03}-{name}',transform=np.linalg.inv(pose[joint])@mat(cf))
  n_meshes+=1
 if obj['key'] in HAIR_KEYS:
  g=textured(mesh_for(obj['key']))
  sc.add_geometry(g,parent_node_name='Hair',node_name='Cabelo_esculpido',geom_name='Cabelo_esculpido',transform=np.linalg.inv(pose['Hair']))
  n_meshes+=1
 buf=sc.export(file_type='glb',include_normals=True)
 n=struct.unpack_from('<I',buf,12)[0]
 gltf=json.loads(buf[20:20+n]);data=bytearray(buf[28+n:])
 idx={v['name']:i for i,v in enumerate(gltf['nodes'])}
 gltf['animations']=[]
 def write(arr,kind):
  x=np.asarray(arr,dtype='<f4')
  view=dict(buffer=0,byteOffset=len(data),byteLength=x.nbytes)
  data.extend(x.tobytes());gltf['bufferViews'].append(view)
  gltf['accessors'].append(dict(bufferView=len(gltf['bufferViews'])-1,componentType=5126,count=len(x),type=kind,min=x.min(axis=0).tolist(),max=x.max(axis=0).tolist()))
  return len(gltf['accessors'])-1
 for title,frames in [('Repouso',obj['frames'][:61]),('Habilidade',obj['frames'][62:])]:
  clip={'name':title,'channels':[],'samplers':[]}
  gltf['animations'].append(clip)
  times=write([[f[0]] for f in frames],'SCALAR')
  world={'':np.broadcast_to(np.eye(4),(len(frames),4,4))}
  for i,(name,parent,_) in enumerate(nodes):
   j=idx[name];node=gltf['nodes'][j];node.pop('matrix',None)
   world[name]=np.array([mat(f[1][i])@pose[name] for f in frames])
   local=np.linalg.inv(world[parent])@world[name]
   quat=Rotation.from_matrix(local[:,:3,:3]).as_quat()
   for t in range(1,len(quat)):
    if quat[t-1]@quat[t]<0:quat[t]*=-1
   for key,values,fmt in [('translation',local[:,:3,3],'VEC3'),('rotation',quat,'VEC4')]:
    if title=='Repouso':node[key]=values[0].tolist()
    clip['channels'].append(dict(sampler=len(clip['samplers']),target=dict(node=j,path=key)))
    clip['samplers'].append(dict(input=times,output=write(values,fmt),interpolation='LINEAR'))
 gltf['buffers'][0]['byteLength']=len(data)
 raw=json.dumps(gltf,separators=(',',':')).encode();raw+=b' '*(-len(raw)%4)
 out=struct.pack('<4sIII4s',b'glTF',2,28+len(raw)+len(data),len(raw),b'JSON')+raw+struct.pack('<I4s',len(data),b'BIN\0')+data
 path=directory/(slug(obj['name'])+'.glb');path.write_bytes(out)
 check=trimesh.load(path,force='scene',process=False)
 assert len(check.geometry)==n_meshes and np.isfinite(check.bounds).all()
 print(path.name,len(check.geometry),sum(len(m.faces) for m in check.geometry.values()),'triângulos')
if __name__=='__main__':
 directory.mkdir(exist_ok=True);samples.mkdir(exist_ok=True)
 result=record()
 assert len(result)==len(designs)==14
 for key,obj in result.items():
  (samples/(slug(obj['name'])+'.json.gz')).write_bytes(gzip.compress(json.dumps(obj,separators=(',',':')).encode(),mtime=0))
  glb(obj)
