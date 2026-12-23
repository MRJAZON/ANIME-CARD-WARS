--!strict
-- Kurama 1 e Modo Baryon. Coreografias separadas do Sábio e do Base.
-- Tempo absoluto em segundos; os pulsos continuam definidos por Movimentos.
local A=require(script.Parent.AcaoCorporal138)
local Rig=require(script.Parent.RigTropa)
local N={}
local V=Vector3.new
local cf=CFrame.new
local angle=A.angles
local ramp=A.ramp
local track=A.track
local pi,sin=math.pi,math.sin
local function supported(key:string):boolean
 return key=="NarutoKurama1" or key=="NarutoBaryon"
end
-- O passo tem arco, desaceleração, apoio e suspensão. Cada chegada é fixa;
-- não há interpolação no chão entre as três arrancadas.
type Step={start:number,finish:number,from:Vector3,to:Vector3,lift:number}
local function kuramaSteps(m:A.Move):{Step}
 local x,y=m.src,m.dst
 local d=V(y.X-x.X,0,y.Z-x.Z).Magnitude
 local g=x+m.dir*math.max(0,d-1.08)
 -- Lateral limitada quando o adversário está perto, para não sair da área.
 local width=math.min(.48,d*.12)
 local a=x:Lerp(g,.30)+m.side*width
 local b=x:Lerp(g,.60)-m.side*width*.86
 local c=x:Lerp(g,.90)+m.side*width*.35
 local h2=g:Lerp(x,.52)-m.side*width*.24
 return {
  {start=.34,finish=.57,from=x,to=a,lift=.26},
  {start=.68,finish=.90,from=a,to=b,lift=.28},
  {start=1.045,finish=1.245,from=b,to=c,lift=.26},
  {start=1.38,finish=1.65,from=c,to=g,lift=.20},
  {start=1.94,finish=2.22,from=g,to=h2,lift=.43},
  {start=2.27,finish=2.55,from=h2,to=x,lift=.38},
 }
end
local function kuramaFlight(t:number):number
 -- Os pés mudam de posição apenas em suspensão; durante os intervalos
 -- a IK contra-rotaciona os ossos e absorve a aterrissagem no lugar.
 return track({{0,0},{.34,0},{.39,1},{.53,1},{.57,0},{.68,0},{.72,1},{.86,1},{.90,0},
  {1.045,0},{1.08,1},{1.20,1},{1.245,0},{1.38,0},{1.42,1},{1.61,1},{1.65,0},
  {1.94,0},{1.98,1},{2.17,1},{2.22,0},{2.27,0},{2.31,1},{2.50,1},{2.55,0}},t)[1]
end
local function flat(v:Vector3,fallback:Vector3):Vector3
 local f=V(v.X,0,v.Z)
 return if f.Magnitude>.001 then f.Unit else fallback
end
local function yaw(v:Vector3):number return math.atan2(v.X,v.Z) end
local function blendAngle(from:number,to:number,w:number):number
 return from+math.atan2(math.sin(to-from),math.cos(to-from))*w
end
function N.stage(m:A.Move,s:A.Sample,t:number):A.Sample
 if m.short or not supported(m.key) then return s end
 local pos=m.src
 if m.key=="NarutoKurama1" and m.kind=="attack" then
  local steps=kuramaSteps(m)
  s.act.air=0
  for _,v in ipairs(steps) do
   if t<v.start then break end
   if t<v.finish then
    local u=(t-v.start)/(v.finish-v.start)
    local w=ramp(t,v.start,v.finish)
    local up=sin(pi*u)
    pos=v.from:Lerp(v.to,w)+V(0,v.lift*up,0)
    s.act.air=up
    break
   end
   pos=v.to
  end
  -- A virada da base ocorre em suspensão (as articulações continuam
  -- girando por cima do quadril), não com as solas coladas ao chão.
  local a=blendAngle(yaw(m.normal),yaw(m.dir),ramp(t,.34,.57))
  a=blendAngle(a,yaw(m.normal),ramp(t,2.27,2.55))
  s.base=cf(pos)*CFrame.Angles(0,a,0)
  s.alpha*=.44 -- o eco dourado ainda existe, mas a pose não desaparece nele
  s.act.reach=ramp(t,1.43,1.65)*(1-ramp(t,1.735,1.87))
 elseif m.key=="NarutoBaryon" and m.kind=="attack" then
  -- A postura fica ancorada. A cadeia quadril/tórax/ombros dá a mira;
  -- as três esferas conservam origem, percurso e contato do VFX vigente.
  s.base=A.facing(m.src,m.normal)
  s.act.air=0
 elseif m.key=="NarutoBaryon" and m.kind=="banish" then
  local behind=m.dst+m.dir*1.29
  local a=yaw(m.normal)
  if t<.64 then
   -- Primeiro recuo visível, depois o aparecimento do outro lado dentro
   -- do desaparecimento já existente no efeito de banimento.
   pos=m.src
  elseif t<2.47 then
   pos=behind
   a=yaw(-m.dir)
  elseif t<3.30 then
   local u=math.clamp((t-2.47)/.83,0,1)
   local w=ramp(t,2.47,3.30)
   pos=behind:Lerp(m.src,w)+V(0,1.02*sin(pi*u),0)+m.side*(.46*sin(pi*u))
   a=blendAngle(yaw(-m.dir),yaw(m.normal),ramp(t,2.52,3.14))
   s.act.air=sin(pi*u)
  else
   pos=m.src;s.act.air=0
  end
  s.base=cf(pos)*CFrame.Angles(0,a,0)
  -- A captura precede o arremesso; o último pulso e fade são inalterados.
  s.act.reach=ramp(t,.96,1.55)*(1-ramp(t,2.22,2.43))
 end
 return s
end

-- Dados de pose: [tempo, inclinação X, giro Y, rotação Z, agachamento h,
-- desvio lateral h, desvio longitudinal h]. As amplitudes passam pelos
-- menores ângulos em ordem (quadril, tórax, ombros), com retorno à guarda.
local kuramaBody:A.Track={
 {0,4,0,0,.018,0,0},{.18,22,8,-6,.073,-.013,-.025},{.32,32,-19,9,.098,.019,-.032},
 {.40,46,-32,17,.005,.012,.028},{.51,29,-17,11,.005,.015,.010},
 {.57,25,17,-8,.065,-.014,.025},{.66,32,32,-14,.083,-.016,-.012},
 {.76,49,34,-17,0,-.005,.030},{.88,24,10,-5,.003,-.010,.010},
 {.91,26,-18,7,.074,.014,.018},{1.035,36,-31,14,.085,.018,-.008},
 {1.12,48,-32,18,.002,.012,.024},{1.24,18,15,-4,.060,.008,.016},
 {1.37,30,-21,-5,.081,-.013,-.024},{1.49,29,-32,7,.005,.004,.025},
 {1.65,37,26,-8,.062,.025,.037},{1.735,37,26,-8,.062,.025,.037},
 {1.83,43,34,-15,.087,.028,.025},{1.93,25,5,4,.078,0,-.015},
 {2.04,-24,-23,13,.004,0,0},{2.18,-16,13,-8,.025,0,0},
 {2.22,22,-10,8,.061,0,-.012},{2.35,-31,25,-14,0,.016,0},
 {2.48,12,4,4,0,0,0},{2.55,4,0,0,.018,0,0},
}
-- Shoulder pitch/yaw/roll, elbow pitch/roll, wrist pitch; as palmas
-- juntas no primeiro carregamento usam a guarda calibrada da própria tropa.
local kuramaRight:A.Track={
 {0,-38,11,29,-69,29,0},{.20,-40,11,30,-69,29,-4},{.31,-47,10,28,-64,28,0},
 {.39,17,-9,-26,-85,0,-13},{.50,-18,-8,-21,-75,0,15},
 {.57,-62,9,-22,-76,3,9},{.69,-81,5,-29,-53,5,-10},
 {.78,-109,8,-29,-47,4,-13},{.88,-60,8,-25,-62,3,4},
 {.92,13,-7,-23,-94,0,-15},{1.07,32,-16,-31,-83,0,18},
 {1.17,-30,-5,-22,-73,0,7},{1.24,3,-8,-22,-86,0,4},
 {1.37,29,15,-27,-102,0,11},{1.47,-52,-8,-15,-56,0,2},
 {1.65,-91,-22,-18,-12,0,-18},{1.735,-91,-22,-18,-12,0,-18},
 {1.83,-69,-19,-23,-22,0,-5},{1.94,-15,10,-21,-64,5,8},
 {2.04,28,-9,-23,-58,0,10},{2.18,-67,12,-23,-74,3,-9},
 {2.22,-54,6,-22,-74,2,0},{2.36,23,0,-25,-58,0,9},
 {2.45,-31,4,2,-68,10,3},{2.55,-38,11,29,-69,29,0},
}
local kuramaLeft:A.Track={
 {0,-38,-11,-29,-69,-29,0},{.20,-40,-11,-30,-69,-29,-4},{.31,-47,-10,-28,-64,-28,0},
 {.39,-96,10,26,-55,0,-8},{.50,-108,10,29,-45,0,-9},
 {.57,16,-5,22,-76,0,9},{.69,31,-14,31,-83,-5,9},
 {.78,31,-9,27,-74,-3,15},{.88,-35,10,22,-66,0,7},
 {.92,-69,5,26,-71,-8,-11},{1.07,-108,10,29,-45,0,-12},
 {1.17,-78,12,23,-69,-5,3},{1.24,-32,2,23,-80,0,7},
 {1.37,-83,10,23,-63,0,-10},{1.47,16,6,30,-87,0,7},
 {1.65,37,8,29,-76,0,14},{1.735,37,8,29,-76,0,14},
 {1.83,22,-8,26,-75,0,7},{1.94,-84,9,24,-56,0,-8},
 {2.04,-93,12,27,-48,0,-11},{2.18,16,-8,27,-76,0,9},
 {2.22,26,-8,24,-67,0,9},{2.36,-91,10,24,-62,0,-8},
 {2.45,-31,-4,-2,-68,-10,3},{2.55,-38,-11,-29,-69,-29,0},
}
-- Alterna a perna propulsora entre as arrancadas, muda altura da dobra.
-- Upper pitch, knee pitch, ankle pitch (all degrees).
local kuramaLegRight:A.Track={
 {0,0,0,0},{.34,0,0,0},{.44,-75,104,-25},{.54,-35,49,0},{.57,0,0,0},
 {.68,0,0,0},{.78,34,72,-45},{.87,-38,57,-18},{.90,0,0,0},
 {1.045,0,0,0},{1.13,-81,108,-31},{1.20,-26,58,-24},{1.245,0,0,0},
 {1.38,0,0,0},{1.49,18,44,-35},{1.60,-48,73,-16},{1.65,0,0,0},
 {1.94,0,0,0},{2.07,-68,100,-20},{2.17,-22,28,0},{2.22,0,0,0},
 {2.27,0,0,0},{2.39,29,71,-30},{2.50,-23,57,-20},{2.55,0,0,0},
}
local kuramaLegLeft:A.Track={
 {0,0,0,0},{.34,0,0,0},{.44,31,71,-40},{.54,-20,57,-20},{.57,0,0,0},
 {.68,0,0,0},{.78,-78,106,-30},{.87,-30,52,-10},{.90,0,0,0},
 {1.045,0,0,0},{1.13,31,74,-33},{1.20,-19,51,-24},{1.245,0,0,0},
 {1.38,0,0,0},{1.49,-75,98,-18},{1.60,-22,39,-11},{1.65,0,0,0},
 {1.94,0,0,0},{2.07,31,67,-33},{2.17,-35,55,-24},{2.22,0,0,0},
 {2.27,0,0,0},{2.39,-72,102,-26},{2.50,-22,50,-10},{2.55,0,0,0},
}

-- Baryon: três puxadas distintas (direita, esquerda e as duas mãos).
-- Os pontos de lançamento são 1.0864, 1.5132 e 1.9400, nunca dano extra.
local baryonBody:A.Track={
 {0,5,4,0,.024,0,0},{.28,20,22,-9,.063,-.02,-.02},{.63,-9,-41,8,.065,.018,-.035},
 {.89,14,-22,4,.092,-.016,-.012},{1.0864,35,44,-16,.043,.029,.038},
 {1.17,39,48,-17,.059,.025,.035},{1.31,12,33,-8,.080,.020,-.020},
 {1.43,13,38,11,.086,.014,-.016},{1.5132,32,-47,16,.043,-.029,.038},
 {1.59,39,-49,18,.067,-.027,.024},{1.72,-10,-21,5,.085,.010,-.027},
 {1.82,10,11,-10,.083,-.018,-.027},{1.94,37,20,-9,.055,.009,.043},
 {2.025,37,20,-9,.055,.009,.043},{2.15,43,29,-11,.090,.018,.030},
 {2.36,21,-16,6,.058,-.009,-.015},{2.60,-5,13,-3,.036,.008,0},
 {2.90,5,4,0,.024,0,0},
}
local baryonRight:A.Track={
 {0,-71,6,-21,-37,0,6},{.28,-48,-10,-25,-99,0,-6},{.63,23,16,-34,-95,8,14},
 {.89,14,9,-33,-85,5,9},{1.0864,-90,-16,-24,-16,0,-17},{1.17,-106,-20,-25,-20,0,-21},
 {1.31,-64,7,-34,-69,0,-2},{1.43,20,-5,-29,-82,3,10},{1.5132,25,-9,-28,-87,0,13},
 {1.59,26,-11,-22,-82,0,13},{1.72,-125,8,-42,-70,3,-3},{1.82,-140,12,-35,-71,0,14},
 {1.94,-92,-7,-29,-15,0,-19},{2.025,-92,-7,-29,-15,0,-19},
 {2.15,-112,-8,-32,-18,0,-18},{2.36,-49,13,-24,-95,0,6},
 {2.60,-80,5,-23,-44,0,0},{2.90,-71,6,-21,-37,0,6},
}
local baryonLeft:A.Track={
 {0,-20,-4,23,-66,0,-3},{.28,8,5,32,-76,-4,10},{.63,-103,-13,32,-49,0,-11},
 {.89,-76,-10,29,-63,0,-7},{1.0864,35,9,28,-82,-3,12},{1.17,25,8,26,-85,0,9},
 {1.31,15,-15,34,-98,-4,8},{1.43,-25,-12,32,-100,0,11},{1.5132,-130,18,26,-15,0,-15},
 {1.59,-137,9,27,-13,0,-22},{1.72,-92,-7,43,-85,-2,-2},{1.82,-140,-12,35,-74,0,17},
 {1.94,-92,7,29,-15,0,-19},{2.025,-92,7,29,-15,0,-19},
 {2.15,-110,8,32,-15,0,-16},{2.36,-42,-13,23,-95,0,5},
 {2.60,-25,-5,23,-72,0,-3},{2.90,-20,-4,23,-66,0,-3},
}

-- Banish: o teleporte prepara a pegada, a elevação parte das pernas;
-- o último giro de quadril projeta o alvo no instante autorizado.
local banishBody:A.Track={
 {0,5,4,0,.024,0,0},{.25,21,-19,-9,.089,-.015,-.03},{.53,34,-28,12,.05,.016,-.016},
 {.64,27,8,5,.032,0,0},{.85,18,-11,-8,.067,-.016,.006},
 {1.06,31,16,8,.084,.018,.015},{1.31,43,-9,6,.100,.008,.03},
 {1.50,37,-21,-12,.101,-.016,.04},{1.72,-22,22,17,.029,.025,.007},
 {1.88,-28,-31,10,.037,.024,-.02},{2.06,12,-62,-19,.071,-.025,-.022},
 {2.22,39,38,14,.057,.027,.04},{2.305,39,38,14,.057,.027,.04},
 {2.40,44,50,17,.085,.026,.024},{2.47,20,14,-8,.081,0,-.015},
 {2.60,-29,-37,17,0,0,0},{2.86,-35,10,-21,0,0,0},
 {3.10,22,24,9,0,0,0},{3.22,21,10,-6,.058,0,0},
 {3.30,5,4,0,.024,0,0},
}
local banishRight:A.Track={
 {0,-71,6,-21,-37,0,6},{.25,21,9,-33,-85,0,10},{.53,45,13,-34,-74,0,18},
 {.64,-40,0,-28,-71,0,0},{.85,-35,12,-30,-81,0,8},
 {1.06,-83,-12,-29,-37,12,-10},{1.31,-96,-9,-18,-24,14,-16},
 {1.50,-75,-11,-20,-73,9,4},{1.72,-149,-6,-23,-53,0,-15},
 {1.88,-159,-10,-25,-64,5,-4},{2.06,-128,-8,-35,-109,4,15},
 {2.22,-99,-20,-19,-14,0,-23},{2.305,-99,-20,-19,-14,0,-23},
 {2.40,-124,-17,-29,-16,0,-18},{2.47,-52,14,-23,-75,0,10},
 {2.63,21,9,-24,-69,0,12},{2.86,-111,10,-32,-42,0,-12},
 {3.10,-34,9,-22,-76,0,4},{3.22,-80,-6,-20,-50,0,-6},
 {3.30,-71,6,-21,-37,0,6},
}
local banishLeft:A.Track={
 {0,-20,-4,23,-66,0,-3},{.25,-95,-9,27,-60,-4,-6},{.53,-130,-4,34,-48,0,-15},
 {.64,-42,0,23,-58,0,0},{.85,-31,-9,27,-79,0,4},
 {1.06,-84,12,29,-37,-12,-10},{1.31,-96,9,18,-24,-14,-16},
 {1.50,-80,11,20,-75,-9,5},{1.72,-148,6,23,-53,0,-15},
 {1.88,-159,10,25,-64,-5,-4},{2.06,-128,8,35,-109,-4,15},
 {2.22,-93,20,19,-16,0,-23},{2.305,-93,20,19,-16,0,-23},
 {2.40,-115,17,29,-20,0,-18},{2.47,-73,-12,23,-65,0,-10},
 {2.63,-119,-9,31,-42,0,-11},{2.86,22,-9,24,-72,0,11},
 {3.10,-53,-9,23,-69,0,4},{3.22,-25,-6,21,-69,0,-6},
 {3.30,-20,-4,23,-66,0,-3},
}
local banishLegR:A.Track={{0,0,0,0},{2.47,0,0,0},{2.61,-66,100,-26},{2.85,-33,59,-15},{3.06,26,69,-28},{3.22,0,0,0},{3.30,0,0,0}}
local banishLegL:A.Track={{0,0,0,0},{2.47,0,0,0},{2.61,28,75,-31},{2.85,-86,109,-30},{3.06,-42,73,-19},{3.22,0,0,0},{3.30,0,0,0}}

function N.pose(r:Rig.Rig,key:string,base:CFrame,t:number,selected:number,hurt:number,act:A.Action?):boolean
 if not supported(key) or (act and act.reduced) then return false end
 if not (r.nodes.RightUpperArm and r.nodes.LeftUpperArm and r.nodes.RightLowerArm and r.nodes.LeftLowerArm
    and r.nodes.RightUpperLeg and r.nodes.LeftUpperLeg and r.nodes.RightFoot and r.nodes.LeftFoot) then return false end
 local kurama=key=="NarutoKurama1"
 local kind=if act then act.kind else ""
 local attack=kind=="attack"
 local banish=not kurama and kind=="banish"
 local motion=attack or banish
 local duration=if kurama then 2.55 elseif banish then 3.30 else 2.90
 local age=if motion and act then math.clamp(act.t,0,duration) else 0
 local active=if motion then math.clamp(math.min(age/.13,(duration-age)/.14),0,1) else 0
 local breath=sin(t*2*pi/(if kurama then 3.92 else 3.85))*(1-.85*active)
 local body=track(if kurama then kuramaBody elseif banish then banishBody else baryonBody,age)
 local ra=track(if kurama then kuramaRight elseif banish then banishRight else baryonRight,age)
 local la=track(if kurama then kuramaLeft elseif banish then banishLeft else baryonLeft,age)
 local air=if motion and kurama then kuramaFlight(age) elseif banish then track({{0,0},{2.47,0},{2.56,1},{3.10,1},{3.30,0}},age)[1] else 0
 local h=r.height
 local hurtLevel=math.clamp(hurt,0,1.32)
 local settle,collapse=0,0
 if act then
  if kind=="summon" or kind=="restore" then settle=track({{0,0},{.20,.12},{.55,.92},{.68,1},{.86,0}},act.t)[1]
  elseif kind=="death" then collapse=math.clamp((act.t-.12)/.66,0,1) end
 end
 local extraLean=8*selected-20*hurtLevel+14*settle+40*collapse
 local sx=body[5]+.013*selected-.011*hurtLevel
 local sy=-body[4]-.012*selected-.034*hurtLevel-.053*settle-.062*collapse
 local sz=body[6]+.008*selected-.015*hurtLevel
 -- O quadril acompanha a transferência de peso e a perna correspondente
 -- corrige a posição dos pés; a rotação global só aumenta em suspensão.
 local offset=V(sx,math.min(sy,-2*(sx*sx+sz*sz)),sz)*h
 local aim=0
 if act and act.goal and attack and not kurama then
  local target=base:PointToObjectSpace(act.goal)
  aim=math.deg(math.clamp(math.atan2(target.X,math.max(.001,target.Z)),-.56,.56))*active
 end
 local p:Rig.Pose={}
 local pitch,yaw_,roll=body[1],body[2]+aim,body[3]
 local rootSpin=angle(pitch*.33*air,yaw_*.17*air,roll*.55*air)
 p.Root=A.bodyRoot(r,offset,rootSpin)
 p.LowerTorso=angle(pitch*.29*(1-air*.33),yaw_*.36,roll*.34)
 p.Torso=angle(pitch*.71+extraLean+breath*1.4,yaw_*.64,roll*.66-hurtLevel*8)
 p.UpperTorso=angle(breath*1.1,0,0)
 p.Neck=angle(-pitch*.16-breath*1.3, -yaw_*.18,roll*-.2)
 p.Head=angle(-pitch*.24-6*selected+9*hurtLevel-breath*1.2,-yaw_*.29+4*breath,-roll*.34+hurtLevel*4)
 -- Segundas camadas atrasam em tempo real: tecido e cabelos reagem ao
 -- impulso anterior em vez de copiarem o primeiro quadro rigidamente.
 local delayed=track(if kurama then kuramaBody elseif banish then banishBody else baryonBody,math.max(0,age-.095))
 p.Hair=angle(-delayed[1]*.13+breath*1.8,-delayed[2]*.10,-delayed[3]*.39)
 p.Cape=angle(-delayed[1]*.30-air*24,delayed[2]*.34,-delayed[3]*.58+2*breath)
 p.Clothing=angle(-delayed[1]*.24-air*16,delayed[2]*.18,-delayed[3]*.42)
 p.Accessories=angle(-delayed[1]*.18,delayed[2]*.18,-delayed[3]*.31+breath)
 p.Bag=angle(-delayed[1]*.25,-delayed[2]*.12,delayed[3]*.24)

 local seal=if kurama then (if motion then 1-ramp(age,.31,.39)+ramp(age,2.43,2.55) else 1) else 0
 local open=math.clamp(settle*.72+collapse*.9+hurtLevel*.45,0,1)
 for _,side in {"Right","Left"} do
  local right=side=="Right"
  local sg=if right then -1 else 1
  local k=if right then ra else la
  local function relax(v:number,goal:number):number return v+(goal-v)*open end
  p[side.."Shoulder"]=cf((-sg*.014*seal+sg*.016*(1-seal))*h,
    (-.020*seal+.003*breath)*h,(.155*seal+.024*(1-seal))*h)
  p[side.."UpperArm"]=angle(0,relax(k[2],0),0)*angle(relax(k[1],-24)+breath*1.4-5*selected,0,relax(k[3],sg*24))
  p[side.."LowerArm"]=angle(relax(k[4],-40),0,relax(k[5],0))
  p[side.."Hand"]=angle(relax(k[6],0)+breath*1.1,0,sg*2*selected)
  p[side.."Claw"]=angle(k[6]*.31,0,0)
  local leg=if kurama then track(if right then kuramaLegRight else kuramaLegLeft,age)
     elseif banish then track(if right then banishLegR else banishLegL,age) else {0,0,0}
  A.leg(r,p,side,p.Root,angle(leg[1],0,sg*9*air),angle(leg[2],0,0),angle(leg[3],0,0),air)
 end
 -- Oito caudas em cadeias articuladas, não peças solidárias ao tronco.
 -- O pulso passa da base à ponta, alterna a direção e termina com atraso.
 for _,joint in ipairs(r.order) do
  local i,j=joint.name:match("^Tail(%d+)_?(%d*)$")
  if i then
   local index=tonumber(i) or 1
   local link=tonumber(j) or 1
   local lag=.041*link+.015*(index-1)
   local ta=math.max(0,age-lag)
   local wind=if attack and not kurama then
      A.pulse(ta,1.0864,.39)-.76*A.pulse(ta,1.5132,.34)+1.03*A.pulse(ta,1.94,.46)
      elseif banish then .75*A.pulse(ta,1.38,.55)+1.24*A.pulse(ta,2.22,.60) else 0
   local wave=sin(t*4.8+index*.73-link*.64)
   local curl=if banish then ramp(ta,.96,1.48)*(1-ramp(ta,2.22,2.56)) else 0
   local pivotPitch=-12*wind-11*curl+wave*(4+active*7)-air*17
   local fan=(index-4.5)
   p[joint.name]=angle(pivotPitch,wind*fan*5.7+wave*8+fan*curl*5.2,
      wave*4-wind*fan*2.8+curl*fan*2.1)
  end
 end
 A.apply(r,base,p,if motion then A.ground(act) else nil)
 -- Ajuste leve ao alvo só na etapa de contato, sem puxar a mão através
 -- do tórax. Baryon abraça pelas caudas/efeito, não requer IK invasiva.
 if kurama and motion and act and act.goal and act.reach>0 then
  Rig.aim(r,"Right",act.goal,act.reach*.23)
 end
 return true
end
return N
