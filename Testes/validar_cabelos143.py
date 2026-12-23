"""Verifica GLB texturizado e integração real dos clones; mock da importação, não Studio."""
from pathlib import Path
import json, numpy as np, trimesh, subprocess
from bancada import run_luau,init,env,adapt,ROOT
d=ROOT/'Originais3D'/'Cabelos143'
meta=json.loads((d/'manifesto.json').read_text())
scene=trimesh.load(d/'AnimeCarss-Cabelos-v1432.glb',force='scene',process=False)
assert len(meta)==11
assert set(scene.geometry)=={'Hair_'+k for k in meta}|{'ACW_Origin','ACW_Front','ACW_Up','ACW_Right','ACW_V1432'}
for key,r in meta.items():
 m=scene.geometry['Hair_'+key]
 assert np.allclose(m.extents,r['dimensoes'],atol=1e-5)
 assert np.isfinite(m.vertices).all() and np.isfinite(m.vertex_normals).all() and np.isfinite(m.visual.uv).all()
 assert len(m.faces)==r['triangulos'] and r['cores']>=7
 assert np.unique(np.asarray(m.visual.material.baseColorTexture).reshape(-1,3),axis=0).shape[0]>35
 closed=m.copy();closed.merge_vertices(merge_tex=True,merge_norm=True)
 assert closed.is_watertight and closed.is_winding_consistent,key
print(len(meta),'cabelos fechados, atlas, UV, normais válidas, 5 marcadores.')
keys='{'+','.join('"'+k+'"' for k in meta)+'}'
setup='''local rs=Instance.new("Folder");local p=Instance.new("Folder");p.Name="AnimeCarssCabelosV1432";p.Parent=rs
local function put(key,pos)
 local m=Instance.new("MeshPart");m.Name=key;m.CFrame=CFrame.new(pos);m.Size=Vector3.one;m.Anchored=true;m.TextureID="";m.Parent=p
 local t=Instance.new("SurfaceAppearance");t.Parent=m
 return m
end
for _,k in '''+keys+''' do put("Hair_"..k,Vector3.zero) end
local o=Vector3.new(0,0,8)
for _,v in {{"ACW_Origin",o},{"ACW_Front",o+Vector3.xAxis*2},{"ACW_Up",o+Vector3.yAxis*2},{"ACW_Right",o-Vector3.zAxis*2},{"ACW_V1432",o-Vector3.xAxis*2}} do put(v[1],v[2]) end
return rs'''
def prep(n,s):
 s=adapt(n,s)
 if n=='Cabelos':s=s.replace('local RS=game:GetService("ReplicatedStorage")','local RS=require("./HairRS")')
 return s
code='''
local H=require("./Cabelos")
local rs=require("./HairRS")
local data=require("./Cabelos143Dados")
local n,tri=H.validateData()
assert(n==30 and tri>26000)
local count=0
for _,v in require("./Elenco") do
 if not data[v.key] then continue end
 local r=F.make(target,v.id,1,false)
 local h=assert(r.model:FindFirstChild("Cabelo esculpido"))
 assert(h:IsA("MeshPart") and h:GetAttribute("AnimeCalibradoV143"))
 assert(h:FindFirstChildWhichIsA("SurfaceAppearance"))
 assert(H.sourceStatus(v.key)=="v143.2 calibrado")
 local record=data[v.key]
 local expected=Vector3.new(table.unpack(record.centro))
 assert((h.CFrame.Position-expected).Magnitude<.0001)
 assert(h.CFrame:VectorToWorldSpace(Vector3.xAxis):Dot(Vector3.zAxis)>.999)
 local originals=0
 for _,p in r.model:GetChildren() do if p:IsA("BasePart") and p:GetAttribute("AnimeJoint")=="Hair" and p~=h then originals+=1 end end
 assert(originals==0,v.key.." hair dupe "..originals)
 F.pose(r,home,0,0,0,0)
 assert(r.skeleton and r.skeleton.nodes.Hair)
 r.model:Destroy();count+=1
end
assert(count==11)
local pack=rs.AnimeCarssCabelosV1432;pack.Parent=nil
local f=F.make(target,"Sasuke@8:1",1,false)
assert(f.model:FindFirstChild("Cabelo esculpido")==nil)
assert(H.sourceStatus("SasukeShippuden")=="mechas nativas")
pack.Parent=rs
assert(H.changed(f.model))
local marker=pack.ACW_V1432;marker.Parent=nil
assert(H.sourceStatus("SasukeShippuden")=="mechas nativas","pacote antigo não deve ser usado")
marker.Parent=pack
local missing=pack.Hair_SasukeShippuden:FindFirstChildWhichIsA("SurfaceAppearance")
missing:Destroy()
local native=F.make(target,"Sasuke@8:1",1,false)
assert(not native.model:FindFirstChild("Cabelo esculpido"),"sem textura deve usar fallback")
print(count,"clones 90 graus, centro exato, sem duplicar cabelo, rig, fallback ausente/sem textura.")
'''
try:print(run_luau(init+code,'lune',env,prep,capture=True,fixtures={'HairRS':setup}))
except subprocess.CalledProcessError as e:print(e.stdout,e.stderr);raise
