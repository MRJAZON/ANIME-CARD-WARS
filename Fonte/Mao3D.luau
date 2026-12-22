--!strict
local Retrato=require(script.Parent.Retrato3D)
local Inspect=require(script.Parent.Inspecao)
local UI=require(script.Parent.AnimeUI)
local Theme=require(script.Parent.Tema)
local C=require(script.Parent.CardCatalog).cards
local Run=game:GetService("RunService")
local Input=game:GetService("UserInputService")
local GuiService=game:GetService("GuiService")
local Tween=game:GetService("TweenService")
local Art=require(script.Parent.ArteHUD)
local function label(parent:Instance,x:number,y:number,w:number,h:number,msg:string):TextLabel
 return UI.label(parent,msg,x,y,w,h,22)
end
local function face(parent:Instance,id:string,phase:number)
 local c=C[id]
 local b=Instance.new("TextButton");b.Name=c.name;b.Text="";b.AutoButtonColor=false
 b.BackgroundTransparency=1;b.BorderSizePixel=0;b.Parent=parent
 local body=Art.draw(b,"Tipo"..c.cost,0,0,1,1,.4)
 local edge=UI.frame(body,.015,.012,.97,.976,Theme.noite);edge.BackgroundTransparency=1
 local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(.09,0);corner.Parent=edge
 local stroke=Instance.new("UIStroke");stroke.Parent=edge
 if c.world then Art.land(body,c.world,.065,.062,.87,.532) end
 local holder=UI.frame(body,.068,.055,.864,.54,Theme.noite);holder.BackgroundTransparency=1;holder.ClipsDescendants=true
 local pose=Retrato.mount(holder,id,phase)
 local badge=Art.draw(body,"Botao",.696,.036,.265,.145,.19)
 UI.label(badge,"T"..c.cost,.035,.04,.93,.91,16,Theme.gelo)
 local cost=Art.mana(body,.006,.008,.334,.248,c.cost)
 cost:SetAttribute("Descricao","Custo "..c.cost.." de mana")
 local name=UI.label(body,c.name,.065,.604,.87,.135,20)
 local class=UI.label(body,c.category or c.role,.06,.74,.88,.082,14,Theme.muted,true)
 local stats=UI.frame(body,.069,.827,.862,.12,Theme.noite);stats.BackgroundTransparency=1
 Inspect.stats(stats,c,c.pv,true)
 local compact:boolean?=nil
 local function layout()
  local small=b.AbsoluteSize.X<86
  if compact==small then return end
  compact=small;class.Visible=not small
  name.Text=if small then (c.family or c.name) else c.name
  name.Size=UDim2.fromScale(.87,if small then .184 else .135)
  stats.Position=UDim2.fromScale(.069,if small then .796 else .827)
  stats.Size=UDim2.fromScale(.862,if small then .145 else .12)
 end
 b:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout);layout()
 return b,pose,stroke
end
local function mount(parent:Frame,onSelect:(number,Vector2)->(),onFuse:((number,number)->())?,preview:((number,number)->(string?,string?))?)
 local sc=Instance.new("ScrollingFrame");sc.Name="Mão";sc.BackgroundTransparency=1;sc.BorderSizePixel=0
 sc.Size=UDim2.fromScale(1,1);sc.ScrollingDirection=Enum.ScrollingDirection.X;sc.ScrollBarThickness=5;sc.Parent=parent
 local slots:{[number]:{id:string,btn:TextButton,pose:(boolean)->(),scale:UIScale,stroke:UIStroke,hover:boolean,phase:number}}={}
 local cards:{string}={};local balance=0;local selected=0;local reference=false;local enabled=false
 local phases:{number}={};local seed=0
 local t=0;local last=0;local incoming=0
 local dragIndex=0;local start=Vector2.zero;local pointer:InputObject?=nil
 local ghost:GuiObject?=nil;local ghostTitle:TextLabel?=nil;local hovered=0;local valid=false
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
  dragIndex=i;start=coords(io);pointer=io;sc.ScrollingEnabled=io.UserInputType==Enum.UserInputType.Touch
 end
 local function move(pos:Vector2)
  if dragIndex==0 then return end
  if not ghost and (pos-start).Magnitude<9 then return end
  if not ghost and pointer and pointer.UserInputType==Enum.UserInputType.Touch and math.abs(pos.X-start.X)>math.abs(pos.Y-start.Y) then
   stopDrag();return
  end
  if not ghost then
   sc.ScrollingEnabled=false
   local c=C[cards[dragIndex]];if not c then stopDrag();return end
   local b=face(layer,cards[dragIndex],phases[dragIndex]);b.ZIndex=41;b.AnchorPoint=Vector2.new(.5,.5);b.Size=UDim2.fromOffset(90,126);b.BackgroundTransparency=1
   local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,8);corner.Parent=b
   local stroke=Instance.new("UIStroke");stroke.Color=Color3.fromRGB(245,224,167);stroke.Thickness=2;stroke.Parent=b
   local l=label(b,.02,.31,.96,.38,"T"..c.cost.." · "..c.name);l.BackgroundColor3=UI.bg;l.BackgroundTransparency=.17;l.ZIndex=42;l.TextWrapped=true;ghostTitle=l;ghost=b
  end
  local b=ghost;if b then b.Position=UDim2.fromOffset(pos.X-layer.AbsolutePosition.X,pos.Y-layer.AbsolutePosition.Y) end
  hovered=0;valid=false
  if inside(pos,sc) then
   local best=math.huge
   for i,v in pairs(slots) do
    local dist=(pos-v.btn.AbsolutePosition-v.btn.AbsoluteSize*.5).Magnitude
    if i~=dragIndex and dist<best and inside(pos,v.btn) then hovered=i;best=dist end
   end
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
  if wasDrag then move(pos) elseif (pos-start).Magnitude>=9 then stopDrag();return end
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
 local priorSelected=0
 local function sync()
  local width,height=sc.AbsoluteSize.X,sc.AbsoluteSize.Y
  if width<1 or height<1 then return end
  local cw=math.max(1,math.min(144,(height-5)*.60))
  local step=math.clamp((width-20-cw)/math.max(1,#cards-1),cw*.76,cw+8)
  local gap=if selected>0 then math.max(6,cw-step+5) else 0
  local span=math.max(0,#cards-1)*step+cw+2*gap
  local pad=math.max(6,(width-span)/2)
  local function left(i:number):number
   return pad+(i-1)*step+(if i==selected then gap elseif i>selected then 2*gap else 0)
  end
  sc.CanvasSize=UDim2.fromOffset(math.max(width,2*pad+span),0)
  if incoming>1 then
   sc.CanvasPosition=Vector2.new(math.max(0,2*pad+span-width),0)
  end
  if selected>0 and selected~=priorSelected then
   local a=left(selected)-5;local extent=a+cw*1.06+12
   sc.CanvasPosition=Vector2.new(math.max(0,math.clamp(sc.CanvasPosition.X,math.min(a,extent-width),a)),0)
  end
  priorSelected=selected
  local scroll=sc.CanvasPosition.X
  local first=math.max(1,1+math.floor((scroll-pad-2*gap)/step))
  local tail=math.min(#cards,1+math.floor((scroll+width-pad)/step))
  for i,v in pairs(slots) do
   if i<first or i>tail or v.id~=cards[i] or v.phase~=phases[i] then v.btn:Destroy();slots[i]=nil end
  end
  for i=first,tail do
   local id=cards[i];local c=C[id];local v=slots[i]
   if not v then
    local b,pose,stroke=face(sc,id,phases[i])
    local scale=Instance.new("UIScale");scale.Parent=b
    if incoming>0 and i>=incoming then scale.Scale=.75 end
    v={id=id,btn=b,pose=pose,scale=scale,stroke=stroke,hover=false,phase=phases[i]};slots[i]=v
    local offset=if incoming>0 and i>incoming-1 then .42 else 0
    b.Position=UDim2.new(0,left(i),.10+offset,0)
    b.MouseEnter:Connect(function() local q=slots[i];if q then q.hover=true end end)
    b.MouseLeave:Connect(function() local q=slots[i];if q then q.hover=false end end)
    b.SelectionGained:Connect(function() local q=slots[i];if q then q.hover=true end end)
    b.SelectionLost:Connect(function() local q=slots[i];if q then q.hover=false end end)
    b.Activated:Connect(function(io)
     if enabled and io.KeyCode==Enum.KeyCode.ButtonA then onSelect(i,b.AbsolutePosition+b.AbsoluteSize*.5) end
    end)
    b.InputBegan:Connect(function(io) beginDrag(i,io) end)
   end
   local available=if reference then balance>0 else balance>=c.cost
   if v.btn:GetAttribute("SemSaldo")~=not available then
    v.btn:SetAttribute("SemSaldo",not available)
   end
   v.stroke.Color=if selected==i then Color3.fromRGB(255,215,102) elseif available then Color3.fromRGB(149,211,189) else UI.panel
   v.stroke.Transparency=if i==selected or i==hovered then 0 elseif c.cost==4 then .32+.25*math.sin(t*2.2) else .62
   v.stroke.Thickness=if selected==i then 3 else 1
   if i==hovered and ghost then v.stroke.Color=if valid then Color3.fromRGB(137,239,172) else Color3.fromRGB(229,93,88);v.stroke.Thickness=3 end
   if i==dragIndex and ghost then v.stroke.Color=Color3.fromRGB(245,218,133);v.stroke.Thickness=3 end
   v.btn.Size=UDim2.fromOffset(cw,cw*7/5)
   v.btn.ZIndex=if selected==i then 4 elseif v.hover then 3 else 1
   local ypos=if selected==i then .035 elseif v.hover then .06 else .12
   v.btn.Position=v.btn.Position:Lerp(UDim2.new(0,left(i),ypos,0),.38)
   v.scale.Scale+=( (if selected==i then 1.06 elseif v.hover then 1.025 else 1)-v.scale.Scale)*.36
   v.pose(selected==i)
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
    local c=C[v.id];local b=face(layer,v.id,v.phase);b.ZIndex=43
    b.AnchorPoint=Vector2.new(.5,.5);b.Size=UDim2.fromOffset(75,105)
    local loc=v.btn.AbsolutePosition+v.btn.AbsoluteSize*.5-layer.AbsolutePosition
    b.Position=UDim2.fromOffset(loc.X,loc.Y)
    local stroke=Instance.new("UIStroke");stroke.Color=Color3.fromRGB(255,225,151);stroke.Thickness=2;stroke.Parent=b
    local txt=label(b,.03,.31,.94,.38,"T"..c.cost.." · "..c.name);txt.BackgroundColor3=UI.bg;txt.BackgroundTransparency=.15;txt.ZIndex=44
    Tween:Create(b,TweenInfo.new(.23,Enum.EasingStyle.Quad),{Position=UDim2.fromOffset(mid.X,mid.Y),Size=UDim2.fromOffset(35,49),BackgroundTransparency=.8}):Play()
    Tween:Create(txt,TweenInfo.new(.23),{TextTransparency=1}):Play()
    task.delay(.25,function() b:Destroy() end)
   end
  end
 end
 local function set(hand:{string},mana:number,sel:number,ref:boolean,active:boolean,newAt:number?)
  if pointer and (hand~=cards or not active) then stopDrag() end
  if cards~=hand then
   local nextPhases:{number}={};local used:{[number]:boolean}={}
   for i,id in ipairs(hand) do
    for j,prior in ipairs(cards) do
     if id==prior and not used[j] then nextPhases[i]=phases[j];used[j]=true;break end
    end
    if not nextPhases[i] then seed+=1;nextPhases[i]=seed*.637 end
   end
   phases=nextPhases
  end
  cards=hand;balance=mana;selected=sel;reference=ref;enabled=active;incoming=newAt or 0
  sync()
 end
 return {phase=function(i:number):number return phases[i] or 0 end,set=set,evolve=evolve,close=function() conn:Disconnect();change:Disconnect();finish:Disconnect();cancel:Disconnect();stopDrag();layer:Destroy();sc:Destroy();table.clear(slots) end}
end
return {mount=mount,inspect=Inspect.card}
