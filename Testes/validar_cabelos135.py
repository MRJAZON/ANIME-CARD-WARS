"""Verifica cada malha, atlas de cor, bytecode, modelo importado simulado, fallback e juntas.
O Lune não cria/renderiza EditableMesh; ensaia a integração com MeshParts substitutos.
"""
from pathlib import Path
import sys,json,numpy as np,trimesh
from bancada import run_luau,init,env,adapt,ROOT
sys.path.insert(0,str(ROOT/'Originais3D'))
from cabelos import mesh_for,EXTRA,KEYS,serialize
D=ROOT/'Originais3D'/'Cabelos'
data=json.loads((D/'manifesto.json').read_text())
keys=[key for keys in KEYS.values() for key in keys]+list(EXTRA)
assert set(keys)==set(data) and len(keys)==19
bundle=trimesh.load(D/'AnimeCarss-Cabelos-v135.glb',force='scene',process=False)
assert set(bundle.geometry)=={'Hair_'+k for k in keys}
for key in keys:
    m=EXTRA[key]() if key in EXTRA else mesh_for(key)
    source=trimesh.load(D/('Hair_'+key+'.glb'),force='scene',process=False)
    glb=source.geometry['Hair_'+key]
    # Faces e UV da paleta preservam os valores por faceta.
    assert np.allclose(glb.extents,m.extents,atol=2.e-5) and len(glb.faces)==len(m.faces)
    im=np.array(glb.visual.material.baseColorTexture.convert('RGB'))
    uv=glb.visual.uv;xy=np.clip((uv*[256,-256]+[0,256]).astype(int),0,255)
    colors=im[xy[:,1],xy[:,0]][glb.faces[:,0]]
    assert np.array_equal(colors,m.visual.face_colors[:,:3]),key
    welded=glb.copy();welded.merge_vertices(merge_tex=True,merge_norm=True)
    assert welded.is_watertight and welded.is_winding_consistent and welded.volume>0,key
    serialize(m) # quantização sem degenerações e orientação consistente
    assert np.isfinite(glb.vertex_normals).all()
    if key in KEYS['Naruto']:
        assert len(m.faces)>=696
    elif key not in EXTRA:
        assert len(m.faces)>690 and len(np.unique(colors,axis=0))>=6
    print(key,len(glb.faces),'triângulos; atlas e normais OK')
# Lune: simula a pasta criada pela importação do GLB. As MeshParts vazias
# servem somente para verificar caminho, cópia, troca, encaixe e escalas.
setup='''
local rs=Instance.new("Folder")
local pack=Instance.new("Folder");pack.Name="AnimeCarssCabelosV135";pack.Parent=rs
for _,key in {"NarutoBase","NarutoKurama1","NarutoBaryon","GaaraShippuden","GaaraFerido","GaaraGuerra","GaaraBeast","HakuClassico","HakuFerida","HakuEdo","TsunadeSenju","TsunadeHokage","TsunadeGuerra","HeadRoblox","VolumeBisel","Legado","SandWave","SandWall","SandSwirl"} do
 local node=Instance.new("Model");node.Name="Hair_"..key.."_Node";node.Parent=pack
 local p=Instance.new("MeshPart");p.Name="Malha";p.Size=Vector3.one;p.Parent=node
end
return rs
'''
def prep(n,s):
 s=adapt(n,s)
 if n=='Cabelos':s=s.replace('local RS=game:GetService("ReplicatedStorage")','local RS=require("./HairRS")')
 return s
code=r'''
local H=require("./Cabelos")
local meshes,triangles=H.validateData();assert(meshes==19 and triangles>16000);print(meshes,triangles,"malhas decodificadas")
local rs=require("./HairRS")
local forms=require("./Elenco")
local count=0
for _,f in forms do
 if f.key=="NarutoSage" or f.key=="Shukaku" then continue end
 local plain=require("./Originais").get(f.key)
 local originalCount=#plain:GetChildren()
 local hand=F.make(target,f.id,1,false)
 local field=F.make(target,f.id,1.25,false)
 assert(hand.model:GetAttribute("AnimeHairState")=="Cabelo3D+Cabeca+Bisel")
 assert(field.model:GetAttribute("AnimeHairState")=="Cabelo3D+Cabeca+Bisel")
 assert(not H.changed(hand.model) and not H.changed(field.model))
 local a=hand.model:FindFirstChild("Cabelo esculpido")
 local b=field.model:FindFirstChild("Cabelo esculpido")
 assert(a and b and a:IsA("MeshPart") and b:IsA("MeshPart") and a~=b)
 assert((b.Size-a.Size*1.25).Magnitude<.001)
 assert(a:GetAttribute("AnimeJoint")=="Hair" and a:GetAttribute("HairMesh")==true)
 local head=hand.model:FindFirstChild("Head")
 assert(head and head:IsA("MeshPart"))
 assert(#plain:GetChildren()==originalCount and not plain:FindFirstChild("Cabelo esculpido"))
 F.pose(hand,home,0,0,0,0)
 F.pose(field,CFrame.new(3,0,2)*CFrame.Angles(0,math.pi,0),0,0,0,0)
 assert(hand.skeleton and hand.skeleton.nodes.Hair and #hand.skeleton.nodes.Hair.items>=1)
 local before=a.CFrame;F.pose(hand,home,1,0,0,0);assert(a.CFrame~=before)
 -- Checagem numérica do recorte de cabeça + malha com dimensões reais.
 local Portrait=require("./Retrato3D")
 for _,aspect in {.76,.96,1.1,1.78} do
  F.pose(hand,home,0,0,0,0)
  local cam=Instance.new("Camera");Portrait.fit(hand,cam,Vector2.new(200*aspect,200))
  for _,p in ipairs({a,head}) do
   for _,x in {-1,1} do for _,y in {-1,1} do for _,z in {-1,1} do
    local point=cam.CFrame:PointToObjectSpace(p.CFrame:PointToWorldSpace(p.Size*V(x,y,z)*.5))
    local top=.5+point.Y/(2*point.Z*math.tan(math.rad(13)))
    local u=.5-point.X/(2*point.Z*math.tan(math.rad(13))*aspect)
    assert(top>.005 and u>0 and u<1,f.key.." recorte "..tostring(top).." "..tostring(u))
   end end end
  end
 end
 local stage=require("./Encenacao").new(f.key,if f.atk>0 then "attack" else "support",Vector3.zero,V(0,0,5),Vector3.zAxis,1,false)
 local s=require("./Encenacao").stage(stage,stage.plan.contact)
 F.pose(field,s.base,stage.plan.contact,0,0,0,nil,s.act)
 assert(a.Parent==hand.model and b.Parent==field.model)
 hand.model:Destroy();field.model:Destroy();count+=1
end
-- Rejeição do pacote como uma fonte não autorizada: fallback nativo ainda articula.
local pack=rs.AnimeCarssCabelosV135;pack.Name="AnimeCarss-Cabelos-v134"
assert(H.sourceStatus(forms[5].key):find("v134 importado"))
pack.Name="AnimeCarssCabelosV135";pack.Parent=nil
local f=forms[5]
local r=F.make(target,f.id,1,false)
assert(r.model:GetAttribute("AnimeHairState")=="Nativo")
assert(not r.model:FindFirstChild("Cabelo esculpido"))
F.pose(r,home,0,0,0,0)
pack.Parent=rs
assert(H.changed(r.model))
local upgraded=F.make(target,f.id,1,false)
assert(upgraded.model:GetAttribute("AnimeHairState")=="Cabelo3D+Cabeca+Bisel")
assert(not H.changed(upgraded.model) and r.model.Parent==target)
-- Duelo: mesmo gerador, clones realmente equipados com a malha.
local S=require("./Encenacao")
local FX=require("./Efeitos3D");local moving=F.make(target,forms[5].id,1,false)
for _,key in {"GaaraShippuden","GaaraFerido","GaaraBeast","Shukaku"} do
 local m=S.new(key,"attack",V(0,0,0),V(0,0,6),Vector3.zAxis,if key=="Shukaku" then 2 else 1,false)
 local p=FX.new(target,242);local seen=false
 for i=0,90 do
  local t=i*m.plan.duration/90;local s=S.stage(m,t);F.pose(moving,s.base,t,0,0,0,nil,s.act)
  FX.begin(p);FX.draw(p,m,s,moving,t,{V(0,1.4,6),V(3,1.4,5)});FX.finish(p)
  assert(p.n+p.meshN<=242)
  for j=1,p.meshN do local part=p.meshes[j].part;assert(part:IsA("MeshPart") and part:GetAttribute("FXMesh"));seen=true end
  for j=1,p.n do assert(p.parts[j].Shape~=Enum.PartType.Ball) end
 end
 assert(seen,key);FX.clear(p);assert(#p.meshes==0)
end
print("Cristas e paredes esculpidas integradas e limpeza confirmada em 4 sequências de areia.")
local twins=require("./Encenacao").twins(target,forms[1].id,1,false)
assert(#twins==2 and twins[1].model:FindFirstChild("Cabelo esculpido") and twins[2].model:FindFirstChild("Cabelo esculpido"))
-- Nenhum efeito sobre avatar do jogador/fallback duelista.
local duelist=F.make(target,"Rival",2,true)
assert(not duelist.model:GetAttribute("AnimeHairKey"))
local legacyId=nil
for id,c in pairs(require("./CardCatalog").cards) do if not c.visual then legacyId=id;break end end
local old=F.make(target,assert(legacyId),1,false)
assert(old.head:FindFirstChild("Cabelo esculpido") and old.model:GetAttribute("AnimeHairState")=="Cabelo3D+Cabeca+Bisel")
print(count,"formas, malha importada simulada, clones, escala, pose, fallback/upgrade, torso e cabeça; duelista preservado.")
'''
# Lune's cached imported cache invalidates on root removal only if its ancestor no longer a descendant of RS.
import subprocess
try:print(run_luau(init+code,'lune',env+'\nlocal ColorSequenceKeypoint,NumberSequenceKeypoint,UDim=rb.ColorSequenceKeypoint,rb.NumberSequenceKeypoint,rb.UDim\n',prep,capture=True,fixtures={'HairRS':setup}))
except subprocess.CalledProcessError as e:print(e.stdout,e.stderr);raise
