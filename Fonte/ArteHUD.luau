--!strict
-- A paleta viaja dentro do cliente. Uma única textura por desenho, compartilhada entre as cartas.
local data=require(script.Parent.ArteDados)
local theme=require(script.Parent.Tema)
local symbols=require(script.Parent.Simbolos)
for name,entry in pairs(symbols) do data.images[name]=entry end
local service=game:GetService("AssetService")
local tween=game:GetService("TweenService")
local A={}
local names={"Dunas","Pradaria","Inferno","Noite_Escura","Bosque","Geleira","Ceu","Rochoso"}
local codes:{[number]:number}={}
for i=1,#data.keys do codes[string.byte(data.keys,i)]=i-1 end
local images:{[string]:EditableImage}={}
local alternatives:{[string]:Frame}={}
local blocked=false
local function frame(parent:Instance?,x:number,y:number,w:number,h:number):Frame
 local f=Instance.new("Frame");f.BorderSizePixel=0;f.Position=UDim2.fromScale(x,y);f.Size=UDim2.fromScale(w,h)
 f.BackgroundTransparency=1;f.Parent=parent;return f
end
function A.decode(name:string):buffer
 local d=data.images[name]
 local pixels=buffer.create(d.w*d.h*4)
 local at=0
 for i=1,#d.runs,2 do
  local offset=codes[string.byte(d.runs,i)]*8
  local value=0
  for j=4,1,-1 do
   value=value*256+assert(tonumber(d.colors:sub(offset+j*2-1,offset+j*2),16))
  end
  local count=codes[string.byte(d.runs,i+1)]+1
  for _=1,count do buffer.writeu32(pixels,at,value);at+=4 end
 end
 assert(at==buffer.len(pixels))
 return pixels
end
local function fallback(name:string,pixels:buffer):Frame
 -- Faixas nativas no modo sem EditableImage. Amostra o mesmo desenho com resolução reduzida.
 local d=data.images[name];local base=frame(nil,0,0,1,1)
 local rows,cols=32,3
 if symbols[name] then rows,cols=22,1 end
 if name=="Mana" then rows,cols=24,1 elseif name=="Letreiro" then rows,cols=35,8 elseif name=="Verso" then rows,cols=70,4 end
 for y=0,rows-1 do
  for x=0,cols-1 do
   local colors:{ColorSequenceKeypoint}={};local alpha:{NumberSequenceKeypoint}={}
   local visible=false
   for t=0,19 do
    local v=t/19
    local index=4*(math.floor(d.h*(y+.5)/rows)*d.w+math.floor((d.w-1)*(x+v)/cols))
    table.insert(colors,ColorSequenceKeypoint.new(v,Color3.fromRGB(buffer.readu8(pixels,index),buffer.readu8(pixels,index+1),buffer.readu8(pixels,index+2))))
    local a=buffer.readu8(pixels,index+3)/255
    visible=visible or a>0
    table.insert(alpha,NumberSequenceKeypoint.new(v,1-a))
   end
   if visible then
    local f=frame(base,x/cols,y/rows,1/cols,1/rows)
    f.BackgroundColor3=Color3.new(1,1,1);f.BackgroundTransparency=0
    local gradient=Instance.new("UIGradient");gradient.Color=ColorSequence.new(colors);gradient.Transparency=NumberSequence.new(alpha);gradient.Parent=f
   end
  end
 end
 return base
end
-- A alternativa chanfrada usa peças nativas de tamanho fixo nos cantos.
local function metal(f:Frame,name:string,unit:number)
 local edge=if name=="Primario" or name=="Tipo4" then theme.ouro elseif name=="Inativo" or name=="Tipo1" then theme.muted else theme.luz
 local fill=if name=="Primario" then theme.ouro elseif name=="Botao" then theme.azul else theme.metal
 local function coat(inset:number,shade:Color3,gradient:boolean)
  local radius=math.max(2,math.floor(unit*12))
  for j=1,2 do
   local bar=frame(f,0,0,1,1)
   local dx=if j==1 then radius else 0
   local dy=if j==2 then radius else 0
   bar.Position=UDim2.fromOffset(dx+inset,dy+inset);bar.Size=UDim2.new(1,-2*(dx+inset),1,-2*(dy+inset))
   bar.BackgroundTransparency=0;bar.BackgroundColor3=shade
   if gradient then
    local g=Instance.new("UIGradient");g.Rotation=90;g.Color=ColorSequence.new(Color3.new(1,1,1),Color3.new(.62,.68,.8));g.Parent=bar
   end
  end
  for _,x in ipairs({0,1}) do for _,y in ipairs({0,1}) do
   local tip=frame(f,x,y,0,0);tip.AnchorPoint=Vector2.new(.5,.5)
   tip.Position=UDim2.new(x,(1-2*x)*(radius+inset),y,(1-2*y)*(radius+inset))
   tip.Size=UDim2.fromOffset(radius*1.414,radius*1.414);tip.Rotation=45;tip.BackgroundColor3=shade;tip.BackgroundTransparency=0
  end end
 end
 coat(0,theme.tinta,false);coat(1,edge,false);coat(2,fill,true)
end
function A.draw(parent:Instance,name:string,x:number,y:number,w:number,h:number,scale:number?):Frame
 local f=frame(parent,x,y,w,h);f.Name=name
 if scale and blocked then metal(f,name,scale);return f end
 local cached=alternatives[name]
 if cached then cached:Clone().Parent=f;return f end
 local d=data.images[name]
 local image=images[name]
 if not image then
  local buf=A.decode(name)
  if not blocked then
   local ok,res=pcall(function()
    local size=Vector2.new(d.w,d.h)
    local asset=assert(service:CreateEditableImage({Size=size}))
    asset:WritePixelsBuffer(Vector2.zero,size,buf)
    return asset
   end)
   if ok then image=res;images[name]=res else blocked=true end
  end
  if not image then
   if scale then metal(f,name,scale);return f end
   local base=fallback(name,buf);alternatives[name]=base;base:Clone().Parent=f;return f
  end
 end
 local im=Instance.new("ImageLabel");im.Size=UDim2.fromScale(1,1);im.BackgroundTransparency=1
 if scale then
  im.ScaleType=Enum.ScaleType.Slice;im.SliceCenter=Rect.new(38,38,58,58);im.SliceScale=scale
 end
 im.ImageContent=Content.fromObject(image);im.Parent=f
 return f
end
function A.land(parent:Instance,id:number,x:number,y:number,w:number,h:number):Frame
 return A.draw(parent,names[id],x,y,w,h)
end
function A.back(part:BasePart)
 -- Frente e verso físicos têm a mesma estampa, sem metadados da carta.
 for _,face in ipairs({Enum.NormalId.Back,Enum.NormalId.Front}) do
  local surf=Instance.new("SurfaceGui");surf.Face=face;surf.Active=false;surf.CanvasSize=Vector2.new(500,700)
  surf.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize;surf.LightInfluence=.1;surf.Parent=part
  A.draw(surf,"Verso",0,0,1,1)
 end
end
function A.mana(parent:Instance,x:number,y:number,w:number,h:number,value:number):Frame
 local f=frame(parent,x,y,w,h);f.Name="Mana";A.draw(f,"Mana",0,0,1,1).Name="Cristal"
 local asp=Instance.new("UIAspectRatioConstraint");asp.AspectRatio=240/248;asp.Parent=f
 local label=Instance.new("TextLabel");label.Name="Saldo";label.Position=UDim2.fromScale(.21,.38);label.Size=UDim2.fromScale(.58,.39)
 label.BackgroundTransparency=1;label.TextScaled=true;label.Font=theme.numero;label.TextColor3=Color3.fromRGB(255,252,232)
 label.TextStrokeTransparency=.19;label.Text=tostring(value);f:SetAttribute("Descricao","Mana disponível "..value);label.ZIndex=3;label.Parent=f
 return f
end
function A.balance(f:Frame,value:number,previous:number,reduce:boolean)
 local label=f:FindFirstChild("Saldo")
 if not label or not label:IsA("TextLabel") then return end
 label.Text=tostring(value);f:SetAttribute("Descricao","Mana disponível "..value)
 if previous<0 or value==previous or reduce then return end
 if value<previous then
  local crystal=f:FindFirstChild("Cristal")
  if crystal and crystal:IsA("Frame") then
   crystal.Position=UDim2.fromScale(0,0);crystal.Size=UDim2.fromScale(1,1)
   tween:Create(crystal,TweenInfo.new(.11,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,0,true),
    {Position=UDim2.fromScale(.075,0),Size=UDim2.fromScale(.85,1)}):Play()
  end
 else
  for i=0,2 do
   local glint=frame(f,.25+i*.115,.78-i*.245,.23,.048)
   glint.BackgroundColor3=Color3.fromRGB(161,255,253);glint.Rotation=-29
   tween:Create(glint,TweenInfo.new(.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out,0,true,.09*i),{BackgroundTransparency=.06}):Play()
   game:GetService("Debris"):AddItem(glint,.62)
  end
 end
end
return A
