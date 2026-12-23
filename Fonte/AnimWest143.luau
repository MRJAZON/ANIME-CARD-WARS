--!strict
-- Coreografias v143: Ichiraku, Hiruko e Bee. Relógio absoluto, sem dano próprio.
local A=require(script.Parent.AcaoCorporal138)
local R=require(script.Parent.RigTropa)
local V,cf=Vector3.new,CFrame.new
local ang=A.angles
local W={}
local keys={TeuchiIchiraku=true,SasoriMarionnette=true,KillerBeeShippuden=true}
local sin,pi=math.sin,math.pi

function W.stage(m:A.Move,s:A.Sample,t:number):A.Sample
 if m.short or not keys[m.key] then return s end
 local back=A.ramp(t,m.plan.release,m.plan.duration)
 local q=math.clamp(t/m.plan.contact,0,1)
 local dir=m.dir
 local yaw0=math.atan2(m.normal.X,m.normal.Z)
 local yaw1=math.atan2(dir.X,dir.Z)
 local turn=math.atan2(sin(yaw1-yaw0),math.cos(yaw1-yaw0))
 local orient=A.ramp(q,0,.30)*(1-back)
 local yaw=yaw0+turn*orient
 local pos=m.src
 if m.key=="TeuchiIchiraku" then
  -- The counter remains at home; only a slight lean behind the throw.
  s.base=cf(pos)*ang(0,math.deg(yaw),0)
  s.act.air=0
 elseif m.key=="SasoriMarionnette" then
  local launch=m.plan.contact*.21
  local apex=m.plan.contact*.58
  local land=m.plan.contact
  local goal=m.dst-m.dir*1.38
  local height=0
  if t<launch then
   s.act.squat=A.ramp(t,.02,launch)
  elseif t<apex then
   local f=A.ramp(t,launch,apex)
   pos=m.src:Lerp(goal,f)
   height=3.65*sin(f*pi*.5)
  elseif t<land then
   pos=goal+dir*.25*A.ramp(t,apex,land)
   local f=A.ramp(t,apex,land)
   height=3.65*(1-f^3)
  elseif t<m.plan.release then pos=goal+dir*.25
  else
   pos=(goal+dir*.25):Lerp(m.src,back)
   height=1.25*sin(back*pi)
  end
  s.base=cf(pos+V(0,height,0))*ang(0,math.deg(yaw),0)
  s.act.air=math.clamp(height/3.65,0,1)
  s.act.squat=math.max(A.pulse(q,.17,.17),A.pulse(q,1,.13))
 else
  -- Bee switches supporting feet twice, accelerates, then hand-supported spin
  -- at the opponent. The last frame freezes at the real contact.
  local goal=m.dst-dir*1.37
  local start=.25
  local spin1=m.plan.contact*.58
  local height=0
  if t<start then
   s.act.squat=A.ramp(t,.03,start)
  elseif t<spin1 then
   local f=math.clamp((t-start)/(spin1-start),0,1);local smooth=A.ramp(f,0,1)
   pos=m.src:Lerp(goal,smooth)+m.side*(sin(f*pi*2)*.45)
   height=.42*math.abs(sin(f*pi*2))
   yaw+=sin(f*2*pi)*.32
  elseif t<m.plan.release then
   local f=A.ramp(t,spin1,m.plan.contact)
   pos=goal+dir*.13*sin(f*pi)+m.side*.21*sin(f*pi*2)
   height=.55*sin(f*pi)+.25*f
   yaw+=2*pi*f
  else
   pos=goal:Lerp(m.src,back)
   height=.25*(1-back)+.72*sin(back*pi)
   yaw+=2*pi
  end
  s.base=cf(pos+V(0,height,0))*ang(0,math.deg(yaw),0)
  s.act.air=math.clamp(height/.55,0,1)
 end
 return s
end

-- normalized phase: 0 guard, .18 anticipation, .38 acceleration,
-- .61 first cut/grab, .84 continuation, 1 contact, 1.06 hitstop, 1.38 reset.
-- Rows: t, root x/y/z (fraction of height), pitch/yaw/roll, spine x/y/z.
local chefRoot:A.Track={
 {0,0,0,0,0,0,0,0,0,0},{.15,-.009,-.025,-.018,-3,-7,-4,-8,-11,-4},
 {.34,.012,-.038,-.021,-5,-9,-6,-12,-23,-8},{.54,.019,.012,.018,2,8,3,12,19,5},
 {.78,.024,.018,.034,4,13,4,18,33,6},{1,.024,.015,.032,5,11,3,21,36,7},
 {1.06,.024,.015,.032,5,11,3,21,36,7},{1.16,.012,-.020,.02,3,4,0,25,26,2},
 {1.38,0,0,0,0,0,0,0,0,0}
}
local chefR:A.Track={
 {0,-45,0,-24,-72,0,6,0},{.19,-29,-15,-31,-92,-7,8,-10},{.35,28,-28,-40,-95,0,-18,18},
 {.55,-96,-20,-37,-62,0,-22,12},{.78,-103,12,-22,-21,-8,-37,-5},
 {1,-78,22,-14,-8,0,54,-11},{1.06,-78,22,-14,-8,0,54,-11},
 {1.19,-33,4,-20,-44,0,12,0},{1.38,-45,0,-24,-72,0,6,0}
}
local chefL:A.Track={
 {0,-22,0,15,-65,0,0,0},{.23,-58,-13,29,-54,2,-15,5},{.42,-88,2,36,-77,0,12,-9},
 {.72,-37,-16,48,-31,0,8,3},{1,12,-18,32,-32,0,5,8},{1.06,12,-18,32,-32,0,5,8},
 {1.20,-22,0,20,-44,0,0,0},{1.38,-22,0,15,-65,0,0,0}
}
local beeRoot:A.Track={
 {0,-.025,-.072,.015,7,-22,-5,3,-20,-10},
 {.12,-.03,-.120,-.018,15,-30,-11,15,-31,7},
 {.28,.025,-.055,.033,24,19,17,26,18,-10},
 {.41,-.023,-.093,.043,13,-20,-14,23,-32,14},
 {.54,.04,-.13,.02,30,37,28,43,37,-16},
 {.64,.015,-.02,.014,65,14,-62,23,49,22},
 {.77,-.028,.045,.03,76,-36,-110,13,-49,-28},
 {.88,.032,.012,-.002,38,44,-49,21,36,19},
 {1,.030,-.035,.057,20,34,8,34,51,13},
 {1.06,.030,-.035,.057,20,34,8,34,51,13},
 {1.17,-.02,-.093,-.01,17,-23,-12,18,-19,-11},
 {1.38,-.025,-.072,.015,7,-22,-5,3,-20,-10}
}
local beeR:A.Track={
 {0,-71,-12,-22,-34,0,-20,8},{.16,36,22,-33,-69,-7,34,-18},
 {.32,-94,-36,-36,-28,0,-20,9},{.46,58,44,-48,-86,0,29,-11},
 {.57,-126,25,-50,-15,0,-28,23},{.68,-47,11,-68,-39,-5,47,-22},
 {.79,76,-40,-77,-60,5,-15,25},{.91,-119,24,-33,-21,0,-19,-14},
 {1,-71,38,-59,-9,0,-25,-17},{1.06,-71,38,-59,-9,0,-25,-17},
 {1.18,-12,-6,-40,-66,0,9,11},{1.38,-71,-12,-22,-34,0,-20,8}
}
local beeL:A.Track={
 {0,25,12,32,-94,-10,14,-4},{.16,-94,-4,25,-23,5,-8,-12},
 {.32,45,3,49,-71,0,33,-5},{.46,-109,37,34,-11,0,16,-13},
 {.57,-11,-27,73,-57,7,8,23},{.68,-83,-41,68,-12,0,-38,-21},
 {.79,-134,10,62,-18,0,45,18},{.91,57,-23,44,-70,0,-8,-15},
 {1,-96,-39,46,-13,0,19,12},{1.06,-96,-39,46,-13,0,19,12},
 {1.18,-35,-2,30,-57,0,-12,5},{1.38,25,12,32,-94,-10,14,-4}
}
local legR:A.Track={
 {0,-25,6,-12,55,-25},{.22,-63,8,-15,106,-40},{.37,16,0,-8,20,-17},
 {.52,-48,-35,-25,105,-37},{.66,-30,-25,-70,36,16},
 {.77,16,29,-72,35,23},{.88,-39,15,-29,87,-33},
 {1,-18,-26,-9,37,-12},{1.06,-18,-26,-9,37,-12},
 {1.18,-65,2,-15,93,-42},{1.38,-25,6,-12,55,-25}
}
local legL:A.Track={
 {0,-14,-5,13,36,-14},{.22,28,0,11,42,-24},{.37,-61,9,18,106,-45},
 {.52,30,20,38,61,-20},{.66,-50,21,80,50,-18},
 {.77,-25,-43,72,28,9},{.88,18,-18,40,51,-23},
 {1,-39,12,17,81,-35},{1.06,-39,12,17,81,-35},
 {1.18,18,-3,12,36,-20},{1.38,-14,-5,13,36,-14}
}

local function phase(act:A.Action?,contact:number,duration:number):number
 if not act then return 0 end
 if act.t<=contact then return math.clamp(act.t/contact,0,1) end
 if act.t<=contact+.085 then return 1+.06*A.ramp(act.t,contact,contact+.085) end
 return 1.06+.32*A.ramp(act.t,contact+.085,duration)
end

function W.pose(r:R.Rig,key:string,base:CFrame,t:number,selected:number,hurt:number,act:A.Action?):boolean
 if not keys[key] or (act and act.reduced) then return false end
 local cast=act~=nil and (act.kind=="attack" or act.kind=="support")
 local contact,duration=1.98,2.95
 if key=="TeuchiIchiraku" then contact,duration=if act and act.kind=="support" then 1.45 else 1.38,if act and act.kind=="support" then 2.25 else 2.20
 elseif key=="SasoriMarionnette" then contact,duration=2.22,3.15 end
 local q=if cast then phase(act,contact,duration) else 0
 local breath=sin(t*pi*.52)*(if cast then 0 else 1)
 local hit=math.clamp(hurt,0,1.32)
 local settle=0
 local down=0
 if act then
  if act.kind=="summon" or act.kind=="restore" then settle=A.pulse(act.t,.42,.40)
  elseif act.kind=="death" then down=A.ramp(act.t,.14,.79) end
 end
 local h=r.height
 local p:R.Pose={}
 if key=="SasoriMarionnette" then
  local torque=A.track({{0,0,0,0,0},{.18,-11,-23,-8,-.07},{.35,-22,17,11,.015},{.58,12,35,-12,.015},{.78,21,-32,18,-.01},{1,28,12,-6,-.08},{1.06,28,12,-6,-.08},{1.19,-17,-8,-3,-.05},{1.38,0,0,0,0}},q)
  p.Root=cf(V(h*.012*breath,h*(torque[4]-.018*selected-.043*settle-.1*down),0))*ang(torque[1]+2*breath-15*hit,torque[2],torque[3]+4*hit+36*down)
  p.LowerTorso=ang(-torque[1]*.25,torque[2]*.24,0)
  p.UpperTorso=ang(torque[1]*.35+3*breath+11*settle,-torque[2]*.35,-torque[3]*.30)
  p.Head=ang(-torque[1]*.35-4*selected,-torque[2]*.24,torque[3]*.30)
  p.Hair=ang(3*breath,0,-5*hit)
  for i=1,5 do
   local joint=if i==1 then "Tail1" else "Tail1_"..i
   local age=math.max(0,q-(i-1)*.036)
   local twist=A.track({{0,0,0,0},{.16,-12,-5,8},{.32,-20,10,22},{.58,31,23,-23},{.77,-13,-39,31},{1,-30,18,-8},{1.06,-30,18,-8},{1.21,-10,2,9},{1.38,0,0,0}},age)
   p[joint]=ang(twist[1]*(if i==1 then .7 else 1)+2.6*sin(t*1.9-i*.65)*(if cast then 0 else 1),twist[2]*(i/5),twist[3]*.68+4*hit*sin(i))
  end
  R.apply(r,base,p)
  return true
 end
 local roots,right,left=if key=="TeuchiIchiraku" then chefRoot else beeRoot,if key=="TeuchiIchiraku" then chefR else beeR,if key=="TeuchiIchiraku" then chefL else beeL
 local root,rs,ls=A.track(roots,q),A.track(right,q),A.track(left,q)
 local chef=key=="TeuchiIchiraku"
 if chef then
  -- Keep architectural parts rigid while breathing/rocking the entire booth
  -- only a fraction of a stud. Chef's shoulder and side reach do the throw.
  p.Root=cf(V(h*.004*breath,0,0))*ang(1.1*breath+root[4]*.20,root[5]*.14,.8*breath+root[6]*.19+4*down)
  p.LowerTorso=cf(V(root[1]*h*.30,root[2]*h*.40,root[3]*h*.33))*ang(root[4]*.60,root[5]*.69,root[6]*.6)
 else
  local offset=V(root[1]*h,h*(root[2]-.021*selected-.028*hit-.047*settle-.15*down),root[3]*h)
  p.Root=A.bodyRoot(r,offset,ang(root[4]-15*hit,root[5],root[6]+30*down+8*hit))
  p.LowerTorso=ang(0,root[8]*.3,root[9]*.25)
 end
 p.Torso=ang(root[7]+2*breath+12*settle-18*hit+44*down,root[8]*.68,root[9]*.65)
 p.UpperTorso=ang(2.2*breath,0,0)
 p.Head=ang(-root[7]*.23-3*selected+9*hit,-root[8]*.30,-root[9]*.37)
 p.Hair=ang(-root[4]*.14+2*breath,root[5]*.10,-root[6]*.15)
 local drag=A.track(roots,math.max(0,q-.085))
 p.Cape=ang(-drag[4]*.45+7*settle,drag[5]*.31,drag[6]*.33)
 p.Clothing=ang(-drag[4]*.20,drag[5]*.22,drag[6]*.17)
 p.Bag=ang(drag[4]*.17,drag[5]*.16,-drag[6]*.23)
 for _,side in {"Right","Left"} do
  local isRight=side=="Right";local sg=if isRight then -1 else 1
  local limb=if isRight then rs else ls
  local outward=math.clamp(settle*.6+hit*.32+down*.72,0,1)
  local function blend(a:number,b:number):number return a+(b-a)*outward end
  p[side.."Shoulder"]=cf(V(sg*h*.011,h*.009*breath,h*(if chef then .007 else .016)))
  p[side.."UpperArm"]=ang(blend(limb[1],-30)-5*selected,blend(limb[2],0),blend(limb[3],sg*30))
  p[side.."LowerArm"]=ang(blend(limb[4],-36),0,blend(limb[5],0))
  p[side.."Hand"]=ang(limb[6],0,limb[7])
  if not chef then
   local leg=A.track(if isRight then legR else legL,q)
   local flight=if cast then math.max(if act then act.air else 0,A.ramp(q,.54,.64)*(1-A.ramp(q,.93,1.16))) else 0
   A.leg(r,p,side,p.Root,ang(leg[1],leg[2],leg[3]),ang(leg[4],0,0),ang(leg[5],0,0),flight)
   p[side.."Weapon"]=ang(10*sin(q*pi*2),-18*sin(q*pi*3),sg*20*sin(q*pi))
  end
 end
 if chef then
  -- Remove bowl from hand only during its visual flight; pooled effect owns
  -- the identical-looking bowl. On return the chef takes the next order.
  local hide=cast and act~=nil and act.kind=="support" and q>=.55 and q<1.24
  local weapon=r.nodes.RightWeapon
  if weapon then for _,item in ipairs(weapon.items) do item.part.Transparency=if hide then 1 else 0 end end
  R.apply(r,base,p)
 else
  A.apply(r,base,p,if cast then A.ground(act) else nil)
 end
 return true
end
return W
