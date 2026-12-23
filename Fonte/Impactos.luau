--!strict
-- Apresentação de um resultado consolidado. Nada neste módulo altera PV.
local Theme=require(script.Parent.Tema)
local F=require(script.Parent.Figuras)
local T=require(script.Parent.Types)
local C=require(script.Parent.CardCatalog).cards
local Audio=require(script.Parent.AudioVFX)
local Tween=game:GetService("TweenService")
local V=Vector3.new
local rgb=Color3.fromRGB
local I={}
local function ripple(parent:Instance,pos:Vector3,color:Color3,reduced:boolean)
 local p=F.part(parent,"Pulso",V(.07,.27,.27),CFrame.new(pos-V(0,.98,0))*CFrame.Angles(0,0,math.pi/2),color,Enum.PartType.Cylinder)
 p.Material=Enum.Material.Neon;p.Transparency=if reduced then .82 else .43
 Tween:Create(p,TweenInfo.new(if reduced then .16 else .34),{Size=V(.055,2.8,2.8),Transparency=1}):Play()
end
function I.mirror(parent:Instance,pos:Vector3,source:Vector3,reduced:boolean)
 local dir=V(source.X-pos.X,0,source.Z-pos.Z)
 if dir.Magnitude<.01 then dir=Vector3.zAxis end
 local center=pos+dir.Unit*.81
 local pane=F.part(parent,"Espelho defensivo",V(1.8,2.65,.12),CFrame.lookAt(center,center+dir.Unit),rgb(154,244,255))
 pane.Material=Enum.Material.Glass;pane.Transparency=.24
 task.delay(if reduced then .12 else .235,function()
  if not pane.Parent then return end
  local base=pane.CFrame;pane:Destroy()
  Audio.play("gelo")
  for i=1,if reduced then 3 else 8 do
   local a=math.pi*i*.76;local v=V(math.cos(a),math.sin(a),.1)
   local ice=F.part(parent,"Estilhaço",V(.28,.65,.06),base*CFrame.new(v*.64)*CFrame.Angles(0,0,a),rgb(147,241,255))
   ice.Transparency=.18
   Tween:Create(ice,TweenInfo.new(.21),{Transparency=1,Position=ice.Position+v*.77-V(0,.41,0)}):Play()
  end
 end)
end
-- Sasori ergue a miniatura ANTES do único impacto consolidado. q é o
-- tempo normalizado pelo contato; o pico e o retorno são determinísticos.
function I.sasoriLift(q:number,reduced:boolean):(number,number,number)
 if reduced or q<=.62 or q>=1 then return 0,0,0 end
 local up=math.clamp((q-.62)/.25,0,1)
 local down=math.clamp((q-.87)/.13,0,1)
 local lift=up*up*(3-2*up)*(1-down^3)
 return 2.45*lift,-.92*lift,.33*lift
end
function I.resultText(result:T.Result):string
 local change=result.change
 local heal=change=="heal"
 local shield=change=="shield"
 local buff=change=="buff"
 local blocked=change=="paralyze"
 local absorbed=result.absorbed or 0
 local pvLoss=result.before-result.after
 local text=if result.dodged then "Esquiva" elseif heal then "+"..(result.after-result.before)
  elseif shield then "+"..(if result.current then result.current.shield or 0 else 0).." ESCUDO"
  elseif buff then "+"..(if result.current then result.current.buffAttack or 0 else 0).." ATK"
  elseif blocked then "Bloq. R"..tostring(if result.current then result.current.blockedRound else "?")
  elseif change=="banish" then "Volta na rodada "..tostring(result.returnRound)
  elseif change=="transform" then "14/14 DEF"
  elseif absorbed>0 and pvLoss==0 then "ESC −"..absorbed
  elseif absorbed>0 then "−"..pvLoss.." DEF · ESC −"..absorbed
  else "−"..pvLoss
 if result.crit and not result.dodged then text="Crítico "..text end
 return text
end
function I.show(parent:Instance,result:T.Result,pos:Vector3,n:number,total:number,reduced:boolean)
 local change=result.change
 local heal=change=="heal"
 local shield=change=="shield"
 local buff=change=="buff"
 local blocked=change=="paralyze"
 local absorbed=result.absorbed or 0
 local pvLoss=result.before-result.after
 local text=I.resultText(result)
 local color=if result.dodged then Theme.luz elseif heal or buff then Theme.cura elseif shield or absorbed>0 and pvLoss==0 then rgb(103,204,255) elseif blocked then rgb(198,161,255) elseif result.crit or change~="damage" then Theme.ouro else Theme.dano
 if n==1 and not result.dodged then Audio.play(if heal or buff or shield then "cura" elseif change=="damage" then "dano" elseif blocked then "chakra" else "areia") end
 if not result.dodged then ripple(parent,pos,color,reduced) end
 if heal and result.after>result.before and not reduced then
  for i=1,5 do
   local dir=V(math.cos(i*1.26),0,math.sin(i*1.26))
   local spark=F.part(parent,"Cura",V(.084,.23,.084),CFrame.new(pos+dir*.72-V(0,.65,0)),color)
   spark.Material=Enum.Material.Neon
   Tween:Create(spark,TweenInfo.new(.39+i*.04),{Position=pos+dir*.41+V(0,1.73,0),Transparency=1}):Play()
  end
 end
 local lift=if result.direct then .23 else .55
 local sign=if total>1 then (if n%2==0 then 1 else -1) else 0
 local start=pos+V(sign*.45,lift,0)
 local pin=F.part(parent,"Resultado",V(.1,.1,.1),CFrame.new(start),color);pin.Transparency=1
 local label=Instance.new("BillboardGui");label.Adornee=pin;label.Size=UDim2.fromOffset(if #text>18 then 190 elseif #text>7 then 137 else 58,if total>2 then 25 else 34)
 if total==2 then label.SizeOffset=Vector2.new(0,if n==1 then .68 else -.68) end
 label.AlwaysOnTop=true;label.LightInfluence=0;label.Parent=pin
 local txt=Instance.new("TextLabel");txt.Size=UDim2.fromScale(1,1);txt.Text=text;txt.Font=Theme.numero;txt.BackgroundTransparency=1
 txt.TextScaled=true;txt.TextColor3=color;txt.TextStrokeTransparency=0;txt.TextStrokeColor3=Theme.tinta;txt.Parent=label
 local duration=if reduced then .31 else .59
 if result.crit and not reduced then
  local scale=Instance.new("UIScale");scale.Scale=1.38;scale.Parent=txt
  Tween:Create(scale,TweenInfo.new(.16),{Scale=1}):Play()
 end
 local horizontal=if reduced then 0 elseif result.dodged then 2.15 else .48
 Tween:Create(pin,TweenInfo.new(duration,Enum.EasingStyle.Linear),{Position=start+V(horizontal,0,0)}):Play()
 Tween:Create(label,TweenInfo.new(duration,if reduced or heal then Enum.EasingStyle.Quad else Enum.EasingStyle.Back,Enum.EasingDirection.Out),{StudsOffsetWorldSpace=V(0,if reduced or result.dodged then .35 else 1.2,0)}):Play()
 Tween:Create(txt,TweenInfo.new(duration*.54,Enum.EasingStyle.Quad,Enum.EasingDirection.In,0,false,duration*.46),{TextTransparency=1,TextStrokeTransparency=1}):Play()
end
function I.guarded(r:T.Result):boolean
 return r.change=="damage" and not r.dodged and not r.direct and C[r.id]~=nil and C[r.id].family=="Haku"
end
return I
