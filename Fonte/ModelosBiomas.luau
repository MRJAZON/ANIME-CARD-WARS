--!strict
-- v139. Esculturas ambientais originais, nativas, sem dependência de MeshId
-- externo. Silhuetas e facetas com paleta própria; nenhuma peça é consultável.
local Dados=require(script.Parent.ModelosDados) :: any
local M={}
local V,cf,rgb=Vector3.new,CFrame.new,Color3.fromRGB
local pi,sin,cos=math.pi,math.sin,math.cos
type Ctx={model:Model,at:CFrame,s:number,lite:boolean}
local function configure(p:BasePart)
 p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
 p:SetAttribute("Decoracao",true);p.CastShadow=true;p.Material=Enum.Material.SmoothPlastic
end
local function part(c:Ctx,name:string,size:Vector3,where:CFrame,color:Color3,shape:string?,alpha:number?):BasePart
 local p:BasePart
 if shape=="wedge" then p=Instance.new("WedgePart")
 else
  local b=Instance.new("Part")
  b.Shape=if shape=="ball" then Enum.PartType.Ball elseif shape=="cylinder" then Enum.PartType.Cylinder else Enum.PartType.Block
  p=b
 end
 p.Name=name;p.Size=size*c.s;p.CFrame=c.at*cf(where.Position*c.s)*where.Rotation
 p.Color=color;p.Transparency=alpha or 0;configure(p)
 p.CastShadow=not c.lite and math.max(size.X,size.Y,size.Z)*c.s>.20
 p.Parent=c.model
 return p
end
local function solid(c:Ctx,name:string,pos:Vector3,size:Vector3,color:Color3,shape:string?,yaw:number?,alpha:number?):BasePart
 return part(c,name,size,cf(pos)*CFrame.Angles(0,yaw or 0,0),color,shape,alpha)
end
local function branch(c:Ctx,name:string,a:Vector3,b:Vector3,diam:number,color:Color3)
 local d=b-a;local x=d.Unit
 local up=if math.abs(x.Y)>.95 then V(0,0,1) else V(0,1,0)
 local z=x:Cross(up).Unit
 local y=z:Cross(x).Unit
 part(c,name,V(d.Magnitude,diam,diam),CFrame.fromMatrix((a+b)*.5,x,y,z),color,"cylinder")
end
-- Uma face triangular são duas cunhas alinhadas à altura da hipotenusa.
-- A espessura fica abaixo de 0,03; não acrescenta silhueta nem física.
local function tri(c:Ctx,name:string,a:Vector3,b:Vector3,d:Vector3,color:Color3)
 local ab,ad,bd=b-a,d-a,d-b
 if ab:Dot(ab)>ad:Dot(ad) and ab:Dot(ab)>bd:Dot(bd) then a,b,d=d,a,b
 elseif ad:Dot(ad)>bd:Dot(bd) then a,b=b,a end
 ab,ad,bd=b-a,d-a,d-b
 local n=ad:Cross(ab)
 if n.Magnitude<.0001 or bd.Magnitude<.0001 then return end
 local right=n.Unit;local back=bd.Unit;local up=back:Cross(right).Unit
 local h=math.abs(ab:Dot(up))
 local function wedge(x:Vector3,z:Vector3,mid:Vector3,len:number)
  if len>.012 and h>.012 then part(c,name,V(.024,h,len),CFrame.fromMatrix(mid,x,up,z),color,"wedge") end
 end
 wedge(right,back,(a+b)*.5,math.abs(ab:Dot(back)))
 wedge(-right,-back,(a+d)*.5,math.abs(ad:Dot(back)))
end
type Palette={Color3}
local function shades(c1:Color3,c2:Color3,c3:Color3,c4:Color3):Palette return {c1,c2,c3,c4} end
-- Duas pirâmides irregulares com anel assimétrico. 4/5/6 lados,
-- uma faceta tem 1~2 cunhas; silhueta orgânica a partir de formas angulares.
local function facet(c:Ctx,name:string,pos:Vector3,half:Vector3,pal:Palette,n:number,seed:number)
 if c.lite then
  -- Pirâmides e placas de cor no modo reduzido, sem voltar a bolas
  -- uniformes. Três primitivas estáticas substituem dezenas de facetas.
  part(c,name,V(half.X*1.47,half.Y*1.28,half.Z*1.52),cf(pos)*CFrame.Angles(0,seed,0),pal[2])
  part(c,name,V(half.X*1.44,half.Y*.94,half.Z*1.37),cf(pos+V(0,half.Y*.47,0))*CFrame.Angles(0,seed+.37,0),pal[3],"wedge")
  part(c,name,V(half.X*.73,half.Y*.54,half.Z*.82),cf(pos+V(-half.X*.27,half.Y*.22,half.Z*.25))*CFrame.Angles(0,seed+pi,0),pal[4],"wedge")
  return
 end
 local ring:{Vector3}={}
 for i=1,n do
  local theta=(i-1)*2*pi/n+seed
  local radius=.89+.13*sin(i*2.73+seed)
  ring[i]=pos+V(half.X*cos(theta)*radius,half.Y*.14*sin(i*3.2+seed),half.Z*sin(theta)*radius)
 end
 local top=pos+V(half.X*.14*sin(seed),half.Y,half.Z*.22*cos(seed))
 local bottom=pos+V(-half.X*.14*sin(seed),-half.Y,-half.Z*.15*cos(seed))
 for i=1,n do
  local j=i%n+1
  tri(c,name,top,ring[i],ring[j],pal[2+(i%3)])
  tri(c,name,bottom,ring[j],ring[i],pal[1+(i%3)])
 end
end
-- Copa arredondada por dois anéis: topo truncado, recorte de folhas
-- assimétricas, facetas laterais inclinadas e fundo de sombra. Nenhuma
-- esfera gigante, nem uma pirâmide pontuda isolada.
local function crown(c:Ctx,name:string,pos:Vector3,half:Vector3,pal:Palette,seed:number)
 if c.lite then facet(c,name,pos,half,pal,4,seed);return end
 local lower:{Vector3}={};local upper:{Vector3}={}
 local n=5
 for i=1,n do
  local q=seed+(i-1)*2*pi/n
  local r=.89+.12*sin(i*2.5+seed)
  lower[i]=pos+V(half.X*cos(q)*r,-half.Y*.21+half.Y*.09*sin(i*3.1),half.Z*sin(q)*r)
  upper[i]=pos+V(half.X*cos(q+.22)*r*.72,half.Y*(.38+.09*cos(i*2.6)),half.Z*sin(q+.22)*r*.76)
 end
 local top=pos+V(-half.X*.12,half.Y*.57,half.Z*.08)
 local bottom=pos+V(half.X*.11,-half.Y*.67,-half.Z*.08)
 for i=1,n do
  local j=i%n+1
  tri(c,name,top,upper[i],upper[j],pal[3+i%2])
  tri(c,name,upper[i],lower[i],lower[j],pal[2+i%3])
  tri(c,name,upper[i],lower[j],upper[j],pal[2+i%2])
  tri(c,name,bottom,lower[j],lower[i],pal[1+i%2])
 end
end
local bark=shades(rgb(72,48,36),rgb(100,66,44),rgb(130,90,55),rgb(164,117,73))
local prairie=shades(rgb(29,75,42),rgb(53,112,50),rgb(87,153,57),rgb(127,182,79))
local forest=shades(rgb(24,63,53),rgb(38,101,64),rgb(61,137,81),rgb(119,165,91))
local night=shades(rgb(32,33,56),rgb(55,47,80),rgb(79,65,108),rgb(110,88,129))
local sand=shades(rgb(152,96,57),rgb(191,137,71),rgb(217,167,89),rgb(239,198,121))
local basalt=shades(rgb(45,40,43),rgb(69,56,57),rgb(91,69,64),rgb(126,90,77))
local ore=shades(rgb(53,60,79),rgb(83,94,119),rgb(116,132,157),rgb(152,170,190))
local ice=shades(rgb(62,125,161),rgb(99,168,196),rgb(158,214,230),rgb(220,241,241))
local snow=shades(rgb(128,172,193),rgb(171,208,223),rgb(215,235,238),rgb(239,244,237))
local clouds=shades(rgb(138,172,194),rgb(185,207,218),rgb(221,234,236),rgb(246,246,232))
local function tree(c:Ctx,kind:string)
 local dark=kind=="ArvoreNoturna";local wooded=kind=="ArvoreBosque"
 local p=if dark then night elseif wooded then forest else prairie
 local wood=if dark then shades(rgb(47,39,57),rgb(71,55,71),rgb(94,68,79),rgb(116,83,89)) else bark
 -- Tronco de segmentos inclinados e bifurcados, raízes reais.
 branch(c,"Casca basal",V(0,.06,0),V(-.11,1.30,.13),.52,wood[1])
 branch(c,"Casca central",V(-.11,1.1,.13),V(.12,2.28,0),.39,wood[2])
 branch(c,"Bifurcação alta",V(.12,2.04,0),V(-.23,3.0,.05),.25,wood[2])
 for i=1,4 do local q=i*pi*.5+.37
  branch(c,"Raiz espraiada",V(0,.35,0),V(.54*cos(q),.12,.53*sin(q)),.24,wood[(i%2)+1])
  branch(c,"Ponta da raiz",V(.49*cos(q),.13,.48*sin(q)),V(.73*cos(q),.045,.72*sin(q)),.12,wood[(i%2)+2])
  branch(c,"Estria da casca",V(.245*cos(q),.22,.245*sin(q)),V(-.11+.185*cos(q+.10),1.19+.13*sin(i),.13+.185*sin(q+.10)),.047,wood[(i%2)+2])
 end
 if not c.lite then
  solid(c,"Nó da casca",V(-.11,.96,.371),V(.16,.22,.037),wood[1],"ball",.12)
  solid(c,"Anel do nó",V(-.11,.98,.392),V(.08,.10,.022),wood[3],"ball",.12)
 end
 branch(c,"Galho esquerdo",V(-.09,1.56,.10),V(-.83,2.36,-.16),.24,wood[2])
 branch(c,"Galho direito",V(.09,1.87,.01),V(.84,2.66,.08),.21,wood[3])
 branch(c,"Galho dianteiro",V(.09,1.37,.15),V(.24,2.27,.56),.19,wood[2])
 if dark then
  branch(c,"Ponta seca A",V(-.83,2.36,-.16),V(-.96,3.07,-.28),.13,wood[3])
  branch(c,"Ponta seca B",V(-.83,2.36,-.16),V(-.51,2.79,-.57),.12,wood[2])
  branch(c,"Ponta seca C",V(.84,2.66,.08),V(.96,3.42,.19),.125,wood[3])
  branch(c,"Ponta seca D",V(.84,2.66,.08),V(.72,3.1,-.33),.1,wood[2])
  crown(c,"Folhagem roxa",V(-.19,2.92,.05),V(.82,.72,.75),p,.9)
  facet(c,"Folhagem de sombra",V(.53,2.68,.12),V(.55,.39,.54),p,4,1.6)
 else
  crown(c,"Copa principal",V(-.13,2.69,.02),V(1.04,.83,.99),p,.27)
  -- Copas menores sobrepostas ao tronco principal, formando folhas densas.
  facet(c,"Copa lateral",V(.63,2.46,.14),V(.67,.54,.69),p,4,1.4)
  facet(c,"Copa lateral",V(-.60,2.40,-.09),V(.63,.49,.67),p,4,1.7)
  if not c.lite then
   for i=1,5 do
    local q=i*2*pi/5+.2
    local leaf=V(.79*cos(q)-.13,2.9+.13*sin(i*3.4),.77*sin(q)+.02)
    part(c,"Mecha de folhas",V(.39,.24,.43),cf(leaf)*CFrame.Angles(.13*sin(i),q,.16*cos(i)),p[2+i%3],"wedge")
    part(c,"Folha em relevo",V(.20,.12,.30),cf(leaf+V(0,.08,.05))*CFrame.Angles(.22,q,.10),p[3+i%2],"wedge")
   end
  end
  -- Frutos/folhas em placas pequenas, não esferas flutuantes.
  if wooded then
   branch(c,"Liana do bosque",V(-.57,2.36,.41),V(-.37,.94,.30),.065,p[1])
   branch(c,"Liana do bosque",V(-.37,.94,.30),V(-.46,.37,.23),.045,p[3])
   for i=1,3 do local q=i*2.05
    solid(c,"Musgo",V(.23*cos(q)-.03,.48+i*.15,.23*sin(q)+.09),V(.22,.15,.07),p[4],nil,q)
   end
  end
 end
end
local cactusPal=shades(rgb(34,82,62),rgb(49,119,74),rgb(76,153,86),rgb(122,180,95))
local function cactus(c:Ctx,young:boolean)
 local h=if young then 2.03 else 3.03
 branch(c,"Caule robusto",V(0,.22,0),V(-.05,h,0),.52,cactusPal[2])
 solid(c,"Coroa",V(-.05,h,0),V(.51,.45,.51),cactusPal[3],"ball")
 for i=1,6 do local q=i*pi/3
  branch(c,"Nervura vertical",V(.218*cos(q),.25,.218*sin(q)),V(-.05+.218*cos(q),h-.08,.218*sin(q)),.105,cactusPal[(i%3)+2])
  for j=1,(if c.lite then 1 else 3) do
   local height=(h-.48)*j/4+.30
   branch(c,"Espinho curto",V(.267*cos(q),height,.267*sin(q)),V(.37*cos(q),height+.045,.37*sin(q)),.035,rgb(212,196,137))
  end
 end
 for _,s in ipairs({-1,1}) do
  local y=h*(if s==1 then .38 else .55)
  branch(c,"Braço do cacto",V(0,y,0),V(s*.60,y+.20,.05),.31,cactusPal[2])
  solid(c,"Curva",V(s*.60,y+.20,.05),V(.33,.34,.33),cactusPal[3],"ball")
  branch(c,"Braço ascendente",V(s*.60,y+.22,.05),V(s*.65,y+.79,.03),.29,cactusPal[3])
  solid(c,"Ponta do braço",V(s*.65,y+.79,.03),V(.30,.30,.30),cactusPal[4],"ball")
 end
 if young then
  for i=1,5 do local q=i*2*pi/5
   solid(c,"Pétala",V(-.05+.16*cos(q),h+.25,.16*sin(q)),V(.17,.08,.28),rgb(194,85,79),"ball",q)
  end
  solid(c,"Pólen",V(-.05,h+.31,0),V(.15,.08,.15),rgb(236,178,65),"ball")
 end
end
local function dune(c:Ctx)
 facet(c,"Duna esculpida",V(0,.13,0),V(1.02,.32,.70),sand,5,.4)
 facet(c,"Crista de areia",V(.19,.20,-.16),V(.69,.29,.47),sand,4,2)
 for i=1,3 do
  local p=V(-.38+i*.20,.115,.45)
  solid(c,"Estria do vento",p,V(.38,.025,.06),sand[4],nil,.24)
 end
end
local function rock(c:Ctx,p:Palette,tall:boolean)
 local h=if tall then 1.29 else .72
 -- Núcleo apoiado em estratos. A face alta é um bloco irregular, não
 -- uma joia simétrica; as cunhas laterais quebram a linha da sedimentação.
 solid(c,"Estrato basal",V(-.12,.20,-.05),V(1.34,.40,1.12),p[1],nil,.14)
 crown(c,"Massa fragmentada",V(-.20,h*.60,-.07),V(.73,h,.72),p,.22)
 part(c,"Lascamento lateral",V(.58,h*.65,.55),cf(V(.44,h*.30,.24))*CFrame.Angles(.12,1.31,-.12),p[2],"wedge")
 part(c,"Placa lateral",V(.63,.21,.51),cf(V(.37,.22,.23))*CFrame.Angles(-.11,.8,.16),p[3])
 part(c,"Bloco desprendido",V(.37,.26,.38),cf(V(-.55,.14,.56))*CFrame.Angles(.15,1.5,-.16),p[2],"wedge")
 part(c,"Bloco desprendido",V(.33,.24,.27),cf(V(.65,.13,-.44))*CFrame.Angles(.3,.68,.04),p[3],"wedge")
 -- Veios sedimentares escalonados, com pequenas transições de cor.
 for i=1,3 do
  local q=i*.54
  part(c,"Fratura sedimentar",V(.48,.062,.05),cf(V(-.32+q*.18,.24+i*.13,.52-.02*i))*CFrame.Angles(0,.12*i,.08*sin(i)),p[i+1])
 end
 if tall and not c.lite then
  for i=1,2 do
   part(c,"Camada mineral",V(.20,.34,.08),cf(V(-.49+.19*i,h*.56,.57))*CFrame.Angles(.1,-.11,.3*i),p[4],"wedge")
  end
 end
end
local function grass(c:Ctx,kind:string)
 local p=if kind=="Arbusto" then prairie else forest
 if kind=="Arbusto" then
  facet(c,"Folhas amplas",V(-.23,.31,.02),V(.52,.36,.48),p,4,.5)
  facet(c,"Folhas jovens",V(.29,.28,.08),V(.43,.29,.46),p,4,2.0)
  for i=1,3 do local q=i*2.09
   solid(c,"Baga",V(.46*cos(q),.34,.43*sin(q)),V(.11,.12,.12),rgb(166,85,64),"ball")
  end
 else
  for i=1,7 do local q=i*2.39
   local from=V(.14*cos(q),.025,.14*sin(q))
   local to=V(.32*cos(q),.25+.13*sin(i*2.1)^2,.31*sin(q))
   branch(c,"Lâmina de capim",from,to,.063,p[1+i%4])
  end
  for i=1,3 do
   local q=i*2.25
   solid(c,"Flor silvestre",V(.26*cos(q),.26,.24*sin(q)),V(.115,.09,.115),rgb(214,182,99),"ball")
  end
 end
end
local function mushrooms(c:Ctx)
 for i=1,3 do
  local q=i*2.39;local a=V(.35*cos(q),.04,.32*sin(q));local h=.26+.09*i
  branch(c,"Estipe",a,a+V(.035,h,0),.135,rgb(179,157,166))
  solid(c,"Chapéu",a+V(.035,h,0),V(.36,.21,.32),rgb(129,80,139),"ball",q)
  solid(c,"Lamelas",a+V(.035,h-.07,0),V(.30,.07,.27),rgb(206,177,196),"ball")
  for j=1,2 do local t=j*pi+.53
   solid(c,"Pintas",a+V(.035+.099*cos(t),h+.09,.10*sin(t)),V(.055,.035,.055),rgb(231,210,211),"ball")
  end
 end
end
local function pool(c:Ctx,kind:string)
 local p=if kind=="Lava" then shades(rgb(67,41,43),rgb(141,46,32),rgb(227,91,31),rgb(244,161,61))
  elseif kind=="AguaNoturna" then shades(rgb(36,51,79),rgb(55,79,120),rgb(82,117,156),rgb(142,162,190))
  elseif kind=="AguaCeu" then shades(rgb(91,156,185),rgb(120,182,207),rgb(179,222,231),rgb(218,238,240)) else ice
 solid(c,"Margem sólida",V(0,.10,0),V(2.03,.24,1.66),p[1],"ball")
 local hot=solid(c,if kind=="Lava" then "Lava quente" else "Lâmina da água",V(0,.207,0),V(1.73,.075,1.38),p[2],"ball")
 hot.Reflectance=if kind=="Lava" then 0 else .10
 if kind=="Lava" then
  local r=shades(rgb(56,40,43),rgb(82,51,44),rgb(124,65,47),rgb(156,82,42))
  for i=1,4 do local q=i*pi*.5+.26
   local pos=V(.78*cos(q),.15,.64*sin(q))
   solid(c,"Crosta vulcânica",pos,V(.48,.25,.44),r[1+i%4],"wedge",q)
   solid(c,"Fratura quente",pos+V(.04,.08,.02),V(.23,.045,.18),r[4],nil,q+.2)
   branch(c,"Fenda incandescente",V(.16*cos(q),.26,.15*sin(q)),V(.62*cos(q),.26,.48*sin(q)),.07,p[4])
  end
 else
  for i=1,4 do local q=i*pi*.5+.18
   local pos=V(.83*cos(q),.13,.61*sin(q))
   solid(c,"Margem luminosa",pos,V(.52,.19,.3),p[3],"ball",q)
  end
  for i=1,3 do
   local wave=solid(c,"Reflexo da superfície",V(.16*cos(i*2),.25,-.43+.26*i),V(.53-i*.08,.018,.035),p[4],nil,.04*i)
   wave.CastShadow=false
  end
 end
end
local function crystal(c:Ctx)
 solid(c,"Pedestal de gelo",V(0,.12,0),V(1.34,.24,1.30),ice[2],"ball")
 solid(c,"Face clara do pedestal",V(-.22,.22,-.14),V(.65,.16,.60),ice[3],"wedge",.17)
 -- Prismas com arestas visíveis, pontas facetadas e veio claro.
 for i=1,3 do
  local a=V((i-2)*.44,.14,.18*cos(i));local h=if i==2 then 2.45 else 1.53+i*.03
  local side=V((i-2)*.22,0,.07*cos(i))
  local b=a+side*.72+V(0,h*.73,0)
  branch(c,"Prisma gelado",a,b,if i==2 then .52 else .36,ice[2])
  facet(c,"Ponta cristalina",b,V(if i==2 then .31 else .23,h*.32,.27),ice,4,i*.37)
  branch(c,"Veio claro",a+V(0,.17,.25),b+V(0,-.07,.20),.060,ice[4])
 end
end
local function cloud(c:Ctx,small:boolean)
 facet(c,"Nuvem inferior",V(-.26,.37,0),V(.78,.38,.63),clouds,4,.9)
 facet(c,"Nuvem superior",V(.20,.77,.04),V(.81,.62,.73),clouds,5,1.9)
 solid(c,"Nuvem lateral",V(.71,.39,-.10),V(.93,.64,.87),clouds[3],"ball",.3)
 solid(c,"Sombra da nuvem",V(.41,.14,.03),V(1.38,.25,.81),clouds[1],"ball",-.12)
 if not small then
  solid(c,"Nuvem alta",V(-.59,.67,.12),V(.75,.77,.76),clouds[3],"ball")
  solid(c,"Bruma alta",V(-.61,.84,-.05),V(.59,.52,.61),clouds[4],"ball")
 end
end
local function snowDrift(c:Ctx)
 facet(c,"Neve acumulada",V(0,.13,0),V(.92,.28,.65),snow,5,.4)
 facet(c,"Crista de neve",V(.36,.22,.03),V(.55,.25,.49),snow,4,1.5)
end
local function lantern(c:Ctx)
 local iron=rgb(57,61,72);local copper=rgb(137,99,58);local gold=rgb(218,162,82)
 solid(c,"Pedestal",V(0,.09,0),V(.71,.18,.71),iron)
 solid(c,"Degrau de pedra",V(0,.26,0),V(.46,.16,.46),copper)
 branch(c,"Poste",V(0,.33,0),V(0,1.39,0),.19,iron)
 solid(c,"Apoio superior",V(0,1.37,0),V(.57,.12,.57),copper)
 solid(c,"Vidro âmbar",V(0,1.70,0),V(.49,.57,.49),rgb(237,182,92),nil,0,.15)
 for i=1,4 do local q=i*pi*.5+pi*.25
  branch(c,"Grade",V(.31*cos(q),1.39,.31*sin(q)),V(.31*cos(q),2.01,.31*sin(q)),.085,iron)
 end
 facet(c,"Telhado piramidal",V(0,2.05,0),V(.41,.26,.41),shades(iron,copper,gold,rgb(178,132,77)),4,pi*.25)
 solid(c,"Finial",V(0,2.33,0),V(.13,.11,.13),gold,"ball")
end
local function revised(c:Ctx,name:string):boolean
 if name=="ArvorePradaria" or name=="ArvoreBosque" or name=="ArvoreNoturna" then tree(c,name)
 elseif name=="Cacto" or name=="CactoJovem" then cactus(c,name=="CactoJovem")
 elseif name=="Duna" then dune(c)
 elseif name=="RochaDeserto" then rock(c,sand,false)
 elseif name=="Basalto" then rock(c,basalt,true)
 elseif name=="RochaMineral" then rock(c,ore,true)
 elseif name=="Arbusto" or name=="Grama" then grass(c,name)
 elseif name=="Cogumelos" then mushrooms(c)
 elseif name=="Lava" or name=="AguaNoturna" or name=="AguaCeu" or name=="Gelo" then pool(c,name)
 elseif name=="Cristais" then crystal(c)
 elseif name=="Nuvem" then cloud(c,false)
 elseif name=="Neve" then snowDrift(c)
 elseif name=="Lanterna" then lantern(c)
 else return false end
 return true
end
function M.make(parent:Instance,name:string,at:CFrame,scale:number,reduced:boolean?):Model
 local model=Instance.new("Model");model.Name=name;model.WorldPivot=cf();model.Parent=parent
 local c:Ctx={model=model,at=at,s=scale,lite=reduced==true}
 if revised(c,name) then return model end
 -- Compatibilidade com nomes históricos ainda não esculpidos.
 local defs=Dados[name]
 if not defs then return model end
 for _,d in ipairs(defs) do
  local o,s,col,r=d[3],d[4],d[5],d[6]
  part(c,d[1],V(s[1],s[2],s[3]),cf(o[1],o[2],o[3],r[1],r[2],r[3],r[4],r[5],r[6],r[7],r[8],r[9]),rgb(col[1],col[2],col[3]),d[2],d[7])
 end
 return model
end
return M
