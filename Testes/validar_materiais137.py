"""Materiais de paleta v137: textura, orientação e integração das cópias.
Lune simula a importação do GLB; não declara render no Roblox Studio."""
import sys,json,numpy as np,trimesh
from bancada import run_luau,init,env,adapt,ROOT
sys.path.insert(0,str(ROOT/'Originais3D'))
from materiais137 import OUT,PALETTE,OLD
from acabamento136 import HAIR_KEYS,SAND_KEYS
m=json.loads((OUT/'manifesto.json').read_text())
sc=trimesh.load(OUT/'AnimeCarss-Materiais-v137.glb',force='scene',process=False)
assert set(sc.geometry)=={'Hair_'+k for k in m['assets']}|{'ACW_Origin','ACW_Front','ACW_Up','ACW_Right'}
for key in m['assets']:
 g=sc.geometry['Hair_'+key]
 assert np.isfinite(g.vertices).all() and np.isfinite(g.vertex_normals).all()
 assert np.isfinite(g.visual.uv).all()
 tex=np.array(g.visual.material.baseColorTexture)
 assert np.unique(tex.reshape(-1,tex.shape[-1]),axis=0).shape[0]>25,key
 closed=g.copy();closed.merge_vertices(merge_tex=True,merge_norm=True)
 assert closed.is_watertight and closed.is_winding_consistent,key
print(len(m['assets']),"superfícies, UV e textura válidas")
oldkeys=['NarutoBase','NarutoKurama1','NarutoBaryon','GaaraShippuden','GaaraFerido','GaaraGuerra','GaaraBeast','HakuClassico','HakuFerida','HakuEdo','TsunadeSenju','TsunadeHokage','TsunadeGuerra','HeadRoblox','VolumeBisel','Legado','SandWave','SandWall','SandSwirl']
def lua_list(xs):return '{'+','.join('"'+x+'"' for x in xs)+'}'
setup='''local rs=Instance.new("Folder")
local v135=Instance.new("Folder");v135.Name="AnimeCarssCabelosV135";v135.Parent=rs
local v136=Instance.new("Folder");v136.Name="AnimeCarssAcabamentoV136";v136.Parent=rs
local v137=Instance.new("Folder");v137.Name="AnimeCarssMateriaisV137";v137.Parent=rs
local function put(pack,key,pos)
 local n=Instance.new("Model");n.Name=key.."_Node";n.Parent=pack
 local r=Instance.new("MeshPart");r.Name="Malha";r.TextureID="";r.Size=Vector3.one;r.CFrame=CFrame.new(pos);r.Parent=n
 local mat=Instance.new("SurfaceAppearance");mat.Parent=r;r.Color=Color3.new(1,1,1);return r
end
for _,key in '''+lua_list(oldkeys)+''' do put(v135,"Hair_"..key,Vector3.zero) end
for _,key in '''+lua_list(HAIR_KEYS+SAND_KEYS)+''' do put(v136,"Hair_"..key,Vector3.zero) end
for _,key in '''+lua_list(m['assets'])+''' do put(v137,"Hair_"..key,Vector3.zero) end
local o=Vector3.new(0,0,5)
-- Different baked rotation in each pack: v136 180°, v137 90°.
for _,marker in {{"ACW_Origin",o},{"ACW_Front",o-Vector3.zAxis*2},{"ACW_Up",o+Vector3.yAxis*2},{"ACW_Right",o-Vector3.xAxis*2}} do put(v136,marker[1],marker[2]) end
for _,marker in {{"ACW_Origin",o},{"ACW_Front",o+Vector3.xAxis*2},{"ACW_Up",o+Vector3.yAxis*2},{"ACW_Right",o-Vector3.zAxis*2}} do put(v137,marker[1],marker[2]) end
return rs
'''
def prep(n,s):
 s=adapt(n,s)
 if n=='Cabelos':s=s.replace('local RS=game:GetService("ReplicatedStorage")','local RS=require("./HairRS")')
 return s
code=r'''
local H=require("./Cabelos")
local rs=require("./HairRS")
local count=0
local forms=require("./Elenco")
for _,form in forms do
 if form.key=="NarutoSage" or form.key=="Shukaku" or form.world then continue end
 local r=F.make(target,form.id,1,false)
 local field=F.make(target,form.id,1.2,false)
 local original=require("./Originais").get(form.key)
 local head=r.model:FindFirstChild("Head")
 assert(head:IsA("MeshPart") and head:GetAttribute("AnimeMaterialV137"):find("HeadSkin"))
 assert(head:FindFirstChildWhichIsA("SurfaceAppearance"))
 local real=assert(r.model:FindFirstChild("Cabelo esculpido"))
 if form.family=="Naruto" then
  assert(H.sourceStatus(form.key):find("v137 calibrado"))
  assert(real.CFrame:VectorToWorldSpace(Vector3.xAxis):Dot(Vector3.zAxis)>.999)
 else assert(H.sourceStatus(form.key):find("v136 calibrado")) end
 local painted=0
 for _,part in r.model:GetChildren() do
  if part:IsA("MeshPart") and part:GetAttribute("AnimeMaterialV137") then
   assert(part:FindFirstChildWhichIsA("SurfaceAppearance"),"revised texture missing")
   assert(part:GetAttribute("AnimeJoint"))
   painted+=1
  end
 end
 assert(painted>=16,form.key..tostring(painted))
 count+=painted
 assert(H.sourceStatus(form.key):find("materiais v137"))
 F.pose(r,home,0,0,0,0)
 F.pose(field,CFrame.new(4,0,2),.4,0,0,0)
 assert(r.skeleton and field.skeleton)
 r.model:Destroy();field.model:Destroy()
end
local mat=rs.AnimeCarssMateriaisV137
mat.Parent=nil
local r=F.make(target,forms[1].id,1,false)
assert(not H.sourceStatus(forms[1].key):find("materiais v137"))
assert(r.model.Head.Color~=Color3.new(1,1,1))
mat.Parent=rs
assert(H.changed(r.model))
local sh=F.make(target,"FormaShukaku",1,false)
assert(H.sourceStatus("Shukaku")=="v136|v136|v136|v136|v136")
assert(sh.model.Barriga:GetAttribute("AnimeSandMaterialV136"))
print(count,"clones com texturas v137 em 13 humanoides; fallback, orientação 90°, cor, articulação e v136 Shukaku.")
'''
import subprocess
try:print(run_luau(init+code,'lune',env,prep,capture=True,fixtures={'HairRS':setup}))
except subprocess.CalledProcessError as e:print(e.stdout,e.stderr);raise
