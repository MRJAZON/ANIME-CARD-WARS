--!strict
local F=require(script.Parent.Figuras)
local P=require(script.Parent.PosicoesArena)
local M=require(script.Parent.Marcadores)
local S={}
export type Marker={outer:Part,gui:SurfaceGui,stroke:UIStroke,glow:UIStroke,second:UIStroke,
 ticks:Frame,cross:Frame,clock:Frame,valid:boolean,hover:boolean}
local function layer(parent:Instance):Frame
 local f=Instance.new("Frame");f.Size=UDim2.fromScale(1,1);f.BackgroundTransparency=1;f.Parent=parent;return f
end
function S.make(pad:Part):Marker
 local folder=Instance.new("Folder");folder.Name="Indicador da posição";folder.Parent=pad
 local size=P.radius*2.47
 local part=F.part(folder,"Contorno",Vector3.new(size,.015,size),pad.CFrame*CFrame.new(0,P.ringY,0),Color3.new())
 part.Transparency=1;part.CastShadow=false
 local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Top;gui.CanvasSize=Vector2.new(256,256)
 gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize;gui.LightInfluence=0;gui.Active=false;gui.Enabled=false;gui.Parent=part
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
 return {outer=part,gui=gui,stroke=stroke,glow=glow,second=second,ticks=ticks,cross=cross,clock=clock,valid=false,hover=false}
end
function S.set(m:Marker,valid:boolean,picked:boolean,heal:boolean,away:boolean)
 m.valid=valid;m.outer:SetAttribute("Disponivel",valid);m.outer:SetAttribute("Escolhido",picked and valid)
 m.gui.Enabled=valid or away;m.clock.Visible=away
 if away and not m.clock:FindFirstChild("Tempo") then require(script.Parent.ArteHUD).draw(m.clock,"Tempo",.29,.29,.42,.42) end
 m.glow.Enabled=valid;m.stroke.Enabled=valid;m.second.Enabled=picked and valid
 m.ticks.Visible=picked and valid;m.cross.Visible=valid and heal
end
function S.hover(m:Marker,on:boolean) m.hover=on end
function S.pulse(m:Marker,t:number,reduced:boolean)
 if m.valid then
  m.glow.Transparency=if m.hover then .43 elseif reduced then .67 else .68+.16*math.sin(t*2.2)
  m.stroke.Color=if m.hover then Color3.fromRGB(255,244,169) else Color3.fromRGB(255,207,73)
 end
end
return S
