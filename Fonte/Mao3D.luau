--!strict
local F=require(script.Parent.Figuras)
local Anime=require(script.Parent.TropasAnime)
local Retrato=require(script.Parent.Retrato3D)
local UI=require(script.Parent.AnimeUI)
local C=require(script.Parent.CardCatalog).cards
local T=require(script.Parent.Types)
local Run=game:GetService("RunService")
local Worlds=require(script.Parent.Mundos)
local Input=game:GetService("UserInputService")
local GuiService=game:GetService("GuiService")
local Tween=game:GetService("TweenService")
local Hand={}
local function label(parent:Instance,x:number,y:number,w:number,h:number,msg:string):TextLabel
 local l=Instance.new("TextLabel");l.Position=UDim2.fromScale(x,y);l.Size=UDim2.fromScale(w,h)
 l.Font=Enum.Font.GothamBlack;l.TextColor3=Color3.fromRGB(255,245,218);l.TextScaled=true;l.BackgroundTransparency=1;l.Text=msg;l.Parent=parent
 local limit=Instance.new("UITextSizeConstraint");limit.MaxTextSize=22;limit.MinTextSize=7;limit.Parent=l
 return l
end
local function mount(parent:Frame,onSelect:(number,Vector2)->(),onFuse:((number,number)->())?,preview:((number,number)->(string?,string?))?)
 local sc=Instance.new("ScrollingFrame");sc.Name="Mão";sc.BackgroundTransparency=1;sc.BorderSizePixel=0
 sc.Size=UDim2.fromScale(1,1);sc.ScrollingDirection=Enum.ScrollingDirection.X;sc.ScrollBarThickness=5;sc.Parent=parent
 local slots:{[number]:{id:string,btn:TextButton,rig:F.Rig,scale:UIScale,stroke:UIStroke,hover:boolean,viewport:ViewportFrame,camera:Camera,viewSize:Vector2}}={}
 local cards:{string}={};local balance=0;local selected=0;local reference=false;local enabled=false
 local t=0;local last=0;local incoming=0
 local dragIndex=0;local start=Vector2.zero;local pointer:InputObject?=nil
 local ghost:Frame?=nil;local ghostTitle:TextLabel?=nil;local hovered=0;local valid=false
 local layer=Instance.new("Frame");layer.Name="Arraste";layer.Size=UDim2.fromScale(1,1);layer.BackgroundTransparency=1;layer.ZIndex=40;layer.Active=false
 local screen=parent:FindFirstAncestorWhichIsA("ScreenGui")
 layer.Parent=screen or parent
 local function coords(io:InputObject):Vector2
  local inset=GuiService:GetGuiInset()
  if io.UserInputType==Enum.UserInputType.Touch then return Vector2.new(io.Position.X,io.Position.Y) end
  local v=Input:GetMouseLocation()
  return if screen and screen:IsA("ScreenGui") and screen.IgnoreGuiInset then v else v-inset
 end
 local function inside(pos:Vector2,object:GuiObject):boolean
  local a,b=object.AbsolutePosition,object.AbsolutePosition+object.AbsoluteSize
  return pos.X>=a.X and pos.X<=b.X and pos.Y>=a.Y and pos.Y<=b.Y
 end
 local function stopDrag()
  if ghost then ghost:Destroy();ghost=nil end;ghostTitle=nil
  pointer=nil;dragIndex=0;hovered=0;valid=false;sc.ScrollingEnabled=true
 end
 local function beginDrag(i:number,io:InputObject)
  if not enabled or pointer or (io.UserInputType~=Enum.UserInputType.MouseButton1 and io.UserInputType~=Enum.UserInputType.Touch) then return end
  dragIndex=i;start=coords(io);pointer=io;sc.ScrollingEnabled=false
 end
 local function move(pos:Vector2)
  if dragIndex==0 then return end
  if not ghost and (pos-start).Magnitude<9 then return end
  if not ghost then
   local c=C[cards[dragIndex]];if not c then stopDrag();return end
   local b=UI.frame(layer,0,0,0,0,UI.roles[c.role] or UI.panel);b.ZIndex=41;b.AnchorPoint=Vector2.new(.5,.5);b.Size=UDim2.fromOffset(105,78);b.BackgroundTransparency=.12
   local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,8);corner.Parent=b
   local stroke=Instance.new("UIStroke");stroke.Color=Color3.fromRGB(245,224,167);stroke.Thickness=2;stroke.Parent=b
   local l=label(b,.05,.05,.90,.90,"T"..c.cost.." · "..c.name);l.ZIndex=42;l.TextWrapped=true;ghostTitle=l;ghost=b
  end
  local b=ghost;if b then b.Position=UDim2.fromOffset(pos.X-layer.AbsolutePosition.X,pos.Y-layer.AbsolutePosition.Y) end
  hovered=0;valid=false
  if inside(pos,sc) then
   for i,v in pairs(slots) do if i~=dragIndex and inside(pos,v.btn) then hovered=i;break end end
  end
  local result:string?=nil;local reason:string?=nil
  if hovered>0 and preview then result,reason=preview(dragIndex,hovered) end
  valid=result~=nil
  local title=ghostTitle;if title then title.Text=if result then "Evolução → T"..C[result].cost.."\n"..C[result].name elseif hovered>0 then (reason or "Incompatível") else C[cards[dragIndex]].name end
  -- Deslize próximo às bordas para acessar cartas fora da área visível.
  if inside(pos,sc) then
   local x=pos.X-sc.AbsolutePosition.X
   if x<28 then sc.CanvasPosition=Vector2.new(math.max(0,sc.CanvasPosition.X-14),0)
   elseif x>sc.AbsoluteSize.X-28 then sc.CanvasPosition=Vector2.new(math.min(math.max(0,sc.AbsoluteCanvasSize.X-sc.AbsoluteSize.X),sc.CanvasPosition.X+14),0) end
  end
 end
 local change=Input.InputChanged:Connect(function(io)
  local active=pointer;if not active then return end
  if io==active or (active.UserInputType==Enum.UserInputType.MouseButton1 and io.UserInputType==Enum.UserInputType.MouseMovement) then move(coords(io)) end
 end)
 local finish=Input.InputEnded:Connect(function(io)
  local active=pointer;if not active or (io~=active and not (active.UserInputType==Enum.UserInputType.MouseButton1 and io.UserInputType==Enum.UserInputType.MouseButton1)) then return end
  local i=dragIndex;local pos=coords(io);local wasDrag=ghost~=nil
  if wasDrag then move(pos) end
  local j=hovered;local fuse=valid and j>0 and wasDrag;local original=slots[i]
  if wasDrag and not fuse and original then
   local copy=ghost;if copy then ghost=nil;ghostTitle=nil;Tween:Create(copy,TweenInfo.new(.15),{Position=UDim2.fromOffset(original.btn.AbsolutePosition.X+original.btn.AbsoluteSize.X*.5-layer.AbsolutePosition.X,original.btn.AbsolutePosition.Y+original.btn.AbsoluteSize.Y*.5-layer.AbsolutePosition.Y),BackgroundTransparency=1}):Play();task.delay(.16,function() copy:Destroy() end) end
  end
  stopDrag()
  if not enabled then return end
  if fuse and onFuse then onFuse(i,j)
  elseif not wasDrag and original and inside(pos,original.btn) then onSelect(i,original.btn.AbsolutePosition+original.btn.AbsoluteSize*.5) end
 end)
 local cancel=Input.InputBegan:Connect(function(io) if io.KeyCode==Enum.KeyCode.Escape then stopDrag() end end)
 local function sync()
  local width,height=sc.AbsoluteSize.X,sc.AbsoluteSize.Y
  if width<1 or height<1 then return end
  local cw=math.clamp(math.floor(height*1.03),110,180)
  local step=cw+8
  local pad=math.max(5,(width-#cards*step)/2)
  sc.CanvasSize=UDim2.fromOffset(math.max(width,2*pad+#cards*step),0)
  if incoming>1 then
   sc.CanvasPosition=Vector2.new(math.max(0,2*pad+#cards*step-width),0)
  end
  local scroll=sc.CanvasPosition.X
  local first=math.max(1,1+math.floor((scroll-pad)/step))
  local tail=math.min(#cards,1+math.floor((scroll+width-pad)/step))
  for i,v in pairs(slots) do
   if i<first or i>tail or v.id~=cards[i] then v.btn:Destroy();slots[i]=nil end
  end
  for i=first,tail do
   local id=cards[i];local c=C[id];local v=slots[i]
   if not v then
    local b=Instance.new("TextButton");b.Name=c.name;b.Text="";b.AutoButtonColor=false;b.BackgroundColor3=UI.roles[c.role] or UI.panel
    b.BorderSizePixel=0;b.Parent=sc
    local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,9);corner.Parent=b
    local gradient=Instance.new("UIGradient");gradient.Rotation=75
    gradient.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(135,156,177));gradient.Parent=b
    local stroke=Instance.new("UIStroke");stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;stroke.Parent=b
    local vp=Instance.new("ViewportFrame");vp.Size=UDim2.fromScale(.94,.43);vp.Position=UDim2.fromScale(.03,.28)
    vp.BackgroundTransparency=.5;vp.BackgroundColor3=UI.bg;vp.BorderSizePixel=0;vp.Ambient=Color3.fromRGB(180,193,209)
    vp.LightColor=Color3.fromRGB(255,236,199);vp.LightDirection=Vector3.new(-1,-1,-1);vp.Parent=b
    local world=Instance.new("WorldModel");world.Parent=vp
    local rig=F.make(world,id,1,false)
    local camera=Instance.new("Camera");camera.FieldOfView=31
    camera.CFrame=CFrame.lookAt(Vector3.new(.9,1.68,4.8),Vector3.new(0,1.25,0))
    camera.Parent=vp;vp.CurrentCamera=camera
    if rig.anime then
     Retrato.fit(rig,camera,Vector2.new(160,100))
     local art=Anime.art(id)
     if art and not rig.anime.available then
      local im=Instance.new("ImageLabel");im.Size=UDim2.fromScale(.94,.43);im.Position=UDim2.fromScale(.03,.28);im.BackgroundTransparency=1;im.ScaleType=Enum.ScaleType.Fit;im.Image=art;im.Parent=b;vp.Visible=false
     elseif not rig.anime.available then
      local missing=label(b,.03,.30,.94,.37,"Modelo Naruto ausente");missing.TextWrapped=true;vp.Visible=false
     end
    end
    local badge=label(b,.025,.015,.28,.13,"T"..c.cost);badge.BackgroundColor3=Color3.fromRGB(31,34,68);badge.BackgroundTransparency=0
    label(b,.64,.015,.33,.13,"◆ "..c.cost)
    label(b,.025,.15,.95,.13,c.name)
    label(b,.025,.70,.95,.12,(c.category or c.role)..(if c.world then " · "..Worlds.names[c.world] else ""))
    local attack=label(b,.025,.83,.46,.16,"⚔ "..c.atk);attack.BackgroundColor3=Color3.fromRGB(142,51,58);attack.BackgroundTransparency=0
    local hp=label(b,.515,.83,.46,.16,"♥ "..c.pv);hp.BackgroundColor3=Color3.fromRGB(36,111,69);hp.BackgroundTransparency=0
    local scale=Instance.new("UIScale");scale.Parent=b
    if incoming>0 and i>=incoming then scale.Scale=.75 end
    v={id=id,btn=b,rig=rig,scale=scale,stroke=stroke,hover=false,viewport=vp,camera=camera,viewSize=Vector2.zero};slots[i]=v
    local offset=if incoming>0 and i>incoming-1 then .42 else 0
    b.Position=UDim2.new(0,pad+(i-1)*step,.10+offset,0)
    b.MouseEnter:Connect(function() local q=slots[i];if q then q.hover=true end end)
    b.MouseLeave:Connect(function() local q=slots[i];if q then q.hover=false end end)
    b.InputBegan:Connect(function(io) beginDrag(i,io) end)
   end
   local available=if reference then balance>0 else balance>=c.cost
   v.btn.BackgroundColor3=if available then UI.roles[c.role] or UI.panel else Color3.fromRGB(55,56,66)
   v.stroke.Color=if selected==i then Color3.fromRGB(255,215,102) elseif available then Color3.fromRGB(149,211,189) else UI.panel
   v.stroke.Thickness=if selected==i then 3 else 1
   if i==hovered and ghost then v.stroke.Color=if valid then Color3.fromRGB(137,239,172) else Color3.fromRGB(229,93,88);v.stroke.Thickness=3 end
   if i==dragIndex and ghost then v.stroke.Color=Color3.fromRGB(245,218,133);v.stroke.Thickness=3 end
   v.btn.Size=UDim2.new(0,cw,.80,0)
   local ypos=if selected==i then .035 elseif v.hover then .06 else .12
   v.btn.Position=v.btn.Position:Lerp(UDim2.new(0,pad+(i-1)*step,ypos,0),.38)
   v.scale.Scale+=( (if selected==i then 1.06 elseif v.hover then 1.025 else 1)-v.scale.Scale)*.36
   F.pose(v.rig,if v.rig.anime then CFrame.identity else CFrame.Angles(0,math.sin(t*.7+i)*.12,0),t+i*.35,if selected==i then .5 else 0,0,0)
   if v.rig.anime and v.rig.anime.available and v.viewport.Visible then
    local size=v.viewport.AbsoluteSize
    if size.X>1 and size.Y>1 and size~=v.viewSize then
     v.viewSize=size;Retrato.fit(v.rig,v.camera,size)
    end
   end
  end
  incoming=0
 end
 local conn=Run.RenderStepped:Connect(function(dt)
  last+=dt;t+=dt
  if last>=.05 then last=0;sync() end
 end)
 -- A combinação visual ocorre somente após a resposta positiva do servidor.
 local function evolve(i:number,j:number)
  local first,second=slots[i],slots[j]
  local mid=Vector2.new(layer.AbsoluteSize.X*.5,layer.AbsoluteSize.Y*.84)
  for _,v in pairs({first,second}) do
   if v then
    local c=C[v.id];local b=UI.frame(layer,0,0,0,0,UI.roles[c.role] or UI.panel);b.ZIndex=43
    b.AnchorPoint=Vector2.new(.5,.5);b.Size=UDim2.fromOffset(92,65)
    local loc=v.btn.AbsolutePosition+v.btn.AbsoluteSize*.5-layer.AbsolutePosition
    b.Position=UDim2.fromOffset(loc.X,loc.Y)
    local stroke=Instance.new("UIStroke");stroke.Color=Color3.fromRGB(255,225,151);stroke.Thickness=2;stroke.Parent=b
    local txt=label(b,.03,.05,.94,.90,"T"..c.cost.." · "..c.name);txt.ZIndex=44
    Tween:Create(b,TweenInfo.new(.23,Enum.EasingStyle.Quad),{Position=UDim2.fromOffset(mid.X,mid.Y),Size=UDim2.fromOffset(44,32),BackgroundTransparency=.8}):Play()
    Tween:Create(txt,TweenInfo.new(.23),{TextTransparency=1}):Play()
    task.delay(.25,function() b:Destroy() end)
   end
  end
 end
 local function set(hand:{string},mana:number,sel:number,ref:boolean,active:boolean,newAt:number?)
  if pointer and (hand~=cards or not active) then stopDrag() end
  cards=hand;balance=mana;selected=sel;reference=ref;enabled=active;incoming=newAt or 0
  sync()
 end
 return {set=set,evolve=evolve,close=function() conn:Disconnect();change:Disconnect();finish:Disconnect();cancel:Disconnect();stopDrag();layer:Destroy();sc:Destroy();table.clear(slots) end}
end
return {mount=mount}
