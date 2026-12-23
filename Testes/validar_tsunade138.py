"""Curas e ataques Tsunade em três direções, entradas e contatos do cliente."""
import json,numpy as np
from bancada import run
script=r'''
local S=require("./Encenacao")
local forms=require("./Elenco")
local rows={}
for _,form in forms do
 if form.family~="Tsunade" then continue end
 local r=F.make(target,form.id,1,false)
 F.pose(r,home,0,0,0,0)
 local b=assert(r.skeleton)
 local kinds={"support"};if form.atk>0 then table.insert(kinds,"attack") end
 for _,kind in kinds do
  for _,offset in {-2.8,0,2.8} do
   local dest=V(offset,0,5.3)
   local stage=S.new(form.key,kind,Vector3.zero,dest,Vector3.zAxis,1,false)
   local function sample(t)
    local s=S.stage(stage,t);F.pose(r,s.base,t,0,0,0,nil,s.act);return s
   end
   local minY=1e6;local heel=-10;local frames={}
   for i=0,math.ceil(stage.plan.duration*60) do
    local t=math.min(i/60,stage.plan.duration)
    local s=sample(t)
    for _,j in {"RightFoot","LeftFoot"} do
     for _,item in b.nodes[j].items do
      local p=item.part;local c=p.CFrame;local h=p.Size*.5
      local y=c.Position.Y-(math.abs(c.RightVector.Y)*h.X+math.abs(c.UpVector.Y)*h.Y+math.abs(c.LookVector.Y)*h.Z)
      minY=math.min(minY,y)
     end
    end
    local f=BLAH
    if form.key=="TsunadeHokage" and kind=="attack" then heel=math.max(heel,b.nodes.RightFoot.world:PointToWorldSpace(b.nodes.RightFoot.pivot).Y-b.nodes.Head.world:PointToWorldSpace(b.nodes.Head.pivot).Y) end
    local parts={}
    for _,j in b.order do
     if j.name=="UpperTorso" or j.name=="RightLowerArm" or j.name=="LeftLowerArm" or j.name=="RightHand" or j.name=="LeftHand" then
      for _,item in j.items do
       local p=item.part
       if p.Name=="Colete" or p.Name=="Mão" or p.Name=="Antebraço" then table.insert(parts,{j=j.name,n=p.Name,cf={p.CFrame:GetComponents()},size={p.Size.X,p.Size.Y,p.Size.Z}}) end
      end
     end
    end
    if i%2==0 then table.insert(frames,{t=t,parts=parts}) end
   end
   local s=sample(stage.plan.contact);assert(s.phase=="IMPACT")
   local gap=if kind=="support" then (F.emitter(r,"RightHand")-(dest+V(0,1.38,0))).Magnitude else 0
   if kind=="support" then assert(gap<.30,"healing gap "..form.key.." "..gap) end
   assert(minY>-.015,form.key.." floor "..minY)
   if form.key=="TsunadeHokage" and kind=="attack" then assert(heel>.25,"heel never above head") end
   if form.key=="TsunadeGuerra" and kind=="attack" then assert(#stage.plan.pulses==2) end
   table.insert(rows,{key=form.key,kind=kind,offset=offset,heel=heel,gap=gap,floor=minY,frames=frames})
  end
 end
 r.model:Destroy()
end
print(serde.encode("json",rows))
'''.replace('    local f=BLAH\n','')
rows=json.loads(run(script))
# same geometric triage as integrated suite, compact independent implementation
def obb(p):return np.asarray(p['cf'][:3]),np.asarray(p['cf'][3:]).reshape(3,3),np.asarray(p['size'])*.46
def overlap(a,b):
 ca,A,ea=obb(a);cb,B,eb=obb(b);R=A.T@B;t=A.T@(cb-ca);ar=np.abs(R)+1e-8
 if np.any(abs(t)>=ea+ar@eb) or np.any(abs(R.T@t)>=eb+ar.T@ea):return False
 for i in range(3):
  for j in range(3):
   d=abs(t[(i+2)%3]*R[(i+1)%3,j]-t[(i+1)%3]*R[(i+2)%3,j])
   ra=ea[(i+1)%3]*ar[(i+2)%3,j]+ea[(i+2)%3]*ar[(i+1)%3,j]
   rb=eb[(j+1)%3]*ar[i,(j+2)%3]+eb[(j+2)%3]*ar[i,(j+1)%3]
   if d>ra+rb:return False
 return True
issues=[]
for row in rows:
 for frame in row['frames']:
  p=frame['parts'];core=max([v for v in p if v['j']=='UpperTorso' and v['n']=='Colete'],key=lambda x:np.prod(x['size']))
  for v in p:
   if v['j']!='UpperTorso' and overlap(core,v):issues.append((row['key'],row['kind'],row['offset'],round(frame['t'],3),v['j']))
print(len(rows),"cenários; quadros",sum(len(x['frames']) for x in rows),"; palma máxima",max(row['gap'] for row in rows),"; calcanhar alto",max(row['heel'] for row in rows),"; piso",min(row['floor'] for row in rows))
print("Caixas",issues[:30],len(issues))
assert len(rows)==15 and not issues
