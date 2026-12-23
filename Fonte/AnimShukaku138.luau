--!strict
-- Shukaku: massa no chão, três ondas (direita, esquerda, ambas).
-- A amplitude vem do quadril, do tronco e das garras, não de levitar
-- o modelo. Poses independentes de FPS; o relógio continua em Movimentos.
local Rig=require(script.Parent.RigTropa)
local A=require(script.Parent.AcaoCorporal138)
local Sh={}
local V,cf=Vector3.new,CFrame.new
local a,track=A.angles,A.track
-- tempo; deslocamento de quadril (fração da altura) X Y Z;
-- flexão/torção/inclinação do tronco; inclinação e torção da cabeça.
local weight:A.Track={
 {0,0,0,0,0,0,0,0,0},
 {.22,0,-.018,.008,4,0,-2,-3,0},
 {.62,-.022,-.036,.026,11,-10,-6,-9,8},
 {.93,.015,.015,-.016,-12,18,6,6,-10},
 {1.16,.024,.033,-.029,-20,24,7,10,-14},
 {1.3608,-.024,-.035,.03,14,-18,-8,-10,11},
 {1.445,-.018,-.032,.026,12,-15,-5,-8,9},
 {1.65,-.014,.026,-.022,-15,-25,-7,8,14},
 {1.8954,.023,-.036,.03,14,18,8,-10,-11},
 {1.97,.016,-.03,.024,12,13,5,-7,-8},
 {2.17,0,.035,-.026,-24,0,0,13,0},
 {2.35,0,.019,-.012,-12,0,0,7,0},
 {2.43,0,-.038,.034,17,0,0,-13,0},
 {2.515,0,-.038,.034,17,0,0,-13,0},
 {2.66,0,-.052,.037,20,0,0,-15,0},
 {2.84,0,-.01,.006,5,0,0,-5,0},
 {3.10,0,.009,-.005,-5,0,0,3,0},
 {3.45,0,0,0,0,0,0,0,0},
}
-- tempo; ombro (rotação axial, abertura), braço (flexão, abertura),
-- antebraço (flexão), garra (flexão). Uma mão abre caminho à seguinte.
local right:A.Track={
 {0,0,0,0,0,0,0},{.18,0,-2,-6,-4,-3,4},
 {.57,7,-7,-8,-8,-12,8},{.94,12,-10,-82,-12,-28,-18},
 {1.16,8,-13,-104,-12,-22,-24},
 {1.3608,-8,-4,-11,-3,8,12},{1.445,-8,-4,-16,-3,6,9},
 {1.64,2,-5,-30,-8,-6,-3},{1.8954,5,-6,-39,-8,-6,0},
 {2.04,3,-9,-59,-11,-19,-14},{2.17,5,-13,-111,-13,-25,-24},
 {2.35,2,-9,-65,-10,-10,-12},
 {2.43,-3,-3,-30,-3,3,5},{2.515,-3,-3,-30,-3,3,5},
 {2.66,-2,-3,-36,-3,2,5},{2.92,0,-2,-11,-4,-3,3},{3.45,0,0,0,0,0,0},
}
local left:A.Track={
 {0,0,0,0,0,0,0},{.18,0,2,-7,4,-4,4},
 {.57,-5,5,-28,8,-10,2},{.94,-5,6,-29,9,-12,4},
 {1.16,-2,4,-28,8,-6,2},
 {1.3608,-2,5,-50,11,-15,-10},{1.445,-4,7,-81,12,-22,-19},
 {1.65,-8,13,-108,12,-24,-24},
 {1.8954,8,4,-15,3,6,9},{1.97,8,4,-16,3,6,9},
 {2.04,-3,9,-59,11,-19,-14},{2.17,-5,13,-111,13,-25,-24},
 {2.35,-2,9,-65,10,-10,-12},
 {2.43,3,3,-30,3,3,5},{2.515,3,3,-30,3,3,5},
 {2.66,2,3,-36,3,2,5},{2.92,0,2,-11,4,-3,3},{3.45,0,0,0,0,0,0},
}
-- Contrapeso: a raiz acompanha a massa; a ponta percorre a mesma curva
-- com atraso de 45 ms por elo. Não copiar a rotação do tronco na cauda.
local tail:A.Track={
 {0,0,0,0},{.45,5,8,-5},{.92,-13,-19,10},{1.16,-20,-23,14},
 {1.3608,9,17,-11},{1.50,4,15,-8},{1.65,-18,23,-14},
 {1.8954,14,-21,10},{2.17,-25,0,12},{2.43,18,0,-8},
 {2.60,8,0,-6},{2.89,-9,8,3},{3.14,3,-4,-1},{3.45,0,0,0},
}
-- Final da transformação: a criatura emerge agachada, alarga os ombros,
-- afunda com o peso das patas e ergue a cabeça. Tempo absoluto.
local emerge:A.Track={
 {0,0,0,0,0},{.5,0,0,0,0},{1.50,-.025,9,-26,8},
 {2.08,-.046,19,-53,-12},{2.23,-.07,25,-25,-17},
 {2.39,-.022,5,-42,-4},{2.60,.025,-12,-34,8},
 {2.78,.009,-4,-12,4},{3.10,0,0,0,0},
}
local function arm(p:Rig.Pose,side:string,v:{number})
 p[side.."Shoulder"]=a(0,v[1],v[2])
 p[side.."UpperArm"]=a(v[3],0,v[4])
 p[side.."LowerArm"]=a(v[5],0,0)
 p[side.."Claw"]=a(v[6],0,0)
end
-- As ancas têm só um grupo de volume; LowerLeg é um nó estrutural sem
-- geometria. Contratransformar o pé pelo quadril evita esticar a criatura
-- com IK humanoide e mantém cada pata imóvel ao comprimir a anca.
local function paw(r:Rig.Rig,p:Rig.Pose,side:string,dy:number,dz:number,roll:number,pitch:number)
 local hip=r.nodes[side.."UpperLeg"]
 local foot=r.nodes[side.."Foot"]
 if not hip or not foot then return end
 local turn=cf(0,dy,dz)*a(pitch,0,roll)
 p[hip.name]=turn
 local x=cf(hip.pivot)*turn*cf(-hip.pivot)
 p[foot.name]=cf(-foot.pivot)*x:Inverse()*cf(foot.pivot)
end
local function neutralArms(p:Rig.Pose,raise:number,spread:number,claw:number)
 arm(p,"Right",{0,-spread,raise,-spread,-raise*.10,claw})
 arm(p,"Left",{0,spread,raise,spread,-raise*.10,claw})
end
function Sh.pose(r:Rig.Rig,key:string,base:CFrame,t:number,selected:number,hurt:number,act:A.Action?):boolean
 if key~="Shukaku" or not r.nodes.RightClaw or not r.nodes.Tail1 or (act and act.reduced) then return false end
 local p:Rig.Pose={}
 local h=r.height
 local x,y,z,pitch,yaw,roll,headX,headY=0,0,0,0,0,0,0,0
 local busy=0
 local age=if act then act.t else 0
 if act and act.kind=="attack" then
  busy=A.ramp(age,0,.22)*(1-A.ramp(age,3.15,3.45))
  local w=track(weight,age)
  x,y,z,pitch,yaw,roll,headX,headY=w[1]*h,w[2]*h,w[3]*h,w[4],w[5],w[6],w[7],w[8]
  if act.goal then
   local goal=base:PointToObjectSpace(act.goal)
   local aim=math.clamp(math.deg(math.atan2(goal.X,goal.Z)),-23,23)
   yaw+=aim*.6*busy;headY+=aim*.4*busy
  end
  arm(p,"Right",track(right,age));arm(p,"Left",track(left,age))
 elseif act and act.kind=="transform" then
  busy=A.ramp(age,0,.3)*(1-A.ramp(age,2.85,3.10))
  local v=track(emerge,age)
  y=v[1]*h;pitch=v[2];headX=v[4]
  neutralArms(p,v[3],5+busy*8,4*busy)
 else
  local settle=0;local fall=0
  if act and (act.kind=="summon" or act.kind=="restore") then
   settle=track({{0,.15},{.33,.4},{.59,1},{.76,.45},{.92,0}},age)[1]
  elseif act and (act.kind=="death" or act.kind=="banish") then
   fall=A.ramp(age,.10,.76)
  elseif act and act.kind=="return" then settle=A.pulse(age,.22,.40) end
  local flinch=math.clamp(hurt,0,1.3)
  busy=math.clamp(settle+fall+flinch,0,1)
  y=h*(-.03*settle-.065*fall-.012*flinch)
  pitch=14*settle+48*fall-13*flinch
  yaw=12*fall-10*flinch
  roll=-14*fall+6*flinch
  headX=6*settle+15*fall+9*flinch
  neutralArms(p,-18*settle-20*flinch+12*fall,8*settle+8*fall,7*settle)
 end
 -- Respiração da criatura oscila lentamente; não perturba o hit-stop.
 local breath=math.sin(t*2*math.pi/4.45)*(1-busy)
 local selection=math.clamp(selected,0,1)*(1-busy)
 y+=h*.005*breath
 pitch+=2.8*breath-3*selection
 headX+=-2*breath-4*selection
 p.LowerTorso=cf(x,y,z)*a(pitch*.45,yaw*.32,roll*.65)
 p.UpperTorso=a(pitch*.55,yaw*.68,roll*.35)
 p.Head=a(headX,headY,roll*-.2)
 paw(r,p,"Right",y*.48,z*.36,roll*.23,pitch*.22)
 paw(r,p,"Left",y*.48,z*.36,roll*.23,pitch*.22)
 for i=1,5 do
  local joint=if i==1 then "Tail1" else "Tail1_"..i
  local v=if act and act.kind=="attack" then track(tail,math.min(age-(i-1)*.045,age)) else {0,0,0}
  local tailFade=if act and act.kind=="attack" then 1-A.ramp(age,3.22,3.45) else 1
  if age>=2.43 and age<=2.515 and act and act.kind=="attack" then
   v=track(tail,2.43-(i-1)*.045)
  end
  local fall=if act and act.kind=="death" then A.ramp(age,.1,.76) else 0
  p[joint]=a(v[1]*.30*tailFade+breath*1.5+fall*7,v[2]*.38*tailFade+math.sin(t*2*math.pi/4.45-i*.54)*2.6*(1-busy),v[3]*.24*tailFade)
 end
 -- Pés usam a posição-base fornecida (inclusive a descida na derrota).
 Rig.apply(r,base,p)
 return true
end
function Sh.stage(m:A.Move,s:A.Sample,t:number):A.Sample
 if m.key~="Shukaku" or m.short then return s end
 -- A garra e os braços fazem o percurso da onda, não o centro do modelo.
 s.base=A.facing(m.src,m.normal)
 s.act.air=0
 if m.kind=="attack" then
  s.act.squat=math.max(A.pulse(t,.62,.31),A.pulse(t,1.3608,.16),A.pulse(t,1.8954,.16),A.pulse(t,2.60,.25))
  s.act.strike=math.max(A.pulse(t,1.3608,.14),A.pulse(t,1.8954,.14),A.pulse(t,2.43,.17))
 end
 return s
end
return Sh
