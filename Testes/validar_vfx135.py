"""Ensaios do VFX nativo e dos efeitos opcionais, sem renderizar Roblox.
Asserções cobrem intensidade, formas de areia, orçamento, finitude e limpeza.
"""
from bancada import run,init,env,adapt,run_luau
import subprocess
print(run(r'''
local S=require("./Encenacao")
local FX=require("./Efeitos3D")
local M=require("./Movimentos")
local forms=require("./Elenco")
local sequenceCount=0
local maxDesktop,maxMobile=0,0
for _,form in forms do
 if form.key=="NarutoSage" then continue end
 local rig=F.make(target,form.id,1,false)
 F.pose(rig,home,0,0,0,0)
 local kinds={}
 if form.atk>0 then table.insert(kinds,"attack") end
 if form.heal then table.insert(kinds,"support") end
 if form.key=="NarutoBaryon" then table.insert(kinds,"banish") end
 if form.key=="GaaraBeast" then table.insert(kinds,"transform") end
 for _,kind in kinds do
  local src,dst=V(0,0,0),if kind=="transform" then V(0,0,0) else V(0,0,6)
  local destinations={dst+V(0,1.45,0)}
  if form.exclusive then table.insert(destinations,V(-3,1.45,5)) end
  local move=S.new(form.key,kind,src,dst,Vector3.zAxis,#destinations,false)
  local sandy=form.key:sub(1,5)=="Gaara" or form.key=="Shukaku"
  local max=0;local unique={};local wedges=0;local last=0
  for _,cap in {242,136} do
   local pool=FX.new(target,cap)
   for i=0,120 do
    local t=i*move.plan.duration/120
    local sample=S.stage(move,t);F.pose(rig,sample.base,t,0,0,0,nil,sample.act)
    FX.begin(pool);FX.draw(pool,move,sample,rig,t,destinations);FX.finish(pool)
    local count=pool.n;max=math.max(max,count)
    assert(count<=cap)
    if cap==242 then maxDesktop=math.max(maxDesktop,count) else maxMobile=math.max(maxMobile,count) end
    for j=1,count do
     local p=pool.parts[j]
     assert(not p.CanCollide and not p.CanQuery and not p.CanTouch)
     for _,v in {p.CFrame:GetComponents()} do assert(v==v and math.abs(v)<10000) end
     assert(p.Size.X>0 and p.Size.Y>0 and p.Size.Z>0)
     if sandy then
      assert(p.Shape~=Enum.PartType.Ball,form.key..": "..p.Name)
      if p.Shape==Enum.PartType.Wedge then wedges+=1 end
     end
     unique[p.Name]=true
    end
   end
   FX.begin(pool);FX.finish(pool)
   for _,p in ipairs(pool.parts) do assert(p.Transparency==1) end
   FX.clear(pool);assert(#pool.parts==0)
  end
  if sandy then assert(wedges>0 and max>=30,form.key)
   local pool=FX.new(target,136);FX.begin(pool);FX.ambient(pool,rig,1,false);FX.finish(pool)
   for i=1,pool.n do assert(pool.parts[i].Shape~=Enum.PartType.Ball) end
   FX.clear(pool)
  end
  local names=0;for _ in pairs(unique) do names+=1 end
  assert(names>=3 and max>=18,form.key..kind)
  assert(move.plan.duration>=1.75 and move.plan.duration<=3.45 and move.plan.duration-move.plan.contact>=.80)
  print(form.key,kind,move.plan.duration,"s, pico",max,"elementos,",names,"formas")
  sequenceCount+=1
 end
 target:ClearAllChildren()
end
assert(sequenceCount==18 and maxDesktop<=242 and maxMobile<=136)
print("18 técnicas, duas qualidades, areia sem esfera, pico",maxDesktop,maxMobile,"limite de partículas 3D respeitado")
'''))
# Native particle and camera effects mocked only at service boundaries.
shim=env+'''
local NumberSequenceKeypoint,ColorSequenceKeypoint,UDim=rb.NumberSequenceKeypoint,rb.ColorSequenceKeypoint,rb.UDim

local debris={AddItem=function(_,a,t) a:SetAttribute("RemoverEm",t) end}
local tween={Create=function(_,obj,info,goal) return {Play=function() for k,v in goal do obj[k]=v end end} end}
local TweenInfo={new=function(...) return {} end}
game.GetService=function(_,name)
 if name=="TweenService" then return tween
 elseif name=="Debris" then return debris
 elseif name=="UserInputService" then return {TouchEnabled=false}
 else return workspace end
end
'''
code='''
local VFX=require("./ImpactoFX")
local cam=Instance.new("Camera")
local f=VFX.new(cam)
local M=require("./Movimentos")
local p=M.plan("GaaraShippuden","attack",1,false,false)
VFX.frame(f,p,"GaaraShippuden","attack",p.contact+.01,false)
assert(f.bloom.Enabled and f.bloom.Intensity>0 and f.tone.Enabled)
VFX.frame(f,p,"GaaraShippuden","attack",p.contact,true)
assert(not f.bloom.Enabled and not f.tone.Enabled)
VFX.destroy(f)
assert(#cam:GetChildren()==0)
local container=Instance.new("Folder");container.Parent=target
for _,key in {"GaaraShippuden","NarutoBase","HakuClassico","TsunadeGuerra","Shukaku"} do
 VFX.emit(container,key,"attack",Vector3.zero,true)
 local effect=container:GetChildren()[#container:GetChildren()]
 assert(effect:GetAttribute("RemoverEm")==1.1 or math.abs(effect:GetAttribute("RemoverEm")-1.1)<.001)
 local emitted=0;for _,a in effect:GetChildren() do if a:IsA("ParticleEmitter") then emitted+=a:GetAttribute("Emitido") end end
 assert(emitted>0 and emitted<100)
end
container:ClearAllChildren();assert(#container:GetChildren()==0)
print("PointLight, ParticleEmitter nativos (emissão simulada), Bloom e ColorCorrection: limite, reset e limpeza")
'''
def impact_adapter(n,s):
 s=adapt(n,s)
 if n=="ImpactoFX":s=s.replace('p:Emit(math.max(1,math.floor(count*(if mobile then .54 else 1))))','p:SetAttribute("Emitido",math.max(1,math.floor(count*(if mobile then .54 else 1))))')
 return s
try: print(run_luau(init+code,'lune',shim,impact_adapter,capture=True))
except subprocess.CalledProcessError as e: print(e.stdout,e.stderr);raise
