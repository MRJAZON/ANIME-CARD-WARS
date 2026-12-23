--!strict
-- Componentes de apresentação: o tabuleiro e a mão rolam horizontalmente no celular.
local Art=require(script.Parent.ArteHUD)
local Tween=game:GetService("TweenService")
local T=require(script.Parent.Tema)
local UI={trim=T.ouro,bg=T.noite,panel=T.metal,ally=T.azul,enemy=T.dano,gold=T.ouro}
UI.roles={Duelista=Color3.fromRGB(130,52,63),["Guardião"]=Color3.fromRGB(34,84,109),Espadachim=Color3.fromRGB(83,62,121),Sentinela=Color3.fromRGB(42,99,77)} :: {[string]:Color3}
function UI.frame(parent:Instance,x:number,y:number,w:number,h:number,color:Color3):Frame
 local f=Instance.new("Frame")
 f.Size=UDim2.fromScale(w,h)
 f.Position=UDim2.fromScale(x,y)
 f.BorderSizePixel=0
 f.BackgroundColor3=color
 f.Parent=parent
 return f
end
function UI.label(parent:Instance,msg:string,x:number,y:number,w:number,h:number,limit:number?,color:Color3?,body:boolean?):TextLabel
 local l=Instance.new("TextLabel");l.Position=UDim2.fromScale(x,y);l.Size=UDim2.fromScale(w,h)
 l.BackgroundTransparency=1;l.Text=msg;l.Font=if body then T.corpo else T.titulo;l.TextColor3=color or T.gelo
 l.TextStrokeColor3=T.tinta;l.TextStrokeTransparency=if body then 1 else .4;l.TextWrapped=true;l.TextScaled=true
 local fit=Instance.new("UITextSizeConstraint");fit.MinTextSize=7;fit.MaxTextSize=limit or 20;fit.Parent=l
 l.Parent=parent;return l
end
function UI.icon(parent:Instance,id:string,x:number,y:number,w:number,h:number):Frame
 local f=Art.draw(parent,id,x,y,w,h);f.AnchorPoint=Vector2.new(.5,.5)
 local aspect=Instance.new("UIAspectRatioConstraint");aspect.AspectRatio=1;aspect.Parent=f
 return f
end
function UI.shell(parent:Instance,x:number,y:number,w:number,h:number,scale:number?):Frame
 local f=Art.draw(parent,"Painel",x,y,w,h,scale or .88)
 f.Active=true;return f
end
function UI.line(parent:Instance,y:number)
 local line=UI.frame(parent,.065,y,.87,0,T.luz);line.Size=UDim2.new(.87,0,0,1)
 local g=Instance.new("UIGradient")
 g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.5,.16),NumberSequenceKeypoint.new(1,1)})
 g.Parent=line
 local gem=UI.frame(parent,.5,y,0,0,T.ouro);gem.AnchorPoint=Vector2.new(.5,.5);gem.Size=UDim2.fromOffset(6,6);gem.Rotation=45
end
function UI.enable(b:TextButton,enabled:boolean,reason:string?)
 b:SetAttribute("Motivo",if enabled then nil else reason);b:SetAttribute("Bloqueado",not enabled)
 b.Selectable=enabled
end
function UI.tile(parent:Instance,msg:string,x:number,y:number,w:number,h:number,color:Color3,act:(()->())?):TextButton
 local b=Instance.new("TextButton");b.Text=msg;b.Name=if msg=="" then "Texto" else msg
 b.AutoButtonColor=false;b.Selectable=act~=nil;b.Active=act~=nil
 b.Position=UDim2.fromScale(x,y);b.Size=UDim2.fromScale(w,h)
 b.BackgroundTransparency=1;b.BackgroundColor3=color;b.BorderSizePixel=0;b.TextScaled=true;b.TextWrapped=true
 b.Font=T.titulo;b.TextColor3=if color==T.dano then T.dano elseif color==T.ouro then T.ouro else T.gelo
 b.TextStrokeColor3=T.tinta;b.TextStrokeTransparency=.37
 local fit=Instance.new("UITextSizeConstraint");fit.MinTextSize=7;fit.MaxTextSize=if h>.1 then 30 else 18;fit.Parent=b
 b.Parent=parent
 if not act then return b end
 b.TextTransparency=1;b.TextStrokeTransparency=1
 local scale=Instance.new("UIScale");scale.Parent=b
 local shadow=UI.frame(b,.045,.18,.91,.85,T.tinta);shadow.BackgroundTransparency=.28
 local inner=UI.frame(b,0,0,1,1,T.noite);inner.BackgroundTransparency=1
 local title=UI.label(b,msg,.052,.085,.896,.81,if h>.1 then 22 else 19)
 local gleam=UI.frame(b,.14,.083,.72,.035,T.luz);gleam.BackgroundTransparency=.83
 local backing:Frame?=nil
 local state=""
 local function style()
  local disabled=b:GetAttribute("Bloqueado")==true
  local gold=b.BackgroundColor3==T.ouro and not disabled
  local variant=if disabled then "Inativo" elseif gold then "Primario" else "Botao"
  if variant~=state then
   if backing then backing:Destroy() end
   backing=Art.draw(inner,variant,0,0,1,1,.38)
   state=variant
  end
  title.TextColor3=if disabled then T.muted elseif gold then T.tinta elseif b.BackgroundColor3==T.dano then Color3.fromRGB(255,193,193) else T.gelo
  title.TextStrokeTransparency=if gold then 1 else .48
  title.Text=if disabled and b:GetAttribute("Motivo") then tostring(b:GetAttribute("Motivo")) else b.Text
  gleam.BackgroundColor3=if gold then T.gelo else T.luz
 end
 b:GetPropertyChangedSignal("BackgroundColor3"):Connect(style)
 b:GetPropertyChangedSignal("Text"):Connect(style)
 b:GetAttributeChangedSignal("Bloqueado"):Connect(style)
 b:GetAttributeChangedSignal("Motivo"):Connect(style)
 style()
 local tweens:{Tween}={};local focus=false
 local function animate(pressed:boolean)
  for _,t in ipairs(tweens) do t:Cancel() end;table.clear(tweens)
  if b:GetAttribute("Bloqueado") then pressed=false;focus=false end
  local function move(inst:Instance,props:{[string]:any})
   local t=Tween:Create(inst,TweenInfo.new(.11,Enum.EasingStyle.Quad),props);table.insert(tweens,t);t:Play()
  end
  move(scale,{Scale=if pressed then .96 elseif focus then 1.022 else 1})
  move(gleam,{BackgroundTransparency=if pressed then .08 elseif focus then .31 else .83})
  move(shadow,{BackgroundTransparency=if pressed then .95 else .28})
 end
 b:GetAttributeChangedSignal("Bloqueado"):Connect(function() animate(false) end)
 local function enter() focus=true;animate(false) end
 local function exit() focus=false;animate(false) end
 b.MouseEnter:Connect(enter);b.MouseLeave:Connect(exit);b.SelectionGained:Connect(enter);b.SelectionLost:Connect(exit)
 local function press(io:InputObject):boolean
  return io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton1 or io.KeyCode==Enum.KeyCode.ButtonA
 end
 b.InputBegan:Connect(function(io) if press(io) then animate(true) end end)
 b.InputEnded:Connect(function(io) if press(io) then animate(false) end end)
 b.Activated:Connect(function() if not b:GetAttribute("Bloqueado") then act() end end)
 b.Destroying:Connect(function() for _,t in ipairs(tweens) do t:Cancel() end end)
 return b
end
function UI.strip(parent:Frame,y:number,h:number,n:number,minWidth:number,offset:number):(ScrollingFrame,Frame)
 local s=Instance.new("ScrollingFrame")
 s.Position=UDim2.fromScale(.015,y)
 s.Size=UDim2.fromScale(.97,h)
 s.BackgroundTransparency=1
 s.BorderSizePixel=0
 s.ScrollBarThickness=5
 s.ScrollingDirection=Enum.ScrollingDirection.X
 s.Parent=parent
 local row=Instance.new("Frame")
 row.BackgroundTransparency=1
 row.Parent=s
 local function resize()
  local width=math.max(s.AbsoluteSize.X,n*minWidth)
  row.Size=UDim2.new(0,width,1,-7)
  s.CanvasSize=UDim2.fromOffset(width,0)
 end
 resize()
 s.CanvasPosition=Vector2.new(offset,0)
 s:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
 return s,row
end
function UI.world(parent:Frame,id:number,name:string,selected:boolean,x:number,y:number,w:number,h:number,act:()->())
 local border=Art.draw(parent,if selected then "Tipo4" else "Tipo2",x,y,w,h,.53)
 local art=Art.land(border,id,.024,.046,.952,.908,true)
 local foot=UI.frame(art,0,.52,1,.48,UI.bg)
 local fade=Instance.new("UIGradient");fade.Rotation=90;fade.Transparency=NumberSequence.new(1,.04);fade.Parent=foot
 local title=UI.tile(art,name,.04,.65,.9,.28,UI.bg,nil);title.BackgroundTransparency=1
 title.TextXAlignment=Enum.TextXAlignment.Left;title.TextStrokeTransparency=.28
 local edge=title:FindFirstChildWhichIsA("UIStroke");if edge then edge.Enabled=false end
 UI.icon(art,T.mundos[id],.105,.18,.14,.27)
 if selected then UI.icon(art,"Pronto",.89,.20,.16,.30) end
 local hit=Instance.new("TextButton");hit.BackgroundTransparency=1;hit.Text="";hit.Size=UDim2.fromScale(1,1);hit.ZIndex=4
 hit.Activated:Connect(function() act() end);hit.Parent=border
end
return UI
