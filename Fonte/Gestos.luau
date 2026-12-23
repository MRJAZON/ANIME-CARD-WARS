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
export type Action={key:string,kind:string,t:number,weight:number,returning:number,strike:number,other:number,air:number,squat:number,goal:Vector3?,reach:number,progress:number?,goalLeft:Vector3?,goalRight:Vector3?,reduced:boolean?}
function G.period(key:string):number return periods[key] or 4.0 end
local function wave(t:number):number return sin(t*2*pi) end
-- v136: curvas específicas de Gaara Shippuden. A tabela é tempo absoluto
-- (segundos), não velocidade de quadro. Dimensões são normalizadas por Altura.
local V=Vector3.new
local rad=math.rad
type Track={{number}}
-- Hermite monotônico por canal: acelera e freia, sem overshoot no contato,
-- sem parar artificialmente em todos os nós intermediários.
local function track(keys:Track,t:number):{number}
 local last=#keys
 local i=1
 while i<last-1 and t>keys[i+1][1] do i+=1 end
 local left,right=keys[i],keys[i+1]
 local d=right[1]-left[1]
 local u=math.clamp((t-left[1])/d,0,1)
 local u2,u3=u*u,u*u*u
 local out:{number}={}
 local function slope(j:number,c:number):number
  if j<=1 or j>=last then return 0 end
  local before,now,after=keys[j-1],keys[j],keys[j+1]
  local h1,h2=now[1]-before[1],after[1]-now[1]
  local v1,v2=(now[c]-before[c])/h1,(after[c]-now[c])/h2
  if v1*v2<=0 then return 0 end
  local w1,w2=2*h2+h1,h2+2*h1
  return (w1+w2)/(w1/v1+w2/v2)
 end
 for c=2,#left do
  out[c-1]=(2*u3-3*u2+1)*left[c]+(u3-2*u2+u)*d*slope(i,c)+(-2*u3+3*u2)*right[c]+(u3-u2)*d*slope(i+1,c)
 end
 return out
end
-- Quadril inicia o movimento antes de tórax, ombro, cotovelo e punho.
-- x/y/z são frações da altura; rotação é graus.
local gaaraHip:Track={
 {0,0,0,0,0,0},{.18,-.014,-.021,-.012,-8,4},{.34,-.025,-.043,-.023,-16,6},
 {.48,-.012,-.052,-.006,7,2},{.74,.025,-.047,.035,24,-5},{.98,.029,-.038,.044,25,-5},
 {1.06,.030,-.039,.045,26,-5},{1.145,.030,-.039,.045,26,-5},{1.29,.020,-.050,.032,32,-6},
 {1.59,-.008,-.029,-.010,7,2},{1.95,0,0,0,0,0},
}
-- pitch, yaw, roll do tronco; cabeça contrarrotaciona parte da torção.
local gaaraTorso:Track={
 {0,0,0,0},{.23,-6,-9,3},{.40,-9,-20,5},{.56,1,0,1},
 {.82,10,18,-4},{1.06,15,21,-5},{1.145,15,21,-5},{1.31,19,23,-6},
 {1.57,2,7,2},{1.95,0,0,0},
}
-- Ombro: recua e abre antes do cotovelo desenrolar. X/Y/Z da translação
-- e pitch/yaw/roll da rotação. A pose final é a guarda cruzada calibrada v135.
local gaaraRight:Track={
 {0,.0241,-.0611,.1097,-42.19,32.13,.89},
 {.22,.015,-.090,.153,-35,20,0},
 {.32,-.004,-.070,.158,-40,10,-8},
 {.42,-.016,-.016,.095,-42,13,-12},
 {.63,-.012,.006,.045,-70,-10,-17},
 {.88,-.005,.012,.033,-84,-24,-8},
 {1.06,-.004,.012,.035,-82,-35,-8},
 {1.145,-.004,.012,.035,-82,-35,-8},
 {1.32,-.012,-.005,.055,-76,-33,-19},
 {1.59,-.009,-.040,.125,-64,-2,6},
 {1.76,.017,-.112,.190,-42,22,8},
 {1.86,.023,-.099,.178,-42.19,32.13,.89},
 {1.95,.0241,-.0611,.1097,-42.19,32.13,.89},
}
-- Dobra do cotovelo em X, dobra lateral em Z. O punho fica por último.
local gaaraElbow:Track={
 {0,-49.09,54.88},{.24,-64,43},{.43,-82,9},{.65,-57,2},
 {.88,-19,0},{1.06,-9,0},{1.145,-9,0},{1.32,-20,-5},
 {1.59,-61,10},{1.76,-49.09,54.88},{1.95,-49.09,54.88},
}
local gaaraWrist:Track={
 {0,0,0},{.32,5,0},{.73,20,-7},{.94,26,-5},{1.06,-33,3},
 {1.145,-33,3},{1.30,-38,7},{1.60,-7,0},{1.95,0,0},
}
local gaaraLeft:Track={
 {0,-.0117,.0116,.1049,-85,-16.09,-13.79,20,-59.98},
 {.30,-.012,.023,.140,-78,-14,-15,13,-51},
 {.53,-.010,-.025,.158,-22,0,-24,-43,-29},
 {.87,-.014,-.033,.143,-16,5,-29,-51,-20},
 {1.06,-.014,-.033,.143,-18,5,-30,-53,-20},
 {1.145,-.014,-.033,.143,-18,5,-30,-53,-20},
 {1.32,-.010,-.038,.155,-24,5,-35,-52,-20},
 {1.64,-.012,.018,.142,-73,-17,-18,8,-52},
 {1.95,-.0117,.0116,.1049,-85,-16.09,-13.79,20,-59.98},
}
-- Orienta vetores sem aumentar o comprimento dos ossos. Caso antiparalelo
-- usa eixo perpendicular determinístico; quando coincidentes, identidade.
local function align(from:Vector3,to:Vector3):CFrame
 if from.Magnitude<1e-6 or to.Magnitude<1e-6 then return cf() end
 local u,v=from.Unit,to.Unit
 local dot=math.clamp(u:Dot(v),-1,1)
 local cross=u:Cross(v)
 if cross.Magnitude>1e-6 then return CFrame.fromAxisAngle(cross.Unit,math.acos(dot)) end
 if dot>0 then return cf() end
 local axis=u:Cross(if math.abs(u.X)<.9 then V(1,0,0) else V(0,0,1))
 return CFrame.fromAxisAngle(axis.Unit,pi)
end
-- IK de dois segmentos: o quadril se desloca mas a sola permanece na matriz
-- de repouso. Comprimentos vêm dos pivôs reais; joelhos dobram para +Z.
local function gaaraPlant(r:Rig.Rig,pose:Rig.Pose,side:string,offset:Vector3)
 local upper,lower,foot=r.nodes[side.."UpperLeg"],r.nodes[side.."LowerLeg"],r.nodes[side.."Foot"]
 if not upper or not lower or not foot then return end
 local hip,knee,ankle=upper.pivot,lower.pivot,foot.pivot
 local u,l=knee-hip,ankle-knee
 local len1,len2=u.Magnitude,l.Magnitude
 if len1<1e-5 or len2<1e-5 then return end
 local target=ankle-offset
 local delta=target-hip
 if delta.Magnitude<1e-5 then return end
 local axis=delta.Unit
 local d=math.clamp(delta.Magnitude,math.abs(len1-len2)+1e-6,len1+len2)
 local along=(len1*len1-len2*len2+d*d)/(2*d)
 local depth=math.sqrt(math.max(0,len1*len1-along*along))
 local forward=V(0,0,1)
 local pole=forward-axis*forward:Dot(axis)
 if pole.Magnitude<1e-5 then pole=V(1,0,0)-axis*axis.X end
 local newKnee=hip+axis*along+pole.Unit*depth
 local reached=hip+axis*d
 local hipRot=align(u,newKnee-hip)
 local kneeRot=align(l,hipRot:VectorToObjectSpace(reached-newKnee))
 pose[upper.name]=hipRot;pose[lower.name]=kneeRot
 pose[foot.name]=(hipRot*kneeRot):Inverse()
end
local function gaaraPose(r:Rig.Rig,base:CFrame,t:number,selected:number,hurt:number,act:Action?):boolean
 if not (r.nodes.RightUpperArm and r.nodes.RightLowerArm and r.nodes.LeftLowerArm and r.nodes.RightFoot and r.nodes.LeftFoot) then return false end
 local h=r.height
 local p:Rig.Pose={}
 local fighting=act~=nil and act.kind=="attack"
 local reduced=if act then act.reduced==true else false
 local age=if fighting and act then math.clamp(if reduced then (if act.t<=.23 then act.t*1.06/.23 elseif act.t<=.30 then 1.06+(act.t-.23)*.085/.07 else 1.145+(act.t-.30)*.805/.35) else act.t,0,1.95) else 0
 local scale=if reduced then .25 else 1
 local hip=track(gaaraHip,age)
 local torso=track(gaaraTorso,age)
 local right=track(gaaraRight,age)
 local elbow=track(gaaraElbow,age)
 local wrist=track(gaaraWrist,age)
 local left=track(gaaraLeft,age)
 local active=if fighting then math.min(1,age/.18,(1.95-age)/.18) else 0
 local breathing=wave(t/G.period("GaaraShippuden"))*(1-.9*active)
 local settle=0
 local collapse=0
 if act then
  if act.kind=="summon" or act.kind=="restore" then
   -- Entra baixo, absorve o pouso e fecha os braços de volta à guarda.
   settle=track({{0,0},{.17,.24},{.56,.94},{.69,1},{.86,0}},act.t)[1]
  elseif act.kind=="death" then
   collapse=math.clamp((act.t-.12)/.66,0,1)
  end
 end
 local reaction=math.clamp(hurt,0,1.32)
 local sx=hip[1]*scale+.013*selected-.018*reaction
 local sy=hip[2]*scale-.022*selected-.032*reaction-.060*settle-.070*collapse
 local sz=hip[3]*scale+.012*selected-.018*reaction+.013*settle
 -- Evita exceder a extensão real dos dois ossos mesmo no repouso.
 local offset=V(sx,math.min(sy,-(sx*sx+sz*sz)*2),sz)*h
 p.Root=cf(offset)
 local aim=0
 if fighting and act and act.goal then
  local target=base:PointToObjectSpace(act.goal)
  aim=math.clamp(math.atan2(target.X,math.max(.001,target.Z)),-.58,.58)*active*scale
 end
 local hipYaw=rad(hip[4]*scale)+aim*.35
 local chestYaw=rad(torso[2]*scale)+aim*.65
 p.LowerTorso=a(0,hipYaw,rad(hip[5]*scale)*.4)
 p.Torso=a(rad(torso[1]*scale)+.020*breathing+.09*selected-.32*reaction+.20*settle+.42*collapse,chestYaw,rad(torso[3]*scale)-.12*reaction+.17*collapse)
 p.UpperTorso=a(.016*breathing,0,0)
 p.Neck=a(-.019*breathing,.018*breathing,0)
 p.Head=a(-.025*breathing-.09*selected+.17*reaction-.11*settle-.15*collapse,-(hipYaw+chestYaw)*.70+aim*.50,.05*reaction)
 local drag=if fighting then track(gaaraTorso,math.max(0,age-.10))[3]*scale else 0
 p.Hair=a(.028*breathing,rad(-drag)*.16,.034*breathing+rad(drag)*.25)
 p.Accessories=a(rad(-drag)*.42,0,0)
 p.Clothing=a(.034*breathing-.13*active*scale+.12*settle,rad(-drag)*.45,rad(-drag)*.25)
 p.Bag=a(.023*breathing+rad(drag)*.43,rad(-drag)*.25,rad(-drag)*.17)
 for _,side in ipairs({"Right","Left"}) do
  local isRight=side=="Right"
  local entryOpen=math.clamp(settle*.85+collapse*.91+reaction*.67,0,1)
  local rArm=if isRight then right else left
  local guard=if isRight then gaaraRight[1] else gaaraLeft[1]
  -- O modo reduzido encurta o tempo e reduz quadril/tórax, mas mantém a trajetória de braços já calibrada para não cruzar a outra mão.
  local function val(i:number):number return guard[i+1]+(rArm[i]-guard[i+1]) end
  local sgn=if isRight then -1 else 1
  local function blend(v:number,goal:number):number return v+(goal-v)*entryOpen end
  -- Abre os cotovelos para os lados nas reações e absorve o pouso.
  -- Não empurra os antebraços por dentro do peito.
  local clearance=if isRight then (1-active)*(1-entryOpen)*.022 else 0
  p[side.."Shoulder"]=cf(blend(val(1),sgn*.012)*h,(blend(val(2),-.008)+.005*breathing-clearance)*h,(blend(val(3),.130)+clearance)*h)
  local aimWindow=math.clamp((age-.40)/.30,0,1)*math.clamp((1.60-age)/.22,0,1)
  local shoulderYaw=rad(blend(val(5),0))+(if isRight then -aim*.42*aimWindow else 0)
  p[side.."UpperArm"]=a(0,shoulderYaw,0)*a(rad(blend(val(4),-29))+.025*breathing-.16*selected,0,rad(blend(val(6),sgn*18)))
  local ex=if isRight then elbow[1] else val(7)
  local ez=if isRight then elbow[2] else val(8)
  p[side.."LowerArm"]=a(rad(blend(ex,-38)),0,rad(blend(ez,0)))
  p[side.."Hand"]=a(if isRight then rad(wrist[1])+.02*breathing else .024*breathing,0,if isRight then rad(wrist[2]) else 0)
  gaaraPlant(r,p,side,offset)
 end
 Rig.apply(r,base,p)
 -- A geometria R6 não tem dedos independentes completos. A peça "Dedo"
 -- existente é articulada junto com o punho para sugerir a mão fechando.
 local clench=if fighting then track({{0,0},{.91,0},{1.06,1},{1.145,1},{1.32,.45},{1.60,0},{1.95,0}},age)[1] else 0
 local palm=r.nodes.RightHand
 if palm and clench>0 then
  for _,item in ipairs(palm.items) do
   if item.part.Name=="Dedo" then
    local pivot=item.bind:PointToWorldSpace(V(0,item.part.Size.Y*.35,-item.part.Size.Z*.25))
    item.part.CFrame=palm.world*cf(pivot)*a(rad(-38)*clench,0,rad(-16)*clench)*cf(-pivot)*item.bind
   end
  end
 end
 return true
end

-- v137: Naruto Base. Tracks in seconds for each anatomical chain.
-- Pelvis moves first, torso/shoulders follow, legs tuck during the spin.
-- Values: crouch x/y/z (fraction of height), whole-body pitch/yaw/roll.
local narutoRoot:Track={
 {0,0,-.020,0,0,0,0},{.16,-.018,-.055,-.025,0,0,0},
 {.33,-.01,-.092,-.032,0,0,0},{.46,0,-.077,-.018,0,0,0},
 {.54,0,0,0,0,0,0},{.70,0,0,0,26,-38,-18},
 {.90,0,0,0,48,-112,-24},{1.10,0,0,0,62,-200,23},
 {1.31,0,0,0,44,-301,19},{1.52,0,0,0,24,-348,-11},
 {1.76,0,0,0,28,-360,-14},{1.845,0,0,0,28,-360,-14},
 {2.035,0,-.094,.020,0,-360,0},{2.13,0,-.085,.012,0,-360,0},
 {2.24,0,0,0,-27,-375,12},{2.43,0,0,0,-35,-351,-14},
 {2.59,0,-.022,0,0,-360,0},{2.65,0,-.020,0,0,-360,0},
}
-- Spine torque continues relative to pelvis. Hip rotation leads arms.
local narutoChest:Track={
 {0,8,6,0},{.18,24,-12,4},{.36,35,-22,-5},{.54,-7,21,-7},
 {.70,25,34,8},{.90,22,42,-11},{1.10,4,20,-22},
 {1.31,-10,-30,15},{1.52,16,-36,-8},{1.76,22,28,-7},
 {1.845,22,28,-7},{1.98,67,10,-12},{2.035,72,6,-10},{2.13,50,-14,9},
 {2.27,-14,23,-13},{2.48,18,-15,11},{2.65,8,6,0},
}
-- Each arm: shoulder pitch, yaw, roll, elbow pitch and roll, wrist.
-- Right hand retains kunai; left counterbalances, then reaches toward
-- the floor at landing. Poses differ in the air, not merely translation.
local narutoRight:Track={
 {0,-34,0,-15,-68,0,0},{.20,12,0,-24,-62,-11,3},
 {.38,35,12,-27,-94,6,16},{.54,-35,-10,-25,-73,0,-9},
 {.72,-94,19,-32,-40,-8,-17},{.90,-132,-15,-36,-62,15,7},
 {1.10,-168,0,-43,-31,0,18},{1.31,-123,-17,-25,-65,0,-15},
 {1.49,-42,18,-37,-105,3,11},{1.60,-80,2,-18,-49,0,-10},
 {1.76,-105,0,-12,-16,0,-25},{1.845,-105,0,-12,-16,0,-25},
 {2.02,32,14,-28,-76,0,4},{2.13,17,13,-25,-82,0,5},
 {2.26,-50,0,-13,-45,0,-10},{2.48,22,0,-24,-52,0,12},
 {2.65,-34,0,-15,-68,0,0},
}
local narutoLeft:Track={
 {0,-20,0,15,-25,0,0},{.20,22,-10,28,-36,7,-4},
 {.39,-8,12,34,-61,8,9},{.54,-116,0,20,-32,0,4},
 {.73,-155,5,27,-18,0,8},{.90,-40,-24,60,-85,0,11},
 {1.10,-69,17,51,-97,-9,-9},{1.31,-33,0,59,-55,0,8},
 {1.52,34,-8,36,-40,0,10},{1.76,50,-10,31,-55,0,12},
 {1.845,50,-10,31,-55,0,12},{1.98,-14,0,12,-8,0,-12},
 {2.035,-8,0,10,-12,0,-15},{2.13,-18,0,20,-30,0,-10},
 {2.26,-125,0,24,-40,0,4},{2.48,-51,0,36,-46,0,6},
 {2.65,-20,0,15,-25,0,0},
}
-- Asymmetric tuck and kick; each leg uses upper/lower/foot angles.
local narutoLegR:Track={
 {0,0,0,0},{.54,0,0,0},{.71,-48,86,-38},{.91,-91,112,-17},
 {1.10,-74,100,-22},{1.31,-35,65,-27},{1.51,-18,40,-11},
 {1.76,25,52,-36},{1.845,25,52,-36},{2.035,0,0,0},
 {2.13,0,0,0},{2.27,-62,96,-20},{2.46,-35,55,-10},{2.59,0,0,0},{2.65,0,0,0},
}
local narutoLegL:Track={
 {0,0,0,0},{.54,0,0,0},{.71,27,45,-29},{.91,-48,94,-27},
 {1.10,-96,112,-17},{1.31,-44,86,-22},{1.51,-23,48,-12},
 {1.76,-48,64,-14},{1.845,-48,64,-14},{2.035,0,0,0},
 {2.13,0,0,0},{2.27,11,66,-20},{2.46,-58,88,-13},{2.59,0,0,0},{2.65,0,0,0},
}
-- Plant pose for Naruto can be solved even while the pelvis is rotating
-- during landing. Foot orientation counter-rotates the entire chain.
local function narutoPlant(r:Rig.Rig,side:string,root:CFrame):Rig.Pose
 local p:Rig.Pose={}
 local upper,lower,foot=r.nodes[side.."UpperLeg"],r.nodes[side.."LowerLeg"],r.nodes[side.."Foot"]
 if not upper or not lower or not foot then return p end
 local hip,knee,ankle=upper.pivot,lower.pivot,foot.pivot
 local u,l=knee-hip,ankle-knee
 local len1,len2=u.Magnitude,l.Magnitude
 local delta=root:PointToObjectSpace(ankle)-hip
 if math.min(len1,len2,delta.Magnitude)<1e-5 then return p end
 local axis=delta.Unit
 local d=math.clamp(delta.Magnitude,math.abs(len1-len2)+1e-6,len1+len2)
 local along=(len1*len1-len2*len2+d*d)/(2*d)
 local depth=math.sqrt(math.max(0,len1*len1-along*along))
 local forward=root:VectorToObjectSpace(V(0,0,1))
 local pole=forward-axis*forward:Dot(axis)
 if pole.Magnitude<1e-5 then pole=V(1,0,0)-axis*axis.X end
 local newKnee=hip+axis*along+pole.Unit*depth
 local reached=hip+axis*d
 local hipRot=align(u,newKnee-hip)
 local kneeRot=align(l,hipRot:VectorToObjectSpace(reached-newKnee))
 p[upper.name]=hipRot;p[lower.name]=kneeRot
 p[foot.name]=(hipRot*kneeRot):Inverse()*root.Rotation:Inverse()
 return p
end
local function narutoPose(r:Rig.Rig,base:CFrame,t:number,selected:number,hurt:number,act:Action?):boolean
 if not (r.nodes.RightUpperArm and r.nodes.RightLowerArm and r.nodes.LeftLowerArm and r.nodes.RightFoot and r.nodes.LeftFoot) then return false end
 if act and act.reduced then return false end -- preserve compact v135 reduced animation
 local h=r.height
 local p:Rig.Pose={}
 local attacking=act~=nil and act.kind=="attack"
 local clone=act~=nil and act.kind=="lift"
 local age=if attacking and act then math.clamp(act.t,0,2.65) else 0
 local root,chest=track(narutoRoot,age),track(narutoChest,age)
 local armsR,armsL=track(narutoRight,age),track(narutoLeft,age)
 local moving=if attacking then math.clamp(math.min(age/.16,(2.65-age)/.16),0,1) else 0
 local breathing=wave(t/G.period("NarutoBase"))*(1-.82*moving)
 local posture=if act then act.kind else ""
 local reaction=math.clamp(hurt,0,1.32)
 local settle=0
 local collapse=0
 if act then
  if posture=="summon" or posture=="restore" then settle=track({{0,0},{.51,.28},{.66,1},{.86,0}},act.t)[1]
  elseif posture=="death" then collapse=math.clamp((act.t-.12)/.66,0,1) end
 end
 if clone and act then
  -- Clone absorbs the crouch then extends his legs and both arms to push.
  local liftAge=math.clamp(act.t,0,1.2)
  local load=track({{0,.015},{.18,.04},{.37,.09},{.54,.012},{.77,.025},{1.2,.02}},liftAge)[1]
  root={0,-load,0,0,0,0};chest={12+load*200,-14,0}
  local push=track({{0,0},{.24,.1},{.37,.28},{.54,1},{.77,.4},{1.2,0}},liftAge)[1]
  armsR={-35-push*106,0,-16,-75+push*62,0,-10*push}
  armsL={-35-push*106,0,16,-75+push*62,0,-10*push}
 end
 local flight=0
 if attacking then
  flight=track({{0,0},{.54,0},{.68,1},{1.845,1},{2.035,0},{2.13,0},{2.26,1},{2.48,1},{2.65,0}},age)[1]
 end
 local dx,dy,dz=root[1],root[2]-.025*selected-.035*reaction-.055*settle-.045*collapse,root[3]
 local offset=V(dx,math.min(dy,-2*(dx*dx+dz*dz)),dz)*h
 local pivot=(r.nodes.RightUpperLeg.pivot+r.nodes.LeftUpperLeg.pivot)*.5
 local spin=a(rad(root[4]),rad(root[5]),rad(root[6]))
 p.Root=cf(offset)*cf(pivot)*spin*cf(-pivot)
 p.LowerTorso=a(0,rad(chest[2]*.35),rad(chest[3]*.30))
 p.Torso=a(rad(chest[1])+.023*breathing+.12*selected-.26*reaction+.25*settle+.38*collapse,rad(chest[2]*.65),rad(chest[3]*.70))
 p.UpperTorso=a(.020*breathing,0,0)
 p.Head=a(rad(-chest[1]*.25)-.036*breathing-.10*selected+.15*reaction,-rad(chest[2]*.48),-rad(chest[3]*.45))
 local drag=if attacking then track(narutoChest,math.max(0,age-.12))[3] else 0
 p.Hair=a(.04*breathing- rad(root[4])*.15,0,rad(-drag)*.35)
 p.Clothing=a(.04*breathing+rad(root[4])*.22,0,rad(drag)*.44)
 p.Cape=a(rad(root[4])*.30,0,rad(drag)*.32)
 p.Accessories=a(.02*breathing+rad(drag)*.28,0,rad(drag)*.27)
 local land=if attacking then math.clamp((age-1.845)/.16,0,1)*math.clamp((2.16-age)/.085,0,1) else 0
 for _,side in {"Right","Left"} do
  local right=side=="Right";local sg=if right then -1 else 1
  local rArm=if right then armsR else armsL
  -- Shoulder blade glide is small and follows the twist. Landing hand lowers.
  p[side.."Shoulder"]=cf(sg*h*(.012+(if right then 0 else .023*land)),.004*h*breathing-(if right then 0 else .060*h*land),.045*h*land)
  local open=math.clamp(settle*.65+collapse*.72+reaction*.36,0,1)
  local pitch=rad(rArm[1])+.031*breathing-.10*selected+.55*open
  p[side.."UpperArm"]=a(0,rad(rArm[2]),0)*a(pitch,0,rad(rArm[3])+sg*.18*open)
  p[side.."LowerArm"]=a(rad(rArm[4])-.18*settle-.20*reaction,0,rad(rArm[5]))
  p[side.."Hand"]=a(rad(rArm[6])+.035*breathing,0,0)
  if right then p.RightWeapon=a(.59+.12*moving,0,.44-.20*moving) end
  local planted=narutoPlant(r,side,p.Root)
  local l=track(if right then narutoLegR else narutoLegL,age)
  local u=side.."UpperLeg";local k=side.."LowerLeg";local f=side.."Foot"
  p[u]=(planted[u] or cf()):Lerp(a(rad(l[1]),0,sg*.11*math.sin(age*5)),flight)
  p[k]=(planted[k] or cf()):Lerp(a(rad(l[2]),0,0),flight)
  p[f]=(planted[f] or cf()):Lerp(a(rad(l[3]),0,0),flight)
 end
 Rig.apply(r,base,p)
 -- Clamp the last few centimetres during the air-to-ground blend without
 -- shifting horizontal support. Ground height comes from the target slot.
 if attacking and act and act.goal then
  local ground=act.goal.Y-1.38
  local minY=math.huge
  for _,side in {"Right","Left"} do
   local foot=r.nodes[side.."Foot"]
   if foot then for _,item in foot.items do
    local c=item.part.CFrame;local half=item.part.Size*.5
    local y=c.Position.Y-(math.abs(c.RightVector.Y)*half.X+math.abs(c.UpVector.Y)*half.Y+math.abs(c.LookVector.Y)*half.Z)
    minY=math.min(minY,y)
   end end
  end
  if minY<ground-.001 then Rig.apply(r,base+V(0,ground-minY,0),p) end
 end
 if clone and act and act.goal and act.reach>0 then
  Rig.aim(r,"Right",act.goalRight or act.goal,act.reach*.80)
  Rig.aim(r,"Left",act.goalLeft or act.goal,act.reach*.80)
 elseif attacking and act and act.goal and act.reach>0 then
  Rig.aim(r,"Right",act.goal,act.reach*.30)
 end
 if land>0 then
  Rig.aim(r,"Left",base:PointToWorldSpace(V(.32*h,.048*h,.49*h)),land)
 end
 return true
end

-- v138: families individually authored. Approved poses bypass this map.
local AnimNaruto138=require(script.Parent.AnimNaruto138)
local AnimGaara138=require(script.Parent.AnimGaara138)
local AnimHaku138=require(script.Parent.AnimHaku138)
local AnimTsunade138=require(script.Parent.AnimTsunade138)
local AnimShukaku138=require(script.Parent.AnimShukaku138)
local AnimWest143=require(script.Parent.AnimWest143)
local AnimRock143=require(script.Parent.AnimRock143)
local AnimSky143=require(script.Parent.AnimSky143)
local AnimDark143=require(script.Parent.AnimDark143)
local novos:{[string]:{pose:(Rig.Rig,string,CFrame,number,number,number,Action?)->boolean}}={
 NarutoKurama1=AnimNaruto138,NarutoBaryon=AnimNaruto138,
 GaaraFerido=AnimGaara138,GaaraGuerra=AnimGaara138,GaaraBeast=AnimGaara138,
 HakuClassico=AnimHaku138,HakuFerida=AnimHaku138,HakuEdo=AnimHaku138,
 TsunadeSenju=AnimTsunade138,TsunadeHokage=AnimTsunade138,TsunadeGuerra=AnimTsunade138,
 Shukaku=AnimShukaku138,
 TeuchiIchiraku=AnimWest143,SasoriMarionnette=AnimWest143,KillerBeeShippuden=AnimWest143,
 JirayaClassico=AnimRock143,SasukeShippuden=AnimRock143,Tobi=AnimRock143,
 KonanShippuden=AnimSky143,KaguyaOtsutsuki=AnimSky143,ShikamaruShippuden=AnimSky143,
 Hashirama=AnimDark143,MadaraUchiha=AnimDark143,Orochimaru=AnimDark143,

}
function G.pose(r:Rig.Rig,key:string,base:CFrame,t:number,selected:number,hurt:number,act:Action?)
 local family=novos[key]
 if family and family.pose(r,key,base,t,selected,hurt,act) then return end
 if key=="GaaraShippuden" and gaaraPose(r,base,t,selected,hurt,act) then return end
 if key=="NarutoBase" and narutoPose(r,base,t,selected,hurt,act) then return end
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
