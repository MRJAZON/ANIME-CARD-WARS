--!strict
-- Haku: three distinct full-body choreographies.  All clocks, hit markers,
-- portal positions and projectile counts remain those of Movimentos/Encenacao.
local Rig=require(script.Parent.RigTropa)
local A=require(script.Parent.AcaoCorporal138)
local H={}
local V=Vector3.new
local cf=CFrame.new
local deg=A.angles
local ramp=A.ramp
local pi=math.pi
local sin=math.sin
local ids:{[string]:boolean}={HakuClassico=true,HakuFerida=true,HakuEdo=true}

local function flat(v:Vector3,fallback:Vector3):Vector3
 local u=V(v.X,0,v.Z)
 return if u.Magnitude>.001 then u.Unit else fallback
end
local function yawBlend(a:Vector3,b:Vector3,u:number):number
 local x,y=math.atan2(a.X,a.Z),math.atan2(b.X,b.Z)
 return x+math.atan2(math.sin(y-x),math.cos(y-x))*u
end
local function orient(pos:Vector3,from:Vector3,to:Vector3,u:number):CFrame
 return cf(pos)*CFrame.Angles(0,yawBlend(from,to,u),0)
end
-- Portal coordinates intentionally identical to Encencao.portal; never
-- migrate the mirrors or advance the fade at a different clock.
local function door(m:A.Move,i:number,n:number):Vector3
 return m.dst+m.dir*1.53+m.side*(i-(n+1)*.5)*1.76
end
function H.stage(m:A.Move,s:A.Sample,t:number):A.Sample
 if not ids[m.key] or m.kind~="attack" or m.short then return s end
 local x,q,back=m.src,s.q,s.returning
 local side,dir=m.side,m.dir
 if m.key=="HakuClassico" then
  -- Quiet lateral ninja step, planted needle release, then a light spring
  -- home. Traversal is confined to the two flight windows.
  local out=ramp(t,.115,.355)
  local home=ramp(t,1.00,1.48)
  local stride=out*(1-home)
  local hop=sin(pi*out)*.22+sin(pi*home)*.25
  local pos=x+side*.53*stride+dir*.19*stride+V(0,hop,0)
  local target=flat(m.dst-pos,dir)
  s.base=orient(pos,m.normal,target,out*(1-home))
  s.act.air=math.clamp(hop/.25,0,1)
  s.act.squat=A.pulse(t,.11,.11)+A.pulse(t,.36,.13)+A.pulse(t,1.00,.11)+A.pulse(t,1.48,.12)
  s.act.reach=.32*A.pulse(t,.49,.15)
  -- Projectile already leaves the hand before the authoritative contact.
  return s
 end
 local count=#m.plan.pulses
 local launch=ramp(q,.055,.27)
 -- Original entrance panel is at source+dir. Dive until it occludes body.
 local pos=x+dir*launch+V(0,.35*sin(pi*launch),0)
 local face=dir
 local airborne=sin(pi*launch)
 local entered=false
 local current=1
 for i,at in ipairs(m.plan.pulses) do
  local approach=if count==1 then .42 else at-.19
  local endAt=if i==count then 1.23 else at+.029
  if q>=approach and q<endAt then
   current=i
   local start=door(m,i,count)
   face=flat(m.dst-start,-dir)
   local u=ramp(q,approach,at)
   -- Low dive/punch vs three throws from distinct banks and heights. The
   -- same origin and final forward offset keep the existing mirrors aligned.
   local rise=if count==1 then .61 elseif i==1 then .25 elseif i==2 then .73 else .40
   local drift=if count==1 then 0 elseif i==2 then -.15 else .13
   local apex=sin(pi*u)
   pos=start+face*(u*.62)+V(0,rise*apex,0)+side*(drift*apex)
   airborne=apex
   entered=true
   break
  end
 end
 if back>0 then
  -- Both the return jump and the disappearance remain under the old
  -- opacity curve. Teleport to source only while alpha already equals 1.
  if back>.4 then
   pos=x+V(0,.25*sin(pi*ramp(back,.54,.94)),0)
   face=dir
   airborne=sin(pi*ramp(back,.54,.94))
  elseif entered then
   local last=door(m,count,count)
   face=flat(m.dst-last,-dir)
   pos=last+face*(.62-.45*ramp(back,.04,.28))+V(0,.20*sin(pi*ramp(back,0,.32)),0)
   airborne=sin(pi*ramp(back,0,.32))
  end
 end
 local facingScale=if entered and back<=.4 then ramp(q,if count==1 then .42 else m.plan.pulses[current]-.19,if count==1 then .458 else m.plan.pulses[current]-.152) else launch*(1-ramp(back,.54,.95))
 s.base=orient(pos,m.normal,face,facingScale)
 s.act.air=math.clamp(airborne,0,1)
 s.act.squat=A.pulse(q,.05,.11)+.65*A.pulse(back,.92,.08)
 if count==1 then s.act.reach=.38*A.pulse(q,1,.12)*(1-ramp(back,0,.26))
 else s.act.reach=.20*s.act.strike end
 -- Never rewrite incoming s.alpha, q, phase, strike or hit markers.
 return s
end

-- Body tracks: root x/y/z as fractions of height; root pitch/yaw/roll;
-- torso pitch/yaw/roll.  The torso leads, the shoulders lag another key.
local classicBody:A.Track={
 {0,0,-.024,0,0,0,0,4,-9,3},
 {.10,-.023,-.047,-.014,0,-7,-5,12,-18,-4},
 {.21,.025,-.035,-.014,7,-12,-17,17,-23,6},
 {.34,.022,-.062,.013,3,-10,-5,13,-31,8},
 {.395,.025,-.040,-.012,-6,-17,5,2,-41,12},
 {.455,-.022,-.047,.024,7,14,-8,21,29,-11},
 {.56,-.033,-.052,.044,9,29,-13,17,35,-14},
 {.72,-.018,-.030,.009,2,12,-5,6,17,-6},
 {.93,-.011,-.025,.004,0,4,1,5,3,2},
 {1.015,.012,-.065,-.009,0,-4,6,15,-11,4},
 {1.20,-.012,-.024,0,-15,17,17,11,-7,-17},
 {1.43,.015,-.041,0,4,-8,-5,14,13,7},
 {1.56,0,-.045,0,0,0,0,10,-4,3},
 {1.80,0,-.024,0,0,0,0,4,-9,3},
}
local classicR:A.Track={
 {0,-44,-3,-19,-61,0,8},{.13,-30,-16,-31,-84,4,-15},
 {.29,22,-27,-37,-81,-9,-14},{.395,34,-22,-36,-94,-6,-32},
 {.455,-95,12,-20,-20,1,38},{.54,-105,17,-17,-10,-9,60},
 {.69,-78,28,-24,-35,0,15},{.93,-47,10,-23,-57,0,8},
 {1.05,-50,-8,-33,-66,-5,-9},{1.22,-30,0,-36,-39,0,15},
 {1.49,-64,-4,-19,-59,0,8},{1.8,-44,-3,-19,-61,0,8},
}
local classicL:A.Track={
 {0,-26,2,17,-36,0,-6},{.14,-14,10,27,-49,7,8},
 {.30,-86,18,21,-29,12,-14},{.395,-106,4,16,-32,-3,0},
 {.455,31,-10,30,-60,-4,-8},{.56,42,-12,32,-34,-4,-2},
 {.72,13,-5,25,-58,5,3},{.93,-20,0,19,-42,0,-6},
 {1.05,-45,8,24,-39,7,3},{1.22,-90,3,31,-26,0,4},
 {1.49,-33,3,22,-43,7,6},{1.8,-26,2,17,-36,0,-6},
}
local feridaBody:A.Track={
 {0,0,-.024,0,0,0,0,6,-13,4},
 {.16,-.017,-.081,-.021,3,-8,-5,21,-22,9},
 {.27,.017,-.055,.018,39,19,-15,23,27,-9},
 {.39,0,-.018,0,71,17,-13,15,-10,-6},
 {.60,0,-.025,0,60,-17,20,6,-25,-8},
 {.73,.013,-.020,0,54,-24,22,5,-27,-6},
 {.92,-.018,-.015,0,38,-31,16,12,-32,5},
 {1.12,-.024,-.022,.010,23,5,-19,20,21,-11},
 {1.29,-.013,-.042,.027,6,18,-12,22,32,-10},
 {1.46,-.028,-.052,.041,5,5,-11,25,22,-8},
 {1.545,-.028,-.052,.041,5,5,-11,25,22,-8},
 {1.67,-.015,-.065,-.008,-15,9,8,15,12,9},
 {1.85,.016,-.021,0,31,-21,-15,9,-18,-9},
 {2.05,0,-.069,0,10,8,4,19,10,4},
 {2.24,0,-.046,0,0,-3,2,9,-3,4},
 {2.38,0,-.024,0,0,0,0,6,-13,4},
}
local feridaR:A.Track={
 {0,-35,0,-15,-59,0,0},{.15,15,-10,-28,-77,-5,-12},
 {.31,-118,-5,-24,-24,-4,-8},{.60,-111,-6,-46,-23,-9,6},
 {.73,-44,-23,-31,-87,1,-14},{.92,16,-16,-36,-96,-3,2},
 {1.12,-82,-10,-19,-56,12,-8},{1.29,-98,0,-17,-13,-3,3},
 {1.46,-99,1,-13,-7,0,14},{1.545,-99,1,-13,-7,0,14},
 {1.67,-55,-9,-33,-48,8,-4},{1.85,-105,-5,-37,-33,0,3},
 {2.05,-55,7,-26,-73,-2,-5},{2.38,-35,0,-15,-59,0,0},
}
local feridaL:A.Track={
 {0,-43,-8,19,-49,4,8},{.15,-72,8,32,-51,2,13},
 {.31,-103,0,30,-30,4,6},{.60,-54,6,34,-34,2,4},
 {.73,-124,-5,25,-51,8,-15},{.92,-118,7,27,-43,4,-5},
 {1.12,-33,0,27,-58,-2,-4},{1.29,24,-9,31,-47,-5,8},
 {1.46,35,-10,37,-29,0,12},{1.545,35,-10,37,-29,0,12},
 {1.67,-27,-4,35,-38,6,6},{1.85,-111,8,31,-37,4,-6},
 {2.05,-46,5,30,-54,9,4},{2.38,-43,-8,19,-49,4,8},
}
-- Right/left leg pitch: hip, knee and ankle. Extra flight blend is driven
-- by the actual hop vs contact, not translation alone.
local classicLeg:A.Track={
 {0,0,0,0,0,0,0},{.115,-20,39,-19,-5,28,-20},
 {.23,-68,91,-27,-13,59,-34},{.355,-4,8,-4,0,10,-8},
 {.55,0,0,0,0,0,0},{1,0,0,0,0,0,0},
 {1.22,-20,69,-32,-63,91,-27},{1.48,0,0,0,0,0,0},
 {1.8,0,0,0,0,0,0},
}
local feridaLeg:A.Track={
 {0,0,0,0,0,0,0},{.16,-30,58,-27,-22,47,-21},
 {.31,-24,70,-29,-64,96,-31},{.55,-86,102,-17,-45,76,-31},
 {.73,-65,92,-28,-22,63,-29},{.92,-81,102,-26,-39,81,-38},
 {1.12,-34,67,-29,-69,96,-22},{1.29,11,40,-37,-45,64,-23},
 {1.46,0,0,0,0,0,0},{1.545,0,0,0,0,0,0},
 {1.67,-30,72,-37,-55,95,-27},{1.85,-64,96,-30,-42,62,-22},
 {2.05,-12,21,-16,-7,23,-19},{2.38,0,0,0,0,0,0},
}

-- Three mask-protected throws.  Each pass changes bank (right/left/forward),
-- hip yaw and leg tuck separately while the mask arm stays near the cheek.
local edoGuardBody={0,-.024,0,0,0,0,7,-10,3}
local edoGuardR={-73,1,-23,-23,0,8}
-- The six values below match the calibrated v135 mask position.
local edoGuardL={-97.46,-8.08,-7.16,-47.33,-24.98,145}
local zeroLeg={0,0,0,0,0,0}
local function mix(x:{number},y:{number},u:number):{number}
 local r:{number}={}
 for i,v in ipairs(x) do r[i]=v+(y[i]-v)*u end
 return r
end
local function edoPose(age:number):( {number},{number},{number},{number},number )
 local q=math.clamp(age/1.96,0,1)
 local body,ra,la,legs=edoGuardBody,edoGuardR,edoGuardL,zeroLeg
 local flight=0
 if q<.37 then
  -- Step into the source mirror; carry the mask and draw needles in.
  local u=ramp(q,0,.10)*(1-ramp(q,.27,.37))
  body=mix(edoGuardBody,{-.014,-.032,.008,59,-18,-16,19,28,-12},u)
  ra=mix(edoGuardR,{-120,-4,-38,-28,-8,-9},u)
  la=mix(edoGuardL,{-105,-6,-10,-40,-21,142},u)
  legs=mix(zeroLeg,{-72,99,-18,-33,83,-28},u)
  flight=math.clamp(sin(pi*ramp(q,.055,.27)),0,1)
 else
  local hits={.56,.78,1}
  for i,at in ipairs(hits) do
   local start=at-.19
   if q>=start and q<(if i==3 then 1.03 else at+.029) then
    local u=math.clamp((q-start)/.19,0,1)
    local side=if i==2 then -1 else 1
    local angle=if i==1 then -18 elseif i==2 then 21 else -7
    local brace=if i==2 then 12 else 4
    local wind=ramp(u,0,.24)
    local snap=ramp(u,.24,.47)
    local settle=ramp(u,.66,1)
    body=A.track({
     {0,.01,-.02,0,47,angle,20*side,14,-17*side,9*side},
     {.24,-.01,-.022,0,33,angle-19*side,25*side,17,-33*side,-8*side},
     {.47,-.02,-.020,.012,16,angle+13*side,-12*side,22,26*side,-9*side},
     {.75,-.012,-.03,.01,8,angle+19*side,-6*side,15,32*side,-4*side},
     {1,0,-.03,.007,brace,angle+9*side,2*side,10,16*side,2*side},
    },u)
    local load=if i==2 then 18 else 9
    ra=mix({24+load,-18,-35,-78,0,-24},{-108+(i-2)*11,6*side,-17,-8,-4,48},snap)
    ra=mix(ra,{-55,3*side,-25,-39,2,9},settle)
    -- Left weapon must not swing away from the mask at the cheek.
    la=mix(edoGuardL,{-103, -10+4*side,-9,-43,-22,145},wind*(1-settle))
    local tuck=if i==2 then {-49,96,-27,-88,104,-21} else {-79,103,-19,-33,70,-29}
    legs=mix(tuck,{0,0,0,0,0,0},settle)
    flight=math.clamp(sin(pi*u),0,1)
    break
   end
  end
 end
 if age>2.045 then
  local u=ramp(age,2.045,2.9)
  body=mix(body,edoGuardBody,u)
  ra=mix(ra,edoGuardR,u);la=mix(la,edoGuardL,u);legs=mix(legs,zeroLeg,u)
  local land=A.pulse(age,2.64,.20)
  body[2]-=.032*land;body[7]+=6*land
  flight*=1-u
 end
 return body,ra,la,legs,flight
end

function H.pose(r:Rig.Rig,key:string,base:CFrame,t:number,selected:number,hurt:number,act:A.Action?):boolean
 if not ids[key] or (act and act.reduced) then return false end
 if not (r.nodes.RightUpperArm and r.nodes.LeftUpperArm and r.nodes.RightLowerArm and r.nodes.LeftLowerArm and r.nodes.RightFoot and r.nodes.LeftFoot) then return false end
 local classic=key=="HakuClassico"
 local ferida=key=="HakuFerida"
 local edo=key=="HakuEdo"
 local fighting=act~=nil and act.kind=="attack"
 local duration=if classic then 1.8 elseif ferida then 2.38 else 2.9
 local age=if fighting and act then math.clamp(act.t,0,duration) else 0
 local breath=sin(t*2*pi/(if classic then 3.8 elseif ferida then 4.05 else 4.17))
 local active=if fighting then ramp(age,0,.10)*(1-ramp(age,duration-.16,duration)) else 0
 breath*=1-.84*active
 local body:{number},ra:{number},la:{number},legs:{number}
 local flight=0
 if classic then
  body=A.track(classicBody,age);ra=A.track(classicR,age);la=A.track(classicL,age);legs=A.track(classicLeg,age)
  flight=math.max(ramp(age,.115,.19)*(1-ramp(age,.27,.355)),ramp(age,1,1.09)*(1-ramp(age,1.37,1.48)))
 elseif ferida then
  body=A.track(feridaBody,age);ra=A.track(feridaR,age);la=A.track(feridaL,age);legs=A.track(feridaLeg,age)
  flight=math.max(ramp(age,.10,.24)*(1-ramp(age,1.12,1.46)),ramp(age,1.545,1.66)*(1-ramp(age,1.94,2.16)))
 else
  body,ra,la,legs,flight=edoPose(age)
 end
 -- Summon/restore and death are authored as weighted body reactions, not a
 -- static mesh fade. The stage controls the already-approved fall/fade.
 local settle,collapse=0,0
 if act and not fighting then
  if act.kind=="summon" or act.kind=="restore" then
   settle=ramp(act.t,0,.25)*(1-ramp(act.t,.40,.78))
  elseif act.kind=="death" then collapse=ramp(act.t,.10,.76) end
 end
 local recoil=math.clamp(hurt,0,1.3)
 local h=r.height
 local offset=V(body[1]+.010*selected-.013*recoil,body[2]-.017*selected-.035*recoil-.064*settle-.04*collapse,body[3]+.008*selected-.009*recoil)*h
 local root=A.bodyRoot(r,offset,deg(body[4]+15*collapse,body[5],body[6]+32*collapse))
 local p:Rig.Pose={Root=root}
 local torsoPitch=body[7]+.8*breath+9*selected-24*recoil+17*settle+27*collapse
 local twist=body[8]+3*breath-15*recoil
 local roll=body[9]+1.4*breath+16*recoil
 p.LowerTorso=deg(0,twist*.42,roll*.35)
 p.Torso=deg(torsoPitch,twist*.58,roll*.65)
 p.UpperTorso=deg(.85*breath,0,0)
 -- Head tracks the throwing line. Edo counterrotation is deliberately
 -- slight so the original handheld mask maintains its cheek clearance.
 p.Neck=deg(-torsoPitch*.22, -twist*(if edo then .06 else .30), -roll*.37)
 p.Head=deg(-torsoPitch*.16-4*selected, -twist*(if edo then .09 else .29), -roll*.25)
 p.Hair=deg(.8*breath-torsoPitch*.10,twist*.20,roll*.30)
 p.Mask=deg(0,0,0)
 local lag=if fighting then sin(age*15)*active else 0
 p.Cape=deg(torsoPitch*.18+8*flight+3*lag,twist*.25,-roll*.28)
 p.Clothing=deg(-torsoPitch*.11-9*flight+2*lag,twist*.12,roll*.31)
 p.Accessories=deg(3*flight,twist*.22,roll*.23)
 for _,side in {"Right","Left"} do
  local right=side=="Right"
  local sg=if right then -1 else 1
  local arm=if right then ra else la
  local mask=edo and not right
  local shiftX=if mask then sg*.026 else sg*.012
  local shiftY=if mask then .006*breath else .004*breath
  local shiftZ=if mask then .13 else (if right then .032 else .018)
  p[side.."Shoulder"]=cf(V(shiftX,shiftY,shiftZ)*h)
  local open=math.clamp(settle*.32+collapse*.62+recoil*.25,0,.8)
  local pitch=arm[1]+1.1*breath-7*selected+34*open
  local yaw=arm[2]+(if mask then 0 else sg*5*open)
  local spread=arm[3]+sg*(12*open)
  local elbow=arm[4]-11*recoil-10*settle
  if mask then pitch=arm[1]+.5*breath;elbow=arm[4];spread=arm[3] end
  p[side.."UpperArm"]=deg(0,yaw,0)*deg(pitch,0,spread)
  p[side.."LowerArm"]=deg(elbow,0,arm[5])
  p[side.."Hand"]=deg(arm[6]+(if mask then 0 else 1.5*breath),0,0)
  if right and not ferida then p.RightWeapon=deg(97-19*active,0,18) end
  if not right and edo then p.LeftWeapon=deg(0,0,0) end
  local i=if right then 1 else 4
  A.leg(r,p,side,root,deg(legs[i],sg*5*flight,sg*11*flight),deg(legs[i+1],0,0),deg(legs[i+2],0,0),flight,nil)
 end
 A.apply(r,base,p,A.ground(act))
 if fighting and act and act.goal and act.reach>0 then
  -- Aim only the throwing/punch arm.  Do not rotate the left mask away.
  Rig.aim(r,"Right",act.goal,act.reach)
 end
 if classic or edo then
  -- identical visual projectile/needle visibility cadence to the original.
  local bundle=r.nodes.RightWeapon
  if bundle then
   local inFlight=fighting and act and (if classic then (act.progress or 0)>.46 and act.returning<.65 else act.strike>.45)
   for _,item in bundle.items do item.part.Transparency=if inFlight and act and act.weight>.4 then 1 else 0 end
  end
 end
 return true
end
return H
