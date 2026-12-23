--!strict
-- Um relógio compartilhado. A câmera é calculada em pose de referência, antes do idle.
local F=require(script.Parent.Figuras)
local E=require(script.Parent.EnquadramentoCamera)
local Anime=require(script.Parent.TropasAnime)
local Cards=require(script.Parent.CardCatalog).cards
local T=require(script.Parent.Tema)
local Run=game:GetService("RunService")
local touch=game:GetService("UserInputService").TouchEnabled
local FX=require(script.Parent.Efeitos3D)
local Hair=require(script.Parent.Cabelos)
local R={}
local callbacks:{[GuiObject]:(number)->()}={}
local connection:RBXScriptConnection?=nil
local elapsed=0
local function step(dt:number)
 elapsed+=dt
 if elapsed<1/(if touch then 20 else 30) then return end
 elapsed=0
 local now=os.clock()
 for area,callback in pairs(callbacks) do
  if not area.Parent then callbacks[area]=nil;continue end
  local p:Instance?=area;local visible=area.AbsoluteSize.X>=2 and area.AbsoluteSize.Y>=2
  while p and visible do
   if p:IsA("GuiObject") and not p.Visible then visible=false
   elseif p:IsA("ScreenGui") and not p.Enabled then visible=false
   elseif p:IsA("ScrollingFrame") then
    local dx=area.AbsolutePosition.X-p.AbsolutePosition.X
    local dy=area.AbsolutePosition.Y-p.AbsolutePosition.Y
    visible=dx<p.AbsoluteSize.X and dx+area.AbsoluteSize.X>0 and dy<p.AbsoluteSize.Y and dy+area.AbsoluteSize.Y>0
   end
   p=p.Parent
  end
  if visible then
   local ok,err=pcall(callback,now)
   if not ok then
    callbacks[area]=nil;area:SetAttribute("Diagnostico",tostring(err))
    warn("[ANIME] Retrato interrompido: "..tostring(err))
   end
  end
 end
 if not next(callbacks) and connection then connection:Disconnect();connection=nil end
end
function R.count():number
 local n=0;for _ in pairs(callbacks) do n+=1 end;return n
end
local function compose(rig:F.Rig)
 local a=rig.anime
 local dir=CFrame.Angles(0,math.rad(8),0):VectorToWorldSpace(if a then Anime.front(a) else rig.base.ZVector).Unit
 local pts=E.corners(rig.model)
 local top,bottom=-math.huge,math.huge
 for _,pt in ipairs(pts) do top=math.max(top,pt.Y);bottom=math.min(bottom,pt.Y) end
 local h=if #pts==0 then 2.6 else math.max(.01,top-bottom)
 if #pts==0 then top=h end
 -- Ignora armas distantes e caudas ao medir a cabeça. Não desloca a câmera com a respiração.
 local headTop=-math.huge;local chin=math.huge;local center=rig.base.Position
 for _,piece in ipairs(rig.model:GetDescendants()) do
  if not piece:IsA("BasePart") or piece.Transparency>=.95 then continue end
  local key=string.lower(tostring(piece:GetAttribute("AnimeJoint") or piece.Name))
  local isHead=key=="head" or key=="cabeça" or key=="cabeca"
  if isHead or key=="hair" or key=="cabelo" or key=="headband" or key=="mask" then
   local c=piece.CFrame;local dim=piece.Size
   local extent=if a then dim.Y else math.abs(c.RightVector.Y)*dim.X+math.abs(c.UpVector.Y)*dim.Y+math.abs(c.ZVector.Y)*dim.Z
   headTop=math.max(headTop,c.Position.Y+extent*.5)
   if isHead and (piece.Name=="Head" or chin==math.huge) and not (piece.Name=="Hair" or piece.Name=="Headband" or piece.Name=="Mask") then chin=math.min(chin,piece.CFrame.Position.Y-piece.Size.Y*.5);center=piece.CFrame.Position end
  end
 end
 if rig.model:GetAttribute("AnimePortraitFull")==true then
  center=rig.base.Position;headTop=top
 elseif chin<math.huge then top=headTop;h=math.min(h,math.max((top-chin)*2.9,top-rig.base.Position.Y)) end
 local creature=rig.family=="Gaara" and rig.model.Name=="FormaShukaku"
 -- Ajustes opcionais no Model fornecido. Uma criatura pode ter proporções próprias.
 local source=if rig.imported then rig.model:FindFirstChildWhichIsA("Model") or rig.model else rig.model
 local function setting(key:string,default:number,lo:number,hi:number):number
  local v=tonumber(source:GetAttribute(key))
  return if v and v==v then math.clamp(v,lo,hi) else default
 end
 local authored=source:GetAttribute("AnimeOriginal")~=nil
 local span=h*setting("AnimePortraitSpan",if creature then .81 elseif a then .693 else .63,.36,1.2)
 local focus=Vector3.new(center.X+setting("AnimePortraitX",0,-.4,.4)*h,top-span*setting("AnimePortraitFocus",.37,.24,.65),center.Z)
 return function(camera:Camera,size:Vector2)
  local aspect=math.max(.4,size.X/math.max(1,size.Y))
  local extent=span*math.max(1,(if authored then 1.13 else .68)/aspect)
  local distance=extent/(2*math.tan(math.rad(13)))+h*.066
  -- Uma janela estreita pede mais distância. Preserve a margem da cabeça.
  local center=if authored then focus-Vector3.yAxis*math.min(h*.055,(extent-span)*.29) else focus
  camera.FieldOfView=26;camera.CFrame=CFrame.lookAt(center+dir*distance,center)
 end
end
function R.fit(rig:F.Rig,camera:Camera,size:Vector2)
 if rig.missing then return end
 compose(rig)(camera,size)
end
-- O Highlight do mundo pode faltar em ViewportFrame. Uma cópia fosca atrás do busto
-- acompanha as peças, com uma única silhueta externa e sem traços entre membros.
function R.mount(parent:GuiObject,id:string,phase:number,clock:(()->number)?,showFX:(()->boolean)?):(boolean)->()
 local function viewport(layer:number):ViewportFrame
  local v=Instance.new("ViewportFrame");v.BackgroundTransparency=1;v.Size=UDim2.fromScale(1,1)
  v.BorderSizePixel=0;v.LightDirection=Vector3.new(-1,-.75,-1);v.ZIndex=layer;v.Parent=parent
  return v
 end
 local vp=viewport(2);vp.Ambient=Color3.fromRGB(176,195,222);vp.LightColor=Color3.fromRGB(255,241,215)
 local world=Instance.new("WorldModel");world.Parent=vp
 local fx=FX.new(world,8)
 local camera=Instance.new("Camera");camera.Parent=vp;vp.CurrentCamera=camera
 local edge=viewport(1);edge.AnchorPoint=Vector2.new(.5,.5);edge.Position=UDim2.fromScale(.5,.5);edge.Size=UDim2.fromScale(1.045,1.035)
 edge.Ambient=Color3.new();edge.LightColor=Color3.new();edge.ImageColor3=Color3.new();edge.CurrentCamera=camera
 local ink=Instance.new("WorldModel");ink.Parent=edge
 local copies:{[BasePart]:BasePart}={}
 local missing=Instance.new("TextLabel");missing.BackgroundColor3=T.noite;missing.BackgroundTransparency=.12
 missing.Position=UDim2.fromScale(.04,.34);missing.Size=UDim2.fromScale(.92,.33);missing.Font=T.corpo;missing.TextColor3=T.gelo
 missing.TextWrapped=true;missing.TextScaled=true;missing.Parent=parent
 local bound=Instance.new("UITextSizeConstraint");bound.MaxTextSize=16;bound.Parent=missing
 local focus:(Camera,Vector2)->()=function() end
 local rig:F.Rig?=nil;local size=Vector2.zero;local nextTry=0
 local function create()
  local c=Cards[id]
  if c.visual and not Anime.template(id) then
   missing.Visible=true;missing.Text=if Anime.loading(id) then "Carregando 3D" else "Modelo pendente"
   parent:SetAttribute("Diagnostico",Anime.diagnose(id));return
  end
  local instance=F.make(world,id,1,false)
  if instance.missing then instance.model:Destroy();missing.Visible=true;return end
  instance.model:SetAttribute("AnimeRetrato",id)
  rig=instance;missing.Visible=false;vp.Visible=true;edge.Visible=true
  F.pose(instance,CFrame.identity,0,0,0,0)
  focus=compose(instance)
  parent:SetAttribute("Diagnostico",Anime.diagnose(id))
  for _,part in ipairs(instance.model:GetDescendants()) do
   if part:IsA("BasePart") and part.Transparency<.95 and part.Archivable then
    local clone=part:Clone();clone:ClearAllChildren();clone.Color=Color3.new()
    clone.Material=Enum.Material.SmoothPlastic;clone.Parent=ink;copies[part]=clone
   end
  end
 end
 vp.Visible=false;edge.Visible=false
 local selected=false;local selectedAt=-100;local zoom=0
 local function tickPortrait(now:number)
  if rig and Hair.changed(rig.model) then
   rig.model:Destroy();rig=nil
   for _,p in pairs(copies) do p:Destroy() end
   table.clear(copies);size=Vector2.zero;nextTry=0
  end
  if not rig and now>=nextTry then
   create();nextTry=now+(if Anime.loading(id) then .2 else 2)
  end
  local r=rig;if not r then return end
  local current=vp.AbsoluteSize
  if current.X>1 and current.Y>1 and size~=current then
   if size.X==0 or math.abs(current.X/current.Y-size.X/size.Y)>.03 then focus(camera,current) end
   size=current
  end
  if clock then now=clock() end
  local age=now-selectedAt
  zoom+=((if selected then 1 else 0)-zoom)*.32
  vp.Ambient=Color3.fromRGB(176+zoom*33,195+zoom*30,222+zoom*24)
  camera.FieldOfView=26-zoom*1.08
  F.pose(r,CFrame.identity,now+phase,if selected then .2+.36*math.sin(math.pi*math.clamp(age/.42,0,1)) else 0,0,0)
  FX.begin(fx);if not showFX or showFX() then FX.ambient(fx,r,now+phase,true) end;FX.finish(fx)
  for part,copy in pairs(copies) do copy.CFrame=part.CFrame end
 end
 local ok,err=pcall(tickPortrait,os.clock())
 if not ok then
  missing.Visible=true;missing.Text="Falha no retrato";parent:SetAttribute("Diagnostico",tostring(err))
  warn("[ANIME] Falha no retrato: "..tostring(err))
  return function(_value:boolean) end
 end
 callbacks[parent]=tickPortrait
 if not connection then connection=Run.RenderStepped:Connect(step) end
 parent.Destroying:Connect(function() callbacks[parent]=nil;table.clear(copies) end)
 return function(value:boolean) if value and not selected then selectedAt=if clock then clock() else os.clock() end;selected=value end
end
return R
