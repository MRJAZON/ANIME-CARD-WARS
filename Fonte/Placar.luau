--!strict
local UI=require(script.Parent.AnimeUI)
local T=require(script.Parent.Tema)
local Players=game:GetService("Players")
local Tween=game:GetService("TweenService")
local P={}
export type Health=(number,number,boolean,boolean,boolean)->()
function P.health(parent:Frame,mirror:boolean,name:string,uid:number?):Health
 local box=UI.shell(parent,if mirror then .728 else .012,.012,.26,.076,.36)
 local x=if mirror then .045 else .232
 local face=Instance.new("ImageLabel");face.Size=UDim2.fromScale(.173,.79);face.AnchorPoint=Vector2.new(.5,.5)
 face.Position=UDim2.fromScale(if mirror then .868 else .132,.5);face.BackgroundColor3=T.noite;face.BorderSizePixel=0;face.Parent=box
 local aspect=Instance.new("UIAspectRatioConstraint");aspect.AspectRatio=1;aspect.Parent=face
 local ring=Instance.new("UIStroke");ring.Thickness=2;ring.Color=T.azul;ring.Parent=face
 if uid and uid>0 then task.spawn(function()
  local ok,img=pcall(function() return Players:GetUserThumbnailAsync(uid,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150) end)
  if ok and face.Parent then face.Image=img end
 end) else UI.label(face,if string.sub(name,1,3)=="Bot" then "BOT" else string.sub(name,1,1),0,.1,1,.8,14) end
 local tag=UI.label(box,name,if mirror then x+.36 else x,.10,.35,.40,18)
 local hp=UI.label(box,"",if mirror then x else x+.36,.10,.35,.40,20);hp.Font=T.numero
 local track=UI.frame(box,x,.56,.715,.253,T.tinta)
 local function band(col:Color3)
  local b=UI.frame(track,if mirror then 1 else 0,0,1,1,col)
  b.AnchorPoint=Vector2.new(if mirror then 1 else 0,0)
  return b
 end
 local lag=band(T.dano);local fill=band(T.cura)
 local g=Instance.new("UIGradient");g.Color=ColorSequence.new(T.gelo,Color3.fromRGB(125,190,207));g.Rotation=90;g.Parent=fill
 local light=UI.frame(fill,0,0,1,.17,T.gelo);light.BackgroundTransparency=.28
 local active=UI.frame(box,if mirror then .99 else .01,.50,.036,.16,T.luz)
 active.AnchorPoint=Vector2.new(.5,.5);active.Rotation=45
 local square=Instance.new("UIAspectRatioConstraint");square.Parent=active
 local current=-1;local pending:Tween?=nil
 box.Destroying:Connect(function() if pending then pending:Cancel() end end)
 return function(value:number,max:number,turn:boolean,threat:boolean,reduce:boolean)
  ring.Color=if turn then T.luz else T.azul;active.Visible=turn
  tag.TextColor3=if threat then T.ouro else T.gelo
  tag.Text=if threat then name.." !" else name
  if value==current then return end
  if pending then pending:Cancel();pending=nil end
  hp.Text=value.."/"..max
  local size=UDim2.fromScale(math.clamp(value/math.max(max,1),0,1),1)
  if reduce or current<0 then lag.Size=size;fill.Size=size
  elseif value<current then
   lag.Size=fill.Size;fill.Size=size
   pending=Tween:Create(lag,TweenInfo.new(.32,Enum.EasingStyle.Quad,Enum.EasingDirection.Out,0,false,.18),{Size=size})
  else
   lag.Size=UDim2.fromScale(0,1)
   pending=Tween:Create(fill,TweenInfo.new(.34,Enum.EasingStyle.Quad),{Size=size})
  end
  if pending then pending:Play() end
  current=value
 end
end
function P.round(parent:Frame):(number,boolean)->()
 local box=UI.shell(parent,.381,.006,.238,.08,.36)
 local title=UI.label(box,"",.15,.056,.7,.445,21,T.ouro)
 local owner=UI.label(box,"",.12,.51,.76,.39,17)
 for _,x in ipairs({.095,.905}) do
  local line=UI.frame(box,x,.5,.136,.026,T.ouro);line.AnchorPoint=Vector2.new(.5,.5)
  local gem=UI.frame(box,x,.5,.06,.21,T.energia);gem.Rotation=45;gem.AnchorPoint=line.AnchorPoint
  local cut=Instance.new("UIAspectRatioConstraint");cut.Parent=gem
  local stroke=Instance.new("UIStroke");stroke.Color=T.luz;stroke.Parent=gem
 end
 return function(n:number,active:boolean)
  title.Text="Rodada "..n
  owner.Text=if active then "Seu turno" else "Turno do rival"
  owner.TextColor3=if active then T.luz else T.gelo
 end
end
return P
