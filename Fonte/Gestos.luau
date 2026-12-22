--!strict
local Rig=require(script.Parent.RigTropa)
local G={}
local cf=CFrame.new
local a=CFrame.Angles
local sin,pi=math.sin,math.pi
local periods:{[string]:number}={
 NarutoBase=4.10,NarutoKurama1=3.92,NarutoBaryon=3.85,GaaraShippuden=4.35,GaaraFerido=4.16,GaaraGuerra=3.85,GaaraBeast=3.6,
 Shukaku=4.45,HakuClassico=3.8,HakuFerida=4.05,HakuEdo=4.17,TsunadeSenju=3.9,TsunadeHokage=3.55,TsunadeGuerra=4.04,
}
export type Action={key:string,kind:string,t:number,weight:number,returning:number,strike:number,other:number,air:number,squat:number,goal:Vector3?,reach:number,progress:number?,goalLeft:Vector3?,goalRight:Vector3?}
function G.period(key:string):number return periods[key] or 4.0 end
local function wave(t:number):number return sin(t*2*pi) end
function G.pose(r:Rig.Rig,key:string,base:CFrame,t:number,selected:number,hurt:number,act:Action?)
 local cycle=t/G.period(key)
 local breath=wave(cycle)*(if act then 1-.80*act.weight else 1)
 local weight=if act then act.weight else 0
 local hit=if act then act.strike else 0
 local second=if act then act.other else 0
 local prep=if act then act.squat else 0
 local jump=if act then act.air else 0
 local reach=if act then act.reach else 0
 local ease=1-math.clamp(weight,0,1)
 local stance=if r.authored then 0 else ease
 local h=r.height
 local pose:Rig.Pose={}
 local heavy=key=="Shukaku"
 local amp=if heavy then .016 elseif key=="GaaraFerido" then .014 else .010
 local lean=.017*breath+selected*.07-hurt*.37+.22*prep+.17*reach
 local twist=.024*wave(cycle)+.37*(hit-second)-.21*hurt
 if key=="NarutoKurama1" then lean+=.36*weight end
 if heavy then lean+=.14*stance end
 -- Quadril fixo no repouso. Os pés não herdam o movimento do peito.
 pose.Torso=cf(.004*h*wave(cycle),h*(amp*breath-.052*prep-.034*hurt),0)*a(lean,twist,.018*wave(cycle-.13)+.09*hurt)
 pose.UpperTorso=a(.014*breath,0,0)
 pose.Neck=a(-.026*breath-.13*hurt,.038*wave(cycle-.15),.023*breath)
 pose.Head=a(-.028*wave(cycle-.04)-.12*selected-.07*prep,.048*wave(cycle-.11)+.19*hurt,-.12*hurt)
 pose.Hair=a(.033*wave(cycle-.12)-.11*jump,0,.018*breath)
 pose.Accessories=a(.027*wave(cycle-.095),.022*breath,0)
 pose.Cape=a(.053*wave(cycle-.14)+jump*.38+.06*weight,0,.024*wave(cycle-.16))
 pose.Clothing=a(.032*wave(cycle-.18)+jump*.19,0,.023*breath)
 pose.Bag=a(.023*wave(cycle-.12),.018*wave(cycle),0)
 for _,s in ipairs({-1,1}) do
  local side=if s<0 then "Right" else "Left"
  local right=s<0
  local phase=wave(cycle+s*.07)
  local arm,spread,fold,wrist=-.1,.12,-.15,0
  if key=="NarutoBase" then arm=if right then -.59 else -.35;fold=if right then -1.18 else -.42;spread=.25
  elseif key=="NarutoKurama1" then arm=-.47;fold=-1.14;spread=-.45
  elseif key=="NarutoBaryon" and right then arm=-1.53;fold=-.08;spread=-.07
  elseif key=="GaaraShippuden" then arm=if right then -.59 else -.79;fold=-1.66;spread=-.57
  elseif key=="GaaraFerido" and not right then arm=-1.19;fold=-1.24;spread=-.38
  elseif key=="GaaraGuerra" then arm=-1.38;spread=.17
  elseif key=="GaaraBeast" then arm=-1.23;spread=.56;fold=-.42
  elseif key=="HakuClassico" then arm=if right then -.72 else -.41;fold=if right then -1.07 else -.52;spread=.34
  elseif key=="HakuFerida" then arm=if right then -.38 else -.62;fold=-.85
  elseif key=="HakuEdo" then arm=if right then -1.45 else -1.0;fold=if right then -.12 else -1.67;spread=if right then 0 else -.43
  elseif key=="TsunadeHokage" and not right then arm=.31;fold=-1.34;spread=.71
  elseif key=="TsunadeGuerra" then arm=if right then -1.38 else -.79;spread=if right then 0 else -.81;fold=if right then -.12 else -1.49
  elseif heavy then arm=if right then -1.12 else .03;spread=.26;fold=-.23
  end
  -- Quatro graus de liberdade por cadeia, ajustados sobre o comprimento medido das peças.
  local yaw,elbow=0,0
  if r.model:GetAttribute("AnimeOriginal") then
   if key=="NarutoKurama1" then arm,yaw,spread,fold,elbow=-.669,-.186,-.498,-1.21,-.507
   elseif key=="GaaraShippuden" then
    if right then arm,yaw,spread,fold,elbow=-.626,-.033,-.693,-.112,-.608
    else arm,yaw,spread,fold,elbow=-.562,-.004,-.827,-.054,-.733 end
   elseif key=="GaaraFerido" and not right then arm,yaw,spread,fold,elbow=-1.833,-.28,-.198,-.37,-.383
   elseif key=="HakuEdo" and not right then arm,yaw,spread,fold,elbow=-1.701,-.141,-.125,-.826,-.436;wrist=2.53*stance
   elseif key=="TsunadeHokage" and not right then arm,yaw,spread,fold,elbow=.638,-.536,.736,-1.84,-.357
   elseif key=="TsunadeGuerra" and not right then arm,yaw,spread,fold,elbow=-1.335,-.427,-.679,-.131,-.248 end
  end
  arm*=stance;spread*=stance;fold*=stance
  if act then
   local power=if right then hit else second
   if act.kind=="support" then
    arm-=if right then 1.48*reach else -.48*jump
    fold-=if right then .48*(weight-reach) else .8*weight
   elseif act.kind=="lift" then
    arm-=weight*2.28;spread+=weight*.26
   elseif act.kind=="banish" or act.kind=="transform" then
    spread+=weight*1.04;arm-=.92*weight;wrist=weight*.4
   elseif key=="TsunadeGuerra" then
    spread+=1.44*weight*(1-reach)
    arm-=power*1.62-.46*jump;fold-=(weight-power)*1.08
   elseif key=="TsunadeHokage" then
    spread+=jump*1.07;arm-=jump*(if right then 1.41 else -.3)
   elseif key=="NarutoKurama1" or key=="NarutoBase" then
    arm+=weight*(if right then .9 else -.87)-power*2.45;fold-=.68*(weight-power)
   elseif key=="GaaraFerido" then
    if not right then arm-=1.5*weight;wrist=hit*.95 else spread+=.43*weight end
   elseif key=="GaaraGuerra" or key=="GaaraBeast" or heavy then
    arm-=(1.88-.73*hit)*weight;spread+=.42*weight
   else
    arm-=if right then 1.37*weight+.26*hit else .43*weight
    fold-=if right then (weight-hit)*.72 else weight*.45
    wrist=if right then -.73*hit else 0
   end
  end
  -- Braços R6 grossos precisam cruzar à frente do tórax, e não por dentro.
  local crossed=if key=="GaaraShippuden" or key=="NarutoKurama1" or (key=="TsunadeGuerra" and not right) then stance else 0
  local maskGuard=if (key=="GaaraFerido" or key=="HakuEdo") and not right then stance else 0
  local off=math.max(crossed,maskGuard)
  local shoulderX,shoulderY,shoulderZ=s*h*.026*off,.006*h*phase-(if right then .045 else .015)*h*crossed,h*.13*off
  if key=="GaaraShippuden" then
   shoulderX=-s*h*.038*stance
   shoulderY=.006*h*phase+(if right then -.088 else -.021)*h*stance
   shoulderZ=(if right then .175 else .093)*h*stance
  elseif key=="NarutoKurama1" then
   shoulderX=-s*h*.038*stance;shoulderY=.006*h*phase-.02*h*stance;shoulderZ=.10*h*stance
  end
  pose[side.."Shoulder"]=cf(shoulderX,shoulderY,shoulderZ)
  pose[side.."UpperArm"]=a(0,yaw*s*stance,0)*a(arm+.037*phase+.26*hurt-selected*.18,0,s*(spread+.016*phase+.37*hurt))
  pose[side.."LowerArm"]=a(fold-.025*phase-.41*hurt,0,elbow*s*stance)
  pose[side.."Hand"]=a(wrist+.035*phase,0,.09*selected*s)
  pose[side.."Claw"]=a(.08*phase-hit*.7,0,.12*s*weight)
  pose[side.."Weapon"]=a(.018*phase-.39*hit,0,0)
  if right and r.model:GetAttribute("AnimeOriginal") then
   if key=="NarutoBase" then
    pose.RightWeapon=a(.59*stance,0,.44*stance)
   elseif key=="HakuClassico" or key=="HakuEdo" then
    pose.RightWeapon=a(1.69*stance+.29*weight,0,.31*stance)
    local bundle=r.nodes.RightWeapon
    if bundle then
     local inFlight=act and act.kind=="attack" and (if key=="HakuClassico" then (act.progress or 0)>.46 and act.returning<.65 else act.strike>.45)
     for _,item in bundle.items do item.part.Transparency=if inFlight and weight>.4 then 1 else 0 end
    end
   end
  end
  local kick=if key=="TsunadeHokage" and right then hit else 0
  local bend=prep+(if key=="NarutoBase" then .25*stance else 0)
  local knee=if right then .95 else .42
  pose[side.."UpperLeg"]=a(-.54*bend-knee*jump-kick*1.22,0,0)
  pose[side.."LowerLeg"]=a(1.08*bend+.82*jump*(1-kick),0,0)
  pose[side.."Foot"]=cf(0,-.84*(1-math.cos(.54*bend)),0)*a(-.54*bend+.21*jump,0,0)
 end
 for _,joint in ipairs(r.order) do
  local i,j=joint.name:match("^Tail(%d+)_?(%d*)$")
  if i then
   local index=tonumber(i) or 1;local link=tonumber(j) or 1
   local wrap=if act and act.kind=="banish" then weight else 0
   pose[joint.name]=a(.095*wave(cycle+.17*index-.084*link)-.43*wrap,.18*wave(cycle+.13*index-.12*link)+wrap*(index-5)*.059,0)
  end
 end
 Rig.apply(r,base,pose)
 if act and act.goal and reach>0 then
  if act.kind=="lift" then
   Rig.aim(r,"Left",act.goalLeft or act.goal,reach);Rig.aim(r,"Right",act.goalRight or act.goal,reach)
  else Rig.aim(r,if second>hit then "Left" else "Right",act.goal,reach) end
 end
end
return G
