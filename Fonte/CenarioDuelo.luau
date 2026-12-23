--!strict
-- Estádio de duelo original. Cenografia 100% local e estática.
-- Não grava Lighting, Workspace do mapa, câmera, colisões, regras ou assets externos.
local S={}
local V,cf=Vector3.new,CFrame.new
local rgb=Color3.fromRGB
local tau=2*math.pi
type Context={root:Folder,origin:Vector3,lite:boolean,parts:number}
local ink=rgb(13,22,42)
local navy=rgb(24,38,62)
local steel=rgb(36,57,81)
local stage=rgb(33,52,73)
local inset=rgb(24,43,65)
local teal=rgb(75,222,212)
local tealDim=rgb(60,141,157)
local gold=rgb(203,160,94)
local darkGold=rgb(111,92,82)
local crowd={rgb(39,64,85),rgb(52,79,99),rgb(64,94,112),rgb(32,55,77),rgb(71,100,123)}
local function part(c:Context,parent:Instance,name:string,size:Vector3,at:CFrame,col:Color3,mat:Enum.Material?,shape:Enum.PartType?):Part
 local p=Instance.new("Part")
 p.Name=name;p.Size=size;p.CFrame=at+c.origin;p.Color=col
 p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
 p.Material=mat or Enum.Material.SmoothPlastic
 if shape then p.Shape=shape end
 p:SetAttribute("CenarioDuelo",true);p.Parent=parent;c.parts+=1
 return p
end
local function group(c:Context,name:string):Folder
 local f=Instance.new("Folder");f.Name=name;f.Parent=c.root;return f
end
local function panel(c:Context,parent:Instance,name:string,size:Vector3,pos:Vector3,col:Color3,mat:Enum.Material?):Part
 return part(c,parent,name,size,cf(pos),col,mat)
end
local function segment(c:Context,parent:Instance,name:string,a:Vector3,b:Vector3,depth:number,height:number,col:Color3,mat:Enum.Material?,oversize:number?):Part
 local mid=(a+b)*.5
 return part(c,parent,name,V(depth,height,(b-a).Magnitude+(oversize or 0)),CFrame.lookAt(mid,b),col,mat)
end
local function oval(rx:number,rz:number,angle:number,y:number):Vector3
 return V(math.cos(angle)*rx,y,math.sin(angle)*rz)
end
local function ring(c:Context,parent:Instance,name:string,rx:number,rz:number,y:number,depth:number,height:number,col:Color3,mat:Enum.Material?,count:number)
 for i=0,count-1 do
  local a=oval(rx,rz,i*tau/count,y);local b=oval(rx,rz,(i+1)*tau/count,y)
  segment(c,parent,name,a,b,depth,height,col,mat,.07)
 end
end
local function line(c:Context,parent:Instance,name:string,a:Vector3,b:Vector3,width:number,col:Color3,mat:Enum.Material?)
 segment(c,parent,name,a,b,width,.045,col,mat)
end
local function signPanel(c:Context,parent:Instance)
 -- Letreiro original em painel físico; não reproduz símbolos de outras franquias.
 local screen=panel(c,parent,"Painel de campeonato",V(37,6.4,.45),V(0,13,-70.3),ink)
 panel(c,parent,"Moldura do painel",V(37.5,6.9,.30),V(0,13,-70.72),steel)
 panel(c,parent,"Friso superior do painel",V(37,.13,.22),V(0,16.23,-69.9),teal,Enum.Material.Neon)
 panel(c,parent,"Friso inferior do painel",V(37,.11,.22),V(0,9.78,-69.9),gold)
 local gui=Instance.new("SurfaceGui");gui.Name="Letreiro ACW";gui.Adornee=screen;gui.Face=Enum.NormalId.Back
 gui.Active=false;gui.AlwaysOnTop=false;gui.LightInfluence=0;gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
 gui.CanvasSize=Vector2.new(920,160);gui.Parent=screen
 local name=Instance.new("TextLabel");name.Name="Marca";name.Size=UDim2.fromScale(1,.62);name.Position=UDim2.fromScale(0,.07)
 name.BackgroundTransparency=1;name.Font=Enum.Font.GothamBlack;name.Text="ANIME CARD WARS";name.TextScaled=true
 name.TextColor3=rgb(245,236,216);name.TextStrokeColor3=ink;name.TextStrokeTransparency=.65;name.Parent=gui
 local sub=Instance.new("TextLabel");sub.Name="Arena";sub.Size=UDim2.fromScale(1,.23);sub.Position=UDim2.fromScale(0,.69)
 sub.BackgroundTransparency=1;sub.Font=Enum.Font.GothamBold;sub.Text="A R E N A   •   D U E L O";sub.TextScaled=true
 sub.TextColor3=rgb(130,229,227);sub.Parent=gui
end
local function floorSet(c:Context)
 local f=group(c,"Plataforma e infografia")
 -- Fundo amplo e contínuo; mesmo em tela vertical e quatro mundos
 -- a câmera olha para um piso escuro, não para a base verde do mapa.
 panel(c,f,"Piso contínuo isolado",V(1400,1.2,1400),V(0,-7.10,0),ink)
 panel(c,f,"Plataforma inferior",V(138,1.05,82),V(0,-6.22,0),navy)
 panel(c,f,"Plataforma principal",V(134,.18,78),V(0,-5.605,0),stage)
 -- Piso em painéis discretos. Não confundir com as casas jogáveis.
 for i=-3,3 do
  local x=i*17
  line(c,f,"Junta do piso",V(x,-5.486,-38),V(x,-5.486,38),.10,inset)
 end
 for i=-2,2 do
  local z=i*15
  line(c,f,"Junta do piso",V(-66,-5.486,z),V(66,-5.486,z),.10,inset)
 end
 -- Emblema original formado por losangos concêntricos e anéis partidos.
 -- O tabuleiro artesanal fica acima; o grafismo só aparece no entorno.
 ring(c,f,"Anel tático exterior",61,33,-5.465,.31,.045,tealDim,nil,20)
 ring(c,f,"Anel tático interior",57.5,30.1,-5.452,.11,.035,darkGold,nil,20)
 for _,side in ipairs({-1,1}) do
  for _,zsign in ipairs({-1,1}) do
   line(c,f,"Chanfrado de plataforma",V(side*51,-5.443,zsign*37),V(side*65,-5.443,zsign*26),.32,tealDim)
   line(c,f,"Linha luminosa",V(side*67,-5.44,zsign*12),V(side*67,-5.44,zsign*34),.22,teal,Enum.Material.Neon)
   local at=cf(side*60,-5.43,zsign*26)*CFrame.Angles(0,math.rad(45),0)
   part(c,f,"Selo de canto",V(2.7,.04,2.7),at,navy)
   part(c,f,"Núcleo do selo",V(1.15,.046,1.15),at,gold)
  end
 end
 -- Traços diagonais gráficos, deliberadamente pouco contrastados.
 for _,side in ipairs({-1,1}) do
  for i=1,3 do
   line(c,f,"Faixa gráfica",V(side*(68+i*3),-6.47,-44+i*6),V(side*(86+i*3),-6.47,-16+i*6),1.1,if i==1 then steel else navy)
  end
 end
end
-- Conjuntos gráficos próximos o suficiente para serem visíveis na
-- câmera estratégica, atrás e fora dos mundos. Sem copiar logos.
local function foregroundStyle(c:Context)
 local f=group(c,"Portais gráficos")
 for _,side in ipairs({-1,1}) do
  -- Sinalização em moldura de carta, no lado do duelista rival.
  local at=cf(side*36,-.3,-33)*CFrame.Angles(0,math.rad(-side*7),0)
  part(c,f,"Base de portal",V(9.2,1.3,4.2),at*cf(0,-2.8,0),ink)
  part(c,f,"Moldura chanfrada",V(8.5,7.1,.66),at*cf(0,1.3,0),steel)
  part(c,f,"Face de terminal",V(7.7,6.3,.30),at*cf(0,1.3,.47),navy)
  part(c,f,"Losango luminoso",V(2.75,2.75,.11),at*cf(0,1.46,.69)*CFrame.Angles(0,0,math.rad(45)),teal,Enum.Material.Neon)
  part(c,f,"Losango interno",V(2.02,2.02,.13),at*cf(0,1.46,.78)*CFrame.Angles(0,0,math.rad(45)),ink)
  part(c,f,"Insígnia dourada",V(.84,.84,.14),at*cf(0,1.46,.87)*CFrame.Angles(0,0,math.rad(45)),gold)
  if not c.lite then
   for _,x in ipairs({-1,1}) do
    part(c,f,"Coluna de luz",V(.16,3.86,.14),at*cf(x*3.45,1.25,.66),tealDim)
    part(c,f,"Corte gráfico",V(1.95,.13,.14),at*cf(x*2.55,-.68,.69)*CFrame.Angles(0,0,math.rad(x*22)),gold)
   end
   -- Percurso de luz no chão, em perspectiva, evita um fundo uniforme.
   line(c,f,"Trilha do portal",V(side*36,-5.42,-26),V(side*52,-5.42,-11),.34,teal,Enum.Material.Neon)
  end
 end
end
local function stadium(c:Context)
 local f=group(c,"Anéis e arquibancada")
 local sectors=if c.lite then 12 else 16
 -- A frente da arena tem a mesma altura baixa que as laterais. A câmera
 -- estratégica passa MUITO acima dos anéis; cinematográficas operam dentro.
 for i=0,sectors-1 do
  local a0,a1=i*tau/sectors,(i+1)*tau/sectors
  local mid=(a0+a1)*.5
  local function band(name:string,rx:number,rz:number,y:number,d:number,h:number,col:Color3,mat:Enum.Material?)
   return segment(c,f,name,oval(rx,rz,a0,y),oval(rx,rz,a1,y),d,h,col,mat,.2)
  end
  band("Base da arquibancada",87,60,-3,6,6,navy)
  band("Painel inclinado da arquibancada",91,63,2.2,3.6,4.6,steel)
  band("Fenda luminosa",87.8,60.2,.5,.16,.18,teal,Enum.Material.Neon)
  band("Patamar inferior",94,66,4.6,5.7,.6,inset)
  band("Segundo patamar",98,70,7.0,5.7,3.0,navy)
  band("Filete superior",96.3,68.0,8.65,.18,.17,tealDim)
  band("Mural externo",105,76,8.6,2.1,9.2,navy)
  band("Trilho superior",104,75,13.35,1,.45,steel)
  if i%2==0 then
   local p=oval(103,74,mid,8.3)
   local radial=V(math.cos(mid),0,math.sin(mid))
   local inward=CFrame.lookAt(p,p-radial)
   part(c,f,"Pilar angular",V(2.5,11.5,2),inward,steel)
   part(c,f,"Faixa vertical",V(.25,8,.15),inward*cf(0,0,-1.15),tealDim)
  end

 end
 -- Bancada de plateia inferior, recuada da mesa (z < -40).
 -- Aparece no enquadramento estratégico sem interferir no rival sentado.
 for _,side in ipairs({-1,1}) do
  panel(c,f,"Tribuna inferior",V(45,3.4,4.8),V(side*35,-3.8,-45),steel)
  panel(c,f,"Faixa da tribuna",V(45,.20,.16),V(side*35,-2.18,-42.48),tealDim)
  if not c.lite then
   for j=1,14 do
    local x=side*(15.5+j*2.7)
    local tint=crowd[(j+(if side>0 then 2 else 0))%#crowd+1]
    local body=V(x,-1.20,-45)
    part(c,f,"Silhueta do público",V(1.85,1.60,.80),cf(body),tint)
    part(c,f,"Cabeça do público",V(1.03,1.03,1.03),cf(body+V(0,1.2,0)),tint,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
   end
  end
 end
 signPanel(c,f)
 -- Vigas e paredes distantes enquadram a arena mesmo com a câmera elevada.
 -- Quatro paredes enormes no volume local, sem luz/sombra sobre a mesa.
 local sky=group(c,"Horizonte fechado")
 local wall=rgb(21,32,54)
 panel(c,sky,"Parede de horizonte norte",V(1420,330,3),V(0,145,-700),wall)
 panel(c,sky,"Parede de horizonte sul",V(1420,330,3),V(0,145,700),wall)
 panel(c,sky,"Parede de horizonte leste",V(3,330,1420),V(700,145,0),wall)
 panel(c,sky,"Parede de horizonte oeste",V(3,330,1420),V(-700,145,0),wall)
 panel(c,sky,"Teto de fundo",V(1420,2,1420),V(0,310,0),wall)
 -- Tailored distant light band: upper tier reads as a stylized stadium,
 -- not as a blank wall, in close-to-ground combat shots.
 local outer=group(c,"Galeria distante")
 local n=if c.lite then 8 else 12
 for i=0,n-1 do
  local a0,a1=i*tau/n,(i+1)*tau/n
  local function far(name:string,rx:number,rz:number,y:number,d:number,h:number,col:Color3,mat:Enum.Material?)
   segment(c,outer,name,oval(rx,rz,a0,y),oval(rx,rz,a1,y),d,h,col,mat,.3)
  end
  far("Galeria escura",143,117,11,4,12,ink)
  far("Costura da galeria",142,116,16.9,.35,.20,tealDim)
  far("Viga da galeria",148,122,23,2.2,2.6,steel)
 end
end
function S.build(parent:Instance,origin:Vector3,lite:boolean):Folder
 local root=Instance.new("Folder");root.Name="CenarioDueloV142";root.Parent=parent
 local c:Context={root=root,origin=origin,lite=lite,parts=0}
 floorSet(c);stadium(c);foregroundStyle(c)
 root:SetAttribute("Pecas",c.parts);root:SetAttribute("Reduzido",lite)
 return root
end
return S
