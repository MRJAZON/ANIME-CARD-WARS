--!strict
-- v143: originais nativos, em centésimos de stud. Frente +Z; pivôs objetivos.
-- Teuchi: bancada, telhado nervurado, noren, utensílios e cozinheiro articulado.
-- Sasori: Hiruko de silhueta baixa e cauda articulada em cinco cadeias metálicas.
-- Killer Bee: corpo encorpado, armadura de nuvem, sete lâminas e gogles físicos.
type PartRow={any}
type Definition={nome:string,p:{PartRow},a:{[string]:{number}}}
local out:{[string]:Definition}={}
local function model(key:string,nome:string):Definition
 local m:Definition={nome=nome,p={},a={Front={0,155,100}}};out[key]=m;return m
end
local function part(m:Definition,j:string,n:string,c:string,shape:number,x:number,y:number,z:number,w:number,h:number,d:number,rx:number?,ry:number?,rz:number?,detail:boolean?)
 table.insert(m.p,{j,n,c,shape,x,y,z,w,h,d,rx or 0,ry or 0,rz or 0,if detail then 1 else 0})
end
local function block(m:Definition,j:string,n:string,c:string,x:number,y:number,z:number,w:number,h:number,d:number,rx:number?,ry:number?,rz:number?)
 part(m,j,n,c,0,x,y,z,w,h,d,rx,ry,rz)
end
local function rod(m:Definition,j:string,n:string,c:string,x:number,y:number,z:number,dia:number,h:number,angle:number?)
 part(m,j,n,c,2,x,y,z,h,dia,dia,0,0,angle or 90)
end
local function wedge(m:Definition,j:string,n:string,c:string,x:number,y:number,z:number,w:number,h:number,d:number,rx:number?,ry:number?,rz:number?)
 part(m,j,n,c,3,x,y,z,w,h,d,rx,ry,rz)
end
local function line(m:Definition,j:string,n:string,c:string,a:{number},b:{number},w:number,d:number)
 local dx,dy,dz=b[1]-a[1],b[2]-a[2],b[3]-a[3]
 local len=math.sqrt(dx*dx+dy*dy+dz*dz)
 -- Rotate a Y-axis beam toward the end of the segment; use explicit Euler Rz/Rx.
 local rz=-math.deg(math.asin(math.clamp(dx/math.max(1e-6,len),-1,1)))
 local rx=math.deg(math.atan2(dz,dy))
 block(m,j,n,c,(a[1]+b[1])*.5,(a[2]+b[2])*.5,(a[3]+b[3])*.5,w,len,d,rx,0,rz)
end
local function ramen(m:Definition,j:string,x:number,y:number,z:number,s:number)
 rod(m,j,"Pé da tigela","592a25",x,y,z,20*s,5*s)
 rod(m,j,"Laca vermelha","a63c30",x,y+6*s,z,34*s,11*s)
 rod(m,j,"Borda cerâmica","f1dbbb",x,y+13*s,z,37*s,4*s)
 rod(m,j,"Caldo","bd7b3e",x,y+15*s,z,30*s,2*s)
 for k=1,9 do
  local a=k*math.pi*2/9
  block(m,j,"Macarrão","e8c783",x+math.cos(a)*9*s,y+16.5*s,z+math.sin(a)*9*s,9*s,1.6*s,2*s,0,math.deg(a)*-1+35,0)
 end
 rod(m,j,"Ovo","f6e5cd",x-6*s,y+17*s,z+3*s,8*s,2.5*s)
 rod(m,j,"Gema","eaa63d",x-6*s,y+18.5*s,z+3*s,3.7*s,1.5*s)
 for k=-1,1 do block(m,j,"Cebolinha","587851",x+7*s+k*3*s,y+18*s,z+1*s+k*4*s,2.5*s,1*s,6*s,0,30+k*60,0) end
 block(m,j,"Nori","364735",x+10*s,y+23*s,z-9*s,9*s,17*s,1.7*s,-23,12,0)
 for i=1,2 do block(m,j,"Hashi","b98759",x-4*s+i*4*s,y+25*s,z-3*s,1.7*s,35*s,1.7*s,62,0,-25) end
end
local function anatomy(m:Definition,x:number,y:number,z:number,s:number,skin:string,skinShade:string,pants:string,pantsShade:string,top:string,topShade:string,foot:string)
 local function b(j:string,n:string,c:string,X:number,Y:number,Z:number,w:number,h:number,d:number,rx:number?,ry:number?,rz:number?)
  block(m,j,n,c,x+X*s,y+Y*s,z+Z*s,w*s,h*s,d*s,rx,ry,rz)
 end
 local function a(n:string,X:number,Y:number,Z:number) m.a[n]={x+X*s,y+Y*s,z+Z*s} end
 b("LowerTorso","Quadril",pants,0,106,0,98,40,60)
 b("UpperTorso","Torso",top,0,174,0,112,105,67)
 b("UpperTorso","Costas",topShade,0,175,-34,105,90,5)
 b("Neck","Pescoço",skinShade,0,226,0,41,24,40)
 b("Head","Head",skin,0,266,0,89,75,78)
 b("Head","Maxilar sombreado",skinShade,0,234,0,72,9,64)
 for _,side in ipairs({"Right","Left"}) do
  local sg=if side=="Right" then -1 else 1
  local sx=sg*30;local ax=sg*82
  b(side.."UpperLeg","Calça",pants,sx,82,0,54,51,57)
  b(side.."LowerLeg","Calça",pantsShade,sx,42,0,52,45,54)
  b(side.."Foot","Sandália",foot,sx,12,8,55,24,79)
  b(side.."Foot","Sola",topShade,sx,3,8,55,6,81)
  b(side.."UpperArm","Braço",skin,ax,187,0,53,61,52)
  b(side.."UpperArm","Ombro sombreado",skinShade,ax,206,-3,55,20,56)
  b(side.."LowerArm","Antebraço",skin,ax,147,0,48,48,48)
  b(side.."Hand","Mão",skin,ax,115,0,49,25,46)
  b(side.."Hand","Polegar",skinShade,ax-sg*25,119,7,10,17,18)
  a(side.."ShoulderPivot",ax,214,0);a(side.."UpperArmPivot",ax,214,0)
  a(side.."LowerArmPivot",ax,161,0);a(side.."HandPivot",ax,128,0)
  a(side.."Hand",ax,112,20)
  a(side.."UpperLegPivot",sx,109,0);a(side.."LowerLegPivot",sx,57,0);a(side.."FootPivot",sx,24,2)
 end
 a("UpperTorsoPivot",0,127,0);a("LowerTorsoPivot",0,108,0);a("TorsoPivot",0,127,0)
 a("NeckPivot",0,222,0);a("HeadPivot",0,229,0);a("HairPivot",0,280,0)
end

do
 local m=model("TeuchiIchiraku","Teuchi • Ichiraku Ramen")
 -- Main hut has enough room behind its counter; roof projects beyond supporting beams.
 m.a.Front={0,144,120}
 local dark,wood,edge,light="473029","896346","bf9664","d6b183"
 local teal,blue,lit="35586c","42778d","6092a5"
 block(m,"Root","Tablado",dark,0,9,0,262,18,162)
 block(m,"Root","Soleira",edge,0,20,76,270,8,13)
 for x=-120,120,20 do block(m,"Root","Tábuas",if x%40==0 then wood else edge,x,21,0,18,4,150) end
 for _,sg in ipairs({-1,1}) do
  block(m,"Root","Pilar",wood,sg*121,131,63,18,222,20)
  block(m,"Root","Pilar recorte",edge,sg*121,133,76,5,219,4)
  block(m,"Root","Emenda inferior",dark,sg*121,33,62,23,25,24)
  block(m,"Root","Pilar posterior",dark,sg*121,131,-71,18,222,18)
  block(m,"Root","Painel lateral",wood,sg*117,99,-36,10,146,60)
  for yy=44,148,25 do block(m,"Root","Travessa lateral",edge,sg*124,yy,-36,5,5,58) end
  line(m,"Root","Mão francesa",dark,{sg*121,198,66},{sg*83,233,66},10,14)
 end
 block(m,"Root","Parede traseira",wood,0,128,-76,224,220,10)
 for xx=-104,104,16 do
  block(m,"Root","Revestimento",if xx%32==0 then edge else light,xx,125,-70,15,212,3)
  block(m,"Root","Madeira traseira",if xx%32==0 then "997451" else "aa845d",xx,126,-82,15,208,3)
 end
 for yy=29,231,49 do block(m,"Root","Travessa traseira",dark,0,yy,-86,231,6,7) end
 for _,sg in {-1,1} do block(m,"Root","Moldura traseira",edge,sg*110,126,-86,7,209,5) end
 block(m,"Root","Placa posterior",dark,0,177,-90,96,45,5)
 block(m,"Root","Placa verniz",edge,0,177,-93,90,39,3)
 block(m,"Root","Placa tinta","a6312c",0,187,-95,58,3,2)
 block(m,"Root","Placa tinta","a6312c",0,177,-95,46,3,2)
 block(m,"Root","Placa tinta","a6312c",0,167,-95,57,3,2)
 block(m,"Root","Prateleira",dark,0,146,-54,202,8,45)
 block(m,"Root","Prateleira superior",edge,0,180,-50,202,7,40)
 for i=-2,2 do
  -- Stacked service bowls have only exterior profiles; full ingredients
  -- are reserved for the visible ramen on counter/hand and FX.
  rod(m,"Root","Cerâmica empilhada","cfc5b0",i*35,187,-45,21,7)
  rod(m,"Root","Cerâmica borda","eee0c3",i*35,191,-45,23,3)
  rod(m,"Root","Tigela sombra","a89e8d",i*35,185,-45,17,3)
 end
 for i=-1,1 do rod(m,"Root","Pote porcelana","c9c6aa",i*30,159,-52,19,19);rod(m,"Root","Tampa","657677",i*30,170,-52,22,4) end
 -- Menus in paper panels; printed ink is built from tiny native strokes, not textures.
 for i=-1,1 do
  block(m,"Root","Menu papel","e0c79f",i*54,207,-62,44,41,2)
  for row=1,3 do
   block(m,"Root","Menu tinta","544039",i*54-9,221-row*9,-60.7,19-row*2,1.3,1)
   block(m,"Root","Preço","884739",i*54+14,221-row*9,-60.7,6,1.7,1)
  end
 end
 block(m,"Root","Balcão",dark,0,73,51,224,100,37)
 for i=-4,4 do block(m,"Root","Painéis balcão",if i%2==0 then "a54932" else "963b30",i*24,74,70,22,77,5) end
 block(m,"Root","Balcão tampo","d1aa77",0,124,49,232,10,55)
 block(m,"Root","Filete balcão","6d342b",0,116,76,232,7,6)
 for i=-1,1 do
  local x=i*68
  rod(m,"Root","Pé banco",dark,x,28,104,6,39)
  rod(m,"Root","Assento","8c3a32",x,53,104,29,8)
  rod(m,"Root","Base banco","36272c",x,10,104,19,5)
  rod(m,"Root","Reflexo banco","b25849",x,58,104,25,2)
 end
 -- Roof slope uses individually separated ceramic/metal ribs, capped ridge and rain trim.
 block(m,"Root","Viga frontal",dark,0,231,66,264,15,25)
 for i=-6,6 do
  local x=i*22
  local col=if i%4==0 then lit elseif i%2==0 then blue else teal
  block(m,"Root","Telha dianteira",col,x,268,39,24,12,103,30,0,0)
  block(m,"Root","Telha traseira",col,x,268,-39,24,12,103,-30,0,0)
  block(m,"Root","Nervura clara",lit,x+10,274,39,2.5,3,101,30,0,0)
  block(m,"Root","Nervura escura",teal,x+10,274,-39,2.5,3,101,-30,0,0)
 end
 rod(m,"Root","Cumeeira","90a5a5",0,296,0,10,303,0)
 block(m,"Root","Beiral dianteiro","7d9ba5",0,244,88,300,10,10)
 block(m,"Root","Beiral traseiro","345363",0,244,-88,300,10,10)
 -- Cloth noren, off-white, individually segmented and not obscuring the chef.
 for i=-2,2 do
  local x=i*51
  block(m,"Root","Noren","eee1c5",x,213,79,48,46,3,3,0,0)
  block(m,"Root","Barra noren","c7b69c",x,190,80,48,3,3)
  for k=-1,1 do block(m,"Root","Dobra noren","d9c9ae",x+k*14,214,82,1.8,39,1.5,3,0,k*1.5) end
 end
 -- Katakana ラーメン and 楽, represented by red strokes on independent cloth panels.
 local red="a6312c"
 local function ink(x:number,y:number,x2:number,y2:number,w:number?)
  local dz=84.8
  line(m,"Root","Caligrafia",red,{x,y,dz},{x2,y2,dz},w or 3.8,2)
 end
 ink(-112,225,-87,225);ink(-114,215,-85,215);ink(-85,215,-92,202);ink(-92,202,-104,197)
 ink(-65,214,-34,214,4)
 ink(-11,224,7,202);ink(10,224,-11,201)
 ink(39,225,50,218);ink(36,201,51,207);ink(51,207,63,225)
 ink(90,224,112,224);ink(101,228,101,200);ink(90,214,112,214);ink(89,201,100,211);ink(101,211,114,201);ink(92,218,109,218)
 -- Chef rises from behind counter; head and arms clear opening.
 anatomy(m,0,42,-3,.48,"c68e68","a76d50","d4c7ac","b7aa8e","ded3b6","bfb196","655246")
 block(m,"UpperTorso","Avental","ebe4d4",0,107,16,48,62,8)
 block(m,"UpperTorso","Gola cruzada","b7aa91",0,133,12,7,31,4,0,0,-27)
 block(m,"UpperTorso","Gola clara","eee3cb",0,133,15,8,31,4,0,0,27)
 for _,sg in ipairs({-1,1}) do
  block(m,if sg==1 then "LeftUpperArm" else "RightUpperArm","Manga","e8e2ce",sg*39,134,-3,27,28,29)
 end
 block(m,"Hair","Touca","f0e8da",0,184,-3,46,24,43)
 block(m,"Hair","Topo touca","fff6de",0,197,-3,45,4,42)
 block(m,"Hair","Faixa touca","d3c9b9",0,175,-3,47,7,44)
 block(m,"Hair","Dobra touca","c4b9a9",-12,185,19,2,19,2,0,0,-4)
 block(m,"Hair","Símbolo touca","a43a30",2,184,20,12,2,1.5)
 block(m,"Hair","Símbolo touca","a43a30",1,185,20,2,12,1.5)
 ramen(m,"RightWeapon",-39,96,12,.50)
 ramen(m,"Root",-86,131,44,.75)
 ramen(m,"Root",81,131,45,.65)
end

do
 local m=model("SasoriMarionnette","Sasori • Hiruko")
 m.a.Front={0,111,110}
 local cloth,deep,light="252733","181923","383b49"
 local seam,red,redLight="39313c","913d46","c07977"
 -- Hunched puppet. Broad cloak underbody, tapering shoulder planes and hem.
 block(m,"LowerTorso","Casulo",deep,0,42,-2,194,84,151)
 block(m,"LowerTorso","Barra",light,0,12,18,202,13,146)
 block(m,"LowerTorso","Barra sombra",deep,0,8,18,202,9,146)
 block(m,"UpperTorso","Manto",cloth,0,91,-10,174,105,145,18,0,0)
 block(m,"UpperTorso","Dorso abaulado",light,0,117,-39,140,69,91,20,0,0)
 for _,sg in ipairs({-1,1}) do
  wedge(m,"UpperTorso","Dobra manto",cloth,sg*94,63,-7,53,115,124,-8,sg*90,0)
  block(m,"UpperTorso","Costura lateral",light,sg*82,64,59,4,102,4,-15,0,sg*12)
  block(m,"UpperTorso","Manga",deep,sg*85,42,45,49,66,67,7,0,sg*18)
  block(m,"UpperTorso","Luz da manga",light,sg*98,51,46,20,50,52,8,0,sg*12)
 end
 block(m,"UpperTorso","Abertura manto",deep,0,75,66,32,104,7,-12,0,0)
 block(m,"UpperTorso","Zíper ferrugem",red,0,73,71,4,106,3,-12,0,0)
 for i=1,10 do block(m,"UpperTorso","Costura fecho",seam,0,23+i*9,74,7,1.6,2,-12,0,0) end
 -- v143.2: emblemas de tecido físico. Roblox PartType.Ball pode impor
 -- esfera uniforme após Size/ScaleTo: as antigas elipses viravam pontinhos.
 -- Cilindros mantêm a espessura axial independente dos dois diâmetros.
 -- Cinco lobos sobrepostos, primeiro todo o contorno e depois todo o miolo,
 -- reproduzem a silhueta de nuvem e deixam a borda contínua sem texturas.
 local function cloud(joint:string,x:number,y:number,z:number,nx:number,nz:number,s:number,flip:number)
  local yaw=math.deg(math.atan2(-nz,nx))
  local planeYaw=math.deg(math.atan2(nx,nz))
  local outline="e5c5b3"
  local fill="ad3643"
  local embroider="8b2938"
  local lobes={{-15,-1,10.5},{-7,7,12.5},{6,9,12},{17,2,10},{1,-5,12}}
  local function pos(u:number,v:number,d:number):(number,number,number)
   return x+nz*u*s*flip+nx*d,y+v*s,z-nx*u*s*flip+nz*d
  end
  local function disk(name:string,col:string,u:number,v:number,r:number,d:number,thick:number)
   local X,Y,Z=pos(u,v,d)
   part(m,joint,name,col,2,X,Y,Z,thick,2*r*s,2*r*s,0,yaw,0,true)
  end
  -- Ponta curva estilizada, feita de círculos menores e barra oblíqua.
  local X,Y,Z=pos(-14,-10,3)
  block(m,joint,"Nuvem ponta contorno",outline,X,Y,Z,26*s,9*s,8,0,planeYaw,flip*24)
  for _,l in ipairs(lobes) do disk("Nuvem contorno costurado",outline,l[1],l[2],l[3],3.5,8) end
  X,Y,Z=pos(-14,-10,8)
  block(m,joint,"Nuvem ponta carmim",fill,X,Y,Z,23*s,5.5*s,7,0,planeYaw,flip*24)
  for _,l in ipairs(lobes) do disk("Nuvem carmim bordada",fill,l[1],l[2],l[3]-1.9,8,7) end
  -- Marca em tom mais escuro na base, sem encobrir a borda clara.
  X,Y,Z=pos(-2,-8,11.5)
  block(m,joint,"Nuvem dobra bordada",embroider,X,Y,Z,19*s,3.1*s,2.4,0,planeYaw,flip*7)
 end
 for _,sg in ipairs({-1,1}) do
  -- A aba de manto é solidária ao UpperTorso: superfície e brocado
  -- acompanham a mesma rotação/tombo em todas as animações.
  block(m,"UpperTorso","Aba frontal de manto",cloth,sg*54,51,77,67,61,16,-2,0,sg*2)
  block(m,"UpperTorso","Costura frontal de manto",seam,sg*54,22,84,63,2.8,4,0,0,sg*2)
  cloud("UpperTorso",sg*54,51,85,0,1,.94,sg)
  -- O lado do casulo tem painel de tecido sobreposto que dá apoio ao brasão.
  block(m,"UpperTorso","Aba lateral de manto",cloth,sg*135,50,-13,26,57,62,0,0,sg*5)
  block(m,"UpperTorso","Vivo lateral",light,sg*150,24,-13,4.8,5,58)
  cloud("UpperTorso",sg*149,50,-13,sg,0,.79,-sg)
  -- Nuvem traseira no casulo, abaixo do engate da cauda; seu pivô segue
  -- a carcaça inferior, sem deslizar na lateral da capa superior.
  block(m,"LowerTorso","Aba traseira do manto",cloth,sg*51,42,-77,68,60,9)
  cloud("LowerTorso",sg*51,43,-82,0,-1,.88,sg)
  -- Pequenos vincos/viés, sem alterar dimensões dos membros nem pivôs.
  line(m,"LowerTorso","Prega traseira",light,{sg*83,22,-83},{sg*90,67,-79},4.5,4)
  block(m,"LowerTorso","Arremate inferior",seam,sg*48,14,-81,71,4,4)
 end
 -- Tilted puppet head, dark faceted lower mask, narrow bandage and strands.
 block(m,"Neck","Mandril",deep,0,124,52,55,31,55,-25,0,0)
 block(m,"Head","Head","94775f",0,140,65,77,62,67,-19,0,0)
 block(m,"Head","Máscara cinza","4c4b52",0,129,92,73,35,18,-19,0,0)
 wedge(m,"Head","Placa mandibular","34353b",0,115,90,60,22,16,-15,180,0)
 for i=-2,2 do block(m,"Head","Segmento máscara","727079",i*12,128,102,3,24,3,-17,0,i*3) end
 block(m,"Head","Bordo superior máscara","34343d",0,145,97,72,6,6,-19,0,0)
 block(m,"Head","Bordo inferior máscara","62616a",0,115,101,57,4.5,5,-19,0,0)
 for _,sg in {-1,1} do
  block(m,"Head","Placa lateral máscara","5b5962",sg*33,129,97,9,31,9,-18,sg*12,sg*5)
  rod(m,"Head","Rebite da máscara","a5a19b",sg*30,134,105,5,5,0)
 end
 for _,sg in ipairs({-1,1}) do
  block(m,"Head","Bandagem lateral","b69c7d",sg*33,144,86,9,45,19,-20,0,sg*12)
  for j=1,4 do block(m,"Head","Sobreposição pano","ae9074",sg*29,154-j*6,91,17,4,3,-17,0,sg*18) end
 end
 block(m,"Hair","Copa escura","33313b",0,167,62,79,27,61,-12,0,0)
 for i=-4,4 do
  local x=i*10;local n=math.abs(i)
  block(m,"Hair","Mecha raiz","504647",x,177-n*2,68,13,22,47,-24,0,i*8)
  wedge(m,"Hair","Mecha facetada",if i%2==0 then "685755" else "463b42",x+i*2,187-n*2,67,16,23,29,-24,0,i*14)
  wedge(m,"Hair","Ponta secundária","7d685e",x+i*2,173-n*2,92,11,23,10,-10,0,i*13)
 end
 m.a.NeckPivot={0,117,44};m.a.HeadPivot={0,127,52};m.a.HairPivot={0,162,65}
 -- White forehead plates and red ties. No painted eyes or mouth.
 for i=-2,2 do line(m,"Head","Faixas","ac9279",{i*14,167,86},{i*9,151,102},5,4) end
 block(m,"Head","Laço ferrugem","793b3e",-39,155,65,14,4,28,0,-15,35)
 block(m,"Head","Laço ferrugem","69343b",39,155,65,14,4,28,0,15,-35)
 -- Shoulder collar angular plates, top rim around the tail emergence.
 wedge(m,"UpperTorso","Colarinho",deep,-55,143,39,55,94,65,-20,32,-8)
 wedge(m,"UpperTorso","Colarinho",light,55,143,39,55,94,65,-20,-32,8)
 wedge(m,"UpperTorso","Face metálica", "c3b8ac",0,153,-23,83,70,38,25,0,0)
 block(m,"LowerTorso","Soquete","4b4a4a",0,91,-75,46,38,31,35,0,0)
 -- Five overlapping joint groups, four interlocking plates per group.
 -- Arc is over and above head with the outer tip forward.
 local nodes:{{number}}={
  {0,93,-76},{12,117,-98},{26,145,-113},{39,176,-121},{50,207,-119},
  {58,238,-109},{60,265,-91},{57,284,-65},{48,296,-36},{34,300,-8},
  {17,297,20},{-4,288,47},{-24,274,73},{-43,254,92},{-55,229,107},
  {-57,205,113},{-55,181,114},{-50,160,113},{-44,141,108},{-40,125,105},
  {-37,111,111}
 }
 for i=1,#nodes-1 do
  local index=math.floor((i-1)/4)+1
  local joint=if index==1 then "Tail1" else "Tail1_"..index
  local a,b=nodes[i],nodes[i+1]
  if (i-1)%4==0 then m.a[joint.."Pivot"]=a end
  local x,y,z=(a[1]+b[1])/2,(a[2]+b[2])/2,(a[3]+b[3])/2
  local th=math.deg(math.atan2(b[3]-a[3],b[2]-a[2]))
  local size=36-(i-1)*.65
  local len=math.sqrt((b[1]-a[1])^2+(b[2]-a[2])^2+(b[3]-a[3])^2)
  local rz=-math.deg(math.asin(math.clamp((b[1]-a[1])/len,-1,1)))
  block(m,joint,"Junta escura","524e50",x,y,z,size*.82,len+2,size*.8,th,0,rz)
  block(m,joint,"Placa cauda",if i%3==0 then "b6aaa5" else "958c8a",x,y,z,size,len-4,size,th,0,rz)
  block(m,joint,"Placa superior","c9c1ba",x,y,z,size*.69,len-7,size+1,th,0,rz)
  for _,sg in ipairs({-1,1}) do
   rod(m,joint,"Rebite metálico","514d54",x+sg*(size*.52),y,z,6.5,3,0)
  end
 end
 wedge(m,"Tail1_5","Ferrão","ded5c9",-36,98,118,15,37,18,28,0,180)
 wedge(m,"Tail1_5","Ferrão gume","887c78",-34,89,125,10,21,14,49,0,180)
 m.a.UpperTorsoPivot={0,59,0};m.a.LowerTorsoPivot={0,44,0};m.a.TorsoPivot={0,62,0}
end

do
 local m=model("KillerBeeShippuden","Killer Bee • Shippuden")
 local skin,shade="946044","784630"
 local navy,navyShade,white,whiteShade="323747","242b37","d6d2c1","a7aca8"
 anatomy(m,0,0,0,1,skin,shade,navy,navyShade,skin,shade,"2f3542")
 local red,blood,steel="9c3d3e","6b2d35","b7bab6"
 -- Heavy R6 torso with white cloud armour and crossed fabric layers.
 block(m,"UpperTorso","Colete",white,0,164,19,119,76,47)
 block(m,"UpperTorso","Colete costas",whiteShade,0,164,-28,119,83,24)
 block(m,"UpperTorso","Peitoral sombreado","bfc2b8",0,142,45,119,19,6)
 block(m,"UpperTorso","Peitoral lateral",whiteShade,-54,168,38,10,60,15,0,0,-4)
 block(m,"UpperTorso","Peitoral lateral",whiteShade,54,168,38,10,60,15,0,0,4)
 block(m,"UpperTorso","Faixa diagonal",white,8,190,42,21,104,7,0,0,-33)
 block(m,"UpperTorso","Faixa sombra","989d9a",14,184,46,4,102,3,0,0,-33)
 block(m,"UpperTorso","Costura armadura","858b8c",0,155,45,103,2.4,2)
 block(m,"UpperTorso","Cinto",whiteShade,0,128,0,124,15,70)
 block(m,"UpperTorso","Corda rubra",red,0,120,0,127,9,75)
 for x=-53,53,8 do block(m,"UpperTorso","Trança cinto",if x%16==3 then blood else "bf5150",x,120,39,8,7,4,0,0,34) end
 block(m,"Clothing","Saia em camadas",whiteShade,0,105,8,124,35,67)
 block(m,"Clothing","Pano dianteiro",white,0,100,42,116,35,7,-12,0,0)
 block(m,"Clothing","Barra","b9bdb4",0,83,47,115,5,5)
 block(m,"Clothing","Corda pendente",red,-12,81,45,8,61,5,8,0,17)
 block(m,"Clothing","Corda pendente",blood,9,76,42,8,64,5,-17,0,-15)
 for _,sg in ipairs({-1,1}) do
  local side=if sg==1 then "Left" else "Right"
  block(m,side.."UpperArm","Músculo superior",skin,sg*83,200,0,57,44,55,0,0,sg*4)
  block(m,side.."UpperArm","Sombra muscular",shade,sg*83,189,27,38,14,3,0,0,sg*10)
  block(m,side.."UpperArm","Braçadeira marfim",white,sg*82,174,0,56,23,58)
  block(m,side.."UpperArm","Arremate",whiteShade,sg*82,185,0,57,5,59)
  for zz=-15,15,15 do block(m,side.."UpperArm","Marca vermelha",red,sg*111,174,zz,3,17,8) end
  block(m,side.."LowerArm","Atadura",whiteShade,sg*82,139,0,50,32,51)
  for ii=0,3 do block(m,side.."LowerArm","Atadura clara",white,sg*82,127+ii*8,0,52,6,53,0,0,sg*3) end
  block(m,side.."UpperLeg","Saia lateral",whiteShade,sg*31,94,0,57,22,62)
  block(m,side.."LowerLeg","Perneira",white,sg*30,43,0,55,36,57)
  block(m,side.."LowerLeg","Faixa vertical",red,sg*30,42,30,16,28,3)
  block(m,side.."LowerLeg","Faixa sombra",blood,sg*30+7,42,31,3,28,3)
  block(m,side.."Foot","Dedos",skin,sg*30,12,36,45,12,18)
  block(m,side.."Foot","Tira",navy,sg*30,17,28,52,8,12,-18,0,0)
 end
 -- Bandana branca, metal fosco and faceted swept hair in four ivory tones.
 block(m,"Head","Bandana",whiteShade,0,291,0,94,21,84)
 block(m,"Head","Bandana dobra",white,0,297,0,95,13,85)
 block(m,"Head","Placa frontal","929a9b",0,293,45,70,19,6)
 block(m,"Head","Placa luz","c6c9c0",0,295,48,62,13,2)
 for _,sg in ipairs({-1,1}) do rod(m,"Head","Rebite",navy,sg*26,294,49,4,2,0) end
 -- Physical rigid dark glasses, not eyes; thin frame and temple arms.
 block(m,"Head","Armação",navy,0,266,42,87,21,6)
 block(m,"Head","Ponte","6b7177",0,269,47,10,5,3)
 for _,sg in ipairs({-1,1}) do
  block(m,"Head","Lente fumê","171d29",sg*23,266,47,38,16,3)
  block(m,"Head","Reflexo lente","505861",sg*23-6,270,49,16,2,1,0,0,-8)
  block(m,"Head","Haste óculos",navy,sg*43,267,18,4,5,50)
 end
 block(m,"Hair","Raiz",whiteShade,0,301,-12,96,23,68)
 block(m,"Hair","Nuca","b6b6a0",0,267,-40,86,51,16)
 for i=-3,3 do
  local x=i*14;local c=if i%2==0 then "e5ddc1" else "c6c4ad"
  wedge(m,"Hair","Mecha longa",c,x,314-1.4*math.abs(i),-11,22,35,54,-18,0,i*10)
  wedge(m,"Hair","Mecha luz",if i%2==0 then "f0e9d5" else "d4d1bb",x+3,322-1.4*math.abs(i),-20,9,20,34,-18,0,i*10)
  wedge(m,"Hair","Mecha nuca","9c9c8a",x,283,-49,18,42,20,18,0,i*8)
 end
 -- Two long scarf ribbons, separate joints from head for delayed follow-through.
 block(m,"Accessories","Lenço",white,0,228,0,104,25,83)
 block(m,"Accessories","Lenço dobra",whiteShade,0,221,40,91,8,10)
 local longRibbon={{37,229,-37},{48,241,-60},{59,254,-89},{63,266,-120},{56,270,-148},{42,260,-172}}
 local shortRibbon={{-37,229,-37},{-43,215,-60},{-53,199,-85},{-58,182,-106}}
 for i=1,#longRibbon-1 do
  local a,b=longRibbon[i],longRibbon[i+1]
  line(m,"Cape","Lenço comprido",if i%2==0 then whiteShade else white,a,b,28-i*2,6)
  line(m,"Cape","Lenço debrum","e9e5d4",{a[1]-12+i,a[2],a[3]},{b[1]-12+i,b[2],b[3]},3.3,7)
 end
 for i=1,#shortRibbon-1 do
  local a,b=shortRibbon[i],shortRibbon[i+1]
  line(m,"Cape","Lenço curto",if i%2==0 then whiteShade else white,a,b,24-i*3,5)
 end
 m.a.CapePivot={0,229,-39}
 -- Seven sword scabbards diagonally arrayed fan behind shoulders. Red wrapped
 -- pommels and brass guards stand out individually, angled to avoid clipping.
 for i=1,7 do
  local x=(i-4)*15
  local tilt=(i-4)*10
  local z=-45-math.abs(i-4)*4
  local y=163+math.abs(i-4)*6
  block(m,"Bag","Bainha espada",navyShade,x,y,z,12,116,13,0,0,tilt)
  block(m,"Bag","Bainha borda","55515a",x+4,y,z-7,3,109,2,0,0,tilt)
  local hx=x-math.sin(math.rad(tilt))*71;local hy=y+math.cos(math.rad(tilt))*71
  block(m,"Bag","Guarda espada","aa855c",hx,hy,z,23,6,20,0,0,tilt)
  block(m,"Bag","Empunhadura",blood,hx-math.sin(math.rad(tilt))*15,hy+math.cos(math.rad(tilt))*15,z,11,30,12,0,0,tilt)
  for k=1,4 do
   local off=(k-2)*6
   block(m,"Bag","Trança empunhadura","bf7971",hx-math.sin(math.rad(tilt))*(15+off),hy+math.cos(math.rad(tilt))*(15+off),z-7,9,2.8,2,0,0,tilt+30)
  end
 end
 -- Two drawn short blades hang beside wrists in idle, their grips align
 -- with actual hand sockets and rotate with the arms during breakdance.
 for _,sg in ipairs({-1,1}) do
  local side=if sg==1 then "Left" else "Right"
  block(m,side.."Weapon","Empunhadura",blood,sg*82,111,11,10,29,11,90,0,0)
  block(m,side.."Weapon","Guarda aço","b69b69",sg*82,111,26,21,6,6)
  block(m,side.."Weapon","Lâmina",steel,sg*82,111,62,13,5,70)
  block(m,side.."Weapon","Gume","e0ddd0",sg*82+sg*7,111,62,2,4,67)
  wedge(m,side.."Weapon","Ponta lâmina","d7d4c7",sg*82,111,100,13,5,15,0,180,0)
 end
end
return out
