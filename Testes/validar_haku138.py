"""Haku v138: poses determinísticas via Lune, sem homologação Studio."""
from bancada import run
src=r'''
local S=require("./Encenacao")
local H=require("./AnimHaku138")
local entries={{"HakuClassico","Goro@6:1",1.80,.93,1},{"HakuFerida","Goro@6:2",2.38,1.46,1},{"HakuEdo","Goro@6:3",2.9,1.96,3}}
local count=0
for _,entry in entries do
 local key,id,dur,hit,pulses=table.unpack(entry)
 local r=F.make(target,id,1,false)
 F.pose(r,home,0,0,0,0)
 local b=assert(r.skeleton)
 for _,tx in {-2.8,0,2.8} do
  local m=S.new(key,"attack",Vector3.zero,V(tx,0,5.3),Vector3.zAxis,1,false)
  assert(m.plan.duration==dur and m.plan.contact==hit and #m.plan.pulses==pulses)
  local function apply(t)
   local s=S.stage(m,t)
   F.pose(r,s.base,t,0,0,0,nil,s.act)
   for _,j in b.order do
    for _,v in {j.world:GetComponents()} do assert(v==v and math.abs(v)<1e5) end
   end
   return s
  end
  local first=apply(0)
  local initial=b.nodes.Torso.world
  local peak=0
  for i=0,math.ceil(dur*60) do
   local t=math.min(i/60,dur)
   local s=apply(t)
   assert(s.alpha>=0 and s.alpha<=1)
   local _,rot=initial:ToObjectSpace(b.nodes.Torso.world):ToAxisAngle()
   peak=math.max(peak,math.abs(rot))
   if s.alpha<.70 then
    for _,side in {"Right","Left"} do
     for _,item in b.nodes[side.."Foot"].items do
      local p=item.part
      local c=p.CFrame;local half=p.Size*.5
      local y=c.Position.Y-(math.abs(c.RightVector.Y)*half.X+math.abs(c.UpVector.Y)*half.Y+math.abs(c.LookVector.Y)*half.Z)
      assert(y>-.015,key.." floor "..t.." "..y)
     end
    end
   end
   count+=1
  end
  assert(peak>math.rad(20))
  if key=="HakuEdo" then
   local launches={}
   for _,q in ipairs(m.plan.pulses) do
    local st=apply((q-.113)*hit)
    assert(st.alpha<.75)
    table.insert(launches,st.base:ToObjectSpace(b.nodes.RightHand.world))
   end
   for i=1,#launches-1 do
    local _,rot=launches[i]:ToObjectSpace(launches[i+1]):ToAxisAngle()
    assert(math.abs(rot)>.06 or (launches[i].Position-launches[i+1].Position).Magnitude>.08)
   end
  end
  assert(apply(hit).phase=="IMPACT")
  local final=apply(dur)
  assert(final.phase=="IDLE" and final.base.Position.Magnitude<.005)
  local testTime=dur*.49
  apply(testTime);local a=b.nodes.RightHand.world
  apply(.1);apply(testTime);local z=b.nodes.RightHand.world
  assert((a.Position-z.Position).Magnitude<.0002 and (a.LookVector-z.LookVector).Magnitude<.0002)
  local short=S.new(key,"attack",Vector3.zero,V(tx,0,5.3),Vector3.zAxis,1,true)
  local s=S.stage(short,.15);local base=s.base
  assert(H.stage(short,s,.15).base==base and not H.pose(b,key,base,.15,0,0,s.act))
 end
 r.model:Destroy()
end
print(count.." amostras Haku: três famílias, três direções, pés acima do chão, contatos, retorno, modo reduzido e determinismo.")
'''
print(run(src))
