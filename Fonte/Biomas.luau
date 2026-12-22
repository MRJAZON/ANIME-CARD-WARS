--!strict
-- O volume é a identidade do mundo. Nenhuma textura 2D é necessária.
local Modelos=require(script.Parent.ModelosBiomas)
local Layout=require(script.Parent.CatalogoBiomas) :: any
local Tween=game:GetService("TweenService")
local F=require(script.Parent.Figuras)
local V=Vector3.new;local cf=CFrame.new;local rgb=Color3.fromRGB
local P=require(script.Parent.PosicoesArena)
local B={colors={rgb(205,160,87),rgb(113,164,78),rgb(80,62,79),rgb(65,83,116),rgb(75,129,95),rgb(151,197,219),rgb(122,173,218),rgb(120,127,144)}}
local accents={rgb(244,201,118),rgb(170,218,112),rgb(182,105,103),rgb(139,135,202),rgb(122,197,154),rgb(193,232,248),rgb(182,221,249),rgb(177,184,201)}
function B.paint(floor:Part,world:number)
 floor.Color=B.colors[world];floor.Material=Enum.Material.SmoothPlastic;floor.Transparency=.15;floor.Reflectance=0
end
function B.decorate(parent:Instance,world:number,side:number)
 local sign=if side==1 then 1 else -1
 local folder=Instance.new("Folder");folder.Name="Bioma"..side;folder.Parent=parent
 -- Delimitação leve do holograma, não há iluminação Neon permanente nem arte no chão.
 local accent=accents[world]
 for _,x in ipairs({-5.63*P.scale,5.63*P.scale}) do
  local border=F.part(folder,"Contorno holográfico",V(.09,.045,P.halfDepth-.2*P.scale),cf(x,.255,sign*P.halfDepth*.5),accent)
  border.Transparency=.22;border.CastShadow=false;border:SetAttribute("Decoracao",true)
 end
 local edge=F.part(folder,"Contorno holográfico",V(11.25*P.scale,.045,.09),cf(0,.255,sign*(P.halfDepth-.13*P.scale)),accent);edge.Transparency=.22;edge.CastShadow=false
 -- Taludes baixos dão volume ao chão sem ocupar as seis zonas de tropa.
 for _,q in ipairs({{-4.6,3.4},{4.6,7.1}}) do
  local relief=F.part(folder,"Talude esculpido",V(1.82,.24,2.8)*P.scale,cf(q[1]*P.scale,.19,sign*q[2]*P.depthScale),B.colors[world]:Lerp(accent,.24),Enum.PartType.Ball)
  relief:SetAttribute("Decoracao",true);relief.Transparency=.08
 end
 for _,d in ipairs(Layout[world]) do
  local model=Modelos.make(folder,d[1],cf(d[2]*P.scale,P.top,sign*d[3]*P.depthScale)*CFrame.Angles(0,math.rad(d[5]),0),d[4]*P.scale)
  -- Somente a superfície de lava pulsa, sem deslocar o terreno ou criar loops por frame.
  if d[1]=="Lava" then
   local hot=model:FindFirstChild("Lava quente",true)
   if hot and hot:IsA("BasePart") then Tween:Create(hot,TweenInfo.new(2.1,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Color=rgb(239,127,40)}):Play() end
  end
 end
end
return B
