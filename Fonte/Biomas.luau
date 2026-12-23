--!strict
-- v139: relevo esculpido, materiais nativos e detalhes periféricos.
-- Toda decoração é visual; o corredor e as seis zonas de tropa ficam livres.
local Modelos=require(script.Parent.ModelosBiomas)
local Layout=require(script.Parent.CatalogoBiomas) :: any
local Tween=game:GetService("TweenService")
local V,cf,rgb=Vector3.new,CFrame.new,Color3.fromRGB
local P=require(script.Parent.PosicoesArena)
local B={colors={rgb(185,138,74),rgb(88,137,70),rgb(73,52,56),rgb(62,67,98),rgb(60,112,81),rgb(137,178,201),rgb(124,169,204),rgb(100,113,134)}}
local accents={rgb(235,184,105),rgb(145,188,97),rgb(169,91,73),rgb(115,112,163),rgb(109,165,130),rgb(188,221,233),rgb(191,222,230),rgb(156,169,188)}
local mats={Enum.Material.Sand,Enum.Material.Grass,Enum.Material.Slate,Enum.Material.Ground,Enum.Material.LeafyGrass,Enum.Material.Snow,Enum.Material.SmoothPlastic,Enum.Material.Slate}
function B.paint(floor:Part,world:number)
 floor.Color=B.colors[world];floor.Material=mats[world];floor.Transparency=0;floor.Reflectance=0
end
-- Faixa livre entre pad e margem. O objeto não acompanha a escala geral
-- da mesa (as miniaturas não duplicaram de escala).
local function metrics():(number,number,number,number)
 local outer=P.width*.5
 local inner=math.abs(P.x)+P.slotWidth*.5
 local strip=math.max(.8,outer-inner)
 local center=(outer+inner)*.5
 local sculpt=math.clamp(strip/3.04,.68,1.55)
 local gap=math.max(.10,P.x-P.slotWidth*.5)
 return center,sculpt,strip,gap
end
local function trim(parent:Instance,name:string,size:Vector3,at:CFrame,color:Color3,material:Enum.Material,patch:boolean?)
 local p:BasePart=if patch then Instance.new("WedgePart") else Instance.new("Part")
 p.Name=name;p.Size=size;p.CFrame=at;p.Color=color
 p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p:SetAttribute("Decoracao",true)
 p.Material=material;p.CastShadow=false;p.Parent=parent
 return p
end
function B.decorate(parent:Instance,world:number,side:number,reduced:boolean?)
 local sign=if side==1 then 1 else -1
 local folder=Instance.new("Folder");folder.Name="Bioma"..side;folder.Parent=parent
 local accent=accents[world]
 local color=B.colors[world]
 local lite=reduced==true
 local edgeX=P.width*.5-.38
 local center,sculpt,strip,gap=metrics()
 -- Margem estratificada: borda escura e filete de cor. Sem luz neon.
 for _,s in ipairs({-1,1}) do
  trim(folder,"Camada de borda",V(.22,.06,P.halfDepth-.30),cf(s*edgeX,P.top+.012,sign*P.halfDepth*.5),color:Lerp(rgb(25,32,42),.38),mats[world])
  trim(folder,"Filete de borda",V(.07,.045,P.halfDepth-.32),cf(s*(edgeX-.13),P.top+.05,sign*P.halfDepth*.5),accent,Enum.Material.SmoothPlastic)
 end
 trim(folder,"Camada de fundo",V(P.width-.7,.065,.22),cf(0,P.top+.018,sign*(P.halfDepth-.22)),color:Lerp(rgb(25,32,42),.35),mats[world])
 trim(folder,"Filete de fundo",V(P.width-.78,.045,.07),cf(0,P.top+.058,sign*(P.halfDepth-.37)),accent,Enum.Material.SmoothPlastic)
 -- Cada escultura recebe fragmentos orgânicos próximos à base;
 -- não há manchas grandes repetidas que pareçam posições adicionais.
 for _,d in ipairs(Layout[world]) do
  local centered=math.abs(d[2])<.01
  local x=if centered then 0 else (if d[2]<0 then -center else center)
  local z=sign*d[3]*(P.halfDepth/10.3)
  -- O corredor central só recebe pequenos detalhes abaixo da miniatura.
  local scale=if centered then math.min(.37,gap*.70)*math.min(d[4],.8) else d[4]*sculpt
  -- Copas laterais de largura controlada; rotações leves evitam
  -- ampliar a projeção dos objetos mais que o espaço disponível.
  local model=Modelos.make(folder,d[1],cf(x,P.top, z)*CFrame.Angles(0,math.rad(d[5]),0),scale,lite)
  if not centered then
   local green=world==2 or world==5
   for i=1,(if lite then 1 else 3) do
    local q=math.rad(d[5])+i*2.32
    local px=x+.39*strip*math.cos(q)
    local pz=z+sign*(.72+.20*i)*math.sin(q)
    local accentColor=if i==2 then color:Lerp(accent,.37) else color:Lerp(rgb(38,45,51),.27)
    local size=if green then V(.11,.25+.07*i,.22) else V(.22+.055*i,.11+.035*i,.25+.045*i)
    trim(folder,if green then "Folha rasteira" else "Fragmento de margem",size,cf(px,P.top+size.Y*.45,pz)*CFrame.Angles(0,q,.09*math.sin(i)),accentColor,mats[world],true)
   end
  end
  if d[1]=="Lava" then
   local hot=model:FindFirstChild("Lava quente",true)
   if hot and hot:IsA("BasePart") then Tween:Create(hot,TweenInfo.new(2.1,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Color=rgb(239,127,40)}):Play() end
  end
 end
end
return B
