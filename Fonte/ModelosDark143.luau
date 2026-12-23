--!strict
-- Novos originais nativos v143. Todas as medidas na unidade de OriginaisDados.
-- As formas são blocadas com camadas de tecido, placas, relevos e mechas
-- facetadas; o rosto permanece liso, como os demais humanoides do jogo.
type Row={any}
type Anchor={number}
type Data={nome:string,p:{Row},a:{[string]:Anchor}}
local data:{[string]:Data}={}
local function model(key:string,name:string,skin:string,cloth:string,shade:string,light:string,boots:string)
 local d:Data={nome=name,p={},a={}};data[key]=d
 local function P(j:string,n:string,c:string,x:number,y:number,z:number,w:number,h:number,depth:number,rx:number?,ry:number?,rz:number?,shape:number?,detail:number?)
  table.insert(d.p,{j,n,c,shape or 0,x,y,z,w,h,depth,rx or 0,ry or 0,rz or 0,detail or 0})
 end
 local function anchor(n:string,x:number,y:number,z:number) d.a[n]={x,y,z} end
 anchor("UpperTorsoPivot",0,126,0);anchor("TorsoPivot",0,126,0)
 anchor("LowerTorsoPivot",0,108,0);anchor("NeckPivot",0,218,0);anchor("HeadPivot",0,227,0)
 anchor("HairPivot",0,276,0);anchor("CapePivot",0,212,-31);anchor("ClothingPivot",0,127,0)
 anchor("AnimeFront",0,173,42);anchor("Front",0,173,42)
 P("LowerTorso","Quadril",shade,0,105,0,96,46,60)
 P("UpperTorso","Túnica",cloth,0,174,0,108,104,61)
 P("UpperTorso","Painel lateral D",shade,-47,173,0,13,98,62)
 P("UpperTorso","Painel lateral E",shade,47,173,0,13,98,62)
 P("UpperTorso","Costura dorsal",light,0,176,-31,3,87,2,0,0,0,0,1)
 P("Neck","Pescoço",skin,0,225,0,39,23,42)
 P("Head","Head",skin,0,263,0,83,72,74)
 P("Head","Maxilar sombra",skin,0,232,-1,78,10,71)
 for _,side in ipairs({"Right","Left"}) do
  local s=if side=="Right" then -1 else 1
  local x=s*79;local l=s*29
  anchor(side.."UpperArmPivot",x,209,0);anchor(side.."ShoulderPivot",x,209,0)
  anchor(side.."LowerArmPivot",x,167,0);anchor(side.."HandPivot",x,130,0);anchor(side.."Hand",x,115,5)
  anchor(side.."UpperLegPivot",l,107,0);anchor(side.."LowerLegPivot",l,59,0);anchor(side.."FootPivot",l,23,0)
  P(side.."UpperArm","Manga",cloth,x,188,0,52,44,56)
  P(side.."UpperArm","Vinco da manga",shade,x+s*26,185,0,3,33,42,0,0,0,0,1)
  P(side.."UpperArm","Bainha",light,x,167,0,53,5,57)
  P(side.."LowerArm","Antebraço",cloth,x,149,0,50,40,52)
  P(side.."LowerArm","Punho",shade,x,131,0,52,10,54)
  P(side.."LowerArm","Costura punho",light,x,135,27,39,2,2,0,0,0,0,1)
  P(side.."Hand","Mão",skin,x,117,2,46,24,48)
  P(side.."Hand","Polegar",skin,x-s*23,122,10,11,15,19)
  P(side.."UpperLeg","Calça",cloth,l,83,0,54,49,56)
  P(side.."UpperLeg","Costura lateral",shade,l+s*26,83,0,3,39,46,0,0,0,0,1)
  P(side.."LowerLeg","Calça inferior",cloth,l,43,0,51,41,50)
  P(side.."LowerLeg","Gola de perna",shade,l,29,0,53,9,53)
  P(side.."Foot","Sandália",boots,l,10,7,54,20,77)
  P(side.."Foot","Sola","17191f",l,3,8,55,6,80)
  P(side.."Foot","Dedos",skin,l,11,39,42,12,13)
  P(side.."Foot","Correia",shade,l,19,19,50,5,14)
  for k=0,3 do P(side.."Foot","Vinco do solado","303039",l,3,-15+k*17,55,7,2,0,0,0,0,1) end
 end
 return P
end
-- Mechas com fundação larga, seção facetada e vinco longitudinal. Não são
-- esferas: cada feixe converge para uma ponta em uma orientação própria.
-- Unidade anatômica do cabelo procedural. Cada trecho segue a direção
-- tridimensional da mecha; a ponta se sobrepõe à raiz, nunca fica suspensa.
local function lock(P:any,n:string,col:string,a:{number},b:{number},w:number,d:number,taper:boolean?)
 local x,y,z=b[1]-a[1],b[2]-a[2],b[3]-a[3]
 local len=math.sqrt(x*x+y*y+z*z)
 if len<.01 then return end
 local rz=math.deg(math.asin(math.clamp(-x/len,-1,1)))
 local rx=math.deg(math.atan2(z,y))
 P("Hair",n,col,(a[1]+b[1])*.5,(a[2]+b[2])*.5,(a[3]+b[3])*.5,w,len+3,d,rx,0,rz,if taper then 3 else 0)
end
local function hair(P:any,palette:{string},style:string)
 local base,shade,mid,shine=palette[1],palette[2],palette[3],palette[4]
 -- Calota de contingência com os quatro cantos cobrindo realmente a cabeça 83×74.
 -- Faixas de bisel convergem acima do crânio, ao contrário de blocos soltos.
 P("Hair","Calota interna",shade,0,293,-1,88,16,80)
 P("Hair","Coroa abaulada",base,0,303,-1,86,10,77)
 P("Hair","Coroa superior",mid,0,309,-2,72,8,63)
 P("Hair","Topo angular",base,0,313,-6,55,5,51)
 P("Hair","Chanfro frontal",base,0,308,29,79,10,20,0,180,0,3)
 P("Hair","Chanfro traseiro",base,0,308,-29,79,10,20,0,0,0,3)
 for _,sg in ipairs({-1,1}) do
  P("Hair","Chanfro lateral",mid,sg*38,307,-1,70,11,18,0,sg*90,0,3)
  P("Hair","Têmpora envolvente",shade,sg*40,269,0,12,63,76)
 end
 P("Hair","Nuca encaixada",base,0,270,-38,87,65,27)
 local depth=if style=="madara" then 34 else 27
 local bottom=if style=="orochimaru" then 175 elseif style=="madara" then 132 else 122
 P("Hair","Volume posterior alto",shade,0,241,-46,86,70,depth,-5,0,0)
 P("Hair","Volume posterior inferior",base,0,(216+bottom)*.5,-52,if style=="madara" then 88 else 77,216-bottom,depth,-5,0,0)
 for _,sg in ipairs({-1,1}) do
  for i=1,5 do
   local x=sg*(5+i*7)
   local targetX=if style=="madara" then sg*(17+i*8) else x+sg*2
   local low=bottom+(if style=="madara" then i*8+(i%2)*6 elseif style=="orochimaru" then i*4 else i*2+(i%2)*5)
   local root={x*.75,299,-24}
   local shoulder={x,260,-49}
   local middle={targetX*.95,low+(299-low)*.42,-67+(i%2)*4}
   local tip={targetX,low,-61+(i%2)*5}
   lock(P,"Raiz penteada "..i,base,root,shoulder,18,19)
   lock(P,"Mecha posterior "..i,if i%2==0 then mid else base,shoulder,middle,20,18)
   lock(P,"Extremidade posterior "..i,if i%3==0 then shine else base,middle,tip,17,14,true)
  end
  if style=="orochimaru" or style=="hashirama" then
   for j=1,3 do
    local low=if style=="orochimaru" then 180+j*5 else 191+j*6
    local z=if style=="orochimaru" then 53-j*8 else 35-j*10
    local root={sg*(19+j*6),303,math.min(37,z)}
    local side={sg*(40+j*2),265,z+4}
    local midPt={sg*(46+j),low+29,if style=="orochimaru" then z+1 else z-2}
    lock(P,"Cabelo lateral raiz "..j,if j%2==0 then mid else base,root,side,17,19)
    lock(P,"Cortina lateral "..j,base,side,midPt,16,16)
    lock(P,"Cortina ponta "..j,mid,midPt,{sg*(44+j),low,z-8},12,12,true)
   end
  else
   -- Perfil de Madara: grandes camadas diagonais apontam atrás do ombro,
   -- assimetria criada sem tufos verticais exagerados.
   for j=1,4 do
    local r={sg*(24+j*3),301-j*5,3-j*9}
    local m={sg*(40+j*3),269-j*10,-25-j*7}
    local endp={sg*(46+j*5),229-j*14,-43-j*2}
    lock(P,"Mecha diagonal raiz "..j,mid,r,m,21,20)
    lock(P,"Mecha diagonal ponta "..j,if j%2==0 then base else mid,m,endp,21,15,true)
   end
  end
 end
 if style=="madara" then
  for j=1,5 do
   local x=-32+j*12
   lock(P,"Coroa penteada "..j,if j%2==0 then mid else base,{x*.7,308,13-j*5},{x,320-j%2*4,-15-j*4},16,17)
   lock(P,"Coroa direção traseira "..j,base,{x,320-j%2*4,-15-j*4},{x+4,300-j*2,-37-j*4},19,13,true)
  end
  for j=1,5 do
   local x=-35+j*12
   local ex=x+18
   local low=292-j*10
   lock(P,"Franja dupla raiz "..j,if j%2==0 then mid else base,{x*.7,307,10},{x+8,289,38},19,16)
   lock(P,"Franja dupla ponta "..j,base,{x+8,289,38},{ex,low,38},16,13,true)
  end
 end
end
local function bandage(P:any,side:string,x:number,y:number,base:string)
 for j=0,4 do
  P(side.."LowerLeg","Bandagem "..j,if j%2==0 then base else "aeaa9d",x,y+j*5,0,53,4.6,53,0,0,if j%2==0 then 2 else -2)
  P(side.."LowerLeg","Linha da bandagem","ddcfb1",x,y+j*5+2,27,43,1.0,1,0,0,if j%2==0 then 2 else -2,0,1)
 end
end
local function armour(P:any,main:string,mid:string,shade:string,light:string,style:string)
 for _,s in ipairs({-1,1}) do
  -- Cada guarda de peito tem a borda lateral chanfrada e sombra real entre placas.
  for i=0,if style=="madara" then 2 else 3 do
   local y=if style=="madara" then 153+i*21 else 152+i*18
   P("UpperTorso","Placa torácica "..i,shade,s*26,y-2,33,51,19,9,0,s*4,0)
   P("UpperTorso","Lâmina torácica "..i,if i%2==0 then main else mid,s*26,y,38,49,if style=="madara" then 19 else 16,6,0,s*4,0)
   P("UpperTorso","Friso superior "..i,light,s*26,y+7,42,46,2.4,2,0,s*4,0,0,1)
   P("UpperTorso","Friso inferior "..i,shade,s*26,y-7,42,46,2.4,2,0,s*4,0,0,1)
   P("UpperTorso","Placa dorsal "..i,main,s*26,y,-33,51,17,8,0,s*-4,0)
   P("UpperTorso","Friso dorsal "..i,mid,s*26,y+7,-38,45,2.6,2,0,s*-4,0,0,1)
  end
  local side=if s<0 then "Right" else "Left"
  for j=0,if style=="madara" then 1 else 2 do
   local width=if style=="madara" then 31 else 35
   P(side.."Shoulder","Ombreira laminada "..j,shade,s*(67+j*7),215-j*13,0,width,17,60,0,0,s*(-10-j*6))
   P(side.."Shoulder","Escama de ombreira "..j,main,s*(69+j*7),218-j*13,0,width-3,12,62,0,0,s*(-10-j*6))
   P(side.."Shoulder","Nervura de ombreira "..j,light,s*(70+j*7),221-j*13,32,width-7,2,3,0,0,s*(-10-j*6),0,1)
  end
  for j=0,3 do
   P(side.."UpperLeg","Faixa de armadura "..j,shade,s*(49+j),118-j*19,0,31,23,63,0,0,s*(-5-j*3))
   P(side.."UpperLeg","Placa de quadril "..j,main,s*(52+j),119-j*19,0,28,18,64,0,0,s*(-5-j*3))
   P(side.."UpperLeg","Ressalto do quadril "..j,mid,s*(55+j),126-j*19,33,22,3,3,0,0,s*(-5-j*3),0,1)
  end
  for j=0,1 do
   P(side.."LowerArm","Braçadeira "..j,main,s*79,143+j*12,26,44,10,8)
   P(side.."LowerArm","Ressalto da braçadeira "..j,light,s*79,146+j*12,31,39,1.8,2,0,0,0,0,1)
  end
 end
 P("UpperTorso","Junção central da couraça",shade,0,177,43,8,74,4)
 P("UpperTorso","Gola anterior",shade,0,218,24,89,13,30)
 P("UpperTorso","Friso da gola",mid,0,222,37,86,4,3)
end
do
 local p=model("Hashirama","Hashirama • Senju","bb8c62","333c37","272c2b","4f5749","34342a")
 armour(p,"874536","aa5f46","542c27","bd8058","hashirama")
 hair(p,{"242427","131416","323336","47484b"},"hashirama")
 -- risca central, placa da Aldeia e cabelos que caem lateralmente,
 -- deixando exposta a frente lisa do rosto.
 p("UpperTorso","Borda lateral do peitoral","542c27",0,141,38,98,6,6)
 p("UpperTorso","Faixa interna do cinto","34352e",0,131,0,101,9,63)
 p("Head","Bandana", "262a27",0,286,0,86,16,78)
 p("Head","Placa metálica","b0b3a3",0,286,41,63,13,5)
 p("Head","Borda placa","e0d3ba",0,292,44,56,2,1,0,0,0,0,1)
 for _,s in ipairs({-1,1}) do
  p("Head","Rebite","4c524c",s*25,286,44,4,4,2,0,0,0,1)
  bandage(p,if s<0 then "Right" else "Left",s*29,26,"d3d0be")
 end
 -- Símbolo da Folha gravado geometricamente.
 for i=0,7 do
  local ang=i*math.pi/4
  p("Head","Gravação curva","3e4a3e",math.cos(ang)*5,286+math.sin(ang)*4,44,4,1.4,1,0,0,math.deg(ang+math.pi/2),0,1)
 end
 p("Head","Cauda da gravação","3e4a3e",6,287,44,8,1.4,1,0,0,-28,0,1)
end
do
 local p=model("MadaraUchiha","Madara • Uchiha","bc906d","29354e","202936","47536e","262a36")
 armour(p,"494754","636171","292936","777585","madara")
 hair(p,{"1c2029","11151b","252a35","373f49"},"madara")
 p("UpperTorso","Peitoral alto do clã","494754",0,211,35,95,15,11)
 p("UpperTorso","Friso largo no peito","777585",0,217,41,82,3,3)
 p("UpperTorso","Costura peitoral inferior","2a2b37",0,145,43,84,4,3)
 p("UpperTorso","Gola alta do clã","343c55",0,223,0,110,20,67)
 p("UpperTorso","Friso da gola","47536e",0,231,0,112,3,69)
 -- Comprimento das abas do casaco separado de cada perna.
 for _,s in ipairs({-1,1}) do
  local side=if s<0 then "Right" else "Left"
  p(side.."UpperLeg","Aba da guerra", "283249",s*29,76,-1,58,89,61,0,0,s*2)
  p(side.."UpperLeg","Aba tom médio","35425b",s*29,79,31,41,76,4,0,0,s*5,0,1)
  p(side.."UpperLeg","Bainha da aba","202936",s*29,34,0,60,5,62)
  p(side.."UpperLeg","Prega central da veste","222c40",s*17,78,34,10,77,5,0,0,s*3)
  p(side.."UpperLeg","Prega lateral da veste","47536e",s*48,73,30,5,68,5,0,0,-s*9)
  p(side.."UpperLeg","Pano posterior","303b52",s*30,74,-32,42,73,4,0,0,s*3)
  p(side.."UpperLeg","Vivo de bainha","4d586d",s*29,35,32,53,2,3)
  bandage(p,side,s*29,24,"d0c8b7")
 end
end
do
 local p=model("Orochimaru","Orochimaru • Clássico","cbb8a8","343643","252833","494c57","26292c")
 hair(p,{"1d2129","14171d","2b303a","3e4551"},"orochimaru")
 p("UpperTorso","Túnica de areia","bcb092",0,174,0,110,105,65)
 p("UpperTorso","Painel de frente","d2c4a5",0,174,34,88,96,5)
 p("UpperTorso","Painel lateral de túnica","93876e",-47,176,27,14,91,18)
 p("UpperTorso","Painel lateral de túnica","a89b80",47,176,27,14,91,18)
 p("UpperTorso","Cruzamento interno","393a44",-2,211,38,59,9,4,-2,0,24)
 p("UpperTorso","Gola V esquerda","d2c6a7",-15,214,40,38,6,3,0,0,-25)
 p("UpperTorso","Gola V direita","a99b7d",13,214,40,37,6,3,0,0,25)
 p("UpperTorso","Vinco de tecido D","9a8d74",-37,179,38,5,56,3,0,0,-4)
 p("UpperTorso","Vinco de tecido E","c6ba9d",38,172,38,6,60,3,0,0,4)
 p("UpperTorso","Gola em V","b5a687",0,222,0,114,11,67)
 p("UpperTorso","Costura da gola","e1d0aa",0,226,35,98,2,2,0,0,0,0,1)
 p("Clothing","Aba frontal da túnica","baad90",0,84,33,69,89,9)
 p("Clothing","Prega esquerda","d1c3a4",-17,89,39,13,78,4,0,0,-4,0,1)
 p("Clothing","Prega direita","96886e",18,83,38,14,83,5,0,0,3,0,1)
 p("Clothing","Bainha","a89a7b",0,40,34,70,5,10)
 p("Clothing","Aba dorsal","a69a80",0,82,-32,72,88,9)
 for _,s in ipairs({-1,1}) do
  local side=if s<0 then "Right" else "Left"
  p(side.."UpperArm","Manga curta de areia","bbae8f",s*79,201,0,55,27,59)
  p(side.."UpperArm","Bainha curta","ded0ae",s*79,188,0,57,4,61)
  bandage(p,side,s*29,25,"d0c5b3")
 end
 -- Obi roxo: segmentos cilíndricos unem pontos da trança espiralada.
 -- O eixo X do Cylinder segue a tangente de cada volta.
 local function rope(n:string,ca:string,a:{number},b:{number},r:number)
  local dx,dy,dz=b[1]-a[1],b[2]-a[2],b[3]-a[3]
  local len=math.sqrt(dx*dx+dy*dy+dz*dz)
  if len<.001 then return end
  p("LowerTorso",n,ca,(a[1]+b[1])*.5,(a[2]+b[2])*.5,(a[3]+b[3])*.5,len+2,r,r,0,math.deg(math.atan2(-dz,dx)),math.deg(math.asin(math.clamp(dy/len,-1,1))),2)
 end
 for strand=0,1 do
  local function pos(i:number):{number}
   local ang=i*2*math.pi/32
   local twist=ang*8+strand*math.pi
   return {math.sin(ang)*(59+4*math.cos(twist)),133+6*math.sin(twist),math.cos(ang)*(39+4*math.cos(twist))}
  end
  for i=0,31 do
   local col=if (i+strand)%4<2 then "79628e" else "685178"
   rope("Trança da faixa",col,pos(i),pos(i+1),13)
  end
 end
 p("LowerTorso","Nó central do obi","69517e",0,134,-48,29,25,22,0,0,-12,1)
 for _,s in ipairs({-1,1}) do
  local function loop(i:number):{number}
   local ang=i*2*math.pi/12
   return {s*(19+20*math.cos(ang)),135+16*math.sin(ang),-49-12*math.sin(ang)^2}
  end
  for j=0,11 do rope("Laçada da trança",if j%3==0 then "8e75a5" else "755d8b",loop(j),loop(j+1),12) end
  rope("Ponta da faixa","685178",{s*12,131,-53},{s*26,102,-61},14)
 end
end
return data
