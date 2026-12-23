"""Regressão offline das três novas formas de Gaara: Lune + NumPy, sem Studio."""
import collections,json
import numpy as np
from bancada import run
src=r'''
local S=require("./Encenacao")
local G=require("./AnimGaara138")
local keyIds={GaaraFerido="Akari@1:2",GaaraGuerra="Akari@1:3",GaaraBeast="Akari@1:4"}
local times={GaaraFerido={2.55,1.62},GaaraGuerra={2.65,1.70},GaaraBeast={3.20,2.20}}
local frames={}
local function near(a,b)
 assert((a.Position-b.Position).Magnitude<.001)
 assert((a.LookVector-b.LookVector).Magnitude<.001)
 assert((a.UpVector-b.UpVector).Magnitude<.001)
end
for key,id in keyIds do
 local r=F.make(target,id,1,false)
 F.pose(r,home,0,0,0,0)
 local b=assert(r.skeleton)
 assert(not G.pose(b,"GaaraShippuden",home,0,0,0,nil))
 assert(not G.pose(b,"NarutoBase",home,0,0,0,nil))
 local short=S.new(key,"attack",Vector3.zero,V(0,0,5.3),Vector3.zAxis,1,true)
 local old=S.stage(short,.23)
 assert(short.plan.duration==.65 and short.plan.contact==.23)
 assert(G.stage(short,old,.23)==old and not G.pose(b,key,old.base,.23,0,0,old.act))
 for _,kind in (if key=="GaaraBeast" then {"attack","transform"} else {"attack"}) do
  local timing=if kind=="transform" then {3.10,2.08} else times[key]
  for _,offset in {0,2.8,-2.8} do
   local m=S.new(key,kind,Vector3.zero,if kind=="transform" then Vector3.zero else V(offset,0,5.3),Vector3.zAxis,if key=="GaaraBeast" then 3 else 1,false)
   assert(m.plan.duration==timing[1] and m.plan.contact==timing[2] and math.abs(m.plan.release-timing[2]-.085)<1e-6)
   if key=="GaaraBeast" and kind=="attack" then
    assert(#m.plan.pulses==3 and m.plan.pulses[1]==.56 and m.plan.pulses[2]==.78 and m.plan.pulses[3]==1)
   else assert(#m.plan.pulses==1) end
   local function poseAt(t,clock)
    local a=S.stage(m,t)
    F.pose(r,a.base,clock,0,0,0,nil,a.act)
    return a
   end
   poseAt(0,0)
   local fl,fr=b.nodes.LeftFoot.items[1].part.CFrame,b.nodes.RightFoot.items[1].part.CFrame
   local function getParts()
    local selected={}
    for _,p in r.model:GetDescendants() do
     if p:IsA("BasePart") and p.Transparency<.95 then
      local j=p:GetAttribute("AnimeJoint")
      if (j=="UpperTorso" and p.Name=="Colete") or (p.Name=="Antebraço" or p.Name=="Mão" or p.Name=="Sola") then
       table.insert(selected,{j=j,n=p.Name,cf={p.CFrame:GetComponents()},size={p.Size.X,p.Size.Y,p.Size.Z}})
      end
     end
    end
    return selected
   end
   for i=0,math.floor(m.plan.duration*60) do
    local t=i/60
    local a=poseAt(t,t)
    if key~="GaaraBeast" or kind=="transform" then
     assert(a.base.Position.Magnitude<.0001)
     near(fl,b.nodes.LeftFoot.items[1].part.CFrame);near(fr,b.nodes.RightFoot.items[1].part.CFrame)
    end
    local function vec(v) return {v.X,v.Y,v.Z} end
    table.insert(frames,{key=key,kind=kind,offset=offset,t=t,parts=getParts(),base=vec(a.base.Position),hip=vec(b.nodes.Root.world.Position),torso=vec(b.nodes.UpperTorso.world.LookVector)})
   end
   local a=poseAt(m.plan.contact,13);assert(a.phase=="IMPACT")
   local h,c,p=b.nodes.RightHand.world,b.nodes.UpperTorso.world,b.nodes.Root.world
   a=poseAt(m.plan.release,13.085)
   near(h,b.nodes.RightHand.world);near(c,b.nodes.UpperTorso.world);near(p,b.nodes.Root.world)
   local function sample(fps)
    for i=0,math.floor(.83*fps) do poseAt(i/fps,12+i/fps) end
    poseAt(.83,12.83)
    return b.nodes.RightHand.world,b.nodes.UpperTorso.world,b.nodes.Root.world
   end
   local h30,c30,p30=sample(30)
   local h60,c60,p60=sample(60)
   near(h30,h60);near(c30,c60);near(p30,p60)
   a=poseAt(m.plan.duration,15)
   assert(a.phase=="IDLE")
   assert(a.base.Position.Magnitude<.0001)
   near(fl,b.nodes.LeftFoot.items[1].part.CFrame);near(fr,b.nodes.RightFoot.items[1].part.CFrame)
  end
 end
end
print(serde.encode("json",frames))
'''
data=json.loads(run(src))
def tr(p):
    return np.array(p['cf'][:3]),np.array(p['cf'][3:]).reshape(3,3),np.array(p['size'])*.5*.95
def sat(a,b):
    """Teste SAT sobre caixas orientadas, tolerância superficial de 5%."""
    ca,A,ea=tr(a);cb,B,eb=tr(b)
    R=A.T@B;t=A.T@(cb-ca);ar=np.abs(R)+1e-8
    overlap=min(np.min((ea+ar@eb)-abs(t)),np.min((eb+ar.T@ea)-abs(R.T@t)))
    for i in range(3):
        for j in range(3):
            d=abs(t[(i+2)%3]*R[(i+1)%3,j]-t[(i+1)%3]*R[(i+2)%3,j])
            ra=ea[(i+1)%3]*ar[(i+2)%3,j]+ea[(i+2)%3]*ar[(i+1)%3,j]
            rb=eb[(j+1)%3]*ar[i,(j+2)%3]+eb[(j+2)%3]*ar[i,(j+1)%3]
            if ra+rb-d< -1e-6:return False
    return overlap>1e-6
def part(p,j,n):return next(x for x in p if x.get('j')==j and x['n']==n)
groups=collections.defaultdict(list)
for f in data: groups[(f['key'],f['kind'],f['offset'])].append(f)
for k,frames in groups.items():
    for f in frames:
        p=f['parts']
        torso=max((v for v in p if v['j']=='UpperTorso' and v['n']=='Colete'),key=lambda v:np.prod(v['size']))
        right=[part(p,'RightLowerArm','Antebraço'),part(p,'RightHand','Mão')]
        left=[part(p,'LeftLowerArm','Antebraço'),part(p,'LeftHand','Mão')]
        for v in p:
            assert np.isfinite(v['cf']).all()
            _,R,_=tr(v);assert np.max(abs(R.T@R-np.eye(3)))<.0001
        for v in right+left:
            assert not sat(v,torso),(k,f['t'],v['j'],'torso')
        for r in right:
            for l in left: assert not sat(r,l),(k,f['t'],r['j'],l['j'])
        for sole in (part(p,j,'Sola') for j in ('RightFoot','LeftFoot')):
            assert sole['cf'][1]-sum(abs(np.array(sole['cf'][6:9])*np.array(sole['size'])*.5))>=-.001,(k,f['t'],'floor')
    # Exige movimento real do corpo além de movimento em base.
    hips=np.array([f['hip'] for f in frames]);torso=np.array([f['torso'] for f in frames])
    assert np.ptp(hips[:,1])>.09,k
    max_turn=np.rad2deg(np.arccos(np.clip(torso@torso[0],-1,1))).max()
    assert max_turn>35,k
    if k[:2]==('GaaraBeast','attack'):
        base=np.array([f['base'] for f in frames])
        assert np.ptp(base[:,1])>=2 and np.ptp(base[:,0])>=4,k
print(f"{len(data)} amostras nas quatro coreografias, três ângulos cada: duração e pulsos, contato parado, pés, piso, caixas de braços/torso e determinismo 30/60 FPS verificados.")
