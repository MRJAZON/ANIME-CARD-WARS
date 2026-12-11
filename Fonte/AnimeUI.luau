--!strict
-- Componentes de apresentação: o tabuleiro e a mão rolam horizontalmente no celular.
local UI={}
UI.bg=Color3.fromRGB(18,20,37)
UI.panel=Color3.fromRGB(46,49,74)
UI.ally=Color3.fromRGB(21,88,90)
UI.enemy=Color3.fromRGB(115,54,76)
UI.gold=Color3.fromRGB(137,92,30)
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
function UI.tile(parent:Instance,msg:string,x:number,y:number,w:number,h:number,color:Color3,act:(()->())?):TextButton
 local b=Instance.new("TextButton")
 b.Text=msg
 b.Font=Enum.Font.GothamBlack
 b.TextColor3=Color3.fromRGB(247,246,239)
 b.TextScaled=true
 b.TextWrapped=true
 b.AutoButtonColor=act~=nil
 b.Selectable=act~=nil
 b.Position=UDim2.fromScale(x,y)
 b.Size=UDim2.fromScale(w,h)
 b.BackgroundColor3=color
 b.BorderSizePixel=0
 local fit=Instance.new("UITextSizeConstraint")
 fit.MinTextSize=8
 fit.MaxTextSize=24
 fit.Parent=b
 local stroke=Instance.new("UIStroke")
 stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 stroke.Color=Color3.fromRGB(102,108,135)
 stroke.Transparency=.14;stroke.Thickness=1.5
 stroke.Parent=b
 local corner=Instance.new("UICorner")
 corner.CornerRadius=UDim.new(0,6)
 corner.Parent=b
 if act then b.Activated:Connect(function() act() end) end
 b.Parent=parent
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
return UI
