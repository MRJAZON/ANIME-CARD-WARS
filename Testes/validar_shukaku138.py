"""Regressão offline do rig real procedural Shukaku; não emula o motor Roblox."""
from bancada import run

if __name__ == "__main__":
    print(run(r'''
local R=require("./RigTropa")
local S=require("./Encenacao")
local Sh=require("./AnimShukaku138")
local G=require("./Gestos")
local M=require("./Movimentos")
local unit=F.make(target,"FormaShukaku",1,false)
F.pose(unit,home,0,0,0,0)
local r=assert(unit.skeleton)
assert(r.nodes.RightClaw and r.nodes.LeftClaw and r.nodes.Tail1_5)
local function ground(part)
 local c,p=part.CFrame,part.Size*.5
 return c.Position.Y-math.abs(c.RightVector.Y)*p.X-math.abs(c.UpVector.Y)*p.Y-math.abs(c.LookVector.Y)*p.Z
end
local function same(a,b)
 local dist=(a.Position-b.Position).Magnitude
 return dist<.0001 and a.XVector:Dot(b.XVector)>.99999 and a.YVector:Dot(b.YVector)>.99999
end
local n=0
for _,goal in ipairs({V(-3,0,3),V(0,0,5),V(3,0,3)}) do
 local m=S.new("Shukaku","attack",V(10,3,-8),V(10,3,-8)+goal,Vector3.zAxis,2,false)
 assert(m.plan.duration==3.45 and m.plan.contact==2.43 and #m.plan.pulses==3)
 assert(math.abs(m.plan.contact*m.plan.pulses[1]-1.3608)<.00001)
 assert(math.abs(m.plan.contact*m.plan.pulses[2]-1.8954)<.00001)
 local function at(t,globalClock)
  local s=S.stage(m,t)
  assert((s.base.Position-m.src).Magnitude<.00001 and s.act.air==0)
  G.pose(r,"Shukaku",s.base,globalClock or t,0,0,s.act)
  local h=r.nodes.Head.items[1].part.CFrame.Position.Y-m.src.Y
  return R.point(r,"RightClaw").Y-m.src.Y,R.point(r,"LeftClaw").Y-m.src.Y,h
 end
 at(0)
 local feet={}
 for _,side in ipairs({"Right","Left"}) do
  for _,item in r.nodes[side.."Foot"].items do feet[item.part]=item.part.CFrame end
 end
 for frame=0,345 do
  at(frame*.01)
  for part,c in pairs(feet) do assert(same(part.CFrame,c),"pata deslizou") end
  for _,side in ipairs({"Right","Left"}) do
   for _,item in r.nodes[side.."Claw"].items do
    -- Tolerância de 0,045 studs: caixa orientada é conservadora
    -- para garras poligonais/arrondadas no contato com o chão.
    assert(ground(item.part)>=m.src.Y-.045,"garra atravessou piso")
   end
  end
  for _,j in ipairs(r.order) do
   local p=j.world.Position
   assert(p.X==p.X and p.Y==p.Y and p.Z==p.Z,"pose NaN")
  end
  n+=1
 end
 local raiseR,_,head1=at(1.16)
 local downR=at(1.3608)
 local _,raiseL=at(1.65)
 local _,downL=at(1.8954)
 local bothR,bothL=at(2.17)
 local hitR,hitL,head2=at(2.43)
 assert(raiseR-downR>1.8 and raiseL-downL>1.8)
 assert(bothR-hitR>1.8 and bothL-hitL>1.8 and head1-head2>.20)
 local all={}
 for _,j in ipairs(r.order) do all[j.name]=j.world end
 at(2.515,8.7)
 for _,j in ipairs(r.order) do assert(same(j.world,all[j.name]),"hit-stop quebrou") end
 local oldTail=r.nodes.Tail1_5.world
 at(2.74);assert(not same(r.nodes.Tail1_5.world,oldTail),"cauda imóvel")
 -- Pedido aleatório de amostras nunca acumula transformações.
 at(1.16,4);local head=r.nodes.Head.world
 at(3.45,10);at(1.16,4);assert(same(r.nodes.Head.world,head),"deriva")
end
local short=S.new("Shukaku","attack",V(0,0,0),V(0,0,4),Vector3.zAxis,2,true)
local s=S.stage(short,.15);local c=s.base
assert(Sh.stage(short,s,.15).base==c)
assert(not Sh.pose(r,"Shukaku",c,.15,0,0,s.act))
assert(not Sh.pose(r,"NarutoSage",home,0,0,0,nil))
local tf=S.new("Shukaku","transform",V(0,0,0),V(0,0,4),Vector3.zAxis,1,false)
assert(tf.plan.duration==3.10 and tf.plan.contact==2.08)
local st=S.stage(tf,2.08)
assert(Sh.pose(r,"Shukaku",st.base,2.08,0,0,st.act))
local down=r.nodes.UpperTorso.world
st=S.stage(tf,3.10)
assert(Sh.pose(r,"Shukaku",st.base,3.10,0,0,st.act))
assert(not same(down,r.nodes.UpperTorso.world))
assert(Sh.pose(r,"Shukaku",home,0,0,0,nil))
local idle=r.nodes.UpperTorso.world
assert(Sh.pose(r,"Shukaku",home,.75,0,0,nil))
assert(not same(idle,r.nodes.UpperTorso.world),"sem respiração")
local settled=r.nodes.Head.world
assert(Sh.pose(r,"Shukaku",home,.75,0,1,nil))
assert(not same(settled,r.nodes.Head.world),"sem reação")
for _,kind in ipairs({"summon","restore","death"}) do
 local phase=S.lifecycle("Shukaku",kind,.59,false);assert(phase)
 G.pose(r,"Shukaku",home,.75,0,0,phase)
 assert(not same(idle,r.nodes.UpperTorso.world),"sem pose de "..kind)
end
print("Shukaku: "..n.." amostras reais em 3 direções, patas plantadas, 3 impactos, hit-stop e retorno determinístico; transformação, repouso, reação e reduzido.")
'''))
