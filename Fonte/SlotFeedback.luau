--!strict
-- Marcadores separados da hitbox e elevados acima do piso.
local F=require(script.Parent.Figuras)
local S={}
local V=Vector3.new;local cf=CFrame.new;local rgb=Color3.fromRGB
export type Marker={outer:Part,inner:Part,label:TextLabel,valid:boolean}
function S.make(pad:Part,name:string):Marker
 local folder=Instance.new("Folder");folder.Name="Indicador da posição";folder.Parent=pad
 local function disk(n:string,diam:number,y:number,c:Color3):Part
  local p=F.part(folder,n,V(.035,diam,diam),pad.CFrame*cf(0,y,0)*CFrame.Angles(0,0,math.pi/2),c,Enum.PartType.Cylinder)
  p.CastShadow=false;p.Transparency=1;return p
 end
 local outer=disk("Contorno",2.30,.19,rgb(50,68,62));local inner=disk("Centro",2.10,.223,rgb(224,239,190))
 local plate=F.part(folder,"Legenda",V(2.08,.02,2.08),pad.CFrame*cf(0,.256,0),rgb(0,0,0));plate.Transparency=1;plate.CastShadow=false
 local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Top;gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize;gui.CanvasSize=Vector2.new(180,180);gui.LightInfluence=0;gui.Active=false;gui.AlwaysOnTop=false;gui.Parent=plate
 local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1;label.Font=Enum.Font.GothamBlack;label.TextScaled=true;label.TextColor3=rgb(40,54,45);label.Text=name;label.Visible=false;label.Parent=gui
 return {outer=outer,inner=inner,label=label,valid=false}
end
function S.set(m:Marker,valid:boolean,occupied:boolean,tint:Color3)
 m.valid=valid;m.outer:SetAttribute("Disponivel",valid);m.label.Visible=valid
 if valid then
  m.outer.Size=V(.035,2.30,2.30);m.inner.Size=V(.035,2.10,2.10)
  m.outer.Color=rgb(49,72,57);m.inner.Color=rgb(221,245,176)
  m.outer.Transparency=.03;m.inner.Transparency=.12
 elseif occupied then m.outer.Transparency=1;m.inner.Transparency=1
 else
  m.outer.Size=V(.035,.75,.75);m.inner.Size=V(.035,.60,.60)
  m.outer.Color=tint:Lerp(rgb(30,40,42),.32);m.inner.Color=tint:Lerp(rgb(240,245,215),.24)
  m.outer.Transparency=.62;m.inner.Transparency=.72
 end
end
function S.hover(m:Marker,on:boolean)
 if m.valid then m.inner.Color=if on then rgb(255,238,169) else rgb(221,245,176) end
end
return S
