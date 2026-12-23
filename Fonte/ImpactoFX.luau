--!strict
-- Complemento visual de alta energia, exclusivamente cliente.
-- Partículas nativas são emitidas uma vez por marcador; a geometria determinística
-- de Efeitos3D permanece visível mesmo com qualidade gráfica baixa.
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local UserInput=game:GetService("UserInputService")
local Audio=require(script.Parent.AudioVFX)
local Motion=require(script.Parent.Movimentos)
local C=require(script.Parent.Cinematica)
local F={}
local V,RGB=Vector3.new,Color3.fromRGB
local white=Color3.new(1,1,1)
local mobile=UserInput.TouchEnabled
type Theme={main:Color3,accent:Color3,dust:Color3,kind:string}
local function theme(key:string,kind:string):Theme
 if key=="TeuchiIchiraku" and kind=="support" then return {main=RGB(106,203,255),accent=RGB(231,247,255),dust=RGB(48,99,151),kind="shield"} end
 if key=="ShikamaruShippuden" and kind=="support" then return {main=RGB(102,77,160),accent=RGB(203,175,246),dust=RGB(49,44,82),kind="shadow"} end
 if kind=="support" then return {main=RGB(68,255,194),accent=RGB(169,255,244),dust=RGB(46,148,180),kind="heal"} end
 if key:sub(1,5)=="Gaara" or key=="Shukaku" or kind=="transform" then
  return {main=RGB(223,156,72),accent=RGB(255,223,149),dust=RGB(143,90,47),kind="sand"}
 elseif key:sub(1,4)=="Haku" then
  return {main=RGB(78,195,255),accent=RGB(219,255,255),dust=RGB(68,130,170),kind="ice"}
 elseif key:sub(1,7)=="Tsunade" then
  return {main=RGB(255,200,107),accent=RGB(218,255,242),dust=RGB(110,98,87),kind="rock"}
 elseif key=="NarutoBaryon" or kind=="banish" then
  return {main=RGB(252,58,50),accent=RGB(255,150,99),dust=RGB(104,30,58),kind="red"}
 elseif key=="NarutoKurama1" then
  return {main=RGB(255,183,32),accent=RGB(255,246,141),dust=RGB(177,106,27),kind="energy"}
 end
 return {main=RGB(63,173,255),accent=RGB(216,254,255),dust=RGB(85,112,146),kind="energy"}
end
export type Feedback={bloom:BloomEffect,tone:ColorCorrectionEffect}
function F.new(camera:Camera):Feedback
 local bloom=Instance.new("BloomEffect");bloom.Name="ACW_ImpactBloom";bloom.Intensity=0;bloom.Threshold=1.1;bloom.Size=26;bloom.Enabled=false;bloom.Parent=camera
 local tone=Instance.new("ColorCorrectionEffect");tone.Name="ACW_ImpactTone";tone.Enabled=false;tone.Parent=camera
 return {bloom=bloom,tone=tone}
end
function F.reset(f:Feedback)
 f.bloom.Enabled=false;f.bloom.Intensity=0
 f.tone.Enabled=false;f.tone.Brightness=0;f.tone.Contrast=0;f.tone.Saturation=0;f.tone.TintColor=white
end
function F.destroy(f:Feedback)
 f.bloom:Destroy();f.tone:Destroy()
end
function F.frame(f:Feedback,p:Motion.Timeline,key:string,kind:string,t:number,reduced:boolean)
 if reduced or t<0 or t>=p.duration then F.reset(f);return end
 local strength=0
 for _,at in ipairs(p.pulses) do
  local dt=t-at*p.contact
  -- Um único pico breve por marcador, sem alternar a tela inteira.
  local hit=C.ramp(dt,-.045,.025)*(1-C.ramp(dt,.025,.32))
  strength=math.max(strength,hit)
 end
 local s=theme(key,kind)
 local charge=C.ramp(t,0,p.prepare)*(1-C.ramp(t,p.contact-.10,p.contact+.05))
 f.bloom.Enabled=true;f.bloom.Intensity=(.16+.90*strength+.10*charge)*(if mobile then .65 else 1)
 f.bloom.Size=20+14*strength
 f.tone.Enabled=true;f.tone.Contrast=.025+.10*strength;f.tone.Saturation=.05+.12*strength
 f.tone.Brightness=.022*strength;f.tone.TintColor=white:Lerp(s.accent,.07*strength)
 -- Raikiri: uma única desaturação e claridade no contato; sem alternância
 -- estroboscópica nem luz em movimento reduzido.
 if key=="SasukeShippuden" and kind=="attack" then
  local dt=t-p.contact
  local flash=C.ramp(dt,-.065,0)*(1-C.ramp(dt,.045,.16))
  f.tone.Saturation=-.92*flash
  f.tone.Contrast=.045+.24*flash
  f.tone.Brightness=(if mobile then .14 else .24)*flash
  f.tone.TintColor=white
 end
end
local function emitter(parent:BasePart,name:string,color:Color3,other:Color3,dust:boolean,count:number,scale:number)
 local p=Instance.new("ParticleEmitter")
 p.Name=name;p.Enabled=false;p.Rate=0
 -- Texturas internas do Studio; se indisponíveis, os elementos 3D
 -- da coreografia continuam sendo desenhados.
 p.Texture=if dust then "rbxasset://textures/particles/smoke_main.dds" else "rbxasset://textures/particles/sparkles_main.dds"
 p.Color=ColorSequence.new(color,other)
 p.Size=if dust then NumberSequence.new({
  NumberSequenceKeypoint.new(0,.18*scale),NumberSequenceKeypoint.new(.3,.75*scale),NumberSequenceKeypoint.new(1,1.65*scale)
 }) else NumberSequence.new({
  NumberSequenceKeypoint.new(0,.34*scale),NumberSequenceKeypoint.new(.25,.21*scale),NumberSequenceKeypoint.new(1,0)
 })
 p.Transparency=if dust then NumberSequence.new({
  NumberSequenceKeypoint.new(0,.45),NumberSequenceKeypoint.new(.25,.18),NumberSequenceKeypoint.new(1,1)
 }) else NumberSequence.new({
  NumberSequenceKeypoint.new(0,.05),NumberSequenceKeypoint.new(.35,.12),NumberSequenceKeypoint.new(1,1)
 })
 p.Lifetime=if dust then NumberRange.new(.48,.78) else NumberRange.new(.23,.53)
 p.Speed=if dust then NumberRange.new(3*scale,7*scale) else NumberRange.new(9*scale,19*scale)
 p.Drag=if dust then 3.5 else 1.9
 p.Acceleration=if dust then V(0,2.1,0) else V(0,-14,0)
 p.SpreadAngle=Vector2.new(180,160);p.EmissionDirection=Enum.NormalId.Top
 p.Rotation=NumberRange.new(0,360);p.RotSpeed=if dust then NumberRange.new(-85,85) else NumberRange.new(-180,180)
 p.LightEmission=if dust then .04 else .88;p.LightInfluence=if dust then .6 else 0
 p.Orientation=if dust then Enum.ParticleOrientation.FacingCamera else Enum.ParticleOrientation.VelocityParallel
 p.Parent=parent
 p:Emit(math.max(1,math.floor(count*(if mobile then .54 else 1))))
end
function F.emit(parent:Instance,key:string,kind:string,pos:Vector3,strong:boolean)
 if not parent.Parent then return end
 local s=theme(key,kind);local scale=if strong then 1.15 else .70
 local anchor=Instance.new("Part")
 anchor.Name="Impacto · partículas";anchor.Size=V(.10,.10,.10);anchor.Transparency=1;anchor.CastShadow=false
 anchor.Anchored=true;anchor.CanCollide=false;anchor.CanTouch=false;anchor.CanQuery=false;anchor.CFrame=CFrame.new(pos);anchor.Parent=parent
 local light=Instance.new("PointLight")
 light.Color=s.main;light.Range=if mobile then 7 else 10*scale;light.Brightness=if strong then 3.1 else 1.7;light.Shadows=false;light.Parent=anchor
 Tween:Create(light,TweenInfo.new(.30,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Brightness=0,Range=1}):Play()
 if s.kind=="sand" or s.kind=="rock" then
  emitter(anchor,"Nuvem de poeira",s.dust,s.accent,true,if strong then 42 else 23,scale)
  emitter(anchor,"Partículas minerais",s.main,s.dust,false,if strong then 29 else 12,scale)
 elseif s.kind=="heal" then
  emitter(anchor,"Fluxo de cura",s.accent,s.main,false,42,.72)
 else
  emitter(anchor,"Faíscas do contato",s.accent,s.main,false,if strong then 58 else 24,scale)
  emitter(anchor,"Vapor residual",s.main,s.dust,true,if strong then 18 else 9,scale*.65)
 end
 Debris:AddItem(anchor,1.1)
 if not strong then Audio.play(if s.kind=="sand" then "areia" elseif s.kind=="ice" then "gelo" else "chakra") end
end
return F
