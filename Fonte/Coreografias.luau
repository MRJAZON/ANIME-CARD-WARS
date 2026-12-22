--!strict
-- Efeitos de campo independentes da anatomia. Cada execução fica sob a pasta descartável da ação.
local Tween=game:GetService("TweenService")
local touch=game:GetService("UserInputService").TouchEnabled
local Audio=require(script.Parent.AudioVFX)
local V=Vector3.new
local cf=CFrame.new
local rgb=Color3.fromRGB
local sand,ice,energy=rgb(247,188,99),rgb(123,233,255),rgb(66,179,255)
local K={}
local function piece(group:Instance,pos:Vector3,size:Vector3,color:Color3,ball:boolean?):Part
 local p=Instance.new("Part");p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false
 p.Material=if color==sand then Enum.Material.Sand else Enum.Material.Neon
 if color==sand then p.Shape=Enum.PartType.Wedge elseif ball then p.Shape=Enum.PartType.Ball end
 p.Size=size;p.Position=pos;p.Color=color;p.Parent=group;return p
end
local function move(p:Part,duration:number,dest:Vector3,size:Vector3?,fade:number?)
 Tween:Create(p,TweenInfo.new(duration,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=dest,Size=size or p.Size,Transparency=fade or 0}):Play()
end
local function later(group:Folder,t:number,callback:()->())
 task.delay(math.max(0,t),function()
  if group.Parent then
   local ok,err=pcall(callback)
   if not ok then warn("[ANIME] Efeito interrompido",err) end
  end
 end)
end
K.beats=require(script.Parent.Movimentos).beats
function K.play(parent:Instance,visual:string,kind:string,from:Vector3,destinations:{Vector3},contact:number)
 local group=Instance.new("Folder");group.Name="Efeito de campo";group.Parent=parent
 local ticks=K.beats(visual,kind)
 local function bolt(a:Vector3,b:Vector3,duration:number,color:Color3,needle:boolean?)
  local size=if needle then V(.055,.055,1.23) else V(.52,.52,.52)
  local p=piece(group,a,size,color,not needle)
  if (b-a).Magnitude>.01 then p.CFrame=cf(a,b) end
  if color==Color3.new() then
   p.Material=Enum.Material.SmoothPlastic
   local glow=piece(group,a,size*1.2,ice,true)
   move(glow,duration,b,nil,.75);glow.Transparency=.62
   later(group,duration,function() glow:Destroy() end)
  end
  move(p,duration,b)
  later(group,duration,function() p:Destroy() end)
 end
 local sandy=string.sub(visual,1,5)=="Gaara" or visual=="Shukaku"
 local cold=string.sub(visual,1,4)=="Haku"
 Audio.play(if sandy then "areia" elseif cold then "gelo" else "chakra")
 for _,dest in ipairs(destinations) do
  local flat=V(dest.X-from.X,0,dest.Z-from.Z)
  local dir=if flat.Magnitude>.01 then flat.Unit else -Vector3.zAxis
  local side=V(dir.Z,0,-dir.X)
  local floor=dest-V(0,1.21,0)
  local function pane(center:Vector3)
   local p=piece(group,center,V(1.35,2.22,.09),ice)
   p.Transparency=.37;p.CFrame=cf(center,center+dir);p.Material=Enum.Material.Glass
   later(group,contact,function() move(p,.26,center+V(0,.32,0),nil,1) end)
  end
  if kind=="transform" or visual=="GaaraFerido" then
   local count=if touch then 7 else 12
   for i=1,count do
    local a=i*math.pi*2/count;local radial=V(math.cos(a),0,math.sin(a))
    local start=floor+radial*1.35
    local p=piece(group,start,V(.75,.15,.8),sand,true)
    move(p,contact*.65,start+V(0,1.22,0),V(.83,3,.83))
    later(group,contact*.65,function()
     move(p,contact*.35,dest+radial*.37,V(1,3.6,1))
    end)
    later(group,contact,function() move(p,.36,floor+radial*1.9,V(.25,.24,.25),1) end)
   end
  elseif kind=="banish" then
   for i=1,8 do
    local a=i*math.pi/4
    local p=piece(group,dest+V(math.cos(a)*1.8,1,math.sin(a)*1.8),V(.16,2.8,.16),rgb(255,179,66))
    move(p,contact,dest+V(math.cos(a)*.43,0,math.sin(a)*.43),nil,.32)
    later(group,contact,function() move(p,.36,dest+V(0,3,0),nil,1) end)
   end
  elseif kind=="support" then
   later(group,contact-.33,function() bolt(from,dest,.33,energy) end)
  elseif visual=="GaaraGuerra" then
   local above=dest+V(0,3.2,0)
   for j=-2,2 do
    local p=piece(group,above+side*j*.55,V(1.77,.63,1.47),sand,true)
    later(group,.2+math.abs(j)*.035,function() bolt(p.Position,dest,contact-.2-math.abs(j)*.035,sand,true) end)
    later(group,contact,function() move(p,.25,p.Position,nil,1) end)
   end
  elseif visual=="HakuFerida" or visual=="HakuEdo" then
   pane(from+dir)
   for j,frac in ipairs(ticks) do
    local behind=dest+dir*1.45+side*(j-(#ticks+1)*.5)*1.56
    pane(behind)
    later(group,frac*contact-.17,function() bolt(behind,dest,.17,ice,visual=="HakuEdo") end)
   end
  elseif visual=="HakuClassico" then
   later(group,contact-.28,function()
    for j=-1,1 do bolt(from+side*j*.3,dest+side*j*.17,.28,ice,true) end
   end)
  elseif visual=="NarutoKurama1" then
   for j=1,3 do
    later(group,j*contact*.22,function()
     local pos=from:Lerp(dest,j*.26)
     local echo=piece(group,pos,V(.42,1.9,.42),rgb(255,215,91),true)
     move(echo,.15,pos-dir*.67,V(.08,1.13,.08),1)
    end)
   end
   later(group,contact-.23,function() bolt(from:Lerp(dest,.78),dest,.23,energy) end)
  else
   for index,frac in ipairs(ticks) do
    local final=index==#ticks
    local flight=if #ticks>1 then .31 else .41
    later(group,frac*contact-flight,function()
     if sandy then
      local wave=piece(group,from-V(0,.97,0),V(1.4,.45,1.4),sand,true)
      move(wave,flight,floor+V(0,.6,0),if final then V(2.6,2.8,2.4) else V(1.7,1.55,1.7))
      later(group,flight,function() move(wave,.2,floor,V(2.7,.16,1.8),1) end)
     elseif visual=="NarutoBaryon" then
      bolt(from+V(0,1,0)+side*(index-2)*.69,dest,flight,Color3.new())
     else
      bolt(from+side*(index-1.5)*.34,dest,flight,energy)
     end
    end)
   end
   if visual=="TsunadeHokage" or visual=="TsunadeGuerra" then
    later(group,contact,function()
     for j=1,7 do
      local r=V(math.cos(j*1.8),0,math.sin(j*1.8))
      local crack=piece(group,floor+r*.76,V(.07,.025,1.48),rgb(35,25,47));crack.Material=Enum.Material.SmoothPlastic
      crack.CFrame=cf(crack.Position,floor+r*1.5)
      move(crack,.55,crack.Position,nil,1)
     end
    end)
   end
  end
 end
end
return K
