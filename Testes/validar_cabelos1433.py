"""Valida GLB real e importações simuladas, incluindo ausência de marcadores, nome diferente,
textura ausente e recuperação do pacote original. Não é Roblox Studio."""
from pathlib import Path
import json,re,numpy as np,trimesh
from bancada import run_luau,init,env,adapt,ROOT
D=ROOT/'Originais3D'/'Cabelos143'
meta=json.loads((D/'manifesto.json').read_text())
scene=trimesh.load(D/'AnimeCarss-Cabelos-v1433.glb',force='scene',process=False)
keys=[key for key,v in meta.items() if v['importar']]
assert len(keys)==9 and len(meta)==11
assert set(scene.geometry)=={'ACW1433_Hair_'+k for k in keys}|{'ACW1433_Origin','ACW1433_Front','ACW1433_Up','ACW1433_Right'}
old=trimesh.load(ROOT.parents[1]/'v143-recovered'/'AnimeCarss-Cabelos-v143.glb',force='scene',process=False)
for key in keys:
 r=meta[key];m=scene.geometry['ACW1433_Hair_'+key]
 assert np.allclose(m.extents,r['dimensoes'],atol=1e-5),key
 assert np.isfinite(m.vertices).all() and np.isfinite(m.vertex_normals).all() and np.isfinite(m.visual.uv).all()
 assert len(m.faces)==r['triangulos'] and r['cores']>=7
 assert np.unique(np.asarray(m.visual.material.baseColorTexture).reshape(-1,3),axis=0).shape[0]>35
 closed=m.copy();closed.merge_vertices(merge_tex=True,merge_norm=True)
 assert closed.is_watertight and closed.is_winding_consistent,key
 if r.get('restaurado'):
  orig=old.geometry['Hair_'+key]
  assert np.allclose(m.vertices,orig.vertices,atol=1e-7) and np.array_equal(m.faces,orig.faces)
  assert np.allclose(m.visual.uv,orig.visual.uv,atol=1e-7)
  assert np.array_equal(np.asarray(m.visual.material.baseColorTexture),np.asarray(orig.visual.material.baseColorTexture)),key
print('9 malhas texturizadas; 3 restauradas com geometria, UV e atlas idênticos à v143.1.')
def catalog(root):
 rows={}
 for p in (root/'Fonte').glob('Cabelos143Dados[ABC].luau'):
  for line in p.read_text().splitlines():
   m=re.match(r'\s*(\w+)=\{centro=',line)
   if m:rows[m[1]]=line
 return rows
cur=catalog(ROOT);base1=catalog(ROOT.parents[1]/'v143-recovered'/'Fontes');base2=catalog(ROOT.parents[1]/'v1432'/'Fontes')
for k in keys:
 if meta[k].get('restaurado'):assert cur[k]==base1[k],k
for k in ('Tobi','SasoriMarionnette'):assert cur[k]==base2[k],k
print('5 registros Luau aprovados preservados byte a byte.')
entries='{'+','.join('{"'+k+'",Vector3.new('+','.join(map(str,meta[k]['layout']))+')}' for k in keys)+'}'
setup='''local rs=Instance.new("Folder")
local p=Instance.new("Folder");p.Name="Nome qualquer do importador";p.Parent=rs
local function orient(pos) return Vector3.new(pos.Z,pos.X,pos.Y) end
local function put(name,pos,parent,texture)
 local m=Instance.new("MeshPart");m.Name=name;m.CFrame=CFrame.new(orient(pos));m.Size=Vector3.one;m.Anchored=true;m.TextureID=if texture then "rbxassetid://12345" else "";m.Parent=parent
 return m
end
for _,entry in '''+entries+''' do put("ACW1433_Hair_"..entry[1].."_Mesh",entry[2],p,true) end
for _,entry in {{"Origin",Vector3.new(0,0,10)},{"Front",Vector3.new(0,0,12)},{"Up",Vector3.new(0,2,10)},{"Right",Vector3.new(2,0,10)}} do put("ACW1433_"..entry[1],entry[2],p,false) end
local old=Instance.new("Folder");old.Name="AnimeCarss-Cabelos-v143";old.Parent=rs
for _,k in {"KillerBeeShippuden","JirayaClassico","KaguyaOtsutsuki"} do put("Hair_"..k,Vector3.zero,old,true) end
for _,entry in {{"Origin",Vector3.new(0,0,10)},{"Front",Vector3.new(0,0,12)},{"Up",Vector3.new(0,2,10)},{"Right",Vector3.new(2,0,10)}} do put("ACW_"..entry[1],entry[2],old,false) end
return rs'''
def prep(n,s):
 s=adapt(n,s)
 if n=='Cabelos':s=s.replace('local RS=game:GetService("ReplicatedStorage")','local RS=require("./HairRS")')
 return s
code='''
local H=require("./Cabelos")
local rs=require("./HairRS")
local data=require("./Cabelos143Dados")
local n,tri=H.validateData();assert(n==30 and tri>26000)
local count=0
for _,v in require("./Elenco") do
 if not data[v.key] then continue end
 local r=F.make(target,v.id,1,false)
 local h=r.model:FindFirstChild("Cabelo esculpido")
 if v.key=="Tobi" or v.key=="SasoriMarionnette" then
  assert(not h and H.sourceStatus(v.key)=="modelo preservado",v.key);continue
 end
 assert(h and h:IsA("MeshPart") and h:GetAttribute("AnimeCalibradoV143"),v.key)
 local rec=data[v.key]
 assert((h.CFrame.Position-Vector3.new(table.unpack(rec.centro))).Magnitude<.0001,v.key)
 -- Fonte orientada em permutação cíclica: tamanho deve retornar ao eixo
 -- canônico corretamente. Testa a permutação com eixos cíclicos.
 local sx,sy,sz=h.Size.X,h.Size.Y,h.Size.Z
 assert(math.abs(sx-rec.size[3])<.001 and math.abs(sy-rec.size[1])<.001 and math.abs(sz-rec.size[2])<.001,v.key)
 assert(h.CFrame:VectorToWorldSpace(Vector3.yAxis):Dot(Vector3.xAxis)>.999,v.key)
 assert(H.sourceStatus(v.key):find("textura OK"),v.key)
 F.pose(r,home,0,0,0,0);assert(r.skeleton and r.skeleton.nodes.Hair)
 r.model:Destroy();count+=1
end
assert(count==9)
local pack=rs:FindFirstChild("Nome qualquer do importador")
for _,part in pack:GetChildren() do if not part.Name:find("_Hair_") then part:Destroy() end end
H.diagnose1433()
assert(H.sourceStatus("SasukeShippuden"):find("layout"),"fallback layout")
local sas=pack:FindFirstChild("ACW1433_Hair_SasukeShippuden_Mesh")
sas.TextureID=""
local r=F.make(target,"Sasuke@8:1",1,false)
local h=assert(r.model:FindFirstChild("Cabelo esculpido"))
assert(h.Color==Color3.fromHex("22252e") and H.sourceStatus("SasukeShippuden"):find("SEM TEXTURA"))
pack.Parent=nil;H.diagnose1433()
for _,k in {"KillerBeeShippuden","JirayaClassico","KaguyaOtsutsuki"} do assert(H.sourceStatus(k):find("v143 original"),k) end
assert(H.sourceStatus("SasukeShippuden"):find("malha não importada"))
print("9 clones calibrados, permutação cíclica, nomes flexíveis, layout sem marcadores, textura ausente, originais restaurados, 2 aprovados nativos.")
'''
print(run_luau(init+code,'lune',env,prep,capture=False,fixtures={'HairRS':setup}))
