--!strict
local F=require(script.Parent.Figuras)
local T=require(script.Parent.Types)
local C=require(script.Parent.CardCatalog).cards
local R=require(script.Parent.Regras)
local Run=game:GetService("RunService")
local Input=game:GetService("UserInputService")
local CAS=game:GetService("ContextActionService")
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local rgb=Color3.fromRGB
local cf=CFrame.new
local V=Vector3.new
local themes={
 {"Pradaria",rgb(123,170,88)},{"Dunas",rgb(214,172,102)},{"Caldeira",rgb(177,86,68)},{"Geleira",rgb(132,196,211)},
 {"Bosque",rgb(62,130,91)},{"Umbral",rgb(104,81,138)},{"Celeste",rgb(190,178,122)},{"Fenda",rgb(79,157,168)}
}
local function placard(part:BasePart,msg:string,w:number,h:number,offset:number):TextLabel
 local gui=Instance.new("BillboardGui")
 gui.Size=UDim2.fromOffset(w,h);gui.StudsOffsetWorldSpace=V(0,offset,0)
 gui.AlwaysOnTop=true;gui.LightInfluence=0;gui.Adornee=part;gui.Parent=part
 local txt=Instance.new("TextLabel")
 txt.Size=UDim2.fromScale(1,1);txt.BackgroundColor3=rgb(30,35,47);txt.BackgroundTransparency=.18
 txt.TextColor3=rgb(255,248,219);txt.Font=Enum.Font.GothamBlack;txt.TextScaled=true;txt.Text=msg;txt.Parent=gui
 return txt
end
local function flash(parent:Instance,pos:Vector3,color:Color3)
 local p=F.part(parent,"Faíscas",V(.1,.1,.1),cf(pos),color)
 p.Transparency=1
 local e=Instance.new("ParticleEmitter")
 e.Rate=0;e.Lifetime=NumberRange.new(.25,.5);e.Speed=NumberRange.new(2,5)
 e.SpreadAngle=Vector2.new(140,140);e.Color=ColorSequence.new(color)
 e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.3),NumberSequenceKeypoint.new(1,0)})
 e.LightEmission=.65;e.Parent=p;e:Emit(15);Debris:AddItem(p,.65)
end
local function projectile(parent:Instance,from:Vector3,to:Vector3,color:Color3,card:boolean)
 local size=if card then V(1.35,.12,1.9) else V(.6,.6,.6)
 local p=F.part(parent,if card then "Carta em voo" else "Golpe direto",size,cf(from),color,if card then Enum.PartType.Block else Enum.PartType.Ball)
 p.Material=Enum.Material.Neon
 Tween:Create(p,TweenInfo.new(.30,Enum.EasingStyle.Quad,Enum.EasingDirection.InOut),{CFrame=cf(to)*CFrame.Angles(0,0,.22)}):Play()
 Debris:AddItem(p,.32)
end
export type Figure={rig:F.Rig,unit:T.Unit,sword:Model?}
export type World={model:Model,at:CFrame,target:CFrame}
local W=require(script.Parent.Mundos)
local A=require(script.Parent.Avatares)
local Biomes=require(script.Parent.Biomas)
local Framing=require(script.Parent.EnquadramentoCamera)
local P=require(script.Parent.PosicoesArena)
local Slot=require(script.Parent.SlotFeedback)
local Scene={}
local Mark=require(script.Parent.Marcadores)
function Scene.open(g:T.Match,seat:number,onPick:(number,number)->(),userIds:{number}?,onAttack:((number)->())?,onBlank:(()->())?)
 local formation=g.cfg.profile=="Arena"
 local cam=assert(workspace.CurrentCamera)
 local oldFovMode=cam.FieldOfViewMode
 local oldType,oldSubject,oldFov,oldPose,oldFocus=cam.CameraType,cam.CameraSubject,cam.FieldOfView,cam.CFrame,cam.Focus
 local oldMouse=Input.MouseBehavior
 local origin=oldPose.Position+V(0,1300,0)
 local scene=Instance.new("Model");scene.Name="AnimeCarss_MesaLocal";scene.Parent=workspace
 local function block(name:string,size:Vector3,pos:Vector3,color:Color3)
  return F.part(scene,name,size,cf(origin+pos),color)
 end
 -- Pavilhão de fantasia isolado, sem alterar Lighting nem o mapa original.
 block("Piso do pavilhão",V(210,1,135),V(0,-4.4,-6),rgb(116,139,89))
 local rug=block("Tapete de folhas",V(78,.22,42),V(0,-3.78,4),rgb(172,192,116))
 local function rugLine(a:Vector3,b:Vector3,width:number,col:Color3)
  F.part(scene,"Traço de tapete",V(width,.03,(b-a).Magnitude),cf(origin+(a+b)*.5,origin+b),col)
 end
 for _,sign in ipairs({-1,1}) do
  rugLine(V(sign*24,-3.65,-16),V(sign*36,-3.65,23),.25,rgb(91,129,75))
  for i=1,5 do
   local z=-15+i*6.2;local x=sign*(24+i*2.1)
   rugLine(V(x,-3.65,z),V(x-sign*8,-3.65,z-4),.18,rgb(104,147,80))
   rugLine(V(x,-3.65,z),V(x+sign*5,-3.65,z-3),.18,rgb(104,147,80))
  end
 end
 block("Estrado do duelista",V(76,3.35,7),V(0,-2.23,if formation then -13.4 else -10),rgb(108,77,53))
 block("Estrado do jogador",V(76,3.35,7),V(0,-2.23,if formation then 24 else 21),rgb(108,77,53))
 local ids=userIds or {}
 local rival=A.make(scene,ids[3-seat],"Rival")
 local own=A.make(scene,ids[seat] or game:GetService("Players").LocalPlayer.UserId,"Jogador")
 local worlds:{World}={}
 local pads:{[number]:Part}={}
 local figures:{[number]:Figure}={}
 local baseColors:{[number]:Color3}={}
 local labels:{[number]:TextLabel}={}
 local dies:{[number]:boolean}={}
 local pulseStart=0
 local movingKey=0
 local hitKey=0
 local rivalAction=""
 local rivalSalt=0
 local currentView=seat
 local opponentX=0
 local destroyed=false
 local focus=0
 local framed=false
 local startTime=os.clock()
 local desiredZoom=0
 local ownShot=false
 local inspectedOwner,inspectedLane=0,0
 local inspectedPose:CFrame?=nil;local inspectedCenter=Vector3.zero
 local inspectedSize=Vector2.zero;local inspectedBase=Vector3.zero
 local faded:{[BasePart]:number}={}
 local function restoreDecor()
  for part,value in pairs(faded) do if part.Parent then part.LocalTransparencyModifier=value end end
  table.clear(faded)
 end
 local markedAtt,markedTarget=0,0
 local ringA:Model?=nil;local ringB:Model?=nil
 local combatFrom:Vector3?=nil;local combatTo:Vector3?=nil
 local result=0
 local function key(owner:number,i:number):number return (owner-1)*24+i end
 local function padFor(owner:number,i:number):Part return pads[key(if owner==seat then 1 else 2,i)] end
 local light=block("Luz da mesa",V(.1,.1,.1),V(0,17,2),rgb(255,255,255))
 light.Transparency=1
 local lamp=Instance.new("PointLight");lamp.Range=55;lamp.Brightness=.35;lamp.Shadows=false;lamp.Parent=light
 local function addWorld(index:number)
  local theme=themes[index]
  local tint=theme[2] :: Color3
  local w=Instance.new("Model");w.Name=tostring(theme[1]);w.WorldPivot=cf();w.Parent=scene
  local function piece(name:string,size:Vector3,pos:Vector3,col:Color3)
   return F.part(w,name,size,cf(pos),col)
  end
  piece("Moldura",V(7.34,.85,9.8),V(0,-.55,0),rgb(87,61,48)).Material=Enum.Material.Wood
  piece("Terreno",V(7.14,.28,9.52),V(0,0,0),tint)
  piece("Fronteira",V(6.9,.06,.11),V(0,.16,0),rgb(246,220,157))
  for side=1,2 do
   for column=1,2 do
    local lane=(index-1)*2+column
    local p=piece("Posição "..side.."-"..lane,V(3.27,.18,4.05),V((column-1.5)*3.48,.22,if side==1 then 2.3 else -2.3),tint:Lerp(rgb(32,47,54),if side==1 then .19 else .32))
    local k=key(side,lane)
    pads[k]=p;baseColors[k]=p.Color;p.CanQuery=true;p:SetAttribute("Lado",side);p:SetAttribute("Coluna",lane)
   end
  end
  -- Pequenos marcos geométricos no fundo distinguem os biomas.
  local accent=tint:Lerp(rgb(255,241,185),.4)
  local function gem(x:number,h:number,glow:boolean)
   local p=piece("Cristal",V(.42,h,.42),V(x,.18+h/2,-4.5),accent)
   p.Orientation=V(0,38,18)
   if glow then p.Material=Enum.Material.Neon end
  end
  if index==1 or index==5 then
   for j=1,(if index==5 then 3 else 1) do
    local x=-2.9+(j-1)*.74
    piece("Tronco",V(.24,.65,.24),V(x,.45,-4.46),rgb(108,82,58)).Material=Enum.Material.Wood
    local crown=piece("Copa",V(.83,1.02,.70),V(x,.99,-4.5),accent)
    crown.Shape=Enum.PartType.Ball
   end
  elseif index==2 then
   for j=1,3 do
    piece("Arenito",V(1.38-j*.22,.30,.58),V(-2.6,.18+j*.28,-4.45),accent)
   end
  elseif index==3 or index==6 then
   for j=1,3 do
    local rock=piece("Basalto",V(.57,.50+j*.21,.52),V(-3+j*.46,.48,-4.45),rgb(61,53,70))
    rock.Orientation=V(9,j*21,-11)
   end
   gem(-2.12,1.03,true)
  elseif index==7 then
   for _,x in ipairs({-2.85,-1.65}) do piece("Coluna",V(.28,1.18,.31),V(x,.75,-4.45),accent) end
   piece("Arquitrave",V(1.65,.25,.4),V(-2.25,1.43,-4.45),accent)
  else
   for j=1,3 do gem(-3+j*.4,.6+j*.26,index==8) end
  end
  local sign=piece("Nome do mundo",V(.1,.1,.1),V(0,.34,-4.7),tint);sign.Transparency=1
  labels[index]=placard(sign,w.Name,76,14,.5)
  local dest=cf(origin+V((index-(g.lanes/2+1)/2)*7.55,0,0))
  local at=dest*cf(0,-4,0)
  w:PivotTo(at);worlds[index]={model=w,at=at,target=dest}
 end
 local terrainColors=Biomes.colors
 local floors:{[number]:Part}={}
 local terrainLabels:{[number]:TextLabel}={}
 local decorated:{[number]:number}={}
 local markers:{[number]:Slot.Marker}={}
 local selectedSlot=0
 local validPads:{Instance}={}
 local hovered:Slot.Marker?=nil
 local function addFormation(index:number,count:number)
  local w=Instance.new("Model");w.Name="Mundo "..index;w.WorldPivot=cf();w.Parent=scene
  -- Mesa artesanal, frisos em camadas e cantos arredondados.
  F.part(w,"Silhueta da mesa",V(P.width,1.40,21.1),cf(0,-.86,0),rgb(69,47,40))
  F.part(w,"Madeira esculpida",V(P.width-.20,1.19,20.95),cf(0,-.78,0),rgb(145,88,49))
  F.part(w,"Friso dourado",V(P.width-.12,.16,20.92),cf(0,-.19,0),rgb(214,163,83))
  F.part(w,"Leito da projeção",V(P.width-.40,.20,20.65),cf(0,-.09,0),rgb(79,105,86))
  F.part(w,"Fronteira",V(P.width-.40,.035,.13),cf(0,.251,0),rgb(235,203,133))
  for _,sign in ipairs({-1,1}) do
   local x=sign*(P.width*.5-.13)
   F.part(w,"Friso lateral",V(.34,.32,20.75),cf(x,-.10,0),rgb(162,101,58))
   for _,z in ipairs({-10.2,0,10.2}) do
    F.part(w,"Canto arredondado",V(.51,.50,.51),cf(x,-.07,z),rgb(222,171,91),Enum.PartType.Ball)
   end
  end
  for side=1,2 do
   local sign=if side==1 then 1 else -1
   local floor=F.part(w,"Projeção contínua",V(P.width-.55,.12,10.15),cf(0,.18,sign*5.15),rgb(100,140,100));floors[key(side,index)]=floor
   for row=1,2 do
    for depth=1,3 do
     local pos=W.pos((index-1)*2+row,depth)
     local x,z=P.offset(row,depth,side)
     local p=F.part(w,"Slot "..P.name(row,depth),V(P.slotWidth,.23,P.slotDepth),cf(x,.16,z),rgb(110,132,104))
     p:SetAttribute("Lado",side);p:SetAttribute("Coluna",pos);p:SetAttribute("Faixa",(index-1)*2+row);p:SetAttribute("Profundidade",depth);p:SetAttribute("SlotArena",true)
     p.CanQuery=true;p.Transparency=1;p.CastShadow=false;pads[key(side,pos)]=p
     markers[key(side,pos)]=Slot.make(p,P.name(row,depth))
    end
   end
   local anchor=F.part(w,"Placa",V(.1,.1,.1),cf(0,.35,sign*10.15),rgb(0,0,0))
   anchor.Transparency=1;local title=placard(anchor,"",83,16,.1);title.BackgroundTransparency=1;title.TextStrokeTransparency=0;terrainLabels[key(side,index)]=title
  end
  local dest=cf(origin+V((index-(count+1)/2)*P.spacing,0,0))
  local at=dest*cf(0,-4,0);w:PivotTo(at)
  worlds[index]={model=w,at=at,target=dest}
 end
 local function sync(view:number)
  if currentView~=view then
   currentView=view
   if rival.model then rival.model:Destroy() else rival.fallback.model:Destroy() end
   if own.model then own.model:Destroy() else own.fallback.model:Destroy() end
   rival=A.make(scene,ids[3-view],"Rival");own=A.make(scene,ids[view] or game:GetService("Players").LocalPlayer.UserId,"Jogador")
  end
  seat=view
  rivalSalt=(3-seat)*.65
  local count=g.lanes/2
  local spacing=7.55
  if formation then
   count=g.lanes/6;spacing=P.spacing
   for i=#worlds+1,count do addFormation(i,count) end
   for side=1,2 do
    local owner=if side==1 then seat else 3-seat
    for i,world in ipairs(g.players[owner].worlds) do
     local tint=terrainColors[world] :: Color3
     terrainLabels[key(side,i)].Text=W.names[world]
     local floor=floors[key(side,i)]
     local dk=key(side,i)
     if decorated[dk]~=world then
      Biomes.paint(floor,world)
      local wm=worlds[i].model;local old=wm:FindFirstChild("Bioma"..side);if old then old:Destroy() end
      local temp=Instance.new("Model");temp.WorldPivot=cf();temp.Parent=wm
      Biomes.decorate(temp,world,side);temp:PivotTo(wm:GetPivot())
      local folder=temp:FindFirstChild("Bioma"..side);if folder then folder.Parent=wm end;temp:Destroy()
      decorated[dk]=world
     end
     for row=1,2 do for depth=1,3 do
      local k=key(side,W.pos((i-1)*2+row,depth))
      baseColors[k]=tint:Lerp(rgb(42,48,55),depth*.045)
      pads[k].Color=baseColors[k];pads[k].Material=Enum.Material.SmoothPlastic
     end end
    end
   end
  else
   for i=#worlds+1,count do addWorld(i) end
  end
  for i,w in ipairs(worlds) do w.target=cf(origin+V((i-(count+1)/2)*spacing,0,0)) end
  for owner=1,2 do
   for i=1,g.lanes do
    local k=key(owner,i)
    local u=g.players[owner].field[i]
    local f=figures[k]
    if f and f.unit~=u then f.rig.model:Destroy();if f.sword then f.sword:Destroy() end;figures[k]=nil end
    if u then
     if not figures[k] then
      local rig=F.make(scene,u.id,1+.065*(C[u.id].cost-1),false)
      figures[k]={rig=rig,unit=u,sword=nil}
     end
     for _,part in ipairs(figures[k].rig.model:GetDescendants()) do
      if part:IsA("BasePart") then
       part.CanQuery=true;part:SetAttribute("Lado",if owner==seat then 1 else 2);part:SetAttribute("Coluna",i)
      end
     end
     local fNow=figures[k]
     local ready=owner==seat and g.turn==seat and g.winner==0 and g.choosing==0 and R.ready(g,u)
     if ready and not fNow.sword then local sword=Mark.sword(scene,1,i);sword:PivotTo(cf(padFor(owner,i).Position+V(.93,1.15,0)));fNow.sword=sword
     elseif not ready and fNow.sword then fNow.sword:Destroy();fNow.sword=nil end
    end
   end
  end
 end
 local function inspect(owner:number,lane:number)
  restoreDecor();inspectedOwner,inspectedLane=owner,lane;inspectedPose=nil
 end
 local function highlight(slot:number,att:number,targetLane:number?)
  markedAtt=att;markedTarget=targetLane or 0
  if markedAtt>0 and not ringA then ringA=Mark.ring(scene,"Atacante selecionado") end
  if markedAtt==0 and ringA then ringA:Destroy();ringA=nil end
  if markedTarget>0 and not ringB then ringB=Mark.ring(scene,"Alvo selecionado") end
  if markedTarget==0 and ringB then ringB:Destroy();ringB=nil end
  selectedSlot=slot;table.clear(validPads)
  if formation and slot>0 and focus>0 then
   local id=g.players[seat].hand[slot]
   if id then
    local index=table.find(g.players[seat].worlds,C[id].world)
    if index then focus=index end
   end
  end
  if hovered then Slot.hover(hovered,false);hovered=nil end
  for side=1,2 do
   local owner=if side==1 then seat else 3-seat
   for i=1,g.lanes do
    local k=key(side,i);local p=pads[k];local valid=false
    local u=g.players[owner].field[i]
    if side==1 and slot>0 then
     local id=g.players[seat].hand[slot]
     if id then
      if formation then
       -- Troca continua possível pelo clique na tropa; não é uma casa livre.
       valid=not u and R.check(g,seat,{kind="summon",lane=i,card=slot})==nil
      else
       local kind=if C[id].from then "evolve" elseif u then "swap" else "summon"
       valid=R.check(g,seat,{kind=kind,lane=i,card=slot})==nil
      end
     end
    end
    if p and baseColors[k] then
     if formation then
      p.Transparency=1
      Slot.set(markers[k],valid,u~=nil,baseColors[k])
      if valid then table.insert(validPads,p) end
     else p.Color=if valid then baseColors[k]:Lerp(rgb(244,217,147),.50) else baseColors[k] end
    end
   end
  end
 end
 local function frame(delta:number)
  if g.lanes<=4 then focus=0;return end
  focus=(focus+delta)%(math.ceil(g.lanes/(if formation then 6 else 4))+1)
 end
 local function hitAt(pos:Vector2):BasePart?
  local ray=cam:ViewportPointToRay(pos.X,pos.Y)
  local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Include
  if formation and selectedSlot>0 and #validPads>0 then
   rp.FilterDescendantsInstances=validPads
   local hit=workspace:Raycast(ray.Origin,ray.Direction*750,rp)
   if hit and hit.Instance:IsA("BasePart") then
    -- O centro elevado do disco é a referência visual do clique, não um alvo atrás da tropa.
    local pad=hit.Instance
    local center=pad.Position+V(0,.223,0)
    local q=cam:WorldToViewportPoint(center)
    local edge=cam:WorldToViewportPoint(center+V(1.15,0,0))
    local radius=math.abs(edge.X-q.X)
    if (pos-Vector2.new(q.X,q.Y)).Magnitude<=radius*1.05 then return pad end
   end
  end
  rp.FilterDescendantsInstances={scene}
  local hit=workspace:Raycast(ray.Origin,ray.Direction*750,rp)
  return if hit and hit.Instance:IsA("BasePart") then hit.Instance else nil
 end
 local function pick(pos:Vector2)
  if destroyed then return end
  local hit=hitAt(pos)
  if hit then
   local side=hit:GetAttribute("Lado");local i=hit:GetAttribute("Coluna")
   if type(side)=="number" and type(i)=="number" then
    if hit:GetAttribute("Espada")==true and side==1 and onAttack and selectedSlot==0 then onAttack(i) else onPick(if side==1 then seat else 3-seat,i) end
    return
   end
  end
  if onBlank then onBlank() end
 end
 local hoverConn=Input.InputChanged:Connect(function(io)
  if io.UserInputType~=Enum.UserInputType.MouseMovement or selectedSlot==0 or not formation then return end
  local hit=hitAt(Input:GetMouseLocation());local nextMarker:Slot.Marker?=nil
  if hit and hit:GetAttribute("SlotArena")==true and hit:GetAttribute("Lado")==1 then
   local lane=hit:GetAttribute("Coluna")
   if type(lane)=="number" then nextMarker=markers[key(1,lane)] end
  end
  if hovered~=nextMarker then
   if hovered then Slot.hover(hovered,false) end
   hovered=nextMarker;if hovered then Slot.hover(hovered,true) end
  end
 end)
 local mouse=Input.InputBegan:Connect(function(io,used)
  if not used and io.UserInputType==Enum.UserInputType.MouseButton1 then pick(Input:GetMouseLocation()) end
 end)
 local touch=Input.TouchTapInWorld:Connect(function(pos,used) if not used then pick(pos) end end)
 cam.CameraType=Enum.CameraType.Scriptable
 cam.FieldOfViewMode=Enum.FieldOfViewMode.Vertical;cam.FieldOfView=42
 Input.MouseBehavior=Enum.MouseBehavior.Default
 CAS:BindActionAtPriority("AnimeCarssMovement",function() return Enum.ContextActionResult.Sink end,false,Enum.ContextActionPriority.High.Value+10,table.unpack(Enum.PlayerActions:GetEnumItems()))
 sync(seat)
 local elapsed=0
 local strategicPose:CFrame?=nil;local strategicCenter=Vector3.zero
 local strategicSize=Vector2.zero;local strategicLanes=-1;local strategicFocus=-1
 local conn=Run.RenderStepped:Connect(function(dt)
  if destroyed then return end
  local t=os.clock()-startTime
  local alpha=1-math.exp(-dt*6)
  for _,w in ipairs(worlds) do
   if (w.target.Position-w.at.Position).Magnitude>.005 then w.at=w.at:Lerp(w.target,alpha);w.model:PivotTo(w.at) end
  end
  local aspect=cam.ViewportSize.X/math.max(1,cam.ViewportSize.Y)
  local n=if focus==0 then g.lanes else 4
  local aimX=if focus==0 then 0 else ((focus-.5)*4-g.lanes*.5)*3.775
  if formation then
   local bands=g.lanes/6
   n=(if focus==0 then bands else 1)*P.spacing/3.775
   aimX=if focus==0 then 0 else (focus-(bands+1)/2)*P.spacing
  end
  local d=math.max(27,(n*3.775+6)/(2*math.tan(math.rad(21))*aspect)+4)
  if formation then d=math.max(25,(n*3.775+5)/(2*math.tan(math.rad(21))*aspect)+3) end
  local age=os.clock()-pulseStart
  local beat=math.sin(math.pi*math.clamp(age/.52,0,1))
  local zoom=desiredZoom*beat
  local cinematic=if ownShot then beat else 0
  local target=origin+V(aimX,1.35,1.0+cinematic*5)
  local cpos=origin+V(aimX,1.35+d*(if formation then .81 else .45)+cinematic*3,d*(if formation then .78 else .91)-zoom+cinematic*6)
  if formation then
   if not strategicPose or strategicSize~=cam.ViewportSize or strategicLanes~=g.lanes or strategicFocus~=focus then
    local half=if focus==0 then (g.lanes/6)*P.spacing*.5 else P.spacing*.5
    local points:{Vector3}={}
    -- Reserva o HUD superior e a mão inferior em todos os tamanhos de tela.
    for _,x in ipairs({-half,half}) do for _,z in ipairs({-P.halfDepth,P.halfDepth}) do
     table.insert(points,origin+V(aimX+x,.25,z));table.insert(points,origin+V(aimX+x,3.1,z))
    end end
    table.insert(points,origin+V(aimX,5.2,-13.4))
    strategicPose,strategicCenter=Framing.fit(points,V(0,1.12,1),cam.ViewportSize,42,{left=.075,right=.925,top=.14,bottom=.69},.96)
    strategicSize=cam.ViewportSize;strategicLanes=g.lanes;strategicFocus=focus
   end
   local normal=assert(strategicPose)
   cpos=normal.Position;target=strategicCenter
  end
  -- Enquadramento estável, sem cortar cabeça/arma e sem aproximar por colisão.
  local inspectionPose:CFrame?=nil
  if inspectedLane>0 then
   local f=figures[key(inspectedOwner,inspectedLane)]
   if f and g.players[inspectedOwner].field[inspectedLane] then
    local pad=padFor(inspectedOwner,inspectedLane)
    local dir=if inspectedOwner==seat then -1 else 1
    if not inspectedPose or inspectedSize~=cam.ViewportSize or (pad.Position-inspectedBase).Magnitude>.30 then
     -- Garante uma pose mundial válida mesmo no primeiro frame de inspeção.
     local base=cf(pad.Position+V(0,.13,0))*CFrame.Angles(0,if dir==-1 then math.pi else 0,0)
     F.pose(f.rig,base,t,0,0,0)
     restoreDecor()
     local blockers:{BasePart}
     inspectedPose,inspectedCenter,blockers=Framing.choose(f.rig.model,V(0,0,dir),cam.ViewportSize,42,scene)
     for _,part in ipairs(blockers) do faded[part]=part.LocalTransparencyModifier;part.LocalTransparencyModifier=1 end
     inspectedSize=cam.ViewportSize;inspectedBase=pad.Position
    end
    inspectionPose=inspectedPose;target=inspectedCenter
   else inspectedLane=0;inspectedPose=nil;restoreDecor() end
  elseif combatFrom and combatTo and age<.74 then
   local middle=(combatFrom+combatTo)*.5
   local distance=(combatFrom-combatTo).Magnitude
   target=target:Lerp(middle,beat*.75)
   cpos=cpos:Lerp(middle+V(5+distance*.35,5+distance*.35,7+distance*.25),beat*.72)
  end
  local pose=inspectionPose or (if formation and not (combatFrom and combatTo and age<.74) then assert(strategicPose) else cf(cpos,target))
  cam.CFrame=if framed then cam.CFrame:Lerp(pose,alpha) else pose
  framed=true;cam.Focus=cf(target);cam.FieldOfView=42
  opponentX+=(aimX-opponentX)*alpha
  local rivalBase=cf(origin+V(opponentX,-.35,if formation then -13.4 else -10.7))
  local lose=if result==seat then .8 else 0
  local win=if result==3-seat then .85 else 0
  A.pose(rival,rivalBase,t+rivalSalt,win+(if rivalAction=="cast" or rivalAction=="end" or rivalAction=="strike" then beat else 0),lose+(if rivalAction=="hurt" then beat else 0))
  A.pose(own,cf(origin+V(opponentX,-.35,if formation then 24 else 21))*CFrame.Angles(0,math.pi,0),t,if rivalAction=="cast" then 0 else beat*.35,0)
  elapsed+=dt
  if elapsed<1/30 then return end
  elapsed=0
  for k,f in pairs(figures) do
   local u=f.unit;local pad=padFor(u.owner,u.lane)
   local dir=if u.owner==seat then -1 else 1
   local lunge=if movingKey==k then beat*math.min(5.0,if combatFrom and combatTo then (combatTo-combatFrom).Magnitude*.6 else 2.3) else 0
   local hurt=if hitKey==k then beat else 0
   local drop=if dies[k] then math.clamp((age-.26)/.32,0,1) else 0
   local pos=pad.Position+V(0,.13-drop*.95,dir*(lunge-hurt*.3))
   local base=cf(pos)*CFrame.Angles(drop*1.3,if dir==-1 then math.pi else 0,0)
   F.pose(f.rig,base,t,if movingKey==k then beat else 0,hurt,0)
   local sword=f.sword
   if sword then
    local ready=u.owner==seat and g.turn==seat and R.ready(g,u) and g.winner==0 and inspectedLane==0
    sword:PivotTo(if ready then cf(pos+V(.93,1.15,0))*CFrame.Angles(0,if dir==-1 then math.pi else 0,-.38) else cf(origin+V(0,-100,0)))
   end
  end
  local aRing=ringA;local bRing=ringB
  if aRing and markedAtt>0 then aRing:PivotTo(cf(padFor(seat,markedAtt).Position+V(0,.15,0))) end
  if bRing and markedTarget>0 then
   bRing:PivotTo(cf(padFor(3-seat,markedTarget).Position+V(0,.15,0)))
   bRing:ScaleTo(1+.055*math.sin(t*5))
  end
  for i,label in pairs(labels) do label.Visible=(focus==0 or focus==math.ceil(i/2)) and (g.lanes<=8 or focus~=0) end
 end)
 local function animate(actor:number,a:T.Action,e:T.Event?,screenPoint:Vector2?,healed:number?)
  restoreDecor();table.clear(dies);movingKey=0;hitKey=0;rivalAction="";combatFrom=nil;combatTo=nil;inspectedLane=0;pulseStart=os.clock();desiredZoom=.6;ownShot=actor==seat and a.kind~="endTurn"
  local i=a.lane or 1
  local source=padFor(actor,i).Position+V(0,1.4,0)
  local dest=padFor(3-actor,a.target or i).Position+V(0,1.4,0)
  if a.kind=="fusion" then return end
  if a.kind=="attack" and e then
   movingKey=key(actor,i)
   local direct=e.target=="Jogador "..(3-actor)
   if direct then
    dest=if actor==seat then origin+V(opponentX,5,if formation then -13.4 else -8) else origin+V(opponentX,3,if formation then 24 else 21)
    rivalAction=if actor==seat then "hurt" else "strike"
    projectile(scene,source,dest,rgb(255,197,92),false)
   else
    hitKey=key(3-actor,a.target or i);dies[hitKey]=e.after==0
    if actor~=seat then rivalAction="strike" end
   end
   combatFrom=source;combatTo=dest
   local function impact()
    if destroyed then return end
    flash(scene,dest,rgb(255,183,88))
    local pin=F.part(scene,"Dano",V(.1,.1,.1),cf(dest),rgb(255,255,255));pin.Transparency=1
    local damage=placard(pin,"−"..e.final,88,44,.6);damage.TextColor3=rgb(255,213,112);damage.BackgroundTransparency=1;damage.TextStrokeTransparency=0
    Tween:Create(pin,TweenInfo.new(.52),{Position=dest+V(0,2.3,0)}):Play();Tween:Create(damage,TweenInfo.new(.52),{TextTransparency=1,TextStrokeTransparency=1}):Play();Debris:AddItem(pin,.55)
   end
   task.delay(.22,impact)
  elseif a.kind=="support" then
   local ally=padFor(actor,a.target or i).Position+V(0,1.3,0)
   flash(scene,ally,rgb(140,210,149))
   local pin=F.part(scene,"Cura",V(.1,.1,.1),cf(ally),rgb(255,255,255));pin.Transparency=1
   local txt=placard(pin,if healed then "+"..healed.." PV" else "Cura",76,30,.5)
   txt.BackgroundTransparency=1;txt.TextColor3=rgb(141,247,166);txt.TextStrokeTransparency=0
   Tween:Create(pin,TweenInfo.new(.50),{Position=ally+V(0,1.7,0)}):Play()
   Tween:Create(txt,TweenInfo.new(.50),{TextTransparency=1,TextStrokeTransparency=1}):Play();Debris:AddItem(pin,.53)
  elseif a.kind~="endTurn" then
   rivalAction=if actor~=seat then "cast" else ""
   local from=origin+V(opponentX+1,4.3,-7)
   if actor==seat then
    local p=screenPoint or Vector2.new(cam.ViewportSize.X*.5,cam.ViewportSize.Y*.85)
    local ray=if screenPoint then cam:ScreenPointToRay(p.X,p.Y) else cam:ViewportPointToRay(p.X,p.Y);from=ray.Origin+ray.Direction*6
   end
   projectile(scene,from,source,rgb(255,217,135),true)
   task.delay(.3,function() if not destroyed then local unit=g.players[actor].field[i]
    local tier=if unit then C[unit.id].cost else 1
    local colors={rgb(126,224,208),rgb(253,185,97),rgb(163,162,255),rgb(255,126,213)}
    flash(scene,source,colors[tier] or colors[1]) end end)
  elseif actor~=seat then rivalAction="end" end
 end
 local function close()
  if destroyed then return end
  restoreDecor();destroyed=true;conn:Disconnect();mouse:Disconnect();touch:Disconnect();hoverConn:Disconnect();scene:Destroy()
  CAS:UnbindAction("AnimeCarssMovement");Input.MouseBehavior=oldMouse
  cam.FieldOfViewMode=oldFovMode;cam.FieldOfView=oldFov;cam.CFrame=oldPose;cam.Focus=oldFocus
  if oldSubject and oldSubject.Parent then cam.CameraSubject=oldSubject end
  cam.CameraType=oldType
 end
 return {sync=sync,highlight=highlight,inspect=inspect,animate=animate,close=close,frame=frame,
 hitAt=hitAt,region=function() return focus end,ending=function(w:number) result=w end}
end
return Scene
