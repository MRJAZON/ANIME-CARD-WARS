--!strict
-- Controlador do duelo. Protocolo v0.11 com os campos opcionais da v0.11.2 (matchId, actionId e eventId, em
-- ProtocoloDuelo). Regras valida a ação antes de a mesa apresentar o resultado; o servidor continua autoritativo.
local T=require(script.Parent.Types)
local Worlds=require(script.Parent.Mundos)
local R=require(script.Parent.Regras)
local Config=require(script.Parent.Config)
local MenuBot=require(script.Parent.MenuBot)
local Cards=require(script.Parent.CardCatalog).cards
local Powers=require(script.Parent.PoderBase)
local Fusion=require(script.Parent.Fusao)
local Players=game:GetService("Players")
local remote=game:GetService("ReplicatedStorage"):WaitForChild("AnimeCarssV11RPC",10) :: RemoteFunction?
local Pick=require(script.Parent.Selection)
local UI=require(script.Parent.AnimeUI)
local FX=require(script.Parent.AudioVFX)
local Scene=require(script.Parent.Mesa3D)
require(script.Parent.TropasAnime).preload()
local Hand=require(script.Parent.Mao3D)
local Score=require(script.Parent.Placar)
local HttpService=game:GetService("HttpService")
local Proto=require(script.Parent.ProtocoloDuelo)
-- Sessão (matchId), actionId por intenção e eventos já encenados. O servidor exige actionId sem chaves.
local proto=Proto.new(function() return HttpService:GenerateGUID(false) end)
local gui=Instance.new("ScreenGui");gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;gui.Name="AnimeCarssHUD";gui.DisplayOrder=12;gui.ResetOnSpawn=false
gui.Parent=(game:GetService("Players").LocalPlayer :: Player):WaitForChild("PlayerGui")
local root=UI.frame(gui,0,0,1,1,UI.bg)
root.Visible=false
local profile=Config.defaultProfile
local luck="Desativada"
local g:T.Match=R.new(Config.make(profile,luck))
local botDifficulty:MenuBot.Difficulty="normal"
local activeBotDifficulty:MenuBot.Difficulty="normal"
local solo=true
local online=false
local userIds:{number}={}
-- Motivo do desfecho vindo do servidor: "rules" ou "left" (W.O.).
local endReason:string?=nil
local chosenPower="Meteoro"
local Alvos=require(script.Parent.Alvos)
local Inspect=require(script.Parent.Inspecao)
local Input=game:GetService("UserInputService")
local targetPick=Alvos.new()
local inspection:Frame?=nil
local Art=require(script.Parent.ArteHUD)
local H=require(script.Parent.Habilidades)
local reduced=false
local journal:{string}={}
local manaIcon:Frame?=nil
local confirm:TextButton?=nil
local inspectCard:TextButton?=nil
local overlay:Frame?=nil
local function dismiss()
 if overlay then overlay:Destroy();overlay=nil end
end
-- Todo pedido passa pelo protocolo (matchId e actionId). O quinto valor indica falha de transporte: o pedido
-- pode ou não ter sido aplicado, então quem chamou ressincroniza com "state" em vez de reenviar.
local function rpc(cmd:string,args:any):(boolean,string,any,number?,boolean)
 if not remote then return false,"Instale o módulo servidor em ServerScriptService.",nil,nil,false end
 local request=Proto.request(proto,cmd,args)
 local success,ok,msg,data,assigned=pcall(function() return (remote :: RemoteFunction):InvokeServer(cmd,request) end)
 if not success then return false,"Falha de comunicação com o servidor.",nil,nil,true end
 return ok,msg,data,assigned,false
end
local function hydrate(data:any)
 if not data then return end
 userIds=data.users or {}
 activeBotDifficulty=if MenuBot.valid(data.botDifficulty) then data.botDifficulty :: MenuBot.Difficulty else "normal"
 for i,q:any in ipairs(data.players) do
  local prev=g.players[i].field;local field:{[number]:T.Unit}={}
  for _,u in ipairs(q.field) do
   local existing=prev[u.lane]
   if existing and existing.id==u.id and existing.uid==u.uid then
    -- O snapshot completo também autoriza a REMOÇÃO de estados opcionais.
    -- Sem isto, uma proteção consumida (nil) reapareceria no próximo quadro.
    for _,k in ipairs({"shield","buffAttack","buffUntil","blockedRound","supportRound","channelUntil","channelTargetUid","charge","returnRound","form"}) do
     (existing :: any)[k]=(u :: any)[k]
    end
    for k,v in pairs(u) do (existing :: any)[k]=v end
    field[u.lane]=existing
   else field[u.lane]=u end
  end
  q.field=field
  local away:{[number]:T.Unit}={}
  for _,u in ipairs((q.away or {}) :: {T.Unit}) do away[u.lane]=u end
  q.away=away
 end
 for _,key in ipairs({"choosing","players","turn","round","lanes","winner","rev","log","cfg"}) do (g :: any)[key]=data[key] end
 endReason=data.endReason
 -- Um evento recebido, encenado ou não, nunca é encenado depois: ressincronizar não repete animações.
 if data.last then
  local item=data.last
  if not proto.seen[item.eventId] then
   local msg=if item.action.kind=="fusion" then "Fusão de duas cartas." else item.message
   table.insert(journal,1,"R"..(if item.event then item.event.round else data.round).." · "..(if item.actor==1 then "I" else "II").."   "..msg)
   if #journal>48 then table.remove(journal) end
  end
  Proto.remember(proto,item.eventId)
 end
end
local page="menu"
local guard=0
local busy=false
local seat=1
local slot,att=0,0
local pending=Pick.new()
local notice=""
local worldPicks:{number}={}
local passTo=1
local from:Vector2?=nil
type Stage=typeof(Scene.open(g,1,function(_a:number,_b:number) end))
type Rack=typeof(Hand.mount(root,function(_a:number,_b:Vector2) end))
local stage:Stage?=nil
local rack:Rack?=nil
local bars:{[number]:Score.Health}={}
local finishButton:TextButton?=nil
local resume:{rev:number,lane:number,uid:number?}?=nil
local showInspection:(number,number)->()
local meter:TextButton?=nil
local powerBtn:TextButton?=nil
local round:((number,boolean)->())?=nil
local hint:TextButton?=nil
local nav:TextButton?=nil
local prevMana=-1
local render:()->()
local choose:(number,number)->()
local botTurn:()->()
-- Chamadas com tabela literal levam ":: T.Action": sem isso o verificador acusa "union type".
local submit:(T.Action)->()
local update:(number?,boolean?)->()
local function name(i:number):string
 if online then return if i==seat then "Você" else "Rival online" end
 if solo then return if i==1 then "Você" else "Bot · "..MenuBot.label(activeBotDifficulty) end
 return if i==1 then "Jogador A" else "Jogador B"
end
local function reset()
 resume=nil;dismiss()
 if inspection then inspection:Destroy();inspection=nil end
 local st=stage;if st then st.inspect(0,0);st.highlight(0,0,0) end
 slot,att=0,0;pending=Pick.new();targetPick=Alvos.new();from=nil
end
local function destroyView()
 dismiss();manaIcon=nil;confirm=nil;inspectCard=nil
 if inspection then inspection:Destroy();inspection=nil end
 local st=stage;if st then st.inspect(0,0) end
 local r=rack;if r then r.close();rack=nil end
 root:ClearAllChildren();table.clear(bars);finishButton=nil
 meter,round,hint,nav,powerBtn=nil,nil,nil,nil,nil
end
-- Uma apresentação pode terminar pelo relógio, por Esc ou na saída da mesa.
-- O callback só consome o resultado já autorizado e roda no máximo uma vez.
local skip:(()->())?=nil
local function afterPresentation(duration:number,callback:()->())
 local function complete()
  if skip~=complete then return end
  skip=nil
  callback()
 end
 skip=complete
 task.delay(duration,complete)
end
local function jump()
 local finish=skip
 if not finish then return end
 if stage then stage.cancelAnimation() end
 finish()
end
local function release()
 skip=nil
 local s=stage;if s then s.close();stage=nil end
end
local function leave()
 jump()
 if busy then return end
 guard+=1;reset()
 release();destroyView();root.Visible=false
end
local function start(v:boolean,net:boolean?)
 if busy then return end
 busy=true
 online=net==true;solo=v;seat=1;chosenPower="Meteoro"
 if online then profile="Arena" end
 -- Uma partida nova (ou a fila) começa sem sessão conhecida; o primeiro snapshot define o matchId.
 Proto.reset(proto);endReason=nil;table.clear(journal)
 local args=MenuBot.request(solo,online,profile,luck,botDifficulty)
 local ok,msg,data,assigned=rpc("start",args)
 busy=false
 if not ok then notice=msg;render();return end
 if not data then page="queue";render();return end
 Proto.adopt(proto,data)
 g=R.new(Config.make(profile,luck));hydrate(data);seat=assigned or 1
 reset();guard+=1;busy=false;worldPicks={};page=if g.choosing~=0 then "worlds" else "duel";notice="Escolha uma carta e toque em uma posição iluminada."
 prevMana=-1;render()
end
-- Snapshot de outra sessão (partida trocada no servidor ou "Partida expirada."): recomeça a mesa do zero,
-- com estado e cena novos, em vez de misturar unidades e cena da partida anterior.
local function switchMatch(data:any,assigned:number?)
 guard+=1;busy=false;release();table.clear(journal);Proto.adopt(proto,data)
 g=R.new(Config.make(profile,luck));hydrate(data);seat=assigned or seat
 reset();worldPicks={};prevMana=-1
 page=if g.winner~=0 then "result" elseif g.choosing~=0 then "worlds" else "duel"
 notice="A partida foi trocada pelo servidor.";render()
end
local function allowed():boolean return not busy and page=="duel" and g.winner==0 and (if online then g.turn==seat elseif solo then g.turn==1 else true) end
local function transient()
 local current=notice;local rev=g.rev
 if current=="" or slot~=0 or att~=0 then return end
 task.delay(4,function()
  if page=="duel" and g.rev==rev and slot==0 and att==0 and current==notice then
   notice="";if hint then hint.Text="" end
  end
 end)
end
local function setNotice(msg:string)
 notice=msg;transient()
 local h=hint;if h then h.Text=msg end
end
-- Desistir (contrato v0.11.2): leave com o matchId encerra a sessão; no online o rival vence por W.O.
-- O leave não devolve snapshot, então a tela volta ao menu com um aviso local.
local function forfeit()
 if busy or page~="duel" then return end
 busy=true;guard+=1
 local ok,msg,data,assigned=rpc("leave",{})
 busy=false
 if not ok then
  if Proto.classify(proto,data)=="other" then switchMatch(data,assigned);return end
  setNotice(msg)
  -- O guard novo cancelou a jogada agendada do bot; agenda de novo.
  if solo and g.turn==2 then botTurn() end
  return
 end
 local wasOnline=online
 release();Proto.reset(proto);online=false;endReason=nil
 notice=if wasOnline then "Você desistiu. O rival venceu por W.O." else "Você desistiu do duelo."
 page="menu";render()
end
update=function(newAt:number?,freezeHP:boolean?)
 local stageNow=stage;local r=rack
 if not stageNow or not r then return end
 local me=g.players[seat]
 for pos,id in ipairs({seat,3-seat}) do
  local p=g.players[id]
  local b=bars[pos]
  local threatened=false
  for lane=1,g.lanes do
   local foe=g.players[3-id].field[lane]
   if foe and Cards[foe.id].atk>0 and not R.defender(g,id,lane) and R.ready(g,foe) and foe.blockedRound~=g.round then threatened=true;break end
  end
  if not freezeHP then b(p.hpAtual,p.hpMaximo,id==g.turn,threatened,reduced) end
 end
 local finish=finishButton
 if finish then
  UI.enable(finish,allowed() and att==0 and not inspection,if att>0 or inspection then "Em seleção" elseif busy then "Aguarde" else "Turno do rival")
  finish.BackgroundColor3=if slot==0 then UI.gold else UI.panel
 end
 local ref=g.cfg.profile=="Referência"
 local resource=if ref then 3-me.entries else me.mana
 local m=meter;if m then
  local cost=if att>0 and targetPick.kind=="transform" then H.transform elseif slot>0 and me.hand[slot] then Cards[me.hand[slot]].cost else 0
  m.Visible=ref or cost>0
  m.Text=if ref then "Entradas" elseif cost>resource then "Faltam "..(cost-resource) else "−"..cost
  m.TextColor3=if cost>resource then UI.gold else UI.trim
  local icon=manaIcon;if icon then Art.balance(icon,resource,prevMana,reduced) end
  prevMana=resource
 end
 if inspectCard then inspectCard.Visible=slot>0 and allowed() end
 local accept=confirm
 if accept then
  accept.Visible=att>0 and allowed()
  local action=Alvos.action(targetPick,g,seat)
  accept.Text=if not action then #targetPick.selected.." de "..targetPick.need elseif action.ally then "Banir aliada?" else "Confirmar"
  UI.enable(accept,action~=nil,nil)
  accept.BackgroundColor3=if action then UI.gold else UI.panel
 end
 local pb=powerBtn;if pb then
  local def=Powers.catalog[me.power]
  if def then
   local cooldown=if me.powerRound==0 then 0 else math.max(0,def.cooldown-(g.round-me.powerRound))
   pb.Text=def.name.." · "..def.cost
   local reason=if cooldown>0 then "Recarga "..cooldown elseif me.mana<def.cost then "Faltam "..(def.cost-me.mana) else nil
   UI.enable(pb,allowed() and not Powers.check(g,seat) and not inspection and att==0 and slot==0,
    if reason then def.name.." · "..def.cost.."\n"..reason else nil)
  end
 end
 local rd=round;if rd then rd(g.round,g.turn==seat) end
 local h=hint;if h then h.Text=notice;transient() end
 local zoom=nav;if zoom then
  zoom.Visible=g.lanes>4
  zoom.Text=if stageNow.region()==0 then "Aproximar ▸" else "Setor "..stageNow.region().." ▸"
 end
 stageNow.highlight(slot,att,targetPick.target,targetPick.kind,targetPick.selected)
 r.set(me.hand,resource,slot,ref,allowed(),newAt)
end
-- Serializa a apresentação: busy bloqueia ações/polling; falhas liberam a câmera e o HUD.
local function present(st:Stage,actor:number,a:T.Action,e:T.Event?,point:Vector2?,heal:number?):number
 local ok,duration=pcall(function()
  return st.animate(actor,a,e,point,heal,function() if stage==st then update(nil) end end)
 end)
 if ok then return duration end
 warn("[ANIME] Falha na apresentação: "..tostring(duration));st.cancelAnimation();return .05
end
local function cancelSelection()
 if skip then jump();return end
 if busy or page~="duel" then return end
 if overlay then dismiss();return end
 local last=resume
 reset();notice=""
 if last and last.rev==g.rev then
  local u=g.players[seat].field[last.lane]
  if u and u.uid==last.uid then showInspection(seat,last.lane);return end
 end
 update(nil)
end
local function startAction(lane:number,kind:string)
 if not allowed() or overlay then return end
 local restore=inspection~=nil
 reset()
 local state,err=Alvos.begin(g,seat,lane,kind)
 if err then notice=err;update(nil);return end
 if restore then resume={rev=g.rev,lane=lane,uid=state.uid} end
 targetPick=state;att=lane
 notice=if kind=="transform" then "Shukaku entra com 14/14 DEF até morrer. Usa a ação." elseif kind=="banish" then "Banir · escolha outra tropa." elseif kind=="support" then Inspect.instruction(Cards[g.players[seat].field[lane].id]) elseif state.need==2 then "Marque duas tropas distintas." else "Escolha um alvo com aro dourado."
 FX.play("select");update(nil)
end
local function attackSelect(lane:number) startAction(lane,"attack") end
local function confirmAction()
 if overlay or not allowed() or att==0 then return end
 local a=Alvos.action(targetPick,g,seat)
 if a then submit(a) else setNotice("Complete a seleção de alvos.") end
end
showInspection=function(owner:number,lane:number)
 reset()
 local st=stage;if not st then return end
 if g.players[owner].field[lane] then st.inspect(owner,lane) end
 inspection=Inspect.open(root,g,owner,lane,seat,cancelSelection,function(kind:string) startAction(lane,kind) end)
 notice="";update(nil)
end
choose=function(owner:number,lane:number)
 if busy or page~="duel" or g.winner~=0 or overlay then return end
 local u=g.players[owner].field[lane]
 local inspectable=u or g.players[owner].away[lane]
 if not allowed() then if inspectable then showInspection(owner,lane) end;return end
 if att>0 then
  if targetPick.kind=="transform" then setNotice("Confirme a transformação ou cancele.");return end
  local yes,msg=Alvos.toggle(targetPick,g,seat,owner,lane)
  if yes then confirmAction() else notice=msg;update(nil) end
  return
 end
 if slot>0 and owner==seat then
  local id=g.players[seat].hand[slot];if not id then reset();update(nil);return end
  local kind=if Cards[id].from then "evolve" elseif u then "swap" else "summon"
  local a:T.Action={kind=kind,card=slot,lane=lane,uid=if u then u.uid else nil}
  if u then
   local yes,msg=Pick.confirm(pending,g,a)
   if not yes then setNotice(msg);return end
  end
  submit(a);return
 end
 if inspectable then showInspection(owner,lane) else cancelSelection() end
end
local function duelHUD()
 -- A cena é criada uma vez; "or" mantém o tipo não opcional para o verificador.
 local st:Stage=stage or Scene.open(g,seat,choose,if not online and not solo then {(Players.LocalPlayer :: Player).UserId,(Players.LocalPlayer :: Player).UserId} else userIds,attackSelect,function() if not busy then cancelSelection() end end)
 stage=st
 st.motion(reduced);st.sync(seat)
 for pos,id in ipairs({seat,3-seat}) do
  local uid=userIds[id] or (if not online and not solo then (Players.LocalPlayer :: Player).UserId else nil)
  bars[pos]=Score.health(root,pos==2,name(id),uid)
 end
 round=Score.round(root)
 manaIcon=Art.mana(root,.012,.731,.064,.066,0)
 meter=UI.tile(root,"",.076,.737,.082,.054,UI.panel,nil)
 confirm=UI.tile(root,"Confirmar",.578,.731,.145,.066,UI.gold,confirmAction)
 inspectCard=UI.tile(root,"Ver ficha",.578,.731,.145,.066,UI.panel,function()
  local id=g.players[seat].hand[slot]
  if not allowed() or not id or overlay then return end
  local r=rack
  overlay=Hand.inspect(root,id,if r then r.phase(slot) else 0,dismiss)
 end)
 hint=UI.tile(root,notice,.166,.737,.404,.054,UI.panel,nil)
 finishButton=UI.tile(root,"Finalizar turno",.735,.731,.252,.066,UI.gold,function() if allowed() then submit({kind="endTurn"} :: T.Action) end end)
 UI.tile(root,"Mapa",.012,.098,.097,.046,UI.panel,leave)
 -- "Mapa" só fecha a tela: o duelo segue no servidor e reabre em "Cartas". "Desistir" encerra o duelo no
 -- servidor (leave; no online o rival vence por W.O.) e pede um segundo toque em até 3 s.
 local quit:TextButton?=nil
 local armedUntil=0
 quit=UI.tile(root,"Desistir",.115,.098,.097,.046,UI.enemy,function()
  jump()
  local q=quit
  if busy or not q or page~="duel" then return end
  if os.clock()>armedUntil then
   armedUntil=os.clock()+3;q.Text="Confirmar?"
   task.delay(3.05,function() if q.Parent and os.clock()>=armedUntil then q.Text="Desistir" end end)
   return
  end
  armedUntil=0;forfeit()
 end)
 nav=UI.tile(root,"Aproximar ▸",.892,.098,.095,.046,UI.panel,function()
  local s=stage;if s and not busy then s.frame(1);update(nil) end
 end)
 UI.tile(root,"Cancelar",.012,.151,.115,.042,UI.panel,cancelSelection)
 if profile=="Arena" then

 powerBtn=UI.tile(root,"Poder · "..g.players[seat].power,.012,.248,.114,.045,UI.panel,function()
  if allowed() then local def=Powers.catalog[g.players[seat].power];if def then submit({kind="power"} :: T.Action) end end
 end)

 end
 local motion:TextButton?=nil
 motion=UI.tile(root,if reduced then "Câmera fixa" else "Movimento",.012,.201,.115,.041,UI.panel,function()
  if busy then return end
  reduced=not reduced;st.motion(reduced)
  if motion then motion.Text=if reduced then "Câmera fixa" else "Movimento" end
 end)
 UI.tile(root,"Histórico",.894,.151,.094,.042,UI.panel,function()
  if busy then return end
  reset();update(nil)
  local box=UI.shell(root,.18,.17,.64,.54);box.Active=true;overlay=box;box.ZIndex=9
  UI.tile(box,"Histórico · "..#journal,.02,.024,.80,.125,UI.panel,nil)
  UI.icon(UI.tile(box,"",.825,.045,.125,.114,UI.panel,dismiss),"Fechar",.5,.5,.62,.64)
  local list=Instance.new("ScrollingFrame");list.Position=UDim2.fromScale(.02,.17);list.Size=UDim2.fromScale(.96,.8)
  list.CanvasSize=UDim2.fromOffset(0,math.max(1,#journal)*37);list.BackgroundTransparency=1;list.BorderSizePixel=0;list.Parent=box
  for i,msg in ipairs(if #journal==0 then {"Nenhuma ação registrada."} else journal) do
   local row=UI.tile(list,msg,0,0,.97,0,UI.panel,nil);row.Size=UDim2.new(.97,0,0,32);row.Position=UDim2.fromOffset(0,(i-1)*37)
  end
 end)
 local dock=UI.frame(root,.012,.80,.975,.195,UI.bg);dock.BackgroundTransparency=.30;UI.line(dock,0)
 rack=Hand.mount(dock,function(i:number,p:Vector2)
  if not allowed() or overlay then return end
  local id=g.players[seat].hand[i]
  if not id then return end
  if g.cfg.profile~="Referência" and Cards[id].cost>g.players[seat].mana then reset();slot=i;notice="Faltam "..(Cards[id].cost-g.players[seat].mana).." de mana.";update(nil);return end
  reset();slot=i;from=p;FX.play("select")
  local c=Cards[id]
  notice=c.name.." · "..(c.category or c.role)..(if c.atk>0 then " · "..c.atk.." ATK" else "").." · "..c.pv.." DEF"..Inspect.extra(c)
  local available=false;local reason="Nenhum destino legal."
  for l=1,g.lanes do
   if not c.world or c.world==g.players[seat].worlds[Worlds.world(l)] then
    local problem=R.check(g,seat,{kind=if c.from then "evolve" elseif g.players[seat].field[l] then "swap" else "summon",lane=l,card=i})
    if not problem then available=true;break end
    reason=problem
   end
  end
  if not available then notice=reason end
  update(nil)
 end,function(i:number,j:number)
  if not allowed() or overlay then return end
  local a:T.Action={kind="fusion",card=i,second=j}
  local problem=R.check(g,seat,a)
  if problem then setNotice(problem);return end
  reset();submit(a)
 end,function(i:number,j:number):(string?,string?)
  if not allowed() or g.cfg.profile~="Arena" then return nil,nil end
  return Fusion.preview(g.players[seat],i,j)
 end)
 update(1)
end
submit=function(a:T.Action)
 if busy or not root.Visible or page~="duel" or overlay then return end
 local actor=g.turn;local oldRound=g.round
 if actor==seat then local problem=R.check(g,seat,a);if problem then reset();notice=problem;update(nil);return end end
 local oldCount=#g.players[seat].hand
 busy=true
 local ok,msg,data,assigned,failed=rpc(if solo and actor==2 then "bot" else "action",{rev=g.rev,action=a})
 if not ok then
  busy=false
  -- Sem resposta, a ação pode ter sido aplicada: consulta o estado em vez de reenviar.
  if failed then
   local reached,_,now,where=rpc("state",{})
   if reached then data,assigned=now,where;msg="Sem resposta do servidor; a mesa foi ressincronizada." end
  end
  if Proto.classify(proto,data)=="other" then switchMatch(data,assigned);return end
  if data then hydrate(data);if stage then stage.sync(seat) end end
  reset();notice=msg
  if g.winner~=0 then page="result";release();render()
  elseif g.choosing~=0 then page="worlds";render()
  else update(nil);if solo and g.turn==2 then botTurn() end end
  return
 end
 if a.kind=="fusion" and actor==seat and rack then rack.evolve(a.card or 0,a.second or 0) end
 hydrate(data)
 if data and data.last then a=data.last.action end
 local e:T.Event?=if data and data.last then data.last.event else nil
 local st=stage
 local delayTime=if a.kind=="attack" then .86 elseif a.kind=="endTurn" then .56 else .44
 if st then delayTime=present(st,actor,a,e,from,nil) end
 FX.play(if a.kind=="attack" and e and string.sub(e.target,1,7)=="Jogador" then "direct" else a.kind)
 reset()
 notice=msg
 if g.choosing~=0 then
  busy=false;worldPicks={};passTo=g.choosing
  page=if solo or online then "worlds" else "handoff";render();return
 end
 local added:number?=if a.kind=="fusion" and actor==seat then #g.players[seat].hand else nil
 if g.round>oldRound then
  if st then st.sync(seat) end
  added=oldCount+1
  notice=if profile=="Progressão" and g.round==3 then "Dois novos mundos · "..g.lanes.." colunas" else "Rodada "..g.round.." · recursos atualizados."
 end
 update(added,(a.kind=="attack" or a.kind=="power") and e~=nil and st~=nil)
 local ticket=guard
 afterPresentation(delayTime,function()
  if ticket~=guard then return end
  busy=false
  if g.winner~=0 then
   busy=true;if st then st.ending(g.winner) end
   FX.play("victory")
   task.delay(.8,function() if ticket==guard then busy=false;page="result";release();render() end end)
   return
  end
  if st then st.sync(seat);st.cancelAnimation() end
  if not solo and not online and a.kind=="endTurn" and g.turn~=seat then page="pass";render();return end
  update(nil)
  if solo and g.turn==2 then botTurn() end
 end)
end
botTurn=function()
 local ticket=guard;local rev=g.rev
 task.delay(.70,function()
  if guard==ticket and root.Visible and page=="duel" and g.rev==rev and solo and g.turn==2 and not busy then submit({kind="endTurn"} :: T.Action) end
 end)
end
render=function()
 destroyView()
 root.BackgroundTransparency=if page=="duel" then 1 else .04
 if page=="duel" then duelHUD();if solo and g.turn==2 then botTurn() end;return end
 if page=="handoff" then
  UI.tile(root,"Passe o aparelho para "..name(passTo),.14,.31,.72,.15,UI.panel,nil)
  UI.tile(root,"Continuar",.28,.53,.44,.13,UI.ally,function()
   seat=passTo;chosenPower="Meteoro";page=if g.choosing~=0 then "worlds" else "duel";render()
  end);return
 end
 if page=="queue" then
  UI.tile(root,"Aguardando outro jogador",.15,.30,.70,.15,UI.panel,nil)
  UI.tile(root,"Cancelar",.30,.55,.40,.12,UI.enemy,function() guard+=1;online=false;rpc("leave",{});page="menu";render() end);return
 end
 if page=="botOptions" then
  MenuBot.draw(root,botDifficulty,function(level)
   if busy then return end
   botDifficulty=level;notice="";render()
  end,function() start(true) end,function()
   if busy then return end
   notice="";page="menu";render()
  end,notice)
  return
 end
 if page=="worlds" then
  local actor=g.choosing
  if online and actor~=seat then UI.tile(root,"Aguardando escolha do rival",.15,.35,.70,.2,UI.panel,nil);return end
  local required=Worlds.count(g.round)
  local revision=g.rev
  local offered=g.players[actor].offered

  UI.tile(root,name(actor).." · Escolha seus mundos",.055,.035,.89,.082,UI.ally,nil)
  local narrow=root.AbsoluteSize.X<root.AbsoluteSize.Y
  local cols=if narrow then 2 else 4
  local gap=if narrow then .121 else .24
  UI.tile(root,"Rodada "..g.round.." · Cada mundo abre duas fileiras de três posições.",.055,.127,.89,.048,UI.panel,nil)
  for i,id in ipairs(offered) do
   local rank=table.find(worldPicks,id)
   UI.world(root,id,Worlds.names[id],rank~=nil,.055+((i-1)%cols)*.90/cols,.19+math.floor((i-1)/cols)*gap,.90/cols-.01,gap-.014,function()
    if busy or g.rev~=revision then return end
    if #offered>=required then
     local q=table.find(worldPicks,id)
     if q then table.remove(worldPicks,q) elseif #worldPicks<required then table.insert(worldPicks,id) end
    end
    render()
   end)
  end
  if g.round==1 then
   for i,id in ipairs({"Meteoro","Aurora","Ruptura"}) do
    local def=Powers.catalog[id]
    UI.tile(root,id.." · "..def.cost.." mana\n"..def.description,.055+(i-1)*.3,.688,.29,.12,if chosenPower==id then UI.gold else UI.panel,function() chosenPower=id;render() end)
   end
  end
  local validate=UI.tile(root,"Confirmar "..#worldPicks.."/"..required,.27,.82,.46,.10,if #worldPicks==required then UI.gold else UI.panel,function()
   if busy or #worldPicks~=required or g.rev~=revision then return end
   busy=true
   local ok,msg,data,assigned=rpc("select",{actor=actor,rev=revision,a=worldPicks[1],b=worldPicks[2],power=chosenPower})
   busy=false
   if not ok then
    if Proto.classify(proto,data)=="other" then switchMatch(data,assigned);return end
    notice=msg;render();return
   end
   hydrate(data);worldPicks={}
   passTo=if g.choosing~=0 then g.choosing else g.turn
   if online then page=if g.choosing~=0 then "worlds" else "duel" elseif solo then seat=1;page="duel" else page="handoff" end
   prevMana=-1;notice="Mundos abertos. Escolha uma carta e uma profundidade.";render()
  end)
  UI.enable(validate,#worldPicks==required,nil)
  if notice~="" then UI.tile(root,notice,.09,.93,.82,.055,UI.panel,nil) end
  return
 end
 if page=="pass" then
  UI.tile(root,"Passe o aparelho para "..name(g.turn),.14,.30,.72,.16,UI.panel,nil)
  UI.tile(root,"Estou pronto",.30,.54,.40,.12,UI.ally,function()
   seat=g.turn;prevMana=-1;page="duel";notice="Seu turno · escolha uma carta ou um atacante.";render()
  end);return
 end
 if page=="result" then
  local title=if g.winner==3 then "Empate" elseif solo then (if g.winner==1 then "Vitória" else "Derrota") else name(g.winner).." venceu"
  UI.tile(root,title,.15,.19,.70,.17,UI.gold,nil)
  UI.tile(root,"Rodada "..g.round.."  ·  "..name(1).." "..g.players[1].hpAtual.." HP  /  "..name(2).." "..g.players[2].hpAtual.." HP",.11,.41,.78,.11,UI.panel,nil)
  if endReason=="left" and (g.winner==1 or g.winner==2) then UI.tile(root,"W.O. · "..name(3-g.winner).." saiu do duelo.",.11,.525,.78,.05,UI.panel,nil) end
  UI.tile(root,"Novo duelo",.18,.58,.31,.13,UI.ally,function() page="menu";render() end)
  UI.tile(root,"Voltar ao mapa",.51,.58,.31,.13,UI.panel,function() page="menu";leave() end);return
 end
 local logo=Art.draw(root,"Letreiro",.5,.165,.82,.22);logo.AnchorPoint=Vector2.new(.5,.5)
 local fit=Instance.new("UIAspectRatioConstraint");fit.AspectRatio=720/190;fit.Parent=logo
 UI.tile(root,"Regras · "..profile,.12,.33,.37,.1,UI.panel,function()
  profile=if profile=="Arena" then "Referência" elseif profile=="Referência" then "Progressão" else "Arena";render()
 end)
 UI.tile(root,"Sorte · "..luck,.51,.33,.37,.1,UI.panel,function()
  luck=if luck=="Desativada" then "Semente" elseif luck=="Semente" then "Aleatória" else "Desativada";render()
 end)
 UI.tile(root,"Treino contra bot · "..MenuBot.label(botDifficulty),.12,.50,.37,.14,UI.ally,function() if not busy then notice="";page="botOptions";render() end end)
 UI.tile(root,"Duelo local",.51,.50,.37,.14,UI.enemy,function() start(false) end)
 UI.tile(root,"Duelo online",.31,.66,.38,.08,UI.gold,function() start(false,true) end)
 UI.tile(root,"Voltar ao mapa",.31,.78,.38,.09,UI.panel,leave)
 if notice~="" then UI.tile(root,notice,.12,.89,.76,.07,UI.panel,nil) end
end
local open=UI.tile(gui,"Cartas",.82,.78,.16,.075,UI.ally,function()
 root.Visible=true;render()
end)
root:GetPropertyChangedSignal("Visible"):Connect(function() open.Visible=not root.Visible end)
-- O outro cliente recebe a revisão autoritativa por consulta periódica.
task.spawn(function()
 while gui.Parent do
  task.wait(.55)
  if online and root.Visible and not busy and (page=="queue" or page=="worlds" or page=="duel") then
   local ticket=guard
   local ok,_,data,assigned=rpc("state",if page=="duel" then {since=g.rev} else {})
   -- Desistência, troca de sessão ou novo início durante a consulta invalidam a resposta.
   if ticket~=guard or busy then continue end
   if data and Proto.classify(proto,data)=="other" then switchMatch(data,assigned);continue end
   if ok and data and (page=="queue" or data.rev>g.rev) then
    -- Rival encontrado na fila: a partida começa com estado novo.
    if page=="queue" then Proto.adopt(proto,data);g=R.new(Config.make(profile,luck)) end
    local previous=g.rev;local oldPage=page;local oldRound=g.round;local oldCount=#g.players[seat].hand
    -- Só o próximo snapshot contíguo, com evento ainda não visto, é encenado; uma lacuna ressincroniza.
    local last=data.last
    local fresh=oldPage=="duel" and Proto.fresh(proto,previous,data)
    seat=assigned or seat;hydrate(data);reset();worldPicks={}
    if g.winner~=0 then
     local st=stage
     if st and fresh and last.actor~=seat and (last.action.kind=="attack" or last.action.kind=="power") then
      busy=true;local shown=guard;local duration=present(st,last.actor,last.action,last.event,nil,nil)
      afterPresentation(duration,function() if guard==shown and stage==st then busy=false;page="result";release();render() end end)
     else page="result";release();render() end
    elseif g.choosing~=0 then page="worlds";render()
    elseif oldPage~="duel" then page="duel";render()
    else
     local st=stage
     if st and fresh and last.actor~=seat and oldRound==g.round then
      local duration=present(st,last.actor,last.action,last.event,nil,nil)
      local currentRev=g.rev;local shown=guard;busy=true
      afterPresentation(duration,function() if guard==shown and stage==st and g.rev==currentRev then busy=false;st.sync(seat);st.cancelAnimation();update(nil) end end)
     elseif st then st.sync(seat) end
     notice=if fresh then last.message elseif data.rev>previous+1 then "Partida ressincronizada." elseif last then last.message else "Partida atualizada."
     update(if g.round>oldRound then oldCount+1 else nil,busy and fresh and (last.action.kind=="attack" or last.action.kind=="power"))
    end
   end
  end
 end
end)
local esc=Input.InputBegan:Connect(function(io,used)
 if io.KeyCode==Enum.KeyCode.Escape and root.Visible then
  if page=="duel" then cancelSelection()
  elseif page=="botOptions" and not busy then page="menu";notice="";render() end
 end
end)
local portrait=root.AbsoluteSize.Y>root.AbsoluteSize.X
local resized=root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
 local narrow=root.AbsoluteSize.Y>root.AbsoluteSize.X
 if portrait~=narrow and (page=="worlds" or page=="botOptions") and root.Visible and not busy then render() end
 portrait=narrow
end)
local function cleanup()
 resized:Disconnect()
 esc:Disconnect();guard+=1;release();destroyView()
end
script.Destroying:Connect(function() cleanup();gui:Destroy() end)
gui.Destroying:Connect(cleanup)
