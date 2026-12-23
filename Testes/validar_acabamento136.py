"""Importação simulada: marcadores, materiais, clones e animação. Não executa Studio."""
import sys,json,numpy as np,trimesh
from bancada import run_luau,init,env,adapt,ROOT
sys.path.insert(0,str(ROOT/'Originais3D'))
from acabamento136 import sculpt,HAIR_KEYS,SAND_KEYS,OUT
sc=trimesh.load(OUT/'AnimeCarss-Acabamento-v136.glb',force='scene',process=False)
meta=json.loads((OUT/'manifesto.json').read_text())
assert set(sc.geometry)=={'Hair_'+k for k in HAIR_KEYS+SAND_KEYS}|{'ACW_Origin','ACW_Front','ACW_Up','ACW_Right'}
for k in HAIR_KEYS+SAND_KEYS:
 m=sc.geometry['Hair_'+k]
 assert np.isfinite(m.vertices).all() and np.isfinite(m.vertex_normals).all()
 assert np.isfinite(m.visual.uv).all()
 tex=np.array(m.visual.material.baseColorTexture)
 assert tex.shape[0]>=128 and np.unique(tex.reshape(-1,tex.shape[-1]),axis=0).shape[0]>100
 welded=m.copy();welded.merge_vertices(merge_tex=True,merge_norm=True)
 assert welded.is_watertight and welded.is_winding_consistent
 if k in HAIR_KEYS:assert np.allclose(m.extents,meta[k]['size'],atol=1e-5) and len(m.faces)==meta[k]['faces']
 print(k,len(m.faces),'faces, textura',tex.shape[:2])
pts={k:sc.graph[k][0][:3,3] for k in ['ACW_Origin','ACW_Front','ACW_Up','ACW_Right']}
o=pts['ACW_Origin'];assert np.allclose(pts['ACW_Front']-o,[0,0,2]);assert np.allclose(pts['ACW_Up']-o,[0,2,0]);assert np.allclose(pts['ACW_Right']-o,[2,0,0])
oldkeys=['NarutoBase','NarutoKurama1','NarutoBaryon','GaaraShippuden','GaaraFerido','GaaraGuerra','GaaraBeast','HakuClassico','HakuFerida','HakuEdo','TsunadeSenju','TsunadeHokage','TsunadeGuerra','HeadRoblox','VolumeBisel','Legado','SandWave','SandWall','SandSwirl']
def lua_list(xs):return '{'+','.join('"'+x+'"' for x in xs)+'}'
setup='''local rs=Instance.new("Folder")
local p=Instance.new("Folder");p.Name="AnimeCarssCabelosV135";p.Parent=rs
local pnew=Instance.new("Folder");pnew.Name="AnimeCarssAcabamentoV136";pnew.Parent=rs
local function put(pack,key,pos)
 local n=Instance.new("Model");n.Name=key.."_Node";n.Parent=pack
 local r=Instance.new("MeshPart");r.Name="Malha";r.TextureID="";r.Size=Vector3.one;r.CFrame=CFrame.new(pos);r.Parent=n
 local mat=Instance.new("SurfaceAppearance");mat.Parent=r;r.Color=Color3.new(1,1,1)
 return r
end
for _,key in '''+lua_list(oldkeys)+''' do put(p,"Hair_"..key,Vector3.zero) end
for _,key in '''+lua_list(HAIR_KEYS+SAND_KEYS)+''' do put(pnew,"Hair_"..key,Vector3.new(0,0,0)) end
local base=Vector3.new(0,0,5)
-- Simulate a 180 degree importer rotation baked into the mesh coordinates.
for _,marker in {{"ACW_Origin",base},{"ACW_Front",base-Vector3.zAxis*2},{"ACW_Up",base+Vector3.yAxis*2},{"ACW_Right",base-Vector3.xAxis*2}} do
 put(pnew,marker[1],marker[2])
end
return rs
'''
def prep(n,s):
 s=adapt(n,s)
 if n=='Cabelos':s=s.replace('local RS=game:GetService("ReplicatedStorage")','local RS=require("./HairRS")')
 return s
code=r'''
local H=require("./Cabelos")
local forms=require("./Elenco")
local rs=require("./HairRS")
local pnew=rs.AnimeCarssAcabamentoV136
local pold=rs.AnimeCarssCabelosV135
local count,materialCount=0,0
for _,form in forms do
 if form.key=="NarutoSage" then continue end
 local model=F.make(target,form.id,1,false)
 local field=F.make(target,form.id,1.25,false)
 if form.key=="Shukaku" then
  assert(H.sourceStatus("Shukaku")=="v136|v136|v136|v136|v136")
  for _,p in model.model:GetDescendants() do
   if p:IsA("MeshPart") and p:GetAttribute("AnimeSandMaterialV136") then
    assert(p:GetAttribute("AnimeJoint")~=nil and p:FindFirstChildWhichIsA("SurfaceAppearance"))
    materialCount+=1
   end
  end
  assert(materialCount>=10)
 else
  local real=assert(model.model:FindFirstChild("Cabelo esculpido"))
  local clone=assert(field.model:FindFirstChild("Cabelo esculpido"))
  if form.family=="Gaara" or form.family=="Haku" or form.family=="Tsunade" then
   assert(real:GetAttribute("AnimeCalibradoV136"),form.key)
   assert(H.sourceStatus(form.key):find("v136 calibrado"))
   assert(real.CFrame.LookVector:Dot(Vector3.zAxis)>.999) -- correction is 180° (LookVector becomes +Z).
   assert((clone.Size-real.Size*1.25).Magnitude<.001)
   count+=1
  else
   assert(real:GetAttribute("AnimeCalibradoV136")==nil and H.sourceStatus(form.key):find("v135 importado"))
  end
  local orig=require("./Originais").get(form.key)
  local head=model.model:FindFirstChild("Head")
  local head0=orig:FindFirstChild("Head")
  assert(head and head0 and head.Color==head0.Color)
  assert(not head:FindFirstChildWhichIsA("SurfaceAppearance"),"bug branco deve ser removido só do volume")
  assert(real:FindFirstChildWhichIsA("SurfaceAppearance"),"cabelo precisa da textura")
 end
 F.pose(model,home,0,0,0,0)
 F.pose(field,CFrame.new(5,0,3)*CFrame.Angles(0,math.pi,0),0,0,0,0)
 assert(model.skeleton and field.skeleton and #model.skeleton.order>2)
 -- Action same client path, RigTropa binds copied joints.
 local S=require("./Encenacao")
 local m=S.new(form.key,if form.atk>0 then "attack" else "support",home.Position,Vector3.new(0,0,5),Vector3.zAxis,1,false)
 local sample=S.stage(m,m.plan.contact)
 F.pose(model,sample.base,m.plan.contact,0,0,0,nil,sample.act)
 model.model:Destroy();field.model:Destroy()
end
assert(count==10)
-- New asset absent: old hairs and palette fallback remain active.
pnew.Parent=nil
assert(H.sourceStatus("GaaraShippuden"):find("v135 importado"))
assert(H.sourceStatus("Shukaku"):find("nativo"))
local fallback=F.make(target,"FormaShukaku",1,false)
assert(fallback.model:GetAttribute("AnimeHairState")=="Areia nativa")
assert(fallback.model:FindFirstChild("Barriga").Color==Color3.fromHex("dbb77a"))
pnew.Parent=rs
assert(H.changed(fallback.model))
print(count,"cabelos calibrados; Shukaku",materialCount,"malhas texturizadas; troca de versão, cor, articulação e mão/campo.")
'''
import subprocess
try: print(run_luau(init+code,'lune',env,prep,capture=True,fixtures={'HairRS':setup}))
except subprocess.CalledProcessError as e:print(e.stdout,e.stderr);raise
