--!strict
-- Gaara (Ferido, Guerra Ninja e Beast Mode) — coreografias v138.
-- Todas as poses são amostradas de tempo absoluto; nenhum estado lógico.
local Rig=require(script.Parent.RigTropa)
local A=require(script.Parent.AcaoCorporal138)
local V=Vector3.new
local cf=CFrame.new
local angle=A.angles
local sin,pi=math.sin,math.pi
local G={}

local durations:{[string]:number}={GaaraFerido=2.55,GaaraGuerra=2.65,GaaraBeast=3.20}
local periods:{[string]:number}={GaaraFerido=4.16,GaaraGuerra=3.85,GaaraBeast=3.60}
type Track=A.Track
-- Root: lateral / baixada / frente como frações da altura, pitch/yaw/roll
-- do corpo inteiro. Coluna e cintura recebem movimentos diferentes.
local woundedRoot:Track={
 {0,.022,-.035,.014,0,0,-3},{.22,.028,-.052,.020,3,-4,-5},
 {.42,.060,-.091,.026,5,-13,-12},{.66,.044,-.073,-.014,-5,-26,-7},
 {.89,.005,-.043,.030,-7,-17,-3},{1.15,-.019,-.064,.054,3,-5,5},
 {1.42,-.052,-.091,.048,11,14,9},{1.62,-.057,-.104,.059,12,22,11},
 {1.705,-.057,-.104,.059,12,22,11},{1.86,-.022,-.095,.021,10,17,8},
 {2.08,.036,-.050,.010,3,2,-4},{2.35,.018,-.047,.004,2,-2,-4},
 {2.55,.022,-.035,.014,0,0,-3},
}
local woundedSpine:Track={
 {0,13,-6,5},{.28,27,-19,12},{.45,35,-27,7},
 {.68,-11,-24,-9},{.93,-17,5,-7},{1.16,5,17,-2},
 {1.44,26,27,3},{1.62,32,33,8},{1.705,32,33,8},
 {1.86,41,28,14},{2.07,16,10,-4},{2.32,20,-12,5},{2.55,13,-6,5},
}
-- Braço [pitch, yaw, roll, cotovelo pitch, cotovelo roll, punho pitch,
-- punho roll]. Ferido mantém o braço esquerdo sobre o rosto; o direito
-- reage, contrabalança o joelho que cede e termina junto ao quadril.
local woundedRight:Track={
 {0,-20,-4,-19,-43,0,1,0},{.24,20,-8,-36,-47,0,-10,-9},
 {.48,28,4,-41,-59,0,-12,12},{.68,-8,12,-26,-105,0,3,0},
 {.98,-23,8,-31,-77,-8,27,-3},{1.23,0,12,-45,-64,-8,5,8},
 {1.62,31,-6,-30,-69,0,-19,-12},{1.705,31,-6,-30,-69,0,-19,-12},
 {1.90,44,-5,-40,-59,0,-15,5},{2.13,8,1,-32,-43,0,4,0},{2.55,-20,-4,-19,-43,0,1,0},
}
local woundedLeft:Track={
 {0,-87,-22,14,-40,-17,4,-8},{.28,-79,-21,24,-53,-15,10,10},
 {.45,-61,-14,30,-78,-14,14,12},{.70,-98,-23,12,-71,-14,18,-10},
 {1.02,-104,-14,17,-40,-7,28,-16},{1.27,-81,-24,9,-51,-11,12,-5},
 {1.47,-66,-12,15,-21,-6,22,-14},{1.62,-64,-12,18,-31,-3,-44,15},
 {1.705,-64,-12,18,-31,-3,-44,15},{1.91,-46,-2,27,-65,0,-30,10},
 {2.13,-69,-17,19,-74,-17,-7,-3},{2.55,-87,-22,14,-40,-17,4,-8},
}
local warRoot:Track={
 {0,0,-.020,0,0,0,0},{.19,-.012,-.043,-.025,2,-7,-4},
 {.37,-.028,-.092,-.041,6,-14,-7},{.53,-.024,-.070,-.026,-6,-5,-4},
 {.78,0,-.026,-.013,-11,8,2},{.99,.024,-.032,.012,-8,12,5},
 {1.14,.032,-.050,.029,-1,19,4},{1.32,.018,-.080,.040,4,8,-3},
 {1.52,-.024,-.089,.052,11,-7,-4},{1.70,-.034,-.101,.056,13,-15,-6},
 {1.785,-.034,-.101,.056,13,-15,-6},{1.94,.011,-.112,.036,14,-8,5},
 {2.15,.020,-.057,-.006,4,5,3},{2.43,-.01,-.040,-.004,1,-2,-2},
 {2.65,0,-.020,0,0,0,0},
}
local warSpine:Track={
 {0,5,2,0},{.25,26,-14,-8},{.41,20,-22,-9},{.6,-18,-15,6},
 {.86,-32,5,10},{1.07,-28,21,13},{1.25,-15,31,5},
 {1.43,21,15,-11},{1.70,40,-18,-8},{1.785,40,-18,-8},
 {1.96,44,-4,9},{2.14,16,12,7},{2.43,-5,-9,-2},{2.65,5,2,0},
}
local warRight:Track={
 {0,-18,0,-29,-22,0,4,0},{.25,30,7,-36,-51,0,9,-17},
 {.47,-18,-12,-53,-70,0,13,-8},{.71,-112,-10,-42,-38,0,15,15},
 {.88,-157,8,-31,-19,0,22,-13},{1.15,-154,15,-34,-24,-5,22,-9},
 {1.37,-105,2,-48,-48,0,-11,-7},{1.50,-66,-8,-40,-35,0,-24,13},
 {1.70,-31,6,-32,-18,0,-52,10},{1.785,-31,6,-32,-18,0,-52,10},
 {1.99,15,-4,-39,-47,0,-15,14},{2.23,-18,5,-33,-54,0,6,4},{2.65,-18,0,-29,-22,0,4,0},
}
local warLeft:Track={
 {0,-18,0,29,-22,0,4,0},{.22,21,-8,32,-53,0,9,12},
 {.48,-34,9,54,-74,0,15,8},{.68,-98,8,43,-45,0,18,-16},
 {.91,-149,-8,30,-31,0,24,16},{1.14,-161,-11,37,-19,5,22,9},
 {1.40,-111,-5,45,-44,0,-8,8},{1.55,-61,12,44,-40,0,-20,-10},
 {1.70,-39,-8,35,-23,0,-51,-11},{1.785,-39,-8,35,-23,0,-51,-11},
 {1.98,8,8,32,-54,0,-12,-12},{2.22,-26,-6,35,-46,0,5,3},{2.65,-18,0,29,-22,0,4,0},
}
local beastRoot:Track={
 {0,0,-.025,0,0,0,0},{.2,-.016,-.06,-.020,5,-8,-3},{.39,-.018,-.09,-.028,4,-16,-7},
 {.6,0,0,0,-5,0,8},{.80,0,0,0,10,12,-13},{1.08,0,0,0,18,21,-21},
 {1.232,0,0,0,24,24,-24},{1.44,0,0,0,8,-12,15},{1.716,0,0,0,20,-27,22},
 {1.91,0,0,0,0,15,-16},{2.20,0,0,0,26,19,-21},{2.285,0,0,0,26,19,-21},
 {2.52,0,0,0,12,-11,16},{2.77,0,-.011,0,0,0,3},
 {2.94,0,-.106,.022,0,0,0},{3.04,0,-.077,.011,0,0,0},{3.20,0,-.025,0,0,0,0},
}
local beastSpine:Track={
 {0,9,0,0},{.25,30,-18,9},{.43,22,-20,3},{.63,-9,11,-12},
 {.83,18,12,-7},{1.232,29,30,-18},{1.45,1,-24,12},{1.716,31,-28,18},
 {1.91,-5,16,-11},{2.20,34,21,-19},{2.285,34,21,-19},
 {2.52,8,-11,15},{2.78,-15,9,0},{2.94,36,-6,10},{3.05,14,-2,8},{3.2,9,0,0},
}
local beastRight:Track={
 {0,-65,0,-35,-56,0,10,0},{.3,15,7,-49,-74,0,-5,8},{.53,-31,-8,-56,-37,0,22,-6},
 {.76,-68,19,-47,-41,0,25,5},{.98,-41,-10,-54,-88,0,9,-9},
 {1.232,-103,-5,-26,-21,0,-35,9},{1.48,-34,8,-48,-83,0,12,15},
 {1.716,-51,7,-59,-68,0,-10,20},{1.93,-20,8,-44,-84,0,15,12},
 {2.20,-95,8,-26,-21,0,-44,9},{2.285,-95,8,-26,-21,0,-44,9},
 {2.48,-50,-9,-56,-57,0,14,10},{2.77,-77,-6,-38,-34,0,8,3},
 {2.94,-15,9,-30,-61,0,4,0},{3.2,-65,0,-35,-56,0,10,0},
}
local beastLeft:Track={
 {0,-65,0,35,-56,0,10,0},{.3,28,-7,42,-64,0,-5,-8},{.54,-35,10,58,-46,0,18,7},
 {.78,-31,9,39,-75,0,14,-8},{.98,-47,11,50,-79,0,12,-7},
 {1.232,-51,-4,59,-52,0,-18,-15},{1.47,-26,4,57,-89,0,14,-17},
 {1.716,-99,-5,25,-18,0,-41,-10},{1.93,-33,10,47,-86,0,21,-4},
 {2.20,-97,-5,32,-31,0,-42,-11},{2.285,-97,-5,32,-31,0,-42,-11},
 {2.48,-51,9,50,-47,0,15,-7},{2.77,-63,4,45,-38,0,10,4},
 {2.94,-21,-8,31,-58,0,6,0},{3.2,-65,0,35,-56,0,10,0},
}
-- Pernas assimétricas durante a órbita. O corpo do Gaara na nuvem tem
-- pernas soltas/recolhidas na subida, apoio nas rajadas e absorção ao pousar.
local beastLegR:Track={
 {0,0,0,0},{.39,0,0,0},{.68,-27,56,-33},{.88,11,58,-30},{1.232,-24,78,-38},
 {1.48,-72,96,-29},{1.716,-42,66,-27},{1.91,-20,44,-30},{2.20,-53,84,-36},
 {2.285,-53,84,-36},{2.52,-35,78,-44},{2.77,-34,54,-21},{2.94,0,0,0},{3.2,0,0,0},
}
local beastLegL:Track={
 {0,0,0,0},{.39,0,0,0},{.68,-63,85,-20},{.88,-37,64,-21},{1.232,-72,96,-24},
 {1.48,-24,58,-35},{1.716,-78,104,-30},{1.91,-45,74,-21},{2.20,-27,75,-38},
 {2.285,-27,75,-38},{2.52,-64,81,-18},{2.77,-30,62,-28},{2.94,0,0,0},{3.2,0,0,0},
}
-- Transformação: luta contra a pressão da areia; as juntas fecham sobre
-- o corpo antes de abrir em expansão, com contato 2,08 e hold .085.
local transformRoot:Track={
 {0,0,-.025,0,0,0,0},{.32,-.03,-.066,-.01,0,-10,-6},{.58,.034,-.102,.028,6,14,5},
 {.80,-.029,-.123,.044,10,-18,-10},{1.06,.024,-.107,.028,9,19,8},
 {1.33,-.027,-.130,.037,14,-19,-9},{1.61,-.009,-.124,.028,12,-8,3},
 {1.87,0,-.075,-.004,-10,0,0},{2.08,0,-.037,0,-12,15,1},{2.165,0,-.037,0,-12,15,1},
 {2.43,0,-.068,.024,7,-9,-3},{2.70,0,-.067,.016,3,3,2},{3.10,0,-.025,0,0,0,0},
}
local transformSpine:Track={
 {0,9,0,0},{.3,25,-10,11},{.61,47,13,-9},{.84,46,-20,13},
 {1.07,40,19,-14},{1.33,54,-20,8},{1.60,56,8,-10},{1.88,-23,5,10},
 {2.08,-42,13,2},{2.165,-42,13,2},{2.43,28,-13,5},{2.70,20,2,-3},{3.10,9,0,0},
}
local transformRight:Track={
 {0,-65,0,-35,-56,0,10,0},{.32,-43,12,-38,-92,0,-12,8},{.62,-28,0,-30,-116,0,-22,5},
 {.86,-37,3,-48,-101,0,-7,-8},{1.12,-28,6,-49,-113,0,8,10},{1.41,-39,-8,-40,-106,0,-14,0},
 {1.63,-58,7,-35,-89,0,-16,6},{1.86,-119,-4,-65,-50,0,15,-8},{2.08,-150,-3,-46,-17,0,-25,10},
 {2.165,-150,-3,-46,-17,0,-25,10},{2.43,-56,8,-67,-50,0,18,-4},{2.72,-30,-7,-37,-69,0,5,4},{3.1,-65,0,-35,-56,0,10,0},
}
local transformLeft:Track={
 {0,-65,0,35,-56,0,10,0},{.32,-43,-12,38,-92,0,-12,-8},{.62,-28,0,30,-116,0,-22,-5},
 {.86,-37,-3,48,-101,0,-7,8},{1.12,-28,-6,49,-113,0,8,-10},{1.41,-39,8,40,-106,0,-14,0},
 {1.63,-58,-7,35,-89,0,-16,-6},{1.86,-119,4,65,-50,0,15,8},{2.08,-150,3,46,-17,0,-25,-10},
 {2.165,-150,3,46,-17,0,-25,-10},{2.43,-56,-8,67,-50,0,18,4},{2.72,-30,7,37,-69,0,5,-4},{3.1,-65,0,35,-56,0,10,0},
}

-- Mantém a orientação e planta dos pés nas duas técnicas terrestres.
-- Beast conserva uma trajetória real em arco, com pouso junto à fonte.
function G.stage(m:A.Move,s:A.Sample,t:number):A.Sample
 if m.short or not durations[m.key] then return s end
 if m.key~="GaaraBeast" or m.kind~="attack" then
  s.base=A.facing(m.src,m.normal)
  if m.kind=="transform" then s.act.goal=m.src+V(0,1.38,0) end
  return s
 end
 local launch,orbitAt,land=.39,.88,2.91
 local top=2.05
 local pos=m.src;local forward=m.normal
 local yaw0=math.atan2(forward.X,forward.Z)
 local yawTarget=math.atan2(m.dir.X,m.dir.Z)
 local turn=math.atan2(sin(yawTarget-yaw0),math.cos(yawTarget-yaw0))
 local radius=math.clamp((m.dst-m.src).Magnitude*.49,1.52,2.78)
 local startOrbit=m.dst-m.dir*radius
 local height=0;local yaw=yaw0
 if t>=launch and t<orbitAt then
  local adv=A.ramp(t,launch,orbitAt)
  height=top*A.ramp(t,launch,.76)
  pos=m.src:Lerp(startOrbit,adv);yaw=yaw0+turn*adv
 elseif t>=orbitAt and t<m.plan.contact then
  local phase=A.ramp(t,orbitAt,m.plan.contact)
  -- One full 360° attack. Each pulse has a genuine body bank in the pose.
  local a=phase*2*pi
  pos=m.dst-m.dir*(math.cos(a)*radius)+m.side*(sin(a)*radius)
  height=top+.19*sin(a*2)*sin(pi*phase)
  yaw=yaw0+turn-a
 elseif t>=m.plan.contact and t<m.plan.release then
  pos=startOrbit;height=top;yaw=yaw0+turn
 elseif t>=m.plan.release and t<land then
  local back=A.ramp(t,m.plan.release,land)
  pos=startOrbit:Lerp(m.src,back)
  height=top*(1-A.ramp(t,m.plan.release+.08,land))
  yaw=yaw0+turn*(1-back)
 end
 s.base=cf(pos+V(0,height,0))*angle(0,math.deg(yaw),0)
 s.act.air=math.clamp(height/top,0,1)
 s.act.squat=A.pulse(t,.36,.25)+A.pulse(t,2.96,.19)
 s.act.strike=math.max(A.pulse(t,1.232,.15),A.pulse(t,1.716,.15),A.pulse(t,2.20,.18))
 return s
end

local function clench(r:Rig.Rig,side:string,amount:number)
 local palm=r.nodes[side.."Hand"]
 if not palm or amount<=0 then return end
 local sg=if side=="Right" then -1 else 1
 for _,item in ipairs(palm.items) do
  if item.part.Name=="Dedo" then
   local pivot=item.bind:PointToWorldSpace(V(0,item.part.Size.Y*.35,-item.part.Size.Z*.25))
   item.part.CFrame=palm.world*cf(pivot)*angle(-36*amount,0,sg*15*amount)*cf(-pivot)*item.bind
  end
 end
end
function G.pose(r:Rig.Rig,key:string,base:CFrame,t:number,selected:number,hurt:number,act:A.Action?):boolean
 if not durations[key] or (act and act.reduced) then return false end
 if not (r.nodes.LeftUpperLeg and r.nodes.RightUpperLeg and r.nodes.LeftLowerArm and r.nodes.RightLowerArm and r.nodes.LeftFoot and r.nodes.RightFoot) then return false end
 local attack=act~=nil and act.kind=="attack"
 local transform=act~=nil and act.kind=="transform" and key=="GaaraBeast"
 local cast=attack or transform
 local duration=if transform then 3.10 else durations[key]
 local age=if cast and act then math.clamp(act.t,0,duration) else 0
 local rootKeys,spineKeys,rightKeys,leftKeys=if key=="GaaraFerido" then woundedRoot else if key=="GaaraGuerra" then warRoot else if transform then transformRoot else beastRoot,
  if key=="GaaraFerido" then woundedSpine else if key=="GaaraGuerra" then warSpine else if transform then transformSpine else beastSpine,
  if key=="GaaraFerido" then woundedRight else if key=="GaaraGuerra" then warRight else if transform then transformRight else beastRight,
  if key=="GaaraFerido" then woundedLeft else if key=="GaaraGuerra" then warLeft else if transform then transformLeft else beastLeft
 local root,chest= A.track(rootKeys,age),A.track(spineKeys,age)
 local right,left=A.track(rightKeys,age),A.track(leftKeys,age)
 local active=if cast then math.min(A.ramp(age,0,.19),1-A.ramp(age,duration-.20,duration)) else 0
 local breathe=sin(t*2*pi/periods[key])*(1-active)
 local hurtAmt=math.clamp(hurt,0,1.32)
 local settle=0
 local collapse=0
 if act then
  if act.kind=="summon" or act.kind=="restore" then
   settle=A.track({{0,0},{.10,.25},{.53,.84},{.69,1},{.86,0}},act.t)[1]
  elseif act.kind=="death" then collapse=A.ramp(act.t,.10,.78) end
 end
 local h=r.height
 local aim=0
 if cast and act and act.goal and key~="GaaraBeast" then
  local v=base:PointToObjectSpace(act.goal)
  aim=math.clamp(math.deg(math.atan2(v.X,math.max(.01,v.Z))),-36,36)*active
 end
 local wounded=key=="GaaraFerido"
 -- Tremor irregular visível nos ombros, mas a pausa de impacto é imóvel.
 local shake=if wounded then
  (if cast then sin(age*27)+.36*sin(age*51) else sin(t*4*pi/periods[key])+.36*sin(t*8*pi/periods[key]))
  *(if cast then active*(1-A.ramp(age,1.55,1.62)*(1-A.ramp(age,1.705,1.79))) else .34)
  else 0
 local sx=root[1]+.017*selected-.035*hurtAmt
 local sy=root[2]-.022*selected-.033*hurtAmt-.062*settle-.16*collapse
 local sz=root[3]+.010*selected-.024*hurtAmt+.019*settle
 local offset=V(sx,math.min(sy,-(sx*sx+sz*sz)*2),sz)*h
 -- Torção do quadril lidera depois o peito acompanha.
 local spin=angle(root[4],root[5]+aim*.27,root[6])
 local p:Rig.Pose={}
 p.Root=A.bodyRoot(r,offset,spin)
 p.LowerTorso=angle(3*breathe,chest[2]*.30+aim*.24,chest[3]*.34)
 p.Torso=angle(chest[1]+2*breathe+5*selected-23*hurtAmt+22*settle+72*collapse,
              chest[2]*.70+aim*.49,chest[3]*.66+2*shake+23*collapse-9*hurtAmt)
 p.UpperTorso=angle(1.2*breathe+shake,0,0)
 p.Neck=angle(-chest[1]*.20-2*breathe, -(root[5]+chest[2])*.20, -chest[3]*.32+1.5*shake)
 p.Head=angle(-root[4]*.34-chest[1]*.20-6*selected+11*hurtAmt-7*settle-26*collapse, -(root[5]+chest[2])*.30,-root[6]*.35)
 local impact=if transform then 2.08 elseif key=="GaaraBeast" then 2.20 elseif wounded then 1.62 else 1.70
 local delay=.13+.085*A.ramp(age,impact,impact+.085)*(1-A.ramp(age,impact+.085,impact+.28))
 local dragTime=if age>=impact and age<=impact+.085 then impact-.13 else age-delay
 local drag=A.track(spineKeys,math.max(0,dragTime))
 p.Hair=angle(3*breathe-drag[1]*.16,drag[2]*.2,-drag[3]*.34+2*shake)
 p.Clothing=angle(-drag[1]*.23+7*settle,drag[2]*.20,-drag[3]*.39)
 p.Cape=angle(-drag[1]*.35+9*settle,drag[2]*.14,-drag[3]*.32)
 p.Bag=angle(drag[1]*.22+2*breathe,-drag[2]*.13,-drag[3]*.30)
 p.Accessories=angle(drag[1]*.22,drag[2]*.20,-drag[3]*.32)
 local flight=if key=="GaaraBeast" and attack then A.ramp(age,.39,.69)*(1-A.ramp(age,2.72,2.94)) else 0
 for _,side in {"Right","Left"} do
  local isRight=side=="Right";local sg=if isRight then -1 else 1
  local limb=if isRight then right else left
  local open=math.clamp(settle*.66+collapse*.82+hurtAmt*.45,0,1)
  local function blend(n:number,v:number):number return n+(v-n)*open end
  -- Ombros têm deslocamento pequeno só na escápula; membros não escalam.
  local front=if wounded and not isRight then .084 else .027
  p[side.."Shoulder"]=cf(sg*h*.015,(.004*breathe+.004*shake)*h,(front+.015*open)*h)
  p[side.."UpperArm"]=angle(0,blend(limb[2],0),0)*angle(blend(limb[1],-24)+2.4*shake-8*selected,0,blend(limb[3],sg*26)+2.0*shake)
  p[side.."LowerArm"]=angle(blend(limb[4],-38)+1.6*shake,0,blend(limb[5],0))
  p[side.."Hand"]=angle(limb[6]+1.5*breathe+3*shake,0,limb[7])
  local l=if key=="GaaraBeast" then A.track(if isRight then beastLegR else beastLegL,age) else {0,0,0}
  -- Ensaio do chão do Guerra e Ferido: as solas ficam no repouso e
  -- joelhos flexionam pela descida real da raiz e rotação do quadril.
  A.leg(r,p,side,p.Root,angle(l[1],0,sg*8),angle(l[2],0,0),angle(l[3],0,0),flight)
 end
 A.apply(r,base,p,if cast then A.ground(act) else nil)
 if cast then
  if wounded then clench(r,"Left",A.ramp(age,1.36,1.62)*(1-A.ramp(age,1.705,2.13)))
  elseif key=="GaaraGuerra" then
   local amount=A.ramp(age,1.37,1.7)*(1-A.ramp(age,1.785,2.18))
   clench(r,"Right",amount);clench(r,"Left",amount)
  elseif transform then
   local amount=A.ramp(age,.39,.83)*(1-A.ramp(age,1.63,2.08))
   clench(r,"Right",amount);clench(r,"Left",amount)
  else
   clench(r,"Right",math.max(A.pulse(age,1.232,.12),A.pulse(if age>=2.20 and age<=2.285 then 2.20 else age,2.2,.16)))
   clench(r,"Left",math.max(A.pulse(age,1.716,.12),A.pulse(if age>=2.20 and age<=2.285 then 2.20 else age,2.2,.16)))
  end
 end
 return true
end
return G
