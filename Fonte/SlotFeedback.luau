--!strict
local F=require(script.Parent.Figuras)
local P=require(script.Parent.PosicoesArena)
local M=require(script.Parent.Marcadores)
local S={}
local touch=game:GetService("UserInputService").TouchEnabled==true
local badgeWidth,badgeHeight=if touch then 70 else 76,if touch then 23 else 26
export type Marker={pad:Part,outer:Part,gui:SurfaceGui,stroke:UIStroke,glow:UIStroke,second:UIStroke,
 ticks:Frame,cross:Frame,clock:Frame,valid:boolean,hover:boolean,status:BillboardGui,badges:{[string]:TextLabel},effectCount:number,badgeScale:number}
local function layer(parent:Instance):Frame
 local f=Instance.new("Frame");f.Size=UDim2.fromScale(1,1);f.BackgroundTransparency=1;f.Parent=parent;return f
end
function S.make(pad:Part):Marker
 local folder=Instance.new("Folder");folder.Name="Indicador da posição";folder.Parent=pad
 local size=P.radius*2.47
 local part=F.part(folder,"Contorno",Vector3.new(size,.015,size),pad.CFrame*CFrame.new(0,P.ringY,0),Color3.new())
 part.Transparency=1;part.CastShadow=false
 local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Top;gui.CanvasSize=Vector2.new(256,256)
 gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize;gui.LightInfluence=0;gui.Active=false;gui.Enabled=false;gui.AlwaysOnTop=false;gui.Parent=part
 local glow=M.circle(gui,.80,17);glow.Transparency=.74
 local stroke=M.circle(gui,.80,5);local second=M.circle(gui,.68,5)
 local ticks=layer(gui)
 for i=1,8 do
  local a=math.pi*i/4;M.tick(ticks,.5+math.sin(a)*.45,.5-math.cos(a)*.45,45*i)
 end
 local cross=layer(gui)
 for _,a in ipairs({0,90}) do
  local bar=M.tick(cross,.5,.12,a);bar.Size=UDim2.fromScale(.05,.18);bar.BackgroundColor3=Color3.fromRGB(110,255,175)
 end
 local clock=layer(gui)
 -- Selos suspensos ao lado da miniatura, nunca no chão nem no
 -- centro do personagem. O deslocamento segue a câmera na horizontal.
 local status=Instance.new("BillboardGui")
 status.Name="Efeitos ativos";status.Adornee=pad;status.StudsOffset=Vector3.new(2.30,0,0);status.StudsOffsetWorldSpace=Vector3.new(0,2.0,0)
 status.Size=UDim2.fromOffset(badgeWidth,badgeHeight);status.LightInfluence=0
 status.MaxDistance=220;status.AlwaysOnTop=true;status.Active=false;status.Enabled=false;status.Parent=part
 local badges:{[string]:TextLabel}={}
 for i,kind in ipairs({"shield","buff","block"}) do
  local tint=if i==1 then Color3.fromRGB(93,206,255) elseif i==2 then Color3.fromRGB(133,245,160) else Color3.fromRGB(184,153,241)
  local label=Instance.new("TextLabel")
  label.Name=kind;label.Size=UDim2.new(1,-4,0,badgeHeight-4);label.AnchorPoint=Vector2.new(.5,0)
  label.Position=UDim2.new(.5,0,0,2);label.BackgroundColor3=Color3.fromRGB(19,26,38)
  label.BackgroundTransparency=.12;label.TextColor3=tint;label.TextScaled=true;label.Font=Enum.Font.GothamBold;label.TextStrokeTransparency=.55
  label.Visible=false;label.Active=false;label.Selectable=false;label.Parent=status
  local fit=Instance.new("UITextSizeConstraint");fit.MinTextSize=10;fit.MaxTextSize=if touch then 14 else 16;fit.Parent=label
  local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(.25,0);corner.Parent=label
  local edge=Instance.new("UIStroke");edge.Color=tint;edge.Transparency=.20;edge.Thickness=1.5;edge.Parent=label
  badges[kind]=label
 end
 return {pad=pad,outer=part,gui=gui,stroke=stroke,glow=glow,second=second,ticks=ticks,cross=cross,clock=clock,valid=false,hover=false,status=status,badges=badges,effectCount=0,badgeScale=1}
end
-- Na visão geral de três/quatro mundos, ocupa menos pixels sem perder contraste.
function S.layout(m:Marker,scale:number,force:boolean?)
 if not force and math.abs(m.badgeScale-scale)<.001 then return end
 m.badgeScale=scale
 local height=math.max(18,math.round(badgeHeight*scale))
 local width=math.max(50,math.round(badgeWidth*scale))
 local n=0
 for _,kind in ipairs({"shield","buff","block"}) do
  local label=m.badges[kind]
  label.Size=UDim2.new(1,-4,0,height-4)
  if label.Visible then label.Position=UDim2.new(.5,0,0,n*height+2);n+=1 end
 end
 m.status.Size=UDim2.fromOffset(width,math.max(1,n)*height)
end
function S.effects(m:Marker,shield:number,bonus:number,blocked:boolean)
 local texts:{[string]:string}={shield=if shield>0 then "ESC "..shield else "",buff=if bonus>0 then "+"..bonus.." ATK" else "",block=if blocked then "BLOQ" else ""}
 local n=0
 for _,kind in ipairs({"shield","buff","block"}) do
  local label=m.badges[kind];local value=texts[kind]
  label.Text=value;label.Visible=value~=""
  if label.Visible then n+=1 end
 end
 m.effectCount=n;m.status.Enabled=n>0
 S.layout(m,m.badgeScale,true)
end
-- A cena pode ocultá-los durante inspeção/cinemática sem perder os dados.
function S.statusVisible(m:Marker,on:boolean)
 m.status.Enabled=on and m.effectCount>0
end
-- Prefere o tronco real, de forma que o indicador acompanhe a tropa.
-- Mesmo os rigs antigos que não têm tronco nomeado usam a referência do pad.
function S.bind(m:Marker,model:Model?)
 local best:BasePart?=nil;local score=0
 if model then
  for _,part in ipairs(model:GetDescendants()) do
   if part:IsA("BasePart") and part.Transparency<.95 and not part:GetAttribute("Auxiliar") then
    local joint=part:GetAttribute("AnimeJoint")
    if joint=="UpperTorso" or joint=="Torso" or part.Name=="Torso" or part.Name=="UpperTorso" or part.Name=="Túnica" then
     local n=part.Size.Magnitude;if n>score then best=part;score=n end
    end
   end
  end
 end
 local adornee=best or m.pad
 if m.status.Adornee~=adornee then m.status.Adornee=adornee end
 m.status.StudsOffsetWorldSpace=Vector3.new(0,if best then .12 else 2.0,0)
end
function S.set(m:Marker,valid:boolean,picked:boolean,heal:boolean,away:boolean,empty:boolean?)
 m.valid=valid;m.outer:SetAttribute("Origem",false);m.outer:SetAttribute("Disponivel",valid);m.outer:SetAttribute("Escolhido",picked and valid)
 -- Os aros de casas VAZIAS não podem desaparecer pela ordem de
 -- transparência das superfícies do cenário. O aro ocupado/origem
 -- permanece ocluído pelo boneco; nada muda na área de clique.
 m.gui.AlwaysOnTop=valid and empty==true and not away
 m.gui.Enabled=valid or away;m.clock.Visible=away
 if away and not m.clock:FindFirstChild("Tempo") then require(script.Parent.ArteHUD).draw(m.clock,"Tempo",.29,.29,.42,.42) end
 m.glow.Enabled=valid;m.stroke.Enabled=valid;m.second.Enabled=picked and valid
 m.stroke.Color=Color3.fromRGB(255,207,73);m.second.Color=Color3.fromRGB(255,207,73)
 m.ticks.Visible=picked and valid;m.cross.Visible=valid and heal
end
-- A origem usa um aro ciano distinto, sem se tornar alvo disponível.
function S.source(m:Marker,on:boolean)
 m.outer:SetAttribute("Origem",on)
 if on then
  m.gui.AlwaysOnTop=false
  m.gui.Enabled=true;m.glow.Enabled=true;m.stroke.Enabled=true;m.second.Enabled=true
  m.stroke.Color=Color3.fromRGB(116,222,255);m.second.Color=Color3.fromRGB(198,241,255);m.glow.Transparency=.42
 elseif not m.valid then
  m.gui.Enabled=m.clock.Visible;m.glow.Enabled=false;m.stroke.Enabled=false;m.second.Enabled=false
 end
end
function S.hover(m:Marker,on:boolean) m.hover=on end
function S.pulse(m:Marker,t:number,reduced:boolean)
 if m.valid then
  m.glow.Transparency=if m.hover then .43 elseif reduced then .67 else .68+.16*math.sin(t*2.2)
  m.stroke.Color=if m.hover then Color3.fromRGB(255,244,169) else Color3.fromRGB(255,207,73)
 end
end
return S
