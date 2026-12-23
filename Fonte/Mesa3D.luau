--!strict
local F=require(script.Parent.Figuras)
local Art=require(script.Parent.ArteHUD)
local Anime=require(script.Parent.TropasAnime)
local Hair=require(script.Parent.Cabelos)
local Orientation=require(script.Parent.OrientacaoPersonagem)
local Attacks=require(script.Parent.AtaquesAnime)
local Cine=require(script.Parent.Cinematica)
local AttackCamera=require(script.Parent.CameraAtaque)
local T=require(script.Parent.Types)
local C=require(script.Parent.CardCatalog).cards
local R=require(script.Parent.Regras)
local Run=game:GetService("RunService")
local Input=game:GetService("UserInputService")
local CAS=game:GetService("ContextActionService")
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local GuiService=game:GetService("GuiService")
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
 e.LightEmission=.65;e.Parent=p;e:Emit(if Input.TouchEnabled then 6 else 15);Debris:AddItem(p,.65)
end
local function projectile(parent:Instance,from:Vector3,to:Vector3,color:Color3,card:boolean)
 local size=if card then V(1.35,1.89,.08) else V(.6,.6,.6)
 local p=F.part(parent,if card then "Carta em voo" else "Golpe direto",size,cf(from),color,if card then Enum.PartType.Block else Enum.PartType.Ball)
 if card then Art.back(p) else p.Material=Enum.Material.Neon end
 Tween:Create(p,TweenInfo.new(.30,Enum.EasingStyle.Quad,Enum.EasingDirection.InOut),{CFrame=cf(to)*CFrame.Angles(0,0,.22)}):Play()
 Debris:AddItem(p,.32)
end
export type Figure={born:number,restore:boolean,last:number,rig:F.Rig,unit:T.Unit,sword:Model?}
export type World={model:Model,at:CFrame,target:CFrame}
local W=require(script.Parent.Mundos)
local A=require(script.Parent.Avatares)
local Biomes=require(script.Parent.Biomas)
local Framing=require(script.Parent.EnquadramentoCamera)
local P=require(script.Parent.PosicoesArena)
local Slot=require(script.Parent.SlotFeedback)
local SelectRay=require(script.Parent.SelecaoArena)
local Preview=require(script.Parent.PreviaCombate)
local Guide=require(script.Parent.GuiaCombate)
local Scene={}
local Background=require(script.Parent.CenarioDuelo)
local Impact=require(script.Parent.Impactos)
local Motion=require(script.Parent.Movimentos)
local Stage=require(script.Parent.Encenacao)
local FX=require(script.Parent.Efeitos3D)
local ImpactFX=require(script.Parent.ImpactoFX)
local Direction=require(script.Parent.Direcao3D)
local Cues=require(script.Parent.Coreografias)
local Audio=require(script.Parent.AudioVFX)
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
 -- Estádio original exclusivamente local, fora do tabuleiro. O mapa e
 -- Lighting ficam intactos; peças sem consulta/colisão não roubam seleção.
 Background.build(scene,origin,Input.TouchEnabled)
 -- As cadeiras substituem os estrados que deixavam os avatares em pé e afastados.
 local ids=userIds or {}
 local rival=A.make(scene,ids[3-seat],"Rival")
 local own=A.make(scene,ids[seat] or (game:GetService("Players").LocalPlayer :: Player).UserId,"Jogador")
 local worlds:{World}={}
 local pads:{[number]:Part}={}
 local figures:{[number]:Figure}={}
 local baseColors:{[number]:Color3}={}
 local labels:{[number]:TextLabel}={}
 local reactions:{[number]:{dir:Vector3,delay:number,strength:number,guard:boolean,visualGuard:string?,sasoriLift:boolean?,die:boolean,banish:boolean}}={}
 local effects=Instance.new("Folder");effects.Name="Sequência";effects.Parent=scene
 local shadows:{[number]:{edge:Part,body:Part}}={}
 local move:Stage.Move?=nil
 local copies:Stage.Copies={}
 local returned:{[number]:boolean}={}
 local pool=FX.new(scene,if Input.TouchEnabled then 136 else 242)
 local feedback=ImpactFX.new(cam)
 local mirrors=FX.new(scene,64)
 local ambient=FX.new(scene,if Input.TouchEnabled then 42 else 85)
 local clearAt=0
 local rate=1
 local track:Motion.Timeline?=nil
 local duration=.52
 local contact=.22
 local targets:{Vector3}={}
 local actionKind=""
 local pulseStart=0
 local movingKey=0
 local hitKey=0
 local special:Anime.Visual?=nil
 local chakra:Attacks.Effect?=nil
 local specialTarget:Vector3?=nil
 local animToken=0
 local attackShot:AttackCamera.Shot?=nil
 local activeCinematic=false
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
 -- Oculta localmente; guarda só o primeiro valor de cada peça para restoreDecor devolver.
 local function fade(parts:{BasePart})
  for _,part in ipairs(parts) do
   if faded[part]==nil then faded[part]=part.LocalTransparencyModifier end
   part.LocalTransparencyModifier=1
  end
 end
 local reduced=false
 local selecting=false
 local combatFrom:Vector3?=nil;local combatTo:Vector3?=nil
 local result=0
 local function key(owner:number,i:number):number return (owner-1)*24+i end
 -- Outras tropas inteiras (com a espada) e cada objeto de decoração inteiro, para a inspeção
 -- não deixar membros ou galhos soltos. Avatares e cadeiras ficam de fora: A.visible cuida deles.
 local function obstacles(skip:Figure):{{BasePart}}
  local groups:{{BasePart}}={}
  for _,other in pairs(figures) do
   if other~=skip then
    local parts:{BasePart}={}
    for _,p in ipairs(other.rig.model:GetDescendants()) do if p:IsA("BasePart") then table.insert(parts,p) end end
    local sword=other.sword
    if sword then for _,p in ipairs(sword:GetDescendants()) do if p:IsA("BasePart") then table.insert(parts,p) end end end
    table.insert(groups,parts)
   end
  end
  local decor:{[Instance]:{BasePart}}={}
  for _,p in ipairs(scene:GetDescendants()) do
   if p:IsA("BasePart") and p:GetAttribute("Decoracao")==true then
    local root:Instance=p
    while root.Parent and root.Parent~=scene and not root.Parent:IsA("Folder") do root=root.Parent :: Instance end
    local list=decor[root]
    if not list then list={};decor[root]=list;table.insert(groups,list) end
    table.insert(list,p)
   end
  end
  return groups
 end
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
  local fullDepth=P.halfDepth*2;local scale=P.scale
  local w=Instance.new("Model");w.Name="Mundo "..index;w.WorldPivot=cf();w.Parent=scene
  -- Mesa artesanal, frisos em camadas e cantos arredondados.
  F.part(w,"Silhueta da mesa",V(P.width,1.40,fullDepth+.5*scale),cf(0,-.86,0),rgb(69,47,40))
  F.part(w,"Madeira esculpida",V(P.width-.20,1.19,fullDepth+.35*scale),cf(0,-.78,0),rgb(145,88,49))
  F.part(w,"Friso dourado",V(P.width-.12,.16,fullDepth+.32*scale),cf(0,-.19,0),rgb(214,163,83))
  F.part(w,"Leito da projeção",V(P.width-.40,.20,fullDepth+.05*scale),cf(0,-.09,0),rgb(79,105,86))
  F.part(w,"Fronteira",V(P.width-.40,.035,.13),cf(0,.251,0),rgb(235,203,133))
  for _,sign in ipairs({-1,1}) do
   local x=sign*(P.width*.5-.13)
   F.part(w,"Friso lateral",V(.34,.32,fullDepth+.15*scale),cf(x,-.10,0),rgb(162,101,58))
   for _,z in ipairs({-.99*P.halfDepth,0,.99*P.halfDepth}) do
    F.part(w,"Canto arredondado",V(.51,.50,.51),cf(x,-.07,z),rgb(222,171,91),Enum.PartType.Ball)
   end
  end
  for side=1,2 do
   local sign=if side==1 then 1 else -1
   local floor=F.part(w,"Projeção contínua",V(P.width-.55,.12,P.halfDepth-.15*scale),cf(0,.18,sign*P.halfDepth*.5),rgb(100,140,100));floors[key(side,index)]=floor
   for row=1,2 do
    for depth=1,3 do
     local pos=W.pos((index-1)*2+row,depth)
     local x,z=P.offset(row,depth,side)
     local p=F.part(w,"Slot "..P.name(row,depth),V(P.slotWidth,.23,P.slotDepth),cf(x,P.padY,z),rgb(110,132,104))
     p:SetAttribute("Lado",side);p:SetAttribute("Coluna",pos);p:SetAttribute("Faixa",(index-1)*2+row);p:SetAttribute("Profundidade",depth);p:SetAttribute("SlotArena",true)
     p.CanQuery=true;p.Transparency=1;p.CastShadow=false;pads[key(side,pos)]=p
     markers[key(side,pos)]=Slot.make(p)
    end
   end
   local anchor=F.part(w,"Placa",V(.1,.1,.1),cf(0,.35,sign*(P.halfDepth-.15*scale)),rgb(0,0,0))
   anchor.Transparency=1;local title=placard(anchor,"",83,16,.1);title.BackgroundTransparency=1;title.TextStrokeTransparency=0;terrainLabels[key(side,index)]=title
  end
  local dest=cf(origin+V((index-(count+1)/2)*P.spacing,0,0))
  local at=if reduced then dest else dest*cf(0,-4,0);w:PivotTo(at)
  worlds[index]={model=w,at=at,target=dest}
 end
 local pendingMaterial=false
 local retryAt=0
 local function sync(view:number)
  pendingMaterial=false
  if currentView~=view then
   currentView=view
   A.destroy(rival);A.destroy(own)
   rival=A.make(scene,ids[3-view],"Rival");own=A.make(scene,ids[view] or (game:GetService("Players").LocalPlayer :: Player).UserId,"Jogador")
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
      Biomes.decorate(temp,world,side,reduced or Input.TouchEnabled);temp:PivotTo(wm:GetPivot())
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
    local hairUpgrade=f~=nil and u~=nil and f.unit==u and actionKind=="" and Hair.changed(f.rig.model)
    local preservedBorn=if hairUpgrade and f then f.born else nil
    if g.players[owner].away[i] then returned[k]=true end
    if f and (f.unit~=u or (u and f.rig.model.Name~=u.id) or (u and f.rig.missing and Anime.template(u.id)~=nil) or hairUpgrade) then
     if movingKey==k and actionKind~="transform" then Attacks.destroy(chakra);chakra=nil;special=nil;specialTarget=nil;animToken+=1 end
     f.rig.model:Destroy();if f.sword then f.sword:Destroy() end;figures[k]=nil end
    if u then
     if not figures[k] then
      local rig=F.make(scene,u.id,(if formation then P.troopScale else 1)*(1+.065*math.max(0,C[u.id].cost-1)),false)
      figures[k]={rig=rig,unit=u,sword=nil,born=if preservedBorn then preservedBorn elseif actionKind=="transform" then -10 else os.clock(),restore=returned[k]==true,last=-1}
      returned[k]=nil
      rig.model:SetAttribute("AnimeUID",u.uid)
      rig.model:SetAttribute("Visual",C[u.id].visual)
      rig.model:SetAttribute("Dono",owner)
      rig.model:SetAttribute("Coluna",i)
     end
     local instance=figures[k].rig.model
     local side=if owner==seat then 1 else 2
     -- Sincroniza todas as peças: acabamento tardio pode adicionar cabelo
     -- sem alterar o lado do Model.
     do
      instance:SetAttribute("Lado",side)
      instance:SetAttribute("AnimeShadowActive",u.channelUntil~=nil and u.channelUntil>g.round)
      instance:SetAttribute("AnimeShield",u.shield or 0)
      instance:SetAttribute("AnimeBuff",if u.buffUntil and u.buffUntil>g.round then u.buffAttack or 0 else 0)
      instance:SetAttribute("AnimeBlocked",u.blockedRound==g.round)
      for _,part in ipairs(instance:GetDescendants()) do
       if part:IsA("BasePart") then
        part.CanQuery=part.Transparency<.95 and part:GetAttribute("Auxiliar")~=true
        part:SetAttribute("Lado",side);part:SetAttribute("Coluna",i)
       end
      end
     end
     local fNow=figures[k]
     if fNow.rig.missing or Hair.waiting(fNow.rig.model) or Hair.changed(fNow.rig.model) then pendingMaterial=true end
     local ready=C[u.id].atk>0 and owner==seat and g.turn==seat and g.winner==0 and g.choosing==0 and R.ready(g,u) and u.blockedRound~=g.round
     if ready and not fNow.sword then local sword=Mark.sword(scene,1,i);sword:ScaleTo(if formation then P.troopScale else 1);sword:PivotTo(cf(padFor(owner,i).Position+V(.93,1.15,0)*P.troopScale));fNow.sword=sword
     elseif not ready and fNow.sword then fNow.sword:Destroy();fNow.sword=nil end
    end
    if formation then
     local marker=markers[key(if owner==seat then 1 else 2,i)]
     if marker then
      local current=figures[k]
      Slot.bind(marker,if u and current then current.rig.model else nil)
      Slot.effects(marker,if u then u.shield or 0 else 0,if u and u.buffUntil and u.buffUntil>g.round then u.buffAttack or 0 else 0,u~=nil and u.blockedRound==g.round)
     end
    end
   end
  end
 end
 local guide=Guide.new(scene)
 local guideAtt,guideRev,guideNeed=0,-1,0
 local guideKind="attack"
 local guideUid:number?=nil
 local guideOptions:{T.Target}={}
 local guideChosen:{T.Target}={}
 local guideHover:T.Target?=nil
 local sourceMarker:Slot.Marker?=nil
 local function clearGuide()
  if sourceMarker then Slot.source(sourceMarker,false);sourceMarker=nil end
  if guideAtt~=0 then
   -- Revogação imediata dos aros antigos, também se o snapshot mudou
   -- antes que o controlador termine de reconstruir a seleção.
   for _,d in ipairs(guideOptions) do
    local side=if d.owner==seat then 1 else 2
    local marker=markers[key(side,d.lane)]
    if marker then Slot.set(marker,false,false,false,g.players[d.owner].away[d.lane]~=nil) end
   end
   table.clear(validPads);selecting=false
  end
  Guide.clear(guide);guideAtt=0;guideRev=-1;guideNeed=0;guideUid=nil;guideHover=nil
  table.clear(guideOptions);table.clear(guideChosen)
 end
 local function refreshGuide()
  if guideAtt==0 or guideRev~=g.rev then clearGuide();return end
  local sourceUnit=g.players[seat].field[guideAtt]
  if not sourceUnit or sourceUnit.uid~=guideUid then clearGuide();return end
  local src=padFor(seat,guideAtt)
  local figure=figures[key(seat,guideAtt)]
  local targetsVisual:{Guide.Target}={}
  local used:{[string]:boolean}={}
  local function add(d:T.Target,picked:boolean)
   local id=if d.direct then "direct" else d.owner..":"..d.lane
   if used[id] then return end
   local preview=Preview.describe(g,seat,guideAtt,guideKind,d)
   if not preview then return end
   local pad=padFor(d.owner,d.lane)
   local point=if d.direct then origin+V(opponentX,1.45,(if d.owner==seat then 1 else -1)*(if formation then P.halfDepth+.65 else 8))
    else pad.Position+V(0,.62,0)
   table.insert(targetsVisual,{pad=pad,point=point,text=preview.text,selected=picked,direct=d.direct==true})
   used[id]=true
  end
  for _,d in ipairs(guideChosen) do add(d,true) end
  if #targetsVisual<guideNeed then
   if guideHover then add(guideHover,false)
   elseif #guideOptions==1 or (#guideOptions>0 and guideOptions[1].direct) then add(guideOptions[1],false) end
  end
  local sourceText:string?=nil
  if guideKind=="transform" then
   local info=Preview.describe(g,seat,guideAtt,guideKind,nil);sourceText=if info then info.text else nil
  end
  local cue=if guideKind=="support" and C[sourceUnit.id].special=="paralyze" then "paralyze" else guideKind
  Guide.draw(guide,src,if figure then figure.rig.model else nil,cue,targetsVisual,sourceText,reduced,Input.TouchEnabled)
 end
 local function inspect(owner:number,lane:number)
  clearGuide();restoreDecor();inspectedOwner,inspectedLane=owner,lane;inspectedPose=nil
 end
 local function highlight(slot:number,att:number,targetLane:number?,kind:string?,chosen:{T.Target}?)
  clearGuide()
  selecting=slot>0 or att>0
  local action=kind or "attack"
  local options:{T.Target}={}
  local need:number=0;local err:string?=nil
  if att>0 then options,need,err=R.options(g,seat,att,action) end
  if att>0 and focus>0 and (action~="attack" or #options>1) then focus=0 end
  selectedSlot=slot;table.clear(validPads)
  if formation and slot>0 and focus>0 then
   local id=g.players[seat].hand[slot]
   if id then
    local world=C[id].world
    local index=if world then table.find(g.players[seat].worlds,world) else nil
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
       local handKind=if C[id].from then "evolve" elseif u then "swap" else "summon"
       valid=R.check(g,seat,{kind=handKind,lane=i,card=slot})==nil
      end
     end
    end
    if p and baseColors[k] then
     if formation then
      p.Transparency=1
      local picked=false
      for _,d in ipairs(options) do
       if d.owner==owner and d.lane==i then valid=true;break end
      end
      if chosen then
       for _,d in ipairs(chosen) do if d.owner==owner and d.lane==i then picked=true end end
      elseif side==2 and i==targetLane then picked=true end
      Slot.set(markers[k],valid,picked,action=="support" and owner==seat,g.players[owner].away[i]~=nil,u==nil)
      if valid then table.insert(validPads,p) end
     else p.Color=if valid then baseColors[k]:Lerp(rgb(244,217,147),.50) else baseColors[k] end
    end
   end
  end
  local sourceUnit=if att>0 then g.players[seat].field[att] else nil
  if att>0 and not err and sourceUnit then
   guideAtt=att;guideRev=g.rev;guideNeed=need;guideKind=action;guideUid=sourceUnit.uid;guideOptions=options
   for _,d in ipairs(chosen or {}) do
    for _,valid in ipairs(options) do
     if d.owner==valid.owner and d.lane==valid.lane and d.uid==valid.uid then table.insert(guideChosen,valid);break end
    end
   end
   if formation then sourceMarker=markers[key(1,att)];if sourceMarker then Slot.source(sourceMarker,true) end end
   refreshGuide()
  end
 end
 local function frame(delta:number)
  if g.lanes<=4 then focus=0;return end
  focus=(focus+delta)%(math.ceil(g.lanes/(if formation then 6 else 4))+1)
 end
 local function hitAt(pos:Vector2,hoverOnly:boolean?):BasePart?
  if pos.X<0 or pos.Y<0 or pos.X>cam.ViewportSize.X or pos.Y>cam.ViewportSize.Y then return nil end
  local ray=cam:ViewportPointToRay(pos.X,pos.Y)
  local originRay,direction=ray.Origin,ray.Direction
  local range=750
  -- O aro pertence ao plano da mesa: a projeção é uma elipse, não
  -- um círculo que também aceitaria cliques nas tropas vizinhas.
  if formation and selecting and #validPads>0 then
   local selected:BasePart?=nil;local nearest=range
   for _,candidate in ipairs(validPads) do if candidate:IsA("BasePart") and candidate.Parent and (focus==0 or W.world(candidate:GetAttribute("Coluna") :: number)==focus or not formation) then
    local t=SelectRay.ring(originRay,direction,candidate.Position+V(0,P.ringY,0),P.radius*1.05,nearest)
    if t and t<nearest then selected=candidate;nearest=t end
   end end
   if selected then return selected end
  end
  if hoverOnly then return nil end
  local function inSector(lane:number):boolean
   return focus==0 or (if formation then W.world(lane) else math.ceil(lane/4))==focus
  end
  -- Restrinja a consulta aos objetos do tabuleiro. A decoração, avatares,
  -- FX e auxiliares nunca têm direito a consumir um clique.
  local choices:{Instance}={}
  local ownerByModel:{[Model]:BasePart}={}
  local padSet:{[BasePart]:boolean}={}
  for _,p in pairs(pads) do if p.Parent and inSector(p:GetAttribute("Coluna") :: number) then table.insert(choices,p);padSet[p]=true end end
  for _,f in pairs(figures) do
   if g.players[f.unit.owner].field[f.unit.lane]==f.unit and f.rig.model.Parent and inSector(f.unit.lane) and (tonumber(f.rig.model:GetAttribute("AnimeFade")) or 0)<.95 then
    local pad=padFor(f.unit.owner,f.unit.lane)
    local w=if formation then P.slotWidth else 3.48
    local d=if formation then P.slotDepth else 4.05
    local height=if formation then P.height else 4.25
    if SelectRay.box(originRay,direction,cf(pad.Position+V(0,height*.5,0)),V(w,height,d),range) then
     ownerByModel[f.rig.model]=pad
     for _,part in ipairs(f.rig.model:GetDescendants()) do
      if part:IsA("BasePart") and part.CanQuery and SelectRay.visible(part) then table.insert(choices,part) end
     end
    end
   end
  end
  local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Include;rp.FilterDescendantsInstances=choices
  local hit=workspace:Raycast(originRay,direction*range,rp)
  local actual:BasePart?=nil;local actualDistance=range
  if hit and hit.Instance:IsA("BasePart") then
   local part=hit.Instance
   if padSet[part] then
    actual=part;actualDistance=hit.Distance
   else
    local node:Instance?=part
    while node and node~=scene do
     if node:IsA("Model") and ownerByModel[node] then
      if part.Transparency<.95 and part.LocalTransparencyModifier<.95 and part:GetAttribute("Auxiliar")~=true then
       actual=ownerByModel[node];actualDistance=hit.Distance
      end
      break
     end
     node=node.Parent
    end
   end
  end
  -- Consulta precisa do envelope por peça, mesmo se MeshPart/Cabelo
  -- perdeu CanQuery durante uma troca. Só quando a consulta nativa
  -- não encontrou uma tropa visível. Se encontrou, só compara peças sem
  -- CanQuery mais próximas, sem substituir a silhueta consultável real.
  local best=actual;local nearest=actualDistance
  local hitTroop=actual~=nil and hit~=nil and hit.Instance~=actual
  do
   for model,pad in pairs(ownerByModel) do
    local w=if formation then P.slotWidth else 3.48
    local d=if formation then P.slotDepth else 4.05
    local height=if formation then P.height else 4.25
    local broad=SelectRay.box(originRay,direction,cf(pad.Position+V(0,height*.5,0)),V(w,height,d),nearest)
    if broad then
     local t=SelectRay.parts(model,originRay,direction,nearest,hitTroop)
     if t and t<nearest then best=pad;nearest=t end
    end
   end
  end
  -- A espada só é acionada pela peça visível, fora da seleção em curso.
  -- Sua área invisível não pode roubar a ficha da miniatura.
  if not selecting and inspectedLane==0 and not combatFrom then
   for _,f in pairs(figures) do
    local sword=f.sword
    if sword and sword.Parent and inSector(f.unit.lane) and g.players[f.unit.owner].field[f.unit.lane]==f.unit and f.unit.owner==seat and g.turn==seat and R.ready(g,f.unit) then
     local pad=padFor(f.unit.owner,f.unit.lane)
     if (sword:GetPivot().Position-pad.Position).Magnitude<4 then
      for _,piece in ipairs(sword:GetDescendants()) do
       if piece:IsA("BasePart") and piece.Transparency<.95 then
        local t=SelectRay.box(originRay,direction,piece.CFrame,piece.Size,nearest)
        if t and t<nearest then best=piece;nearest=t end
       end
      end
     end
    end
   end
  end
  return best
 end
 local function pick(pos:Vector2)
  if destroyed then return end
  local hit=hitAt(pos)
  if hit then
   local side=hit:GetAttribute("Lado");local i=hit:GetAttribute("Coluna")
   if type(side)=="number" and type(i)=="number" then
    if hit:GetAttribute("Espada")==true and side==1 and onAttack and not selecting then onAttack(i) else onPick(if side==1 then seat else 3-seat,i) end
    return
   end
  end
  if onBlank then onBlank() end
 end
 local hoverConn=Input.InputChanged:Connect(function(io)
  if io.UserInputType~=Enum.UserInputType.MouseMovement or (selectedSlot==0 and guideAtt==0) or not formation then return end
  local hit=hitAt(Input:GetMouseLocation(),true);local nextMarker:Slot.Marker?=nil
  local nextTarget:T.Target?=nil
  if hit and hit:GetAttribute("SlotArena")==true then
   local lane,side=hit:GetAttribute("Coluna"),hit:GetAttribute("Lado")
   if type(lane)=="number" and type(side)=="number" then
    nextMarker=markers[key(side,lane)]
    local owner=if side==1 then seat else 3-seat
    for _,d in ipairs(guideOptions) do if d.owner==owner and d.lane==lane then nextTarget=d;break end end
   end
  end
  if guideAtt~=0 and guideHover~=nextTarget then guideHover=nextTarget;refreshGuide() end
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
 local strategicSize=Vector2.zero;local strategicInset=-1;local strategicLanes=-1;local strategicFocus=-1;local strategicRivalHeight=-1;local strategicRivalWidth=-1
 local rivalOutline:{Vector3}={};local outlineModel:Model?=nil
 local conn=Run.RenderStepped:Connect(function(dt)
  if destroyed then return end
  if guideAtt~=0 and guideRev~=g.rev then clearGuide() end
  local t=os.clock()-startTime
  if pendingMaterial and t>=retryAt and actionKind=="" then
   retryAt=t+1
   for _,f in pairs(figures) do
    if (f.rig.missing and Anime.template(f.unit.id)) or Hair.changed(f.rig.model) then sync(seat);break end
   end
  end
  local alpha=if reduced then 1 else 1-math.exp(-dt*7)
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
  local age=(os.clock()-pulseStart)*rate
  local sample=if move and age<duration then Stage.stage(move,age) else nil
  if move and sample then ImpactFX.frame(feedback,move.plan,move.key,move.kind,age,reduced) elseif special and track and age<duration then ImpactFX.frame(feedback,track,"NarutoSage",actionKind,age,reduced) else ImpactFX.reset(feedback) end
  local fov=42
  local beat=math.sin(math.pi*math.clamp(age/duration,0,1))
  local gesture=beat
  if track then
   local state,strength=Motion.sample(track,age)
   gesture=strength
   if effects:GetAttribute("Fase")~=state then effects:SetAttribute("Fase",state) end
  end
  local zoom=desiredZoom*beat
  local cinematic=if ownShot then beat else 0
  local target=origin+V(aimX,1.35,1.0+cinematic*5)
  local cpos=origin+V(aimX,1.35+d*(if formation then .81 else .45)+cinematic*3,d*(if formation then .78 else .91)-zoom+cinematic*6)
  if formation then
   local inset=GuiService:GetGuiInset().Y
   if not strategicPose or strategicSize~=cam.ViewportSize or strategicInset~=inset or strategicLanes~=g.lanes or strategicFocus~=focus or strategicRivalHeight~=rival.height or strategicRivalWidth~=rival.width then
    local half=if focus==0 then (g.lanes/6)*P.spacing*.5 else P.spacing*.5
    -- Contorno real do rival (cabelo, chapéu e cartas) na base dele em formação (rivalBase, abaixo).
    local outline:{Vector3}={}
    for _,p in ipairs(rivalOutline) do table.insert(outline,V(0,.05,-P.halfDepth-rival.gap)+p) end
    -- Mesa e rival entre a linha dos retratos e a barra de ações, em todos os tamanhos de tela.
    strategicPose,strategicCenter=Framing.strategic(origin+V(aimX,0,0),half,P.halfDepth,rival,cam.ViewportSize,inset,outline)
    strategicSize=cam.ViewportSize;strategicInset=inset;strategicLanes=g.lanes;strategicFocus=focus;strategicRivalHeight=rival.height;strategicRivalWidth=rival.width
   end
   local normal=assert(strategicPose)
   cpos=normal.Position;target=strategicCenter
  end
  -- Enquadramento estável, sem cortar cabeça/arma e sem aproximar por colisão.
  local inspectionPose:CFrame?=nil
  if inspectedLane>0 and not reduced then
   local f=figures[key(inspectedOwner,inspectedLane)]
   if f and g.players[inspectedOwner].field[inspectedLane] then
    local pad=padFor(inspectedOwner,inspectedLane)
    local dir=if inspectedOwner==seat then -1 else 1
    if not inspectedPose or inspectedSize~=cam.ViewportSize or (pad.Position-inspectedBase).Magnitude>.30 then
     -- Garante uma pose mundial válida mesmo no primeiro frame de inspeção.
     local base=Orientation.facing(pad.Position+V(0,P.baseY,0),V(0,0,dir))
     F.pose(f.rig,base,os.clock()+(f.unit.uid or f.unit.lane)*.37,0,0,0)
     restoreDecor()
     local blockers:{BasePart}
     inspectedPose,inspectedCenter,blockers=Framing.choose(f.rig.model,if f.rig.anime then Anime.front(f.rig.anime) else V(0,0,dir),cam.ViewportSize,42,scene,nil,nil,f.rig.anime~=nil)
     fade(blockers)
     -- Tropas e decoração entre a câmera e o alvo saem da frente só durante a inspeção.
     fade(Framing.foreground(assert(inspectedPose),42,cam.ViewportSize,f.rig.model,obstacles(f)))
     inspectedSize=cam.ViewportSize;inspectedBase=pad.Position
    end
    inspectionPose=inspectedPose;target=inspectedCenter
   else inspectedLane=0;inspectedPose=nil;restoreDecor() end
  elseif not reduced and special and Cine.camera and combatFrom and combatTo and age<Cine.duration then
   local f=figures[movingKey]
   if f and f.rig.anime and f.rig.anime.available then
    activeCinematic=true
    local source=combatFrom;local dest=combatTo
    if not attackShot or attackShot.viewport~=cam.ViewportSize then
     restoreDecor()
     local blockers:{BasePart};local targetFigure=figures[hitKey]
     attackShot,blockers=AttackCamera.begin(f.rig.model,source,dest,cam.ViewportSize,scene,f.rig.anime.height,if targetFigure then targetFigure.rig.model else nil)
     fade(blockers)
    end
    local normal=if formation then assert(strategicPose) else cf(cpos,target)
    inspectionPose,target=AttackCamera.frame(assert(attackShot),age,normal)
   end
  elseif not reduced and sample and move and Cine.camera then
   activeCinematic=true
   local normal=if formation then assert(strategicPose) else cf(cpos,target)
   local shot,center,lens=Direction.frame(move,sample,targets,age,cam.ViewportSize,normal,false)
   inspectionPose=shot;target=center;fov=lens
   if age>=clearAt then
    restoreDecor();fade(Framing.decorBetween(scene,center,shot.Position));clearAt=age+.16
   end
  elseif not reduced and not move and not special and combatFrom and combatTo and age<duration then
   local points:{Vector3}={}
   for _,dest in ipairs(targets) do
    for _,dx in ipairs({-2,2}) do
     table.insert(points,dest+V(dx,-1.7,0));table.insert(points,dest+V(dx,4.6,0))
    end
   end
   table.insert(points,combatFrom+V(0,3,0));table.insert(points,combatFrom-V(0,1.7,0))
   local shot,middle=Framing.fitEdges(points,V(.13,.72,1),cam.ViewportSize,42,{left=.17,right=.87,top=.20,bottom=.70},.84)
   local weight=.78*beat
   local normal=if formation then assert(strategicPose) else cf(cpos,target)
   inspectionPose=normal:Lerp(shot,weight);target=target:Lerp(middle,weight)
  end
  if activeCinematic and (reduced or age>=duration or (not special and not move)) then activeCinematic=false;restoreDecor() end
  local pose=inspectionPose or (if formation then assert(strategicPose) else cf(cpos,target))
  cam.CFrame=if framed then cam.CFrame:Lerp(pose,if activeCinematic and not reduced then 1-math.exp(-dt*19) else alpha) else pose
  framed=true;cam.Focus=cf(target);cam.FieldOfView=fov
  opponentX+=(aimX-opponentX)*alpha
  local rivalBase=cf(origin+V(opponentX,.05,if formation then -P.halfDepth-rival.gap else -10.7-rival.gap))
  local lose=if result==seat then .8 else 0
  local win=if result==3-seat then .85 else 0
  A.pose(rival,rivalBase,t+rivalSalt,win+(if rivalAction=="cast" or rivalAction=="end" or rivalAction=="strike" then beat else 0),lose+(if rivalAction=="hurt" then beat else 0))
  -- Quando o avatar real do rival carrega (ou troca), mede o contorno dele já sentado e com as cartas na mão;
  -- a visão estratégica é recalculada no próximo quadro.
  if rival.model~=outlineModel then outlineModel=rival.model;rivalOutline=A.envelope(rival) or {};strategicPose=nil end
  A.pose(own,cf(origin+V(opponentX,.05,if formation then P.halfDepth+own.gap else 21+own.gap))*CFrame.Angles(0,math.pi,0),t,if rivalAction=="cast" then 0 else beat*.35,0)
  -- Mostra o próprio duelista apenas se o enquadramento não estiver por trás dele.
  A.visible(own,(activeCinematic or inspectedLane>0) and cam.CFrame.Position.Z<origin.Z+P.halfDepth+.7)
  elapsed+=dt
  if elapsed<1/30 then return end
  elapsed=0
  FX.begin(pool);FX.begin(mirrors);FX.begin(ambient)
  if move and sample then Stage.lift(move,sample,copies,t)
  elseif #copies>0 then
   for _,clone in copies do clone.model:Destroy() end
   table.clear(copies)
  end
  -- A trilha persistente das sombras pertence à sessão visual. Reutiliza
  -- duas placas sem colisão/raycast por origem, sem temporizadores próprios.
  for _,link in pairs(shadows) do link.edge.Transparency=1;link.body.Transparency=1 end
  if inspectedLane==0 then
   local byUid:{[number]:Figure}={}
   for _,f in pairs(figures) do
    if f.unit.uid then byUid[f.unit.uid]=f end
   end
   for k,f in pairs(figures) do
    local u=f.unit
    if not u.channelUntil or u.channelUntil<=g.round or not u.channelTargetUid then continue end
    if k==movingKey and actionKind=="support" and age<contact then continue end
    local target=byUid[u.channelTargetUid]
    local liveSource=g.players[u.owner].field[u.lane]
    if not liveSource or liveSource.uid~=u.uid or not target or target.unit.returnRound then continue end
    local liveTarget=g.players[target.unit.owner].field[target.unit.lane]
    if not liveTarget or liveTarget.uid~=target.unit.uid then continue end
    local a=padFor(u.owner,u.lane).Position+V(0,.147,0)
    local b=padFor(target.unit.owner,target.unit.lane).Position+V(0,.147,0)
    local dist=(b-a).Magnitude;if dist<.05 then continue end
    local entry=shadows[k]
    if not entry then
     local edge=F.part(scene,"Possessão das sombras · margem",V(.31,.024,1),cf(),rgb(112,75,152))
     local body=F.part(scene,"Possessão das sombras · núcleo",V(.19,.025,1),cf(),rgb(19,10,33))
     for _,part in ipairs({edge,body}) do part.CastShadow=false;part:SetAttribute("Auxiliar",true) end
     entry={edge=edge,body=body};shadows[k]=entry
    end
    local middle=(a+b)*.5
    local basis=CFrame.lookAt(middle,b)
    entry.edge.CFrame=basis;entry.body.CFrame=basis+V(0,.016,0)
    entry.edge.Size=V(.31,.024,dist);entry.body.Size=V(.19,.025,dist)
    entry.edge.Transparency=if reduced then .55 else .43+.055*math.sin(t*2.2)
    entry.body.Transparency=.12
   end
  end
  for k,f in pairs(figures) do
   local u=f.unit;local pad=padFor(u.owner,u.lane)
   local dir=if u.owner==seat then -1 else 1
   local lunge=if not move and movingKey==k and not reduced and actionKind=="attack" and not f.rig.missing then gesture*math.min(5.0,if combatFrom and combatTo then (combatTo-combatFrom).Magnitude*.6 else 2.3) else 0
   local reaction=reactions[k]
   local elapsedHit=age-contact-(if reaction then reaction.delay else 0)
   local hurt,drop,grabRoll=0,0,0
   local pos=pad.Position+V(0,P.baseY,dir*lunge)
   local entrance=os.clock()-f.born
   if reaction then
    local dist,dy
    hurt,drop,dist,dy=Stage.hurt(elapsedHit,reaction.strength,reaction.die,reaction.banish,reduced)
    if (reaction.guard or reaction.visualGuard) and not reduced then FX.guard(mirrors,pos+V(0,1.42,0),-reaction.dir,age-contact,reaction.visualGuard) end
    if move and not reaction.guard and not reaction.banish and age<contact then
     for _,at in ipairs(move.plan.pulses) do
      if at<1 then hurt+=.26*math.sin(math.pi*math.clamp((age-at*contact)/.28,0,1)) end
     end
    end
    if reaction.sasoriLift then
     local h,roll,push=Impact.sasoriLift(age/math.max(.01,contact),reduced)
     dy+=h;dist+=push;grabRoll=roll
     hurt+=.50*math.clamp(h/2.45,0,1)
    end
    if reaction.banish and not reduced then dy+=.72*Cine.ramp(age/contact,.76,1)*(1-Cine.ramp(elapsedHit,0,.43)) end
    pos+=reaction.dir*dist+V(0,dy,0)
    Stage.fade(f.rig.model,if reaction.banish then Cine.ramp(elapsedHit,.38,.77) else drop)
   elseif entrance<.86 and not reduced and k~=movingKey then
    FX.entry(ambient,pos,entrance,f.restore)
    pos+=V(0,(if f.restore then 1.85 else .62)*(1-Cine.ramp(entrance,.08,.65)),0)
    Stage.fade(f.rig.model,1-Cine.ramp(entrance,0,.22))
   elseif k~=movingKey then
    Stage.fade(f.rig.model,0)
    if inspectedLane==0 and (cam.CFrame.Position-pos).Magnitude>(if formation then 40*P.spacing/15 else 40) and t-f.last<.078 then continue end
   end
   f.last=t
   local ageAnime:number?=nil
   local angle=if dir==-1 then math.pi else 0
   if special and movingKey==k and f.rig.anime and age<special.duration then
    ageAnime=age
    local goal=specialTarget
    local start=pad.Position+V(0,P.baseY,0)
    if goal then
     local diff=V(goal.X-start.X,0,goal.Z-start.Z)
     if diff.Magnitude>.01 then
      local goalAngle=math.atan2(diff.X,diff.Z)
      local turn=Cine.ramp(age,Cine.prepare,Cine.open)*(1-Cine.ramp(age,Cine.impactEnd,Cine.recover))
      angle+=math.atan2(math.sin(goalAngle-angle),math.cos(goalAngle-angle))*turn
      pos=AttackCamera.travel(start,goal,age)
     end
    end
   end
   local base=if f.rig.anime then Orientation.facing(pos,V(math.sin(angle),0,math.cos(angle)))*CFrame.Angles(drop*1.3,0,grabRoll) else cf(pos)*CFrame.Angles(drop*1.3,angle,grabRoll)
   local clock=os.clock()+(f.unit.uid or f.unit.lane)*.37
   if movingKey==k and sample and move then
    F.pose(f.rig,sample.base,clock,0,0,0,nil,sample.act)
    Stage.fade(f.rig.model,sample.alpha)
    FX.draw(pool,move,sample,f.rig,age,targets)
   else
    local selectWeight=if u.lane==inspectedLane and u.owner==inspectedOwner then .34 else 0
    local lifecycle=if reaction and reaction.die then Stage.lifecycle(f.rig.key,"death",elapsedHit,reduced)
     elseif not reaction and entrance<.86 then Stage.lifecycle(f.rig.key,if f.restore then "restore" else "summon",entrance,reduced) else nil
    F.pose(f.rig,base,clock,if movingKey==k then gesture else selectWeight,hurt,0,ageAnime,lifecycle)
    if not reduced and not reaction and (cam.CFrame.Position-pos).Magnitude<(if formation then 52*P.spacing/15 else 52) then FX.ambient(ambient,f.rig,clock,inspectedLane==0) end
   end
   if movingKey==k and special and chakra and f.rig.anime then
    if age<special.duration then
     local hand=Anime.hand(f.rig.anime)
     local p=hand
     -- Refinamento local: o efeito existe neste ramo (checado na condição acima).
     Attacks.update(chakra :: Attacks.Effect,p,age)
    else Attacks.destroy(chakra);chakra=nil end
   end
   local sword=f.sword
   if sword then
    local ready=not selecting and not combatFrom and u.owner==seat and g.turn==seat and R.ready(g,u) and u.blockedRound~=g.round and g.winner==0 and inspectedLane==0 and not activeCinematic
    sword:PivotTo(if ready then cf(pos+V(.93,1.15,0)*P.troopScale)*CFrame.Angles(0,if dir==-1 then math.pi else 0,-.38) else cf(origin+V(0,-100,0)))
   end
  end
  FX.finish(pool);FX.finish(mirrors);FX.finish(ambient)
  local shownWorlds=if focus>0 then 1 else math.max(1,g.lanes/6)
  local badgeScale=(if shownWorlds>=4 then .78 elseif shownWorlds>=3 then .88 else 1)*(if cam.ViewportSize.X<900 then .90 else 1)
  for k,marker in pairs(markers) do
   Slot.pulse(marker,t,reduced)
   Slot.layout(marker,badgeScale)
   local lane=(k-1)%24+1
   Slot.statusVisible(marker,inspectedLane==0 and not activeCinematic and (focus==0 or W.world(lane)==focus))
  end
  for i,label in pairs(labels) do label.Visible=(focus==0 or focus==math.ceil(i/2)) and (g.lanes<=8 or focus~=0) and inspectedLane==0 end
  -- Os nomes dos mundos ficam sempre à frente (AlwaysOnTop); na inspeção cobririam a tropa.
  for _,title in pairs(terrainLabels) do title.Visible=inspectedLane==0 and not combatFrom end
 end)
 local function cancelAnimation()
  clearGuide();ImpactFX.reset(feedback)
  move=nil;clearAt=0;table.clear(copies);FX.begin(pool);FX.finish(pool);FX.begin(mirrors);FX.finish(mirrors)
  for _,f in pairs(figures) do Stage.fade(f.rig.model,0) end
  track=nil;effects:SetAttribute("Fase","IDLE")
  animToken+=1;Attacks.destroy(chakra);chakra=nil;special=nil;specialTarget=nil
  restoreDecor();attackShot=nil;activeCinematic=false;effects:ClearAllChildren();table.clear(reactions);table.clear(targets);rate=1;actionKind="";movingKey=0;hitKey=0;rivalAction="";combatFrom=nil;combatTo=nil;inspectedLane=0;pulseStart=0;desiredZoom=0;ownShot=false
 end
 local function animate(actor:number,a:T.Action,e:T.Event?,screenPoint:Vector2?,healed:number?,onImpact:(()->())?)
  cancelAnimation();local token=animToken;pulseStart=os.clock();desiredZoom=0;ownShot=false;actionKind=a.kind;duration=.52;contact=.22
  local i=a.lane or 1
  if a.kind=="fusion" then return .44 end
  local source=padFor(actor,i).Position+V(0,1.4,0)
  local dest=padFor(3-actor,a.target or i).Position+V(0,1.4,0)
  if e and (a.kind=="attack" or a.kind=="support" or a.kind=="transform" or a.kind=="banish" or a.kind=="power") then
   movingKey=if a.kind=="power" then 0 else key(actor,i)
   local attacker=figures[movingKey]
   if a.kind=="attack" and attacker and attacker.rig.anime and attacker.rig.anime.available and not reduced then
    special=Anime.definition(e.card)
   end
   local visual=special
   local results=e.results or {}
   local keyVisual=if C[e.card] then C[e.card].visual or "" else ""
   local plan=Motion.plan(keyVisual,a.kind,#results,reduced,visual~=nil)
   track=plan;duration=plan.duration;contact=plan.contact
   rate=if visual then Cine.rate() else 1
   if a.kind=="power" then source=origin+V(0,3,if actor==seat then P.halfDepth else -P.halfDepth) end
   for n,r in ipairs(results) do
    if r.direct then
     dest=origin+V(opponentX,1.8,(if r.owner==seat then 1 else -1)*(if formation then P.halfDepth+.6 else 8))
     rivalAction=if r.dodged or r.change~="damage" then "" elseif actor==seat then "hurt" else "strike"
    else
     dest=padFor(r.owner,r.lane).Position+V(0,1.55,0)
     local k=key(r.owner,r.lane)
     if n==1 then hitKey=k end
     if (r.change=="damage" and not r.dodged) or r.change=="banish" then
      local diff=V(dest.X-source.X,0,dest.Z-source.Z)
      local defending=if C[r.id] then C[r.id].visual else nil
      local visualGuard=if r.change=="damage" and (defending=="SasoriMarionnette" or defending=="Hashirama") then defending else nil
      reactions[k]={dir=if diff.Magnitude>.001 then diff.Unit else V(0,0,1),delay=if Impact.guarded(r) then (if reduced then .07 else .19) else 0,
       strength=math.clamp(.26+math.abs(r.before-r.after)*.118+(if r.crit then .24 else 0),.33,1.32),guard=Impact.guarded(r),visualGuard=visualGuard,sasoriLift=keyVisual=="SasoriMarionnette" and a.kind=="attack" and r.change=="damage" and not r.dodged,die=r.change=="damage" and r.removed,banish=r.change=="banish"}
     end
    end
    table.insert(targets,dest)
   end
   combatFrom=source;combatTo=targets[1] or source
   if visual and attacker and attacker.rig.anime then
    specialTarget=combatTo;Audio.play("chakra")
    chakra=Attacks.create(visual.attack,effects,Anime.hand(attacker.rig.anime),attacker.rig.anime.height)
   elseif attacker and keyVisual~="" and keyVisual~="NarutoSage" and not reduced and not attacker.rig.missing then
    local start=padFor(actor,i).Position+V(0,P.baseY,0)
    local point=targets[1] or source
    move=Stage.new(keyVisual,a.kind,start,V(point.X,start.Y,point.Z),V(0,0,if actor==seat then -1 else 1),#results,false)
    if keyVisual=="NarutoBase" and a.kind=="attack" then copies=Stage.twins(effects,e.card,attacker.rig.scale,false) end
    Audio.play(if keyVisual:sub(1,4)=="Haku" then "gelo" elseif keyVisual:sub(1,5)=="Gaara" or keyVisual=="Shukaku" then "areia" else "chakra")
   elseif not reduced and a.kind~="power" then
    Cues.play(effects,keyVisual,a.kind,source,targets,contact)
   end
   if (move or visual) and not reduced then
    for n,at in ipairs(plan.pulses) do
     local strong=n==#plan.pulses
     local effectKey=keyVisual
     task.delay(at*contact/rate,function()
      if destroyed or token~=animToken or reduced then return end
      for _,where in ipairs(targets) do
       local success,problem=pcall(ImpactFX.emit,effects,effectKey,a.kind,where,strong)
       if not success then warn("[ANIME] Partículas opcionais: "..tostring(problem)) end
      end
     end)
    end
   end
   task.delay(math.max(0,(contact-.07)/rate),function()
    if destroyed or token~=animToken then return end
    for n,r in ipairs(results) do if Impact.guarded(r) then
     if reduced then Impact.mirror(effects,targets[n],source,true) else Audio.play("gelo") end
    end end
   end)
   local function impact()
    if destroyed or token~=animToken then return end
    local ok,problem=pcall(function()
     if visual then Attacks.impact(visual.attack,effects,targets[1]) end
     if a.kind=="transform" then sync(seat) end
     for n,r in ipairs(results) do Impact.show(effects,r,targets[n],n,#results,reduced) end
    end)
    if not ok then warn("[ANIME] Impacto interrompido",problem) end
    if onImpact then onImpact() end
   end
   task.delay(contact/rate,impact)
   return duration/rate+.06
  elseif a.kind~="endTurn" then
   rivalAction=if actor~=seat then "cast" else ""
   local from=origin+V(opponentX+1,4.3,if formation then -P.halfDepth+5.9 else -7)
   if actor==seat then
    local p=screenPoint or Vector2.new(cam.ViewportSize.X*.5,cam.ViewportSize.Y*.85)
    local ray=if screenPoint then cam:ScreenPointToRay(p.X,p.Y) else cam:ViewportPointToRay(p.X,p.Y);from=ray.Origin+ray.Direction*6
   end
   effects:SetAttribute("Fase","SUMMON")
   if not reduced then projectile(effects,from,source,rgb(23,53,120),true) end
   task.delay(.3,function()
    if destroyed or token~=animToken then return end
    sync(seat)
    if not reduced then local unit=g.players[actor].field[i]
    local tier=if unit then C[unit.id].cost else 1
    local colors={rgb(126,224,208),rgb(253,185,97),rgb(163,162,255),rgb(255,126,213)}
    flash(effects,source,colors[tier] or colors[1]) end end)
  elseif actor~=seat then rivalAction="end" end
  return if a.kind=="endTurn" then .56 elseif reduced then .44 else 1.19
 end
 local function close()
  if destroyed then return end
  animToken+=1;Attacks.destroy(chakra);chakra=nil
  restoreDecor();Guide.close(guide);ImpactFX.destroy(feedback);destroyed=true;A.destroy(rival);A.destroy(own);conn:Disconnect();mouse:Disconnect();touch:Disconnect();hoverConn:Disconnect();scene:Destroy()
  CAS:UnbindAction("AnimeCarssMovement");Input.MouseBehavior=oldMouse
  cam.FieldOfViewMode=oldFovMode;cam.FieldOfView=oldFov;cam.CFrame=oldPose;cam.Focus=oldFocus
  if oldSubject and oldSubject.Parent then cam.CameraSubject=oldSubject end
  cam.CameraType=oldType
 end
 return {sync=sync,highlight=highlight,inspect=inspect,animate=animate,cancelAnimation=cancelAnimation,close=close,frame=frame,
 motion=function(value:boolean) reduced=value;inspectedPose=nil;restoreDecor();if guideAtt~=0 then refreshGuide() end end,hitAt=hitAt,region=function() return focus end,ending=function(w:number) result=w end}
end
return Scene
