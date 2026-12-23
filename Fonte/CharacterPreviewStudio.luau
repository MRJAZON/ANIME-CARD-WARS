--!strict
-- Módulo opt-in em Play local. Sem evento remoto, sem alteração de Lighting ou do servidor.
local Run=game:GetService("RunService")
assert(Run:IsStudio() and Run:IsClient(),"Ferramenta exclusiva do cliente no Roblox Studio")
local Players=game:GetService("Players")
local Input=game:GetService("UserInputService")
local Forms=require(script.Parent.Elenco)
local Catalog=require(script.Parent.CardCatalog).cards
local F=require(script.Parent.Figuras)
local Anime=require(script.Parent.TropasAnime)
local Hair=require(script.Parent.Cabelos)
local Stage=require(script.Parent.Encenacao)
local FX=require(script.Parent.Efeitos3D)
local Feedback=require(script.Parent.ImpactoFX)
local Impact=require(script.Parent.Impactos)
local Shots=require(script.Parent.Direcao3D)
local Attacks=require(script.Parent.AtaquesAnime)
local Portrait=require(script.Parent.Retrato3D)
local Motion=require(script.Parent.Movimentos)
local Cine=require(script.Parent.Cinematica)
local T=require(script.Parent.Tema)
local cf,rot,V=CFrame.new,CFrame.Angles,Vector3.new
local rgb=Color3.fromRGB
local controller={}
local running:ScreenGui?=nil
function controller.close()
 if running then running:Destroy() end
end
local function round(p:GuiObject,n:number)
 local u=Instance.new("UICorner");u.CornerRadius=UDim.new(0,n);u.Parent=p
end
local function box(parent:Instance,x:number,y:number,w:number,h:number,color:Color3):Frame
 local f=Instance.new("Frame");f.Position=UDim2.fromScale(x,y);f.Size=UDim2.fromScale(w,h)
 f.BorderSizePixel=0;f.BackgroundColor3=color;f.Parent=parent;round(f,9);return f
end
local function label(parent:Instance,name:string,x:number,y:number,w:number,h:number,color:Color3,size:number):TextLabel
 local f=Instance.new("TextLabel");f.Position=UDim2.fromScale(x,y);f.Size=UDim2.fromScale(w,h)
 f.BackgroundTransparency=1;f.Text=name;f.Font=T.titulo;f.TextColor3=color;f.TextScaled=true;f.TextWrapped=true;f.Parent=parent
 local limit=Instance.new("UITextSizeConstraint");limit.MaxTextSize=size;limit.Parent=f
 return f
end
local function button(parent:Instance,name:string,x:number,y:number,w:number,h:number,fn:()->()):TextButton
 local b=Instance.new("TextButton");b.Position=UDim2.fromScale(x,y);b.Size=UDim2.fromScale(w,h)
 b.BackgroundColor3=T.metal;b.BorderSizePixel=0;b.Text=name;b.TextColor3=T.gelo;b.Font=T.corpo;b.TextScaled=true
 b.TextWrapped=true;b.AutoButtonColor=true;b.Parent=parent;round(b,6)
 local pad=Instance.new("UIPadding");pad.PaddingLeft=UDim.new(.035,0);pad.PaddingRight=pad.PaddingLeft;pad.PaddingTop=UDim.new(.08,0);pad.PaddingBottom=pad.PaddingTop;pad.Parent=b
 local bound=Instance.new("UITextSizeConstraint");bound.MaxTextSize=17;bound.Parent=b
 b.Activated:Connect(function() fn() end);return b
end
function controller.open()
 assert(Run:IsStudio() and Run:IsClient())
 if running then return end
 assert(not workspace:FindFirstChild("AnimeCarss_MesaLocal"),"Feche a partida antes de abrir o estúdio.")
 local camera=assert(workspace.CurrentCamera)
 local oldType,oldPose,oldFocus,oldFov,oldMode=camera.CameraType,camera.CFrame,camera.Focus,camera.FieldOfView,camera.FieldOfViewMode
 local player=assert(Players.LocalPlayer)
 local pg=player:WaitForChild("PlayerGui")
 local hud=pg:FindFirstChild("AnimeCarssHUD")
 local wasEnabled=hud and hud:IsA("ScreenGui") and hud.Enabled
 local gui=Instance.new("ScreenGui");gui.Name="CharacterPreviewStudio";gui.DisplayOrder=180;gui.ResetOnSpawn=false
 gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;gui.Parent=pg;running=gui
 local scene=Instance.new("Model");scene.Name="ACW · Estúdio local";scene.Parent=workspace
 local connected:{RBXScriptConnection}={}
 local effect:Attacks.Effect?=nil
 local feedback=Feedback.new(camera)
 local function clean()
  for _,c in connected do c:Disconnect() end
  Attacks.destroy(effect);effect=nil;Feedback.destroy(feedback);scene:Destroy()
  if hud and hud:IsA("ScreenGui") and hud.Parent then hud.Enabled=wasEnabled==true end
  camera.CameraType=oldType;camera.FieldOfViewMode=oldMode;camera.FieldOfView=oldFov;camera.CFrame=oldPose;camera.Focus=oldFocus
  running=nil
 end
 gui.Destroying:Connect(clean)
 if hud and hud:IsA("ScreenGui") then hud.Enabled=false end
 camera.CameraType=Enum.CameraType.Scriptable;camera.FieldOfViewMode=Enum.FieldOfViewMode.Vertical
 local src=V(0,6000,0)
 local one=src+V(5.15,0,0)
 local two=one+V(-.12,0,-3.45)
 local function base(point:Vector3,r:number,color:Color3)
  for i,c in {color,rgb(61,78,97)} do
   local d=r-i*.08
   local part=F.part(scene,"Plataforma",V(.13,d,d),cf(point+V(0,-.23+i*.08,0))*rot(0,0,math.pi/2),c,Enum.PartType.Cylinder)
   if i==1 then part.Material=Enum.Material.Neon end
  end
 end
 local grey=rgb(101,118,141)
 F.part(scene,"Piso",V(140,.24,140),cf(src-V(0,.34,0)),grey)
 for j=1,4 do F.part(scene,"Fundo",V(112,100,.5),cf(src)*rot(0,j*math.pi/2,0)*cf(0,25,-54),grey) end
 base(src,4.25,T.luz);base(one,2.9,T.ouro);base(two,2.9,rgb(183,147,255))
 local fill=F.part(scene,"Luz",Vector3.one,cf(src+V(1,5,3)),T.gelo);fill.Transparency=1
 local light=Instance.new("PointLight");light.Color=T.gelo;light.Range=15;light.Brightness=1.24;light.Parent=fill
 local targets={F.training(scene,1),F.training(scene,2)}
 local layer=Instance.new("Folder");layer.Name="Atores";layer.Parent=scene
 local fx=FX.new(scene,242)
 local left=box(gui,.012,.014,.212,.969,T.noite)
 local right=box(gui,.776,.014,.212,.969,T.noite)
 local strip=box(gui,.24,.014,.52,.067,T.noite)
 label(strip,"CHARACTER PREVIEW STUDIO",.026,.12,.73,.76,T.luz,22)
 button(strip,"Fechar",.79,.12,.19,.76,controller.close)
 label(left,"ELENCO    /    "..#Forms,.04,.012,.92,.043,T.ouro,20)
 label(right,"RETRATO  3D",.04,.012,.92,.038,T.ouro,18)
 local portrait=box(right,.063,.062,.874,.216,rgb(29,63,101))
 local status=box(gui,.24,.852,.52,.131,T.noite)
 local title=label(status,"",.03,.04,.94,.41,T.gelo,22)
 local details=label(status,"",.03,.5,.94,.37,T.luz,16)
 local display=label(gui,"",.34,.13,.32,.07,T.ouro,24);display.TextStrokeTransparency=.37
 local index=1;local current=Forms[index]
 local idle=0;local age=0;local rate=1;local duration=1
 local yaw=0;local pitch=.18;local roll=0;local distance=9.5
 local effects=true;local cinema=true;local again=false;local paused=false;local dual=false;local outline=true
 local focus=src+V(1.53,1.43,0)
 local move:Stage.Move?=nil
 local copies:Stage.Copies={}
 local actor:F.Rig?=nil
 local transformed=false
 local action="IDLE"
 local choose:(boolean)->()=function() end
 local choices:{TextButton}={}
 local scroll=Instance.new("ScrollingFrame");scroll.Name="Elenco";scroll.Position=UDim2.fromScale(.035,.065);scroll.Size=UDim2.fromScale(.93,.859);scroll.BackgroundTransparency=1;scroll.BorderSizePixel=0;scroll.ScrollBarThickness=5;scroll.ScrollBarImageColor3=T.luz;scroll.CanvasSize=UDim2.fromOffset(0,#Forms*36+4);scroll.Parent=left
 local buttons:{[string]:TextButton}={}
 local actionLabels={{"IDLE","Respirar"},{"SUMMON","Invocar"},{"SELECT","Selecionar"},{"ATTACK","Ataque"},{"SPECIAL","Especial"},{"HURT","Dano"},{"CRIT","Dano crítico"},{"HEAL","Cura"},{"TRANSFORM","Transformar"},{"BANISH","Banir"},{"RESTORE","Restaurar"},{"DEATH","Derrota"}}
 local function state(name:string):boolean
  if name=="TRANSFORM" then return current.key=="GaaraBeast" end
  return name=="CRIT" or Motion.states[current.key][name]==true
 end
 local function ink()
  for _,p in layer:GetDescendants() do if p:IsA("Highlight") then p.Enabled=outline end end
 end
 local function reset(name:string)
  if not state(name) then details.Text="Esta ação não se aplica à forma selecionada.";return end
  Attacks.destroy(effect);effect=nil;layer:ClearAllChildren();table.clear(copies)
  FX.begin(fx);FX.finish(fx)
  if transformed then
   portrait:Destroy();portrait=box(right,.063,.062,.874,.216,rgb(29,63,101))
   choose=Portrait.mount(portrait,current.id,0,function() return idle end,function() return effects end)
  end
  age=0;duration=if name=="DEATH" or name=="BANISH" then 1.60 else 1.35;action=name;move=nil;transformed=false
  local a=F.make(layer,current.id,1,false);actor=a
  F.pose(a,cf(src),idle,0,0,0)
  choose(name=="SELECT")
  local kind=if name=="ATTACK" then "attack" elseif name=="SPECIAL" then "banish" elseif name=="HEAL" then "support" elseif name=="TRANSFORM" then "transform" else nil
  if kind and not a.missing then
   local m=Stage.new(current.key,kind,src,if name=="TRANSFORM" then src else one,Vector3.zAxis,if dual and current.exclusive then 2 else 1,false)
   move=m;duration=m.plan.duration
   if current.key=="NarutoBase" then copies=Stage.twins(layer,current.id,1,false) end
   if a.anime and effects then effect=Attacks.create("Rasengan",layer,F.emitter(a,"RightHand"),a.anime.height) end
  end
  ink()
  for k,b in buttons do b.BackgroundColor3=if k==name then T.azul else T.metal;b.TextColor3=if state(k) then T.gelo else rgb(107,132,167) end
 end
 local function selectForm(i:number)
  transformed=false;paused=false;current=Forms[i];index=i;roll=0;dual=current.exclusive==true
  for j,b in choices do b.BackgroundColor3=if i==j then T.azul else T.metal end
  portrait:Destroy();portrait=box(right,.063,.062,.874,.216,rgb(29,63,101))
  choose=Portrait.mount(portrait,current.id,0,function() return idle end,function() return effects end)
  reset("IDLE")
  local heal=buttons.HEAL;if heal then heal.Text=if current.special=="shield" then "Escudo" elseif current.special=="buff" then "Buff ATK" elseif current.special=="paralyze" then "Paralisar" else "Cura" end
 end
 for i,v in Forms do
  local text=string.format("%02d   %s%s",i,v.family,if v.form~="" then " · "..v.form else "")
  local b=button(scroll,text,0,0,.96,0,function() selectForm(i) end);b.Position=UDim2.fromOffset(0,(i-1)*36);b.Size=UDim2.new(.96,0,0,32);choices[i]=b
 end
 local dualButton:TextButton
 dualButton=button(left,"2º alvo",.046,.937,.908,.049,function() dual=not dual end)
 label(right,"ANIMAÇÃO",.04,.286,.92,.039,T.ouro,18)
 for i,item in actionLabels do
  local k=item[1]
  buttons[k]=button(right,item[2],.043+.464*((i-1)%2),.335+math.floor((i-1)/2)*.052,.449,.046,function() paused=false;reset(k) end)
 end
 local function pair(y:number,a:string,b:string,fn:()->(),other:()->()):(TextButton,TextButton)
  return button(right,a,.043,y,.449,.045,fn),button(right,b,.507,y,.449,.045,other)
 end
 local pauseButton,loopButton=pair(.659,"Pausar","Repetir",function() paused=not paused end,function() again=not again end)
 local restart,toggle=pair(.711,"Reiniciar","Contorno",function() reset(action);paused=false end,function() outline=not outline;ink() end)
 restart.BackgroundColor3=T.azul
 local fxButton,camButton=pair(.763,"Efeitos","Cine",function()
  effects=not effects
  if not effects then Attacks.destroy(effect);effect=nil
  elseif actor and actor.anime and move then effect=Attacks.create("Rasengan",layer,F.emitter(actor,"RightHand"),actor.anime.height) end
 end,function() cinema=not cinema end)
 local speeds:{TextButton}={}
 for i,speed in {.25,.5,1,2} do
  speeds[i]=button(right,({"¼×","½×","1×","2×"})[i],.043+(i-1)*.232,.815,.217,.046,function()
   rate=speed
   for j,b in speeds do b.BackgroundColor3=if i==j then T.azul else T.metal end
  end)
 end
 speeds[3].BackgroundColor3=T.azul
 pair(.871,"Girar peça","Girar vista",function() roll+=math.pi/6 end,function() yaw+=math.pi/6 end)
 pair(.925,"Aproximar","Afastar",function() distance=math.max(3,distance-1) end,function() distance=math.min(24,distance+1) end)
 local nav=box(gui,.29,.774,.42,.062,T.noite)
 for i,n in {"Frente","Lado","Costas","Livre"} do
  button(nav,n,.015+(i-1)*.246,.1,.232,.8,function()
   yaw=if i==4 then -.55 else (i-1)*math.pi/2;pitch=if i==4 then .34 else .09
   roll=0;focus=src+V(0,1.42,0);distance=if i==4 then 10 else 6
  end)
 end
 local drag:Vector2?=nil
 table.insert(connected,Input.InputBegan:Connect(function(input,used)
  if used then return end
  if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then drag=Vector2.new(input.Position.X,input.Position.Y) end
 end))
 table.insert(connected,Input.InputEnded:Connect(function(input)
  if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then drag=nil end
 end))
 table.insert(connected,Input.InputChanged:Connect(function(input)
  if input.UserInputType==Enum.UserInputType.MouseWheel then distance=math.clamp(distance-input.Position.Z,3,24)
  elseif drag and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
   local p=Vector2.new(input.Position.X,input.Position.Y);local diff=p-drag;drag=p
   yaw-=diff.X*.009;pitch=math.clamp(pitch+diff.Y*.008,-.1,1.43)
  end
 end))
 Anime.preload();selectForm(1)
 local function frame(dt:number)
  if not paused then idle+=dt*rate;age+=dt*rate end
  if age>duration+.45 and action~="IDLE" and again then reset(action) end
  local a=actor;if not a then return end
  if a.missing and Anime.template(current.id) then selectForm(index);return end
  -- O retrato já atualizava após a chegada da malha. O ator no Workspace
  -- agora usa a mesma revisão, sem substituir o rig no meio de um golpe.
  if not transformed and Hair.changed(a.model) and (action=="IDLE" or (age>duration+.45 and action~="DEATH" and action~="BANISH")) then
   reset("IDLE");return
  end
  local m=move;local time=math.min(age,duration)
  local sample=if m then Stage.stage(m,time) else nil
  local normal=cf(focus)*rot(0,yaw,0)*rot(-pitch,0,0)*cf(0,0,distance)
  local dests={one+V(0,1.38,0)}
  if m and m.kind=="transform" then dests[1]=src+V(0,1.38,0)
  elseif dual and current.exclusive then table.insert(dests,two+V(0,1.38,0)) end
  camera.CFrame=normal;camera.Focus=cf(focus);camera.FieldOfView=42
  display.Text=""
  FX.begin(fx)
  if effects and sample and m then Feedback.frame(feedback,m.plan,m.key,m.kind,time,false) else Feedback.reset(feedback) end
  if sample and m then
   if time>=m.plan.contact and action=="TRANSFORM" and not transformed then
    a.model:Destroy();a=F.make(layer,"FormaShukaku",1,false);actor=a;transformed=true;ink()
    portrait:Destroy();portrait=box(right,.063,.062,.874,.216,rgb(29,63,101))
    choose=Portrait.mount(portrait,"FormaShukaku",0,function() return idle end,function() return effects end)
   end
   F.pose(a,sample.base*rot(0,roll*(1-sample.weight),0),idle,0,0,0,if a.anime then time else nil,sample.act)
   Stage.fade(a.model,sample.alpha)
   Stage.lift(m,sample,copies,idle)
   if effects then
    FX.draw(fx,m,sample,a,time,dests)
    if effect then
     Attacks.update(effect,F.emitter(a,"RightHand"),time)
     effect.data.emitter.TimeScale=if paused then 0 else math.min(rate,1)
    end
   end
   if cinema then
    local view,center,fov=Shots.frame(m,sample,dests,time,camera.ViewportSize,normal,true)
    camera.CFrame=view;camera.Focus=cf(center);camera.FieldOfView=fov
   end
   if time>=m.plan.contact and time<m.plan.contact+.52 then
    display.Text=if action=="HEAL" then (if current.special=="shield" then "Escudo +"..tostring(Catalog[current.id].shieldAmount) elseif current.special=="buff" then "ATK +2" elseif current.special=="paralyze" then "Sombra · bloqueio" else "Cura · contato") elseif action=="TRANSFORM" then "Transformação" elseif #dests==2 then "Contato simultâneo" else "Contato"
   end
  else
   local knock,vanish,offset,dy=0,0,0,0
   local selected=0
   local entry=action=="SUMMON" or action=="RESTORE"
   if action=="HURT" or action=="CRIT" or action=="BANISH" or action=="DEATH" then
    local guard=(current.family=="Haku" or current.key=="SasoriMarionnette" or current.key=="Hashirama") and action~="BANISH"
    local at=time-.23
    if guard and effects then FX.guard(fx,src+V(0,1.38,0),Vector3.zAxis,at,current.key) end
    knock,vanish,offset,dy=Stage.hurt(at-(if guard then .17 else 0),if action=="CRIT" then 1.32 else .6,action=="DEATH",action=="BANISH",false)
    if action=="BANISH" then vanish=Cine.ramp(at,.54,1.06) end
    if at>=0 and at<.43 then display.Text=if action=="CRIT" then "Crítico" else action end
   elseif entry then
    dy=(1-Cine.ramp(time,.13,.93))*(if action=="RESTORE" then 1.85 else .62)
    vanish=1-Cine.ramp(time,0,.38)
    if effects then FX.entry(fx,src,time,action=="RESTORE") end
   elseif action=="SELECT" then selected=.62*math.sin(math.pi*Cine.ramp(time,0,.6)) end
   local lifecycle=if entry then Stage.lifecycle(a.key,if action=="RESTORE" then "restore" else "summon",time,false)
    elseif action=="DEATH" then Stage.lifecycle(a.key,"death",time-.23,false) else nil
   F.pose(a,cf(src+V(0,dy,-offset))*rot(0,roll,0)*rot(if action=="DEATH" then vanish*1.3 else 0,0,0),idle,selected,knock,0,nil,lifecycle)
   Stage.fade(a.model,vanish)
   if effects and vanish<.03 then FX.ambient(fx,a,idle,false) end
  end
  FX.finish(fx)
  for j,dummy in targets do
   local point=if j==1 then one else two
   local hit,d,dy,fade=0,0,0,0
   local liftRoll=0
   if m and m.kind~="support" and m.kind~="transform" and j<=#dests then
    local at=time-m.plan.contact
    local ban=m.kind=="banish"
    local force,_,dist,up=Stage.hurt(at,.76,false,ban,false)
    hit,d,dy=force,dist,up
    if m.key=="SasoriMarionnette" and at<0 then
     local q=time/m.plan.contact;local h,roll,shift=Impact.sasoriLift(q,false)
     dy=h;liftRoll=roll;d=-shift
    end
    if ban then fade=Cine.ramp(at,.32,.66);dy+=.72*Cine.ramp(time/m.plan.contact,.76,1)*(1-Cine.ramp(at,0,.43)) end
   end
   F.pose(dummy,cf(point+V(d,dy,0))*rot(0,-1.57,0)*rot(0,0,liftRoll),idle+j,0,hit,0)
   Stage.fade(dummy.model,if j==2 and not dual then 1 else fade)
  end
  local shown=current
  title.Text=if a.missing then Anime.diagnose(current.id) else tostring(a.model:GetAttribute("AnimeOriginal") or shown.family.." · "..shown.form)
  details.Text=if a.missing then "Veja GUIA.md · importação do Sábio" else string.format("%s    ·    %.2f s    ·    %.2g×     |     Arraste para orbitar",if sample then sample.phase else action,if action=="IDLE" then idle else time,rate)
  if current.world and not a.missing then details.Text..=" · "..tostring(a.model:GetAttribute("AnimeHairRevision") or "modelo nativo") end
  pauseButton.Text=if paused then "Continuar" else "Pausar"
  for _,pairing in {{dualButton,dual},{loopButton,again},{toggle,outline},{fxButton,effects},{camButton,cinema}} do
   local b=pairing[1] :: TextButton;b.BackgroundColor3=if pairing[2] then T.azul else T.metal
  end
 end
 table.insert(connected,Run.RenderStepped:Connect(function(dt)
  local ok,err=pcall(frame,dt)
  if not ok then controller.close();warn("[ACW] Estúdio interrompido",err) end
 end))
end
return controller
