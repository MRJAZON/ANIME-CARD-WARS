--!strict
local Rig=require(script.Parent.RigTropa)
local A=require(script.Parent.AcaoCorporal138)
local D={}
local V,cf=Vector3.new,CFrame.new
local ang=A.angles
type Track=A.Track
type Choreo={root:Track,chest:Track,right:Track,left:Track}
-- Each track is a complete pose authored from the character's center of gravity.
-- t normalized to technique contact; hold and return are independent.
-- Root: lateral, vertical, depth, hip pitch/yaw/roll.
-- Arms: pitch,yaw,roll,elbow pitch/roll,wrist pitch.
local hash:Choreo={
 root={{0,0,-.018,0,0,0,0},{.18,-.03,-.055,-.018,6,-13,-5},{.36,-.06,-.105,.01,13,-20,-7},{.53,-.07,-.22,.08,27,-26,-13},{.67,-.05,-.22,.10,28,-16,-12},{.78,-.045,-.17,.09,20,-7,-7},{1,-.045,-.17,.09,20,0,-5},{1.16,-.05,-.18,.06,21,6,-2},{1.45,-.018,-.035,-.01,2,-3,2},{1.7,0,-.018,0,0,0,0}},
 chest={{0,0,0,0},{.18,5,-16,-4},{.36,17,-21,-8},{.53,36,14,-14},{.67,44,23,-11},{.82,31,14,-8},{1,23,9,-4},{1.16,27,-4,0},{1.45,7,1,3},{1.7,0,0,0}},
 right={{0,-23,0,26,-91,9,16},{.18,-43,-8,18,-90,6,19},{.36,15,-19,-27,-65,-5,4},{.53,-2,11,6,-10,0,-60},{.67,1,10,2,-8,0,-61},{.82,12,7,2,-12,0,-55},{1,12,7,2,-12,0,-55},{1.16,30,7,-10,-25,0,-35},{1.45,-4,-4,10,-61,0,4},{1.7,-23,0,26,-91,9,16}},
 left={{0,-23,0,-26,-91,-9,16},{.18,-43,8,-18,-90,-6,19},{.36,-25,13,25,-65,7,8},{.53,-36,-10,28,-85,5,-5},{.67,-28,-10,32,-79,5,-15},{.82,-28,-10,30,-80,5,-15},{1,-28,-10,30,-80,5,-15},{1.16,-34,5,33,-82,8,0},{1.45,-21,5,1,-60,0,8},{1.7,-23,0,-26,-91,-9,16}}
}
local mad:Choreo={
 root={{0,0,-.01,0,0,0,0},{.20,.025,-.018,-.025,0,-17,2},{.38,.04,-.08,-.08,-8,-24,6},{.55,.02,-.115,-.045,5,-12,1},{.76,-.02,-.105,.07,19,15,-4},{1,-.02,-.10,.08,22,12,-5},{1.14,-.04,-.075,.09,26,9,-8},{1.36,-.014,-.04,0,7,-4,-3},{1.7,0,-.01,0,0,0,0}},
 chest={{0,3,0,0},{.20,-3,-20,2},{.38,-12,-17,8},{.55,-3,8,3},{.76,23,11,-5},{1,35,14,-5},{1.14,37,0,-9},{1.36,6,-6,0},{1.7,3,0,0}},
 right={{0,-40,0,36,-97,15,8},{.20,-21,-8,14,-62,10,4},{.38,-10,-12,-42,-41,0,-8},{.55,-69,8,18,-93,3,-12},{.76,-57,-12,34,-74,5,12},{1,-53,-14,33,-76,5,15},{1.14,-36,-7,22,-55,5,3},{1.36,-12,0,-8,-40,5,2},{1.7,-40,0,36,-97,15,8}},
 left={{0,-46,0,-35,-93,-12,8},{.20,-9,16,-23,-51,-8,8},{.38,27,10,30,-30,-5,0},{.55,3,5,38,-31,0,4},{.76,15,0,48,-24,0,7},{1,17,0,48,-24,0,7},{1.14,20,-7,49,-32,0,6},{1.36,-5,-7,14,-47,-4,3},{1.7,-46,0,-35,-93,-12,8}}
}
local oro:Choreo={
 root={{0,.01,-.025,0,1,5,2},{.15,.045,-.042,-.025,-8,-18,4},{.34,.05,-.075,-.03,0,-29,7},{.49,-.02,-.10,.03,12,2,-5},{.68,-.05,-.115,.07,18,18,-7},{.85,-.06,-.095,.09,25,24,-8},{1,-.06,-.095,.095,28,23,-8},{1.14,-.045,-.115,.07,26,17,-5},{1.36,.023,-.06,-.01,4,-11,2},{1.7,.01,-.025,0,1,5,2}},
 chest={{0,4,4,4},{.15,-8,-17,9},{.34,-10,-29,12},{.49,18,8,-8},{.68,26,20,-15},{1,37,17,-9},{1.14,32,9,-5},{1.36,8,-8,3},{1.7,4,4,4}},
 right={{0,-35,-5,-15,-62,0,9},{.15,28,-8,-29,-52,0,0},{.34,48,-19,-35,-80,-7,-10},{.49,-25,7,-28,-58,0,8},{.68,-72,1,-8,-15,0,-12},{.85,-84,-2,-2,-5,0,-20},{1,-86,-4,-3,-6,0,-22},{1.14,-71,-5,-12,-11,0,-20},{1.36,-15,0,-17,-51,0,-3},{1.7,-35,-5,-15,-62,0,9}},
 left={{0,-8,4,18,-55,0,6},{.15,-36,9,15,-80,0,12},{.34,-55,-6,25,-83,0,8},{.49,-18,8,38,-67,0,12},{.68,20,6,37,-44,0,8},{1,31,5,43,-35,0,9},{1.14,21,3,37,-44,0,9},{1.36,-13,4,23,-61,0,6},{1.7,-8,4,18,-55,0,6}}
}
local choreos:{[string]:Choreo}={Hashirama=hash,MadaraUchiha=mad,Orochimaru=oro}
local timings:{[string]:{number}}={Hashirama={2.65,1.83},MadaraUchiha={2.60,1.56},Orochimaru={2.32,1.43}}
function D.stage(m:A.Move,s:A.Sample,t:number):A.Sample
 if not choreos[m.key] then return s end
 local q=math.clamp(t/m.plan.contact,0,1)
 local returning=A.ramp(t,m.plan.release,m.plan.duration)
 local yaw0=math.atan2(m.normal.X,m.normal.Z);local target=math.atan2(m.dir.X,m.dir.Z)
 local delta=math.atan2(math.sin(target-yaw0),math.cos(target-yaw0))
 local turn=A.ramp(q,0,.23)*(1-returning)
 -- All are ranged techniques: no generic slide across the board.
 s.base=cf(m.src)*ang(0,math.deg(yaw0+delta*turn),0)
 s.act.air=0
 s.act.squat=A.pulse(q,.53,.24)
 s.act.reach=A.ramp(q,.36,.85)*(1-returning)
 s.act.strike=A.pulse(q,1,.16)*(1-returning)
 return s
end
function D.pose(r:Rig.Rig,key:string,base:CFrame,t:number,selected:number,hurt:number,act:A.Action?):boolean
 local c=choreos[key];if not c or (act and act.reduced) then return false end
 if not (r.nodes.LeftUpperLeg and r.nodes.RightUpperLeg and r.nodes.LeftLowerArm and r.nodes.RightLowerArm) then return false end
 local tuning=timings[key]
 local age=0
 local active=0
 if act and act.kind=="attack" then
  local dt=act.t-tuning[2]
  age=if dt<=0 then math.clamp(act.t/tuning[2],0,1) elseif dt<=.085 then 1 else 1+.7*A.ramp(dt,.085,tuning[1]-tuning[2])
  active=math.min(A.ramp(age,0,.25),1-A.ramp(age,1.45,1.7))
 end
 local r0=A.track(c.root,age);local chest=A.track(c.chest,age)
 local breath=math.sin(t*math.pi*2/(if key=="Hashirama" then 4.3 elseif key=="MadaraUchiha" then 4.9 else 3.4))*(1-active)
 local settle=0;local collapse=0
 if act and (act.kind=="summon" or act.kind=="restore") then
  settle=A.track({{0,0},{.18,.38},{.55,1},{.71,.55},{.90,0}},act.t)[1]
 elseif act and act.kind=="death" then collapse=A.ramp(act.t,.12,.78) end
 local damage=math.clamp(hurt,0,1.2)
 local h=r.height;local p:Rig.Pose={}
 p.Root=A.bodyRoot(r,V(r0[1]-.05*damage,r0[2]-.015*selected-.05*damage-.06*settle-.18*collapse,r0[3]+.018*settle)*h,ang(r0[4],r0[5],r0[6]+12*collapse))
 p.LowerTorso=ang(1.2*breath,chest[2]*.27,chest[3]*.3)
 p.Torso=ang(chest[1]+2*breath+7*selected-29*damage+13*settle+71*collapse,chest[2]*.73,chest[3]*.7+10*damage)
 p.UpperTorso=ang(breath*1.4,0,0)
 p.Neck=ang(-chest[1]*.21-2*breath,-chest[2]*.44,-chest[3]*.29)
 p.Head=ang(-chest[1]*.17-4*selected+10*damage-19*collapse,-r0[5]*.25,2*breath)
 local drag=A.track(c.chest,math.max(0,age-.105))
 p.Hair=ang(-drag[1]*.24+3*breath,drag[2]*.27,-drag[3]*.34)
 p.Clothing=ang(-drag[1]*.29,drag[2]*.16,-drag[3]*.25)
 p.Cape=ang(-drag[1]*.35+2.5*breath,drag[2]*.18,-drag[3]*.27)
 for _,side in ipairs({"Right","Left"}) do
  local sg=if side=="Right" then -1 else 1
  local limb=A.track(if sg<0 then c.right else c.left,age)
  local open=math.clamp(.52*damage+.45*settle+.83*collapse,0,1)
  local function mix(v:number,w:number):number return v+(w-v)*open end
  local rest=(1-A.ramp(age,0,.28))+A.ramp(age,1.37,1.7)
  rest=math.clamp(rest,0,1)*(1-open)
  local shoulderIn=if key=="MadaraUchiha" then .045*rest else 0
  p[side.."Shoulder"]=cf(sg*(.012-shoulderIn)*h,.005*breath*h,(.023+.018*rest)*h)
  local upperPose=ang(0,limb[2],0)*ang(mix(limb[1],-32),0,mix(limb[3],sg*32))
  local lowerPose=ang(mix(limb[4],-37),0,mix(limb[5],0))
  local handPose=ang(limb[6]+breath*1.4,0,0)
  if key=="Hashirama" then
   -- Prayer silhouette: arms extend toward the sternum, paired hands
   -- turn upright and approach the same centerline.
   local u=ang(-78,0,-sg*44)
   local l=ang(-2,0,0)
   local wrist=(u*l):Inverse()*ang(0,0,-sg*90)
   upperPose=upperPose:Lerp(u,rest);lowerPose=lowerPose:Lerp(l,rest);handPose=handPose:Lerp(wrist,rest)
  elseif key=="MadaraUchiha" then
   -- One forearm over the other, not fists raised in a boxer guard.
   local u=ang(if sg<0 then -43 else -81,0,-sg*57)
   local l=ang(if sg<0 then -19 else -5,0,-sg*12)
   local wrist=(u*l):Inverse()*ang(7,sg*54,-sg*19)
   upperPose=upperPose:Lerp(u,rest);lowerPose=lowerPose:Lerp(l,rest);handPose=handPose:Lerp(wrist,rest)
  end
  p[side.."UpperArm"]=upperPose
  p[side.."LowerArm"]=lowerPose
  p[side.."Hand"]=handPose
  -- Stable foot contacts; Madara takes a short rear step, returning to guard.
  local upper=r.nodes[side.."UpperLeg"]
  local foot=r.nodes[side.."Foot"]
  local ankle:Vector3?=nil
  if foot and key=="MadaraUchiha" then
   local shift=A.ramp(age,.12,.42)*(1-A.ramp(age,1.15,1.62))
   ankle=foot.pivot+V(sg*.028*h*shift,.028*h*A.pulse(age,.28,.16),if sg<0 then -.18*h*shift else .035*h*shift)
  end
  A.leg(r,p,side,p.Root,ang(0,0,sg*9),ang(0,0,0),ang(0,0,0),0,ankle)
 end
 A.apply(r,base,p,if act and act.kind=="attack" then A.ground(act) else nil)
 if key=="Hashirama" and age>.43 and age<1.30 then
  local target=base:PointToWorldSpace(V(-h*.24,h*.105,h*.32))
  Rig.aim(r,"Right",target,.73*A.ramp(age,.43,.59)*(1-A.ramp(age,1.14,1.30)))
 end
 return true
end
return D
