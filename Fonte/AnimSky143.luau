--!strict
-- Cenas absolutas, reversíveis, sem alterar dano ou duração das regras.
-- Konan desenrola o papel com o ombro e punho; Kaguya flutua com mangas
-- independentes; Shikamaru planta os pés, baixa e mantém selo da sombra.
local Rig=require(script.Parent.RigTropa)
local A=require(script.Parent.AcaoCorporal138)
local S={}
local V,cf=Vector3.new,CFrame.new
local angle=A.angles
local sin,pi=math.sin,math.pi
type Track=A.Track
local timings:{[string]:{number}}={
 KonanShippuden={2.40,1.38},
 KaguyaOtsutsuki={2.35,1.27},
 ShikamaruShippuden={2.65,1.48},
}
local function phase(t:number,c:number,d:number):number
 if t<=c then return math.clamp(t/c,0,1) end
 if t<c+.085 then return 1 end
 return 1+math.clamp((t-c-.085)/(d-c-.085),0,1)
end
function S.stage(m:A.Move,s:A.Sample,t:number):A.Sample
 if m.short or not timings[m.key] or (m.kind~="attack" and m.kind~="support") then return s end
 local q=phase(t,m.plan.contact,m.plan.duration)
 local heading=math.atan2(m.normal.X,m.normal.Z)
 local facing=math.atan2(m.dir.X,m.dir.Z)
 local rot=math.atan2(sin(facing-heading),math.cos(facing-heading))
 local turn=A.ramp(q,.02,.40)*(1-A.ramp(q,1.48,2))
 if m.key=="ShikamaruShippuden" then
  -- Hold the stance during the release of the spell, and turn back only
  -- after the authoritative active flag disappears (idle below).
  turn=A.ramp(q,.02,.40)
 end
 local pos=m.src
 s.base=cf(pos)*CFrame.Angles(0,heading+rot*turn,0)
 s.act.reach=A.ramp(q,.45,.85)*(1-A.ramp(q,1.12,1.6))
 s.act.air=0
 return s
end
-- Root: lateral, vertical, forward fraction of height; pitched, yawed,
-- banked. Separate chest, arm and pelvis timing emphasizes weight.
local konanRoot:Track={
 {0,0,-.012,0,0,0,0},{.14,.018,-.023,-.008,0,-9,4},
 {.33,.031,-.066,-.040,13,-24,8},{.49,.021,-.040,-.018,1,-21,6},
 {.65,-.028,-.010,.013,-8,18,-4},{.82,-.023,-.047,.030,12,27,-7},
 {1,-.028,-.055,.042,13,15,-8},{1.15,-.035,-.064,.032,15,11,-10},
 {1.38,-.013,-.035,.020,2,4,-4},{1.62,.011,-.022,-.008,-2,-4,1},
 {2,0,-.012,0,0,0,0},
}
local konanChest:Track={
 {0,3,0,0},{.14,0,-13,8},{.33,22,-36,9},{.49,-14,-25,5},
 {.65,-21,25,-16},{.82,11,36,-16},{1,24,32,-8},{1.15,32,22,-15},
 {1.38,10,6,-3},{1.62,-6,-6,3},{2,3,0,0},
}
local konanRight:Track={
 {0,-13,3,-9,-14,0},{.14,4,-12,-16,-37,7},{.33,24,-18,-31,-54,-8},
 {.49,-30,-31,-48,-91,16},{.65,-109,8,-38,-78,8},
 {.82,-83,10,-40,-32,-27},{1,-76,9,-20,-7,-48},{1.15,-96,18,-28,-14,-34},
 {1.38,-44,9,-21,-48,21},{1.62,-17,-13,-24,-36,9},{2,-13,3,-9,-14,0},
}
local konanLeft:Track={
 {0,-8,0,10,-17,0},{.14,-16,4,21,-40,-4},{.33,-65,7,34,-76,15},
 {.49,-82,5,47,-65,14},{.65,23,-14,73,-29,-5},{.82,36,-6,39,-55,12},
 {1,24,-8,26,-67,12},{1.15,12,-3,28,-76,-6},{1.38,-23,5,32,-55,4},
 {1.62,-24,1,23,-36,0},{2,-8,0,10,-17,0},
}
local kaguyaRoot:Track={
 {0,0,.17,0,-3,0,0},{.18,.013,.191,-.02,-8,-4,4},
 {.34,.024,.24,-.031,-12,-11,8},{.50,.012,.29,-.01,-4,-12,3},
 {.68,-.013,.27,.012,5,12,-3},{.83,-.021,.244,.033,12,17,-7},
 {1,-.026,.238,.036,14,11,-7},{1.15,-.025,.207,.04,10,7,-8},
 {1.39,0,.19,0,-7,-3,1},{1.66,.010,.188,-.014,-6,-4,2},{2,0,.17,0,-3,0,0},
}
local kaguyaChest:Track={
 {0,-5,0,0},{.18,-12,-6,4},{.34,-17,-21,10},{.50,-8,-25,6},
 {.68,10,21,-7},{.83,16,28,-9},{1,21,18,-8},{1.15,18,13,-7},
 {1.39,-8,0,4},{1.66,-9,-3,2},{2,-5,0,0},
}
local kaguyaRight:Track={
 {0,-64,-4,-37,-28,18},{.18,-72,-13,-48,-55,24},{.34,-98,-19,-57,-82,32},
 {.50,-120,-12,-61,-60,34},{.68,-89,13,-37,-23,24},
 {.83,-84,10,-25,-16,-12},{1,-88,4,-15,-12,-31},{1.15,-92,3,-20,-15,-33},
 {1.39,-67,-8,-38,-47,14},{1.66,-58,-5,-39,-35,18},{2,-64,-4,-37,-28,18},
}
local kaguyaLeft:Track={
 {0,-59,0,36,-33,18},{.18,-71,13,48,-49,18},{.34,-98,18,54,-69,34},
 {.50,-102,10,67,-56,31},{.68,-47,-11,73,-28,15},{.83,-39,-8,63,-31,0},
 {1,-43,-9,54,-35,-7},{1.15,-47,-8,44,-33,-3},
 {1.39,-65,11,49,-50,12},{1.66,-55,8,40,-37,19},{2,-59,0,36,-33,18},
}
local shadowRoot:Track={
 {0,0,-.020,0,0,19,-3},{.14,-.016,-.052,-.016,9,17,4},
 {.29,-.021,-.11,-.038,18,-13,5},{.45,.02,-.22,-.058,28,-16,-4},
 {.60,.028,-.281,-.033,30,-7,-4},{.83,.012,-.296,.012,22,5,1},
 {1,0,-.31,.05,26,0,0},{1.15,0,-.31,.05,26,0,0},{1.6,0,-.31,.05,26,0,0},{2,0,-.31,.05,26,0,0},
}
local shadowChest:Track={
 {0,4,7,0},{.14,15,15,5},{.29,24,-13,3},{.45,42,-15,-6},
 {.60,36,-8,-4},{.83,29,0,0},{1,32,0,0},{2,32,0,0},
}
local shadowRight:Track={
 {0,-10,-3,-12,-17,0},{.14,-5,-7,-39,-41,4},{.29,-33,17,-34,-70,13},
 {.45,-54,23,-20,-88,20},{.60,-63,25,-18,-57,-10},{.83,-61,19,-8,-48,-12},
 {1,-62,26,-7,-45,-9},{2,-62,26,-7,-45,-9},
}
local shadowLeft:Track={
 {0,-66,-7,24,-97,8},{.14,-70,-8,31,-92,-17},{.29,-54,-12,31,-72,9},
 {.45,-52,-23,19,-88,-19},{.60,-62,-25,18,-57,10},{.83,-61,-19,8,-48,12},
 {1,-62,-26,7,-45,-9},{2,-62,-26,7,-45,-9},
}
local function arm(p:Rig.Pose,side:string,k:{number},shoulder:number)
 p[side.."Shoulder"]=angle(0,shoulder,0)
 p[side.."UpperArm"]=angle(k[1],k[2],k[3])
 p[side.."LowerArm"]=angle(k[4],0,0)
 p[side.."Hand"]=angle(k[5],0,0)
end
local function body(r:Rig.Rig,base:CFrame,root:{number},chest:{number},right:{number},left:{number},lag:{number},key:string,act:A.Action?,idle:boolean)
 local rootCF=A.bodyRoot(r,V(root[1],root[2],root[3])*r.height,angle(root[4],root[5],root[6]))
 local p:Rig.Pose={
  Root=rootCF,LowerTorso=angle(chest[1]*.27,chest[2]*.34,chest[3]*.3),
  Torso=angle(chest[1]*.49,chest[2]*.48,chest[3]*.47),UpperTorso=angle(chest[1]*.24,chest[2]*.18,chest[3]*.23),
  Neck=angle(-chest[1]*.22,-chest[2]*.20,-chest[3]*.16),
  Head=angle(-root[4]*.29,-root[5]*.29,-root[6]*.34),
  Hair=angle(-lag[1]*.23,-lag[2]*.18,-lag[3]*.38),
  Clothing=angle(-lag[1]*.55,lag[2]*.22,-lag[3]*.42),Cape=angle(-lag[1]*.43,-lag[2]*.19,-lag[3]*.39),
 }
 arm(p,"Right",right,chest[2]*.12);arm(p,"Left",left,chest[2]*.12)
 if key=="KaguyaOtsutsuki" then
  -- Relaxed airborne legs, robe and hair move on delay, never ground-snap.
  p.RightUpperLeg=angle(4+chest[1]*.10,0,-6);p.RightLowerLeg=angle(13,0,0)
  p.LeftUpperLeg=angle(-9-chest[1]*.10,0,5);p.LeftLowerLeg=angle(18,0,0)
  p.RightFoot=angle(-17,0,0);p.LeftFoot=angle(-14,0,0)
  A.apply(r,base,p,nil)
 else
  local rightTarget:Vector3?=nil;local leftTarget:Vector3?=nil
  if key=="ShikamaruShippuden" and r.nodes.RightFoot and r.nodes.LeftFoot then
   local crouch=math.clamp((-root[2]-.03)/.28,0,1)
   local stance=if idle then .90 else (1-crouch)*.65
   -- The crossed idle leg is physically supported near the other ankle;
   -- the caster separates feet as he drops into the shadow seal.
   rightTarget=r.nodes.RightFoot.pivot+V(r.height*.16*stance,r.height*.06*stance,-r.height*.034*stance-r.height*.025*crouch)
   leftTarget=r.nodes.LeftFoot.pivot+V(r.height*.045*crouch,0,r.height*.06*crouch)
  end
  A.leg(r,p,"Right",rootCF,cf(),cf(),cf(),0,rightTarget)
  A.leg(r,p,"Left",rootCF,cf(),cf(),cf(),0,leftTarget)
  A.apply(r,base,p,A.ground(act) or base.Position.Y)
 end
 if key=="ShikamaruShippuden" then
  -- Selo de mãos: intersecta as duas esferas de alcance dos ombros,
  -- encontrando um centro atingível sem alongar braços ou mover ombros.
  local seal=A.ramp(-root[2],.12,.28)
  local ru,lu=r.nodes.RightUpperArm,r.nodes.LeftUpperArm
  local rh,lh=Rig.point(r,"RightHand"),Rig.point(r,"LeftHand")
  if seal>.001 and ru and lu and rh and lh then
   local rs=ru.world:PointToWorldSpace(ru.pivot)
   local ls=lu.world:PointToWorldSpace(lu.pivot)
   local dr,dl=(rh-rs).Magnitude,(lh-ls).Magnitude
   local d=(ls-rs).Magnitude
   if d>.001 then
    local axis=(ls-rs).Unit
    local along=math.clamp((dr*dr-dl*dl+d*d)/(2*d),0,d)
    local mid=rs+axis*along
    local project=(rh+lh)*.5-mid
    project-=axis*project:Dot(axis)
    local gap=r.height*.055
    local rr=math.sqrt(math.max(0,dr*dr-(along-gap)^2))
    local lr=math.sqrt(math.max(0,dl*dl-(d-along-gap)^2))
    if project.Magnitude>.001 and rr>.015 and lr>.015 then
     local forward=project.Unit
     Rig.aim(r,"Right",mid-axis*gap+forward*rr,seal)
     Rig.aim(r,"Left",mid+axis*gap+forward*lr,seal)
    end
   end
  end
 elseif act and act.goal then
  Rig.aim(r,"Right",act.goal,.68*act.reach)
 end
end
function S.pose(r:Rig.Rig,key:string,base:CFrame,t:number,selected:number,hurt:number,act:A.Action?):boolean
 local tm=timings[key]
 if not tm or (act and act.reduced) then return false end
 local action=act and act.kind or "idle"
 local konan=key=="KonanShippuden"
 local kaguya=key=="KaguyaOtsutsuki"
 local phaseActive=act~=nil and ((konan and action=="attack") or (not konan and action=="support"))
 local rt=if konan then konanRoot elseif kaguya then kaguyaRoot else shadowRoot
 local ct=if konan then konanChest elseif kaguya then kaguyaChest else shadowChest
 local rr=if konan then konanRight elseif kaguya then kaguyaRight else shadowRight
 local ll=if konan then konanLeft elseif kaguya then kaguyaLeft else shadowLeft
 if phaseActive and act then
  local q=phase(act.t,tm[2],tm[1])
  local root=A.track(rt,q);local chest=A.track(ct,q);local right=A.track(rr,q);local left=A.track(ll,q)
  local lag=A.track(ct,phase(math.max(0,act.t-.10),tm[2],tm[1]))
  if not konan and not kaguya and r.model:GetAttribute("AnimeShadowActive")~=true and q>1.18 then
   local recover=A.ramp(q,1.18,2)
   for _,pair in {{root,rt[1]},{chest,ct[1]},{right,rr[1]},{left,ll[1]}} do
    for i=1,#pair[1] do pair[1][i]+=(pair[2][i+1]-pair[1][i])*recover end
   end
  end
  body(r,base,root,chest,right,left,lag,key,act,false)
  return true
 end
 if act and action~="death" and action~="summon" and action~="restore" then return false end
 local active=not konan and not kaguya and r.model:GetAttribute("AnimeShadowActive")==true
 local q=if active then 1 else 0
 local wave=sin(t*2*pi/(if kaguya then 3.8 elseif konan then 3.7 else 4.1))
 local root=A.track(rt,q);local chest=A.track(ct,q)
 local right=A.track(rr,q);local left=A.track(ll,q)
 local death=if act and action=="death" then A.ramp(act.t,.02,.74) else 0
 local enter=if act and action~="death" then A.pulse(act.t,.22,.30) else 0
 root[2]+=(if kaguya then .028 else .007)*wave-.13*death-.09*enter
 root[4]+=2*wave+26*death+17*enter-10*hurt
 root[6]+=6*death
 chest[1]+=2*wave+35*death-24*hurt+21*enter;chest[2]+=selected*8-hurt*12
 right[1]+=4*wave+16*death-20*enter;left[1]-=3*wave-16*death+20*enter
 right[3]-=8*selected;left[3]+=8*selected
 body(r,base,root,chest,right,left,A.track(ct,q),key,nil,not active)
 return true
end
return S
