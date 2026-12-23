--!strict
-- Senju: salto, giro e palma. Hokage: chute de machado. Guerra: dois
-- socos distintos. Coreografias visuais absolutas, sem tocar nas regras.
local Rig=require(script.Parent.RigTropa)
local A=require(script.Parent.AcaoCorporal138)
local V=Vector3.new
local cf=CFrame.new
local a=A.angles
local sin,pi=math.sin,math.pi
local T={}
local keys:{[string]:boolean}={TsunadeSenju=true,TsunadeHokage=true,TsunadeGuerra=true}
type Track=A.Track
local function time(key:string,kind:string):(number,number)
 if kind=="support" then return if key=="TsunadeGuerra" then 1.30 else 1.10,if key=="TsunadeGuerra" then 2.25 else 2.00 end
 return if key=="TsunadeGuerra" then 1.76 else 1.42,if key=="TsunadeGuerra" then 2.72 else 2.35
end
-- q=1 é o contato, e a pausa .085 s mantém a mesma silhueta.
local function phase(t:number,c:number,d:number):number
 if t<=c then return math.max(0,t/c) end
 if t<=c+.085 then return 1 end
 return 1+math.clamp((t-c-.085)/(d-c-.085),0,1)
end
local function yaw(dir:Vector3):number return math.atan2(dir.X,dir.Z) end
local function lerpYaw(from:number,to:number,u:number):number
 return from+math.atan2(sin(to-from),math.cos(to-from))*u
end
function T.stage(m:A.Move,s:A.Sample,t:number):A.Sample
 if m.short or not keys[m.key] or (m.kind~="support" and m.kind~="attack") then return s end
 local healing=m.kind=="support"
 local war=m.key=="TsunadeGuerra" and not healing
 if m.key=="TsunadeSenju" and not healing then return s end
 local q=phase(t,m.plan.contact,m.plan.duration)
 local lift,launch,arrive,returnAt,landing
 if healing then lift,launch,arrive,returnAt,landing=1.24,.24,.89,1.27,1.89
 elseif war then lift,launch,arrive,returnAt,landing=.84,.19,.53,1.29,1.88
 else lift,launch,arrive,returnAt,landing=3.12,.24,1,1.29,1.89 end
 local distance=(m.dst-m.src).Magnitude
 local stand=m.dst-m.dir*math.min(distance,if healing then 1.16 elseif war then 1.54 else .63)
 if healing then stand+=m.side*.48 end
 local pos=m.src
 local heading=yaw(m.normal)
 local face=yaw(m.dir)
 local flying=0
 if q>=launch and q<arrive then
  local u=math.clamp((q-launch)/(arrive-launch),0,1)
  local v=A.ramp(u,0,1)
  local arc=sin(pi*u)
  pos=m.src:Lerp(stand,v)+V(0,lift*arc,0)+m.side*(if healing then .28*arc^2 elseif war then -.16*arc^2 else .22*arc^2)
  flying=arc
  heading=lerpYaw(heading,face,A.ramp(u,0,.77))
  -- Giro controlado enquanto os pés estão livres; termina mirando a palma.
  if healing then
   heading+=if m.key=="TsunadeSenju" then math.rad(360)*A.ramp(u,.12,.84) else math.rad(if m.key=="TsunadeGuerra" then -38 else 65)*sin(pi*u)^2
  end
 elseif q>=arrive and q<returnAt then
  pos=stand;heading=face
 elseif q>=returnAt and q<landing then
  local u=(q-returnAt)/(landing-returnAt)
  local v=A.ramp(u,0,1)
  flying=sin(pi*u)
  pos=stand:Lerp(m.src,v)+V(0,(if healing then .78 else 1.05)*flying,0)-m.side*.20*flying^2
  heading=lerpYaw(face,heading,A.ramp(u,.25,1))
 end
 s.base=cf(pos)*a(0,math.deg(heading),0)
 s.act.air=flying
 s.act.reach=if healing then A.ramp(q,.76,1)*(1-A.ramp(q,1.06,1.25)) elseif war then math.max(A.pulse(q,.68,.12),A.pulse(q,1,.13)) else 0
 if war then s.act.strike=A.pulse(q,.68,.105);s.act.other=A.pulse(q,1,.12) end
 return s
end

-- Root (lateral, altura, deslocamento anterior em frações do rig; pitch,
-- yaw, roll), depois coluna (rotação adicional). As pernas plantam por IK.
local healRoot:Track={
 {0,0,-.01,0,0,0,0},{.14,-.01,-.055,-.025,7,-9,-4},{.24,-.035,-.11,-.032,16,-22,-9},
 {.37,-.021,-.014,.015,-9,-13,-8},{.59,.016,0,.022,-14,19,9},{.78,.021,-.006,.045,4,12,-4},
 {.90,-.02,-.09,.02,15,11,-7},{1,-.01,-.058,.018,7,12,-3},{1.11,-.01,-.06,.005,7,9,-4},
 {1.27,0,-.105,-.035,17,10,7},{1.46,.01,0,-.022,-10,-7,-8},{1.70,-.015,-.005,.01,-6,-7,4},
 {1.90,.01,-.09,.018,15,5,1},{2,0,-.01,0,0,0,0}}
local healSpine:Track={
 {0,3,0,0},{.14,12,-14,-6},{.24,26,-28,-10},{.37,-16,-25,-4},{.59,-15,40,9},{.78,12,-15,9},
 {.9,25,8,1},{1,15,6,2},{1.16,17,4,-2},{1.27,26,16,7},{1.46,-18,-18,-9},{1.70,-8,13,6},{1.90,29,9,5},{2,3,0,0}}
-- Arm pitch, yaw, roll, elbow pitch, wrist pitch.
local healR:Track={
 {0,-22,2,-23,-39,0},{.15,25,-6,-33,-65,7},{.24,39,4,-43,-48,-11},{.37,-47,-17,-51,-48,18},
 {.59,-102,-17,-44,-73,12},{.78,-67,4,-36,-52,19},{.9,-86,9,-25,-23,14},{1,-83,8,-16,-8,0},
 {1.12,-83,8,-16,-8,0},{1.27,-52,13,-39,-64,-7},{1.46,26,-6,-44,-35,8},{1.70,-31,-8,-36,-50,-4},
 {1.90,-46,1,-31,-61,5},{2,-22,2,-23,-39,0}}
local healL:Track={
 {0,-14,0,21,-31,0},{.15,29,8,36,-62,-5},{.24,48,10,42,-35,7},{.37,-48,-10,69,-27,-8},
 {.59,-21,7,82,-42,9},{.78,16,-8,39,-66,6},{.9,21,-8,43,-45,5},{1,18,-6,33,-41,4},
 {1.14,9,8,33,-54,5},{1.27,-56,-13,38,-62,10},{1.46,-43,2,51,-36,-5},{1.70,25,-7,40,-39,10},
 {1.90,-35,5,35,-62,-3},{2,-14,0,21,-31,0}}
local heelRoot:Track={
 {0,0,-.013,0,0,0,0},{.13,-.016,-.055,-.025,14,-7,-5},{.24,-.036,-.13,-.023,23,-26,-10},
 {.37,.013,-.006,.03,-19,-14,5},{.55,.026,0,.03,-27,14,18},{.72,.035,0,.035,-22,17,12},
 {.86,.018,-.004,.025,13,11,10},{1,-.024,-.105,.04,24,-7,-9},
 {1.13,-.028,-.137,.055,26,-16,-10},{1.29,-.015,-.095,-.035,15,-11,-7},
 {1.55,.02,0,-.03,-12,17,8},{1.72,-.01,0,.015,-6,10,-6},{1.9,-.012,-.10,.015,18,5,4},{2,0,-.013,0,0,0,0}}
local heelSpine:Track={
 {0,3,0,0},{.15,20,-14,-5},{.24,36,-25,-8},{.37,-24,-14,6},{.55,-25,-22,17},
 {.72,-65,19,12},{.86,14,27,-4},{1,37,-11,-8},{1.13,43,-19,-9},{1.29,19,12,8},
 {1.55,-21,5,9},{1.72,-8,-10,-4},{1.9,28,6,5},{2,3,0,0}}
local heelR:Track={
 {0,-25,0,-24,-49,0},{.15,28,5,-44,-64,9},{.24,49,11,-35,-58,-5},{.37,-135,-3,-55,-26,9},
 {.55,-147,14,-35,-37,14},{.72,-106,14,-72,-50,4},{.86,33,2,-70,-37,-8},{1,38,-11,-46,-77,9},
 {1.13,15,-5,-55,-72,-5},{1.29,-71,12,-38,-58,7},{1.55,-63,8,-48,-79,-4},{1.72,12,1,-51,-57,3},{1.90,-48,-4,-30,-62,0},{2,-25,0,-24,-49,0}}
local heelL:Track={
 {0,-30,0,27,-63,0},{.15,39,-10,41,-58,5},{.24,58,-9,35,-42,10},{.37,-108,9,74,-47,-5},
 {.55,-24,14,94,-25,10},{.72,24,-12,75,-49,4},{.86,-76,3,57,-84,-4},{1,-52,-7,38,-78,10},
 {1.13,-34,-9,41,-59,12},{1.29,-47,12,53,-74,-10},{1.55,-32,-4,78,-43,10},{1.72,-13,12,44,-62,-2},{1.90,-45,-8,38,-72,2},{2,-30,0,27,-63,0}}
local warRoot:Track={
 {0,0,-.023,0,0,0,0},{.12,-.026,-.095,-.036,15,22,8},{.19,.025,-.09,-.035,17,-21,-8},
 {.33,-.03,0,.03,-4,-24,-13},{.47,.03,-.015,.03,6,21,8},{.53,-.02,-.094,.025,18,-27,-8},
 {.59,.015,-.07,-.018,8,-32,5},{.68,-.025,-.066,.058,16,34,-10},
 {.73,-.015,-.085,.035,20,28,-8},{.83,.04,-.10,-.016,12,42,12},
 {.92,.03,-.055,.035,9,-17,7},{1,.02,-.076,.065,17,-39,12},
 {1.13,.012,-.12,.045,25,-26,5},{1.29,.022,-.10,-.022,12,14,8},{1.56,-.024,0,-.023,-10,-13,-8},
 {1.76,.015,0,.019,7,10,5},{1.9,0,-.11,.01,19,-7,2},{2,0,-.023,0,0,0,0}}
local warSpine:Track={
 {0,5,0,0},{.12,20,15,8},{.19,26,-17,-7},{.33,-19,-25,-9},{.47,4,16,10},{.53,25,-22,-5},
 {.59,9,-30,4},{.68,24,33,-8},{.73,29,22,-9},{.83,26,30,10},{.92,9,-21,8},{1,28,-32,12},
 {1.13,35,-26,8},{1.29,28,18,-7},{1.56,-15,-14,-9},{1.76,8,11,7},{1.9,34,-8,4},{2,5,0,0}}
local warR:Track={
 {0,-40,0,-32,-82,5},{.12,18,-5,-47,-102,-4},{.19,-41,-7,-30,-92,5},{.33,-86,-10,-41,-72,3},
 {.47,-35,2,-43,-90,0},{.53,24,8,-36,-106,-5},{.59,41,9,-55,-93,5},{.68,-82,3,-16,-8,-8},
 {.73,-98,-6,-26,-16,-10},{.83,-39,8,-28,-106,6},{.92,9,-3,-37,-98,10},{1,17,5,-35,-95,8},
 {1.13,-21,-4,-36,-90,-7},{1.29,-49,-9,-41,-83,4},{1.56,-34,10,-64,-42,8},{1.76,-31,2,-37,-58,0},{1.9,-55,2,-36,-91,6},{2,-40,0,-32,-82,5}}
local warL:Track={
 {0,-35,0,29,-73,0},{.12,-58,-5,35,-94,5},{.19,17,8,46,-107,-6},{.33,-21,10,50,-91,0},
 {.47,-68,-8,39,-82,5},{.53,-38,-8,36,-94,10},{.59,-61,3,39,-86,-3},{.68,18,6,37,-104,5},
 {.73,31,-9,45,-103,10},{.83,45,-8,35,-115,-6},{.92,-33,7,27,-68,5},{1,-81,-3,18,-8,-10},
 {1.13,-98,6,24,-21,-6},{1.29,-51,2,48,-80,7},{1.56,-45,-5,61,-48,-6},{1.76,-15,9,42,-67,3},{1.9,-42,-4,34,-88,2},{2,-35,0,29,-73,0}}
-- Flight angles: R pitch/knee/ankle, L pitch/knee/ankle.
local healLeg:Track={
 {0,0,0,0,0,0,0},{.24,0,0,0,0,0,0},{.37,-45,71,-18,29,94,-23},
 {.59,-13,42,-26,-69,107,-29},{.78,-34,63,-21,-23,49,-25},{.90,0,0,0,0,0,0},
 {1.27,0,0,0,0,0,0},{1.46,-29,72,-20,-63,94,-33},{1.70,-42,60,-22,-16,46,-25},{1.89,0,0,0,0,0,0},{2,0,0,0,0,0,0}}
local heelLeg:Track={
 {0,0,0,0,0,0,0},{.24,0,0,0,0,0,0},{.37,-59,106,-28,12,87,-16},
 {.55,-122,47,-12,-45,102,-30},{.72,-158,4,-14,-36,84,-32},
 {.86,-102,9,-8,-33,58,-20},{1,0,0,0,0,0,0},
 {1.29,0,0,0,0,0,0},{1.5,-47,97,-27,19,72,-29},{1.7,-12,55,-23,-42,67,-18},{1.89,0,0,0,0,0,0},{2,0,0,0,0,0,0}}
local warLeg:Track={
 {0,0,0,0,0,0,0},{.19,0,0,0,0,0,0},{.33,-52,89,-25,39,103,-33},{.47,-23,42,-22,-41,72,-30},
 {.53,0,0,0,0,0,0},{1.29,0,0,0,0,0,0},{1.53,-46,76,-21,21,85,-25},
 {1.76,-19,45,-23,-30,52,-18},{1.89,0,0,0,0,0,0},{2,0,0,0,0,0,0}}
local function arm(p:Rig.Pose,side:string,k:{number},shoulder:number)
 p[side.."Shoulder"]=a(0,shoulder,0)
 p[side.."UpperArm"]=a(k[1],k[2],k[3])
 p[side.."LowerArm"]=a(k[4],0,0)
 p[side.."Hand"]=a(k[5],0,0)
end
function T.pose(r:Rig.Rig,key:string,base:CFrame,t:number,selected:number,hurt:number,act:A.Action?):boolean
 if not keys[key] or (act and act.reduced) then return false end
 local kind=if act then act.kind else "idle"
 if kind~="attack" and kind~="support" then
  if act and kind~="summon" and kind~="restore" and kind~="death" then return false end
  local wave=sin(t*2*pi/(if key=="TsunadeSenju" then 3.9 elseif key=="TsunadeHokage" then 3.55 else 4.04));local p:Rig.Pose={}
  local war=key=="TsunadeGuerra"
  local settle=if act and kind~="death" then A.track({{0,0},{.18,.3},{.52,1},{.86,0}},act.t)[1] else 0
  local fall=if act and kind=="death" then A.ramp(act.t,.07,.74) else 0
  local hit=math.clamp(hurt,0,1.32)
  local shift=math.max(settle,fall,hit*.4)
  if shift>.001 then
   p.Root=A.bodyRoot(r,V(-.012*hit,-.095*settle-.16*fall-.035*hit,-.026*hit)*r.height,a(-11*hit+11*settle+29*fall,-7*hit,8*fall-4*hit))
   for _,side in {"Right","Left"} do A.leg(r,p,side,p.Root,cf(),cf(),cf(),0) end
  end
  p.Torso=cf(V(0,r.height*.010*wave*(1-shift),0))*a(3+2*wave-22*hit+35*settle+49*fall,selected*9-12*hit,9*fall)
  p.Head=a(-2-wave*1.4+11*hit-15*fall,-selected*7,2-8*fall)
  p.Hair=a(2*wave+11*hit-20*fall,0,1.2*wave+8*settle)
  local rp=if war then -40 else if key=="TsunadeHokage" then -25 else -22
  local lp=if war then -35 else if key=="TsunadeHokage" then -30 else -14
  arm(p,"Right",{rp+50*settle+28*fall-24*hit,2,-23-selected*4-22*shift,(if war then -82 else -39)-24*settle+18*fall,0},0)
  arm(p,"Left",{lp-34*settle+24*fall-16*hit,0,21+selected*4+24*shift,(if war then -73 else -31)-35*settle+17*fall,0},0)
  Rig.apply(r,base,p);return true
 end
 if key=="TsunadeSenju" and kind=="attack" then return false end
 assert(act)
 local contact,duration=time(key,kind)
 local q=phase(act.t,contact,duration)
 local heal=kind=="support"
 local war=key=="TsunadeGuerra" and not heal
 local root=A.track(if heal then healRoot elseif war then warRoot else heelRoot,q)
 local spine=A.track(if heal then healSpine elseif war then warSpine else heelSpine,q)
 local right=A.track(if heal then healR elseif war then warR else heelR,q)
 local left=A.track(if heal then healL elseif war then warL else heelL,q)
 local legs=A.track(if heal then healLeg elseif war then warLeg else heelLeg,q)
 local lag=A.track(if heal then healSpine elseif war then warSpine else heelSpine,phase(math.max(0,act.t-.09),contact,duration))
 local rootCF=A.bodyRoot(r,V(root[1],root[2],root[3])*r.height,a(root[4],root[5],root[6]))
 local p:Rig.Pose={Root=rootCF,LowerTorso=a(spine[1]*.32,spine[2]*.38,spine[3]*.48),
  Torso=a(spine[1]*.46,spine[2]*.42,spine[3]*.38),UpperTorso=a(spine[1]*.22,spine[2]*.20,spine[3]*.14),
  Neck=a(-spine[1]*.18,-spine[2]*.29,-spine[3]*.20),Head=a(-root[4]*.22,-root[5]*.29,-root[6]*.28),
  Hair=a(-lag[1]*.32,-lag[2]*.23,-lag[3]*.32),Clothing=a(-lag[1]*.38,lag[2]*.24,-lag[3]*.50)}
 if heal and key=="TsunadeGuerra" then
  local charge=A.ramp(q,.22,.46)*(1-A.ramp(q,.58,.76))
  right[1]-=24*charge;right[3]-=15*charge;right[4]-=24*charge
 end
 arm(p,"Right",right,spine[2]*.11);arm(p,"Left",left,spine[2]*.11)
 local flying=if heal then A.ramp(q,.24,.37)*(1-A.ramp(q,.78,.90))+A.ramp(q,1.27,1.46)*(1-A.ramp(q,1.70,1.89))
  elseif war then A.ramp(q,.19,.33)*(1-A.ramp(q,.47,.53))+A.ramp(q,1.29,1.53)*(1-A.ramp(q,1.76,1.89))
  else A.ramp(q,.24,.37)*(1-A.ramp(q,.87,1))+A.ramp(q,1.29,1.50)*(1-A.ramp(q,1.70,1.89))
 local heelAnkle:Vector3?=nil
 if not heal and not war and r.nodes.RightFoot then
  heelAnkle=r.nodes.RightFoot.pivot+V(0,0,r.height*.23*A.ramp(q,.87,1)*(1-A.ramp(q,1.29,1.5)))
 end
 A.leg(r,p,"Right",rootCF,a(legs[1],0,0),a(legs[2],0,0),a(legs[3],0,0),flying,heelAnkle)
 A.leg(r,p,"Left",rootCF,a(legs[4],0,0),a(legs[5],0,0),a(legs[6],0,0),flying)
 A.apply(r,base,p,A.ground(act))
 if act.goal then
  if heal then Rig.aim(r,"Right",act.goal,act.reach)
  elseif war then
   Rig.aim(r,"Right",act.goal,A.pulse(q,.68,.10))
   Rig.aim(r,"Left",act.goal,A.pulse(q,1,.11))
  end
 end
 return true
end
return T
