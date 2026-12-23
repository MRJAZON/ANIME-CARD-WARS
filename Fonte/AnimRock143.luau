--!strict
-- v143: Jiraya, Sasuke e Tobi. Trilhas autorais em tempo absoluto;
-- o relógio e o contato únicos vêm do servidor/Movimentos.
local Rig=require(script.Parent.RigTropa)
local A=require(script.Parent.AcaoCorporal138)
local V,cf=Vector3.new,CFrame.new
local sin,pi=math.sin,math.pi
local angle=A.angles
local ramp=A.ramp
local R={}
local times:{[string]:{number}}={
 JirayaClassico={3.00,1.98},
 SasukeShippuden={2.32,1.45},
 Tobi={2.85,1.91},
}
type Track=A.Track
type Set={root:Track,chest:Track,right:Track,left:Track}
-- root: lateral / baixar / avanço (%Altura), inclinação / guinada / banca.
-- braço: ombro pitch/yaw/roll, cotovelo pitch/roll, punho.
local sets:{[string]:Set}={
 JirayaClassico={
 root={{0,0,-.073,.025,8,0,-4},{.20,-.015,-.120,.015,15,-14,-9},{.36,-.034,-.093,.021,9,-20,-12},{.58,.014,-.015,.024,-12,12,15},{.83,.035,-.089,.040,13,24,13},{1.06,-.025,-.018,.018,-9,-10,-16},{1.29,-.032,-.093,.035,14,-22,-13},{1.51,.019,-.02,.020,-9,10,10},{1.72,-.026,-.09,.043,18,-18,-10},{1.98,0,-.106,.085,22,8,0},{2.065,0,-.106,.085,22,8,0},{2.25,.018,-.122,.080,26,-12,5},{2.55,0,-.015,.012,-6,0,-5},{2.82,.006,-.101,.006,9,-5,4},{3,0,-.073,.025,8,0,-4}},
 chest={{0,13,-7,5},{.25,31,-19,9},{.36,21,-31,15},{.58,-17,22,-12},{.83,22,28,-17},{1.06,-16,-15,8},{1.29,24,-27,16},{1.51,-7,21,-17},{1.72,28,20,10},{1.98,40,-16,3},{2.065,40,-16,3},{2.25,45,-21,-6},{2.55,-13,8,6},{2.82,29,-8,-5},{3,13,-7,5}},
 right={{0,-25,-5,-13,-48,-8,0},{.28,-31,6,-21,-76,4,-12},{.56,14,12,-41,-44,-9,13},{.83,-45,6,-24,-65,7,6},{1.06,-5,-12,-39,-35,5,-15},{1.29,-39,10,-30,-68,5,-12},{1.60,-48,33,-14,-100,10,16},{1.77,-64,48,14,-56,15,-5},{1.98,-95,31,12,-22,8,11},{2.065,-95,31,12,-22,8,11},{2.25,-86,21,19,-12,0,14},{2.55,-18,-10,-36,-71,0,0},{3,-25,-5,-13,-48,-8,0}},
 left={{0,-15,-9,21,-71,5,-3},{.28,7,-8,35,-47,-5,12},{.56,-46,-7,27,-80,10,-12},{.83,-8,0,40,-38,3,0},{1.06,-49,-8,20,-73,-4,8},{1.29,-10,9,37,-39,-4,-15},{1.60,-55,-34,18,-105,-13,10},{1.77,-68,-45,-14,-51,-16,-5},{1.98,-96,-31,-12,-22,-8,11},{2.065,-96,-31,-12,-22,-8,11},{2.25,-87,-21,-19,-12,0,14},{2.55,-14,9,33,-65,0,0},{3,-15,-9,21,-71,5,-3}},
 },
 SasukeShippuden={
 root={{0,0,-.021,.010,2,-7,0},{.15,.012,-.060,-.010,8,-19,-8},{.32,.034,-.125,-.030,15,-30,-12},{.47,.024,-.09,.012,25,-22,-6},{.74,-.026,-.048,.082,38,-10,11},{1.02,-.04,-.072,.075,44,19,-7},{1.24,.018,-.102,.082,19,37,12},{1.45,.030,-.11,.075,19,42,13},{1.535,.030,-.11,.075,19,42,13},{1.73,-.025,-.125,.035,24,47,-8},{2.00,.008,-.025,0,-7,-14,-5},{2.32,0,-.021,.010,2,-7,0}},
 chest={{0,2,5,-4},{.15,10,-19,-6},{.32,24,-39,-12},{.47,37,-25,4},{.74,36,-23,-9},{1.02,36,12,14},{1.24,18,38,-7},{1.45,35,23,-12},{1.535,35,23,-12},{1.73,43,29,-14},{2,3,-15,6},{2.32,2,5,-4}},
 right={{0,-16,6,-18,-28,3,-3},{.16,21,0,-38,-61,0,-16},{.32,39,16,-36,-107,3,-20},{.47,37,-10,-45,-64,8,31},{.74,55,-14,-39,-36,-6,40},{1.02,6,-9,-33,-94,10,22},{1.24,-67,33,-19,-58,5,0},{1.45,-102,12,-13,-9,4,-18},{1.535,-102,12,-13,-9,4,-18},{1.73,-115,8,-19,-14,-7,-19},{2.00,-27,-4,-27,-45,5,-6},{2.32,-16,6,-18,-28,3,-3}},
 left={{0,-15,-12,-8,-39,-4,14},{.16,-59,-28,12,-78,-4,10},{.32,-78,-32,15,-84,-7,-8},{.47,-17,-7,18,-71,6,-6},{.74,-76,-7,30,-61,6,0},{1.02,-24,0,20,-30,8,-8},{1.24,21,2,32,-54,-4,0},{1.45,41,-8,45,-17,0,15},{1.535,41,-8,45,-17,0,15},{1.73,48,5,35,-34,-4,3},{2.00,-23,-9,21,-54,-3,8},{2.32,-15,-12,-8,-39,-4,14}},
 },
 Tobi={
 root={{0,0,-.032,.005,-3,4,-6},{.20,.016,-.065,-.01,7,-15,13},{.49,.019,-.088,.055,16,-40,10},{.72,0,-.012,.02,-6,15,-14},{.92,-.02,-.05,.025,4,-15,5},{1.16,.012,-.078,.031,13,-28,-8},{1.38,.025,-.05,.01,-6,20,12},{1.65,-.020,-.1,.045,21,24,-10},{1.91,-.016,-.075,.080,22,41,-13},{1.995,-.016,-.075,.080,22,41,-13},{2.18,.031,-.11,.026,17,47,9},{2.45,-.010,-.034,0,-5,-13,-6},{2.85,0,-.032,.005,-3,4,-6}},
 chest={{0,-6,8,-7},{.20,18,-23,15},{.49,24,-38,-17},{.72,-10,33,12},{.92,6,-15,4},{1.16,31,-19,-11},{1.38,-13,27,7},{1.65,18,36,15},{1.91,37,22,-10},{1.995,37,22,-10},{2.18,31,38,-8},{2.45,-5,-15,10},{2.85,-6,8,-7}},
 -- Duas voltas completas: rotação do ombro diretamente amostrada em graus.
 right={{0,-152,10,-26,-29,4,0},{.16,-126,8,-25,-38,0,14},{.33,-47,10,-36,-30,0,12},{.54,72,6,-41,-17,0,-12},{.75,178,8,-25,-20,0,0},{.92,234,8,-25,-29,0,0},{1.10,280,8,-31,-27,0,6},{1.31,418,8,-35,-18,0,-8},{1.51,555,9,-23,-18,2,0},{1.67,594,8,-18,-41,5,14},{1.91,630,34,-15,-7,4,-13},{1.995,630,34,-15,-7,4,-13},{2.18,671,9,-33,-28,6,-5},{2.45,570,2,-42,-48,-4,14},{2.85,568,10,-26,-29,4,0}},
 left={{0,-155,-10,27,-28,-3,4},{.16,-88,-4,40,-65,-6,-10},{.33,-46,-9,36,-76,0,-4},{.54,9,-2,29,-47,4,10},{.75,-39,-12,43,-42,0,-12},{.92,-66,-13,41,-69,-4,-6},{1.16,-31,6,28,-42,7,12},{1.38,19,5,38,-44,5,-5},{1.65,-18,-12,32,-74,10,4},{1.91,45,-8,42,-38,-4,15},{1.995,45,-8,42,-38,-4,15},{2.18,24,-2,38,-56,8,8},{2.45,-87,-7,30,-74,-3,7},{2.85,-155,-10,27,-28,-3,4}},
 }
}
local function hopPos(m:A.Move,t:number,goal:Vector3):(Vector3,number,number)
 local bounds={.36,.83,1.29,1.76}
 local lateral=math.min(1.04,(m.dst-m.src).Magnitude*.17)
 local points={m.src,m.src:Lerp(goal,.33)-m.side*lateral,m.src:Lerp(goal,.67)+m.side*lateral,goal}
 for i=1,3 do
  if t<bounds[i+1] then
   local u=math.clamp((t-bounds[i])/(bounds[i+1]-bounds[i]),0,1)
   local h=(if i==2 then .65 else .53)*sin(pi*u)
   return points[i]:Lerp(points[i+1],ramp(u,0,1))+V(0,h,0),math.clamp(h/.62,0,1),i
  end
 end
 return goal,0,3
end
function R.stage(m:A.Move,s:A.Sample,t:number):A.Sample
 if m.short or not times[m.key] or m.kind~="attack" then return s end
 local key=m.key;local pos=m.src;local air=0
 local dir=m.dir;local back=0;local face=m.normal
 local goal=m.src+dir*math.max(0,V(m.dst.X-m.src.X,0,m.dst.Z-m.src.Z).Magnitude-1.16)
 local faceIn=ramp(t,.12,.32)
 if key=="JirayaClassico" then
  if t>=.36 and t<1.76 then
   pos,air=hopPos(m,t,goal)
  elseif t>=1.76 and t<2.34 then pos=goal
  elseif t>=2.34 then
   back=ramp(t,2.34,2.86)
   air=sin(pi*back);pos=goal:Lerp(m.src,back)+V(0,.76*air,0)
  end
  s.act.squat=math.max(A.pulse(t,.29,.22),A.pulse(t,.83,.08),A.pulse(t,1.29,.08),A.pulse(t,1.76,.13),A.pulse(t,2.88,.11))
 elseif key=="SasukeShippuden" then
  if t>.47 and t<1.18 then
   local u=ramp(t,.47,1.18)
   local sid=.30*sin(pi*math.clamp((t-.47)/.71,0,1)*2)
   pos=m.src:Lerp(goal,u)+m.side*sid
   air=.18+math.abs(sin((t-.47)*19))*.26
  elseif t>=1.18 and t<1.81 then pos=goal
  elseif t>=1.81 then
   back=ramp(t,1.81,2.23);air=sin(pi*back)
   pos=goal:Lerp(m.src,back)+V(0,.45*air,0)
  end
  s.act.squat=math.max(A.pulse(t,.32,.24),A.pulse(t,1.26,.14),A.pulse(t,2.25,.14))
 else
  -- Completamente invisível no único salto espacial; volta pelo mesmo portal.
  local behind=m.dst+dir*1.08
  if t>=.70 and t<2.25 then pos=behind;face=-dir
  elseif t>=2.25 then pos=m.src;face=m.normal end
  s.alpha=math.max(ramp(t,.30,.70)*(1-ramp(t,1.15,1.53)),ramp(t,2.02,2.25)*(1-ramp(t,2.40,2.70)))
  s.act.squat=math.max(A.pulse(t,.38,.20),A.pulse(t,1.59,.20))
 end
 if key~="Tobi" then
  local a0=math.atan2(m.normal.X,m.normal.Z);local ad=math.atan2(dir.X,dir.Z)
  local d=math.atan2(sin(ad-a0),math.cos(ad-a0))
  local yaw=a0+d*faceIn*(1-back)
  s.base=cf(pos)*CFrame.Angles(0,yaw,0)
 else
  if t<.70 then
   local a0=math.atan2(m.normal.X,m.normal.Z);local ad=math.atan2(dir.X,dir.Z)
   local d=math.atan2(sin(ad-a0),math.cos(ad-a0))
   local yaw=a0+d*faceIn
   s.base=cf(pos)*CFrame.Angles(0,yaw,0)
  else s.base=A.facing(pos,face) end
 end
 s.act.air=air
 s.act.strike=A.pulse(t,m.plan.contact,.23)
 s.act.reach=ramp(t,m.plan.contact-.28,m.plan.contact)*(1-ramp(t,m.plan.release,m.plan.release+.22))
 return s
end

function R.pose(r:Rig.Rig,key:string,base:CFrame,t:number,selected:number,hurt:number,act:A.Action?):boolean
 local set=sets[key];if not set or (act and act.reduced) then return false end
 if not (r.nodes.RightUpperLeg and r.nodes.LeftFoot and r.nodes.RightLowerArm and r.nodes.LeftLowerArm) then return false end
 local attack=act~=nil and act.kind=="attack"
 local duration,contact=times[key][1],times[key][2]
 local age=if attack and act then math.clamp(act.t,0,duration) else 0
 local active=if attack then ramp(age,0,.16)*(1-ramp(age,duration-.18,duration)) else 0
 local breath=sin(t*2*pi/(if key=="SasukeShippuden" then 3.53 elseif key=="Tobi" then 3.77 else 4.21))*(1-active)
 local root,chest=A.track(set.root,age),A.track(set.chest,age)
 local right,left=A.track(set.right,age),A.track(set.left,age)
 local settle,collapse=0,0
 if act then
  if act.kind=="summon" or act.kind=="restore" then settle=A.track({{0,0},{.14,.1},{.45,.4},{.66,1},{.86,0}},act.t)[1]
  elseif act.kind=="death" then collapse=ramp(act.t,.10,.78) end
 end
 local h=r.height;local pain=math.clamp(hurt,0,1.32)
 local p:Rig.Pose={}
 local air=if attack and act then act.air else 0
 local off=V(root[1]+.011*selected-.025*pain,root[2]+.007*breath-.028*pain-.051*settle-.14*collapse,root[3]+.011*selected-.020*pain)*h
 p.Root=A.bodyRoot(r,off,angle(root[4],root[5],root[6]))
 p.LowerTorso=angle(2*breath,chest[2]*.28,chest[3]*.35)
 p.Torso=angle(chest[1]+2*breath-20*pain+23*settle+68*collapse,chest[2]*.72,chest[3]*.65-10*pain+21*collapse)
 p.UpperTorso=angle(1.3*breath,0,0)
 p.Neck=angle(-chest[1]*.28-2*breath,-chest[2]*.31,-chest[3]*.32)
 p.Head=angle(-root[4]*.37-4*selected+9*pain-7*settle-19*collapse,-root[5]*.34,-root[6]*.46)
 local delayed=if age>=contact and age<=contact+.085 then contact-.105 else math.max(0,age-.105)
 local drag=A.track(set.chest,delayed)
 p.Hair=angle(3*breath-drag[1]*.16,drag[2]*.16,-drag[3]*.28)
 p.Cape=angle(-drag[1]*.41+11*air+12*settle,drag[2]*.18,-drag[3]*.40)
 p.Clothing=angle(-drag[1]*.22+7*air,drag[2]*.12,-drag[3]*.31)
 p.Bag=angle(2*breath+drag[1]*.15,-drag[2]*.14,-drag[3]*.22)
 p.Accessories=angle(2*breath+drag[1]*.11,drag[2]*.12,-drag[3]*.21)
 for _,side in {"Right","Left"} do
  local isRight=side=="Right";local sg=if isRight then -1 else 1
  local limb=if isRight then right else left
  local open=math.clamp(settle*.55+collapse*.84+pain*.38,0,1)
  local function blend(n:number,v:number):number return n+(v-n)*open end
  p[side.."Shoulder"]=cf(sg*h*.008,h*(.004*breath),h*.018)
  p[side.."UpperArm"]=angle(0,blend(limb[2],0),0)*angle(blend(limb[1],-32+720*(if key=="Tobi" and isRight and age>1.65 then 1 else 0))-8*selected,0,blend(limb[3],sg*23))
  p[side.."LowerArm"]=angle(blend(limb[4],-39),0,blend(limb[5],0))
  p[side.."Hand"]=angle(limb[6]+2*breath,0,0)
  local lift=0;local swing=0;local knee=0;local toe=0
  if key=="JirayaClassico" then
   -- Alternância das pontas dos pés: E/D/E. Perna livre recolhida na batida.
   local hopIndex=if age<.83 then 1 elseif age<1.29 then 2 else 3
   local supportLeft=(hopIndex%2)==1
   local single=attack and age>=.36 and age<1.76
   local offGround=single and ((not isRight)~=supportLeft)
   lift=if offGround then math.max(.83,air) else air*.64
   swing=if offGround then -48-17*air else 13-16*air
   knee=if offGround then 88 else 38*air
   toe=if offGround then -31 else 20*air
  elseif key=="SasukeShippuden" then
   local stride=sin((age-.47)*19+(if isRight then 0 else pi))
   local run=if age>.47 and age<1.18 then 1 else 0
   lift=math.max(air*.72,run*math.max(0,stride))
   swing=-72*stride*run-25*air;knee=(20+60*math.max(0,stride))*run+18*air;toe=-17*air
  else lift=air*.70;swing=-20*air;knee=24*air end
  A.leg(r,p,side,p.Root,angle(swing,0,sg*8),angle(knee,0,0),angle(toe,0,0),lift)
 end
 A.apply(r,base,p,if attack then A.ground(act) else nil)
 -- Mão esquerda repousa sobre a empunhadura real da Kusanagi.
 if key=="SasukeShippuden" then
  local rest=(1-active)*(1-math.clamp(pain+settle+collapse,0,1))
  local weapon=r.nodes.Accessories
  if weapon and rest>.001 then
   for _,item in weapon.items do
    if item.part.Name=="Punho da Kusanagi" then
     local grip=item.part.CFrame.Position+V(0,.06*h,0)
     Rig.aim(r,"Left",grip,rest)
     break
    end
   end
  end
 end
 -- Reúne as mãos na esfera sem esticar os segmentos. O contato permanece único.
 if key=="JirayaClassico" and attack and act and act.goal then
  local converge=ramp(age,1.55,1.85)*(1-ramp(age,2.065,2.26))
  if converge>.001 then
   local grip=base:PointToWorldSpace(V(0,h*.61,h*.46))
   Rig.aim(r,"Right",grip+base.RightVector*.12*h,converge*.86)
   Rig.aim(r,"Left",grip-base.RightVector*.12*h,converge*.86)
  end
 elseif (key=="SasukeShippuden" or key=="Tobi") and attack and act and act.goal then
  -- A pose-chave traz a mão à altura da vítima real, sem alongar ossos.
  -- Congela no contato e acompanha a janela de recuperação.
  local converge=ramp(age,contact-.26,contact)*(1-ramp(age,contact+.085,contact+.24))
  if converge>.001 then Rig.aim(r,"Right",act.goal,converge) end
 end
 return true
end
return R
