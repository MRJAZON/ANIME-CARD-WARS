"""Bateria do elenco v138: amostra real dos módulos em Lune, não Roblox Studio."""
import json,math,sys,hashlib
from pathlib import Path
import numpy as np
from bancada import run
src=r'''
local S=require("./Encenacao")
local G=require("./Gestos")
local M=require("./Movimentos")
local forms=require("./Elenco")
local output={}
local function v3(p) return {p.X,p.Y,p.Z} end
local function finite(cf)
 for _,v in {cf:GetComponents()} do assert(v==v and math.abs(v)<1e5) end
end
local function delta(a,b)
 local _,angle=a:ToObjectSpace(b):ToAxisAngle()
 local v=math.abs(angle)%(2*math.pi)
 return math.deg(math.min(v,2*math.pi-v))
end
for _,form in forms do
 if form.key=="NarutoSage" or form.world then continue end
 local r=F.make(target,form.id,1,false)
 F.pose(r,home,0,0,0,0)
 local b=assert(r.skeleton)
 local actions={}
 if form.atk>0 then table.insert(actions,"attack") end
 if form.heal then table.insert(actions,"support") end
 if form.key=="NarutoBaryon" then table.insert(actions,"banish") end
 if form.key=="GaaraBeast" then table.insert(actions,"transform") end
 for _,kind in actions do
  local ground=V(0,0,5.3)
  local m=S.new(form.key,kind,Vector3.zero,ground,Vector3.zAxis,if form.key=="Shukaku" and kind=="attack" then 2 else 1,false)
  local basePlan=M.plan(form.key,kind,if form.key=="Shukaku" and kind=="attack" then 2 else 1,false,false)
  assert(m.plan.contact==basePlan.contact and m.plan.duration==basePlan.duration)
  local first=S.stage(m,0);F.pose(r,first.base,0,0,0,0,nil,first.act)
  local initial={}
  for _,j in b.order do initial[j.name]=first.base:ToObjectSpace(j.world) end
  local out={key=form.key,kind=kind,contact=m.plan.contact,duration=m.plan.duration,frames={},peak=0,torso=0,handGap=0,feet=1e6}
  local function poseAt(age,clock)
   local s=S.stage(m,age);F.pose(r,s.base,clock,0,0,0,nil,s.act)
   return s
  end
  local count=math.ceil(m.plan.duration*60)
  for i=0,count do
   local age=i*m.plan.duration/count
   local s=poseAt(age,age)
   finite(s.base)
   assert(s.alpha==s.alpha and s.alpha>=-.001 and s.alpha<=1.001,form.key.." alpha")
   assert(s.act.t==s.act.t and s.q==s.q and s.q>=0 and s.q<=1.001)
   local f={t=age,alpha=s.alpha,base={s.base:GetComponents()},parts={}}
   for _,j in b.order do
    finite(j.world)
    local current=s.base:ToObjectSpace(j.world)
    local angle=delta(initial[j.name],current)
    out.peak=math.max(out.peak,angle)
    if j.name=="Torso" or j.name=="UpperTorso" then out.torso=math.max(out.torso,angle) end
    for _,item in j.items do
     local p=item.part
     if p.Name=="Colete" or p.Name=="Antebraço" or p.Name=="Mão" or p.Name=="Sandália" or p.Name=="Sola" or p.Name=="Pata" or p.Name=="Garra" or p.Name=="Head" then
      table.insert(f.parts,{j=j.name,n=p.Name,cf={p.CFrame:GetComponents()},size={p.Size.X,p.Size.Y,p.Size.Z}})
     end
     if j.name:find("Foot") and s.alpha<.70 then
      local c=p.CFrame;local half=p.Size*.5
      local y=c.Position.Y-(math.abs(c.RightVector.Y)*half.X+math.abs(c.UpVector.Y)*half.Y+math.abs(c.LookVector.Y)*half.Z)
      out.feet=math.min(out.feet,y)
     end
    end
   end
   if i%2==0 or i==count then table.insert(out.frames,f) end
  end
  local contact=poseAt(m.plan.contact,11)
  assert(contact.phase=="IMPACT",form.key.." contact")
  if kind=="support" then
   local goal=ground+V(0,1.38,0)
   out.handGap=(F.emitter(r,"RightHand")-goal).Magnitude
  end
  local function sample(fps)
   local age=m.plan.duration*.61
   for i=0,math.floor(age*fps) do poseAt(i/fps,11) end
   local s=poseAt(age,11);return b.nodes.Head.world,s.base
  end
  local h30,p30=sample(30);local h60,p60=sample(60)
  assert((h30.Position-h60.Position).Magnitude<.0002 and (h30.LookVector-h60.LookVector).Magnitude<.0002 and (p30.Position-p60.Position).Magnitude<.0002,form.key.." não determinístico")
  local final=poseAt(m.plan.duration,0)
  assert(final.phase=="IDLE",form.key.." retorno")
  assert((final.base.Position-m.src).Magnitude<.005,form.key.." retorno deslocado")
  assert(out.peak>15,form.key.." pose rígida")
  table.insert(output,out)
 end
 -- Idle, selection, entry, restore, damage and death are sampled on actual rig.
 for _,kind in {"summon","restore","death"} do
  for i=0,30 do
   local age=i/30
   F.pose(r,home,age,if kind=="death" then 0 else .2,if kind=="death" then .75 else 0,0,nil,S.lifecycle(form.key,kind,age,false))
   for _,j in b.order do finite(j.world) end
  end
 end
 r.model:Destroy()
end
print(serde.encode("json",output))
'''
data=json.loads(run(src))
def tr(p):
 c=np.array(p['cf'][:3]);R=np.array(p['cf'][3:]).reshape(3,3);e=np.array(p['size'])*.5*.92
 return c,R,e
def sat(a,b):
 ca,A,ea=tr(a);cb,B,eb=tr(b);R=A.T@B;t=A.T@(cb-ca);ar=np.abs(R)+1e-8
 overlap=min(np.min((ea+ar@eb)-abs(t)),np.min((eb+ar.T@ea)-abs(R.T@t)))
 for i in range(3):
  for j in range(3):
   d=abs(t[(i+2)%3]*R[(i+1)%3,j]-t[(i+1)%3]*R[(i+2)%3,j])
   ra=ea[(i+1)%3]*ar[(i+2)%3,j]+ea[(i+2)%3]*ar[(i+1)%3,j]
   rb=eb[(j+1)%3]*ar[i,(j+2)%3]+eb[(j+2)%3]*ar[i,(j+1)%3]
   if ra+rb-d< -1e-6:return False
 return overlap>1e-6
issues={}
for row in data:
 label=row['key']+'/'+row['kind']
 hits=[]
 for f in row['frames']:
  if f['alpha']>.75:continue
  torso=[v for v in f['parts'] if v['j']=='UpperTorso' and v['n']=='Colete']
  if not torso:continue
  torso=max(torso,key=lambda x:np.prod(x['size']))
  for p in f['parts']:
   if p['j'] in ('RightLowerArm','LeftLowerArm','RightHand','LeftHand') and p['n'] in ('Antebraço','Mão') and sat(torso,p):
    hits.append((round(f['t'],3),p['j']))
 if hits:issues[label]=hits
 print(f"{label:25s} {row['duration']:.2f}/{row['contact']:.2f}s; pico juntas {row['peak']:.1f}°; tronco {row['torso']:.1f}°; chão {row['feet']:.4f}; mão cura {row['handGap']:.3f}; caixas {len(hits)}")
print(sum(len(x['frames']) for x in data),"quadros coletados a 30Hz;",len(data),"ações, relógio determinístico 30/60fps, poses de ciclo de vida finitas.")
print("Caixas intersectadas (triagem geométrica; não representa as malhas inteiras):", {k:(len(v),v[:5],v[-5:]) for k,v in issues.items()})
Path('/tmp/acw-elenco138-metrics.json').write_text(json.dumps(data))
assert len(data)==18
assert not issues,issues
assert all(x['feet']>-.015 for x in data),"pé atravessando piso"
assert all(x['handGap']<.60 for x in data if x['kind']=='support'),"contato de cura fora"
# User-defined approved source invariants, before any publication.
if len(sys.argv)>1:
 base=Path(sys.argv[1])
 for p in Path('Fonte').glob('*.luau'):
  if p.name in ('Gestos.luau','Encenacao.luau') or p.name.startswith('Anim') and p.stem.endswith('138') or p.name=='AcaoCorporal138.luau':continue
  assert (base/p).exists() and p.read_bytes()==(base/p).read_bytes(),p
 print("Regras, efeitos, modelos, materiais v137 e módulos não relacionados preservados.")
