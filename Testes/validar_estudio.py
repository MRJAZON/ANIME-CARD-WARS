"""Testes de tempo, geometria e enquadramento com as peças e os módulos reais no Lune."""
from bancada import run,ROOT
import json,gzip,struct,numpy as np,trimesh,sys
sys.path.insert(0,str(ROOT/"Originais3D"))
from cabelos import RAW,KEYS
HAIR_KEYS={k for keys in KEYS.values() for k in keys}
code=r'''
local S=require("./Encenacao")
local FX=require("./Efeitos3D")
local D=require("./Direcao3D")
local P=require("./Retrato3D")
local M=require("./Movimentos")
local Anim=require("./TropasAnime")
local total,frames,events=0,0,0
local low,high=1,0
local narrow=1
local minX,maxX=1,0
local maxPool=0
local function verify(c)
 for _,n in {c:GetComponents()} do assert(n==n and math.abs(n)<10000,"CFrame não finito") end
end
local function count(pool,name)
 local n=0;for i=1,pool.n do if pool.parts[i].Name==name then n+=1 end end;return n
end
for _,v in require("./Elenco") do
 if v.key=="NarutoSage" then continue end
 local model=Anim.template(v.id)
 assert(model and model==Anim.template(v.id) and model:GetAttribute("AnimeOriginal"))
 local r=F.make(target,v.id,1,false)
 F.pose(r,home,0,0,0,0)
 local b=r.skeleton
 assert(not r.missing and b and #b.order>=20 and r.model:FindFirstChildOfClass("Highlight"))
 for _,j in b.order do total+=#j.items end
 local heads={}
 for _,p in r.model:GetChildren() do
  if p:IsA("BasePart") then
   assert(p.Anchored and not p.CanQuery and not p.CanTouch and not p.CanCollide)
   if p:GetAttribute("AnimeJoint")=="Hair" or p:GetAttribute("AnimeJoint")=="Head" then table.insert(heads,p) end
  end
 end
 local foot=b.nodes.RightFoot.items[1].part
 local ref=foot.CFrame
 local head=b.nodes.Head.items[1].part
 local y0=head.CFrame.Y;local diff=0
 for _,aspect in {.76,.96,1.1,1.78} do
 F.pose(r,home,0,0,0,0)
 local cam=Instance.new("Camera")
 P.fit(r,cam,Vector2.new(200*aspect,200))
 for i=0,90 do
  F.pose(r,home,i/20,if aspect==.96 then .56 else 0,0,0)
  diff=math.max(diff,math.abs(y0-head.CFrame.Y))
  assert(foot.CFrame==ref,v.key.." pé móvel")
  if i%5~=0 then continue end
  local margin=1
  for _,p in heads do
   for _,x in {-1,1} do for _,y in {-1,1} do for _,z in {-1,1} do
    local q=cam.CFrame:PointToObjectSpace(p.CFrame:PointToWorldSpace(p.Size*V(x,y,z)*.5))
    local top=.5+q.Y/(2*q.Z*math.tan(math.rad(12.46)))
    local u=.5-q.X/(2*q.Z*math.tan(math.rad(12.46))*aspect)
    assert(u>0 and u<1,v.key.." "..u.." aspect "..aspect);narrow=math.min(narrow,u,1-u);if aspect==1.1 then minX=math.min(minX,u);maxX=math.max(maxX,u) end
    margin=math.min(margin,top)
   end end end
  end
  if aspect==1.1 then low=math.min(low,margin);high=math.max(high,margin) end
  assert(margin>.006,v.key.." margem "..margin)
 end
 end
 assert(diff>.014,v.key)
 local fx=FX.new(target,242)
 local actions={}
 if v.atk>0 then table.insert(actions,"attack") else assert(not M.states[v.key].ATTACK) end
 if v.heal then table.insert(actions,"support") end
 if v.key=="NarutoBaryon" then table.insert(actions,"banish") end
 if v.key=="GaaraBeast" then table.insert(actions,"transform") end
 for _,kind in actions do
  local src=V(1,.13,2);local dst=if kind=="transform" then src else V(3,.13,-5)
  local m=S.new(v.key,kind,src,dst,-Vector3.zAxis,if v.exclusive then 2 else 1,false)
  local dest={dst+V(0,1.38,0)}
  if v.exclusive then table.insert(dest,V(-3,1.51,-4)) end
  local doubles=if v.key=="NarutoBase" then S.twins(target,v.id,1,false) else {}
  if v.key=="NarutoBase" then assert(#doubles==2 and doubles[1].model~=r.model) end
  local previous=-1
  local steps=0
  for i=0,80 do
   local t=i*m.plan.duration/80
   local s=S.stage(m,t)
   verify(s.base)
   assert(s.alpha>=0 and s.alpha<=1)
   F.pose(r,s.base,t,0,0,0,nil,s.act)
   S.lift(m,s,doubles,t)
   FX.begin(fx);FX.draw(fx,m,s,r,t,dest);FX.finish(fx)
   local normal=CFrame.lookAt(V(0,18,19),Vector3.zero)
   local camera,center,fov=D.frame(m,s,dest,t,Vector2.new(1366,768),normal,false)
   verify(camera);assert(center.X==center.X and fov>35 and fov<=42)
   if i==0 or i==80 then assert((camera.Position-normal.Position).Magnitude<.002) end
   if s.alpha>.52 and previous<=.52 and v.key=="NarutoKurama1" then steps+=1 end
   previous=s.alpha
   if v.key=="NarutoBaryon" and kind=="attack" and s.q>.24 and s.q<.52 then assert(count(fx,"Núcleo escuro")==3) end
   if v.key=="HakuClassico" and s.q>.55 and s.q<.93 then assert(count(fx,"Agulha lançada")==3) end
   if v.key=="HakuEdo" and s.q>.46 and s.q<1 then assert(count(fx,"Espelho")==4 and count(fx,"Agulha lançada")<=3) end
   for _,j in b.order do verify(j.world) end
   for j=1,fx.n do local p=fx.parts[j];verify(p.CFrame);assert(not p.CanQuery) end
   maxPool=math.max(maxPool,fx.n);frames+=1
  end
  if v.key=="NarutoKurama1" then assert(steps==3) end
  if v.key=="TsunadeGuerra" and kind=="attack" then
   local a=S.stage(m,m.plan.contact*.68).act;local b2=S.stage(m,m.plan.contact).act
   assert(a.strike>.99 and a.other==0 and b2.strike==0 and b2.other>.99)
  end
  if v.key=="HakuEdo" then
   for i,at in m.plan.pulses do
    local s=S.stage(m,m.plan.contact*at)
    assert(s.alpha<.01 and (s.base.Position-S.portal(m,i,3)).Magnitude<.7)
    if i<3 then assert(S.stage(m,m.plan.contact*(at+.028)).alpha>.9) end
   end
  end
  if kind=="support" then
   local t=m.plan.contact;local s=S.stage(m,t);F.pose(r,s.base,t,0,0,0,nil,s.act)
   local gap=(F.emitter(r,"RightHand")-dest[1]).Magnitude
   print(v.key,"distância mão/centro",string.format("%.3f",gap))
   assert(gap<.52)
  end
  local last=S.stage(m,m.plan.duration)
  assert((last.base.Position-src).Magnitude<.001 and last.alpha<.001 and last.phase=="IDLE")
  events+=1
 end
 FX.begin(fx);FX.guard(fx,V(0,1,0),Vector3.zAxis,.08);FX.finish(fx)
 assert(count(fx,"Trinca")==14)
 FX.clear(fx);assert(#fx.parts==0)
 target:ClearAllChildren()
end
print(total,"peças",events,"sequências",frames,"amostras",maxPool,"partes no pico do lote")
print(string.format("Retratos 1,10x selecionados: topo %.2f%% a %.2f%%, cabeça em X %.2f%% a %.2f%%",100*low,100*high,100*minX,100*maxX))
print("Margem lateral mínima nas quatro proporções",narrow);assert(narrow>0)
assert(total==1388 and events==18 and minX>0 and maxX<1)
'''
print(run(code))
d=ROOT/'Originais3D'
assert len(list((d/'Malhas').glob('*.glb')))==14
tri=0
for f in sorted((d/'Malhas').glob('*.glb')):
 b=f.read_bytes()
 assert b[:4]==b'glTF' and len(b)==struct.unpack_from('<I',b,8)[0]
 length=struct.unpack_from('<I',b,12)[0]
 g=json.loads(b[20:20+length])
 obj=json.loads(gzip.decompress((d/'Amostras'/(f.stem+'.json.gz')).read_bytes()))
 raw=sum(1 for p in obj['parts'] if p[6]=='Hair' and p[0] in RAW) if obj['key'] in HAIR_KEYS else 0
 assert len(g['meshes'])==len(obj['parts'])-raw+(1 if obj['key'] in HAIR_KEYS else 0) and len(g['animations'])==2
 sc=trimesh.load(f,force='scene',process=False)
 assert np.isfinite(sc.bounds).all() and 2.2<sc.extents[1]<3.6
 for key,mesh in sc.geometry.items():
  welded=mesh.copy();welded.merge_vertices(merge_tex=True,merge_norm=True)
  assert welded.is_winding_consistent and welded.is_watertight and welded.volume>0
  assert np.isfinite(mesh.vertex_normals).all()
  tri+=len(mesh.faces)
 for anim in g['animations']:
  assert len(anim['channels'])==len(obj['nodes'])*2
  for track in anim['samplers']:
   for which in ['input','output']:
    a=g['accessors'][track[which]];v=g['bufferViews'][a['bufferView']]
    data=np.frombuffer(b,'<f4',v['byteLength']//4,offset=28+length+v['byteOffset'])
    assert np.isfinite(data).all()
    if which=='input':assert (np.diff(data)>0).all()
    if a['type']=='VEC4':assert np.allclose(np.linalg.norm(data.reshape((-1,4)),axis=1),1)
print('14 GLB, 28 clipes,',tri,'triângulos, malhas fechadas, normais finitas e rotações unitárias.')
