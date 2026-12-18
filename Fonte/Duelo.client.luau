--!strict
-- Controlador do duelo. Protocolo v0.11 com os campos opcionais da v0.11.2 (matchId, actionId e eventId, em
-- ProtocoloDuelo). Regras valida a ação antes de a mesa apresentar o resultado; o servidor continua autoritativo.
local T=require(script.Parent.Types)
local Worlds=require(script.Parent.Mundos)
local R=require(script.Parent.Regras)
local Config=require(script.Parent.Config)
local Cards=require(script.Parent.CardCatalog).cards
local Powers=require(script.Parent.PoderBase)
local Fusion=require(script.Parent.Fusao)
local Players=game:GetService("Players")
local remote=game:GetService("ReplicatedStorage"):WaitForChild("AnimeCarssV11RPC",10) :: RemoteFunction?
local Pick=require(script.Parent.Selection)
local UI=require(script.Parent.AnimeUI)
local FX=require(script.Parent.AudioVFX)
local Scene=require(script.Parent.Mesa3D)
local Hand=require(script.Parent.Mao3D)
local Tween=game:GetService("TweenService")
local HttpService=game:GetService("HttpService")
local Proto=require(script.Parent.ProtocoloDuelo)
-- Sessão (matchId), actionId por intenção e eventos já encenados. O servidor exige actionId sem chaves.
local proto=Proto.new(function() return HttpService:GenerateGUID(false) end)
local gui=Instance.new("ScreenGui");gui.Name="AnimeCarssHUD";gui.DisplayOrder=12;gui.ResetOnSpawn=false
gui.Parent=(game:GetService("Players").LocalPlayer :: Player):WaitForChild("PlayerGui")
local root=UI.frame(gui,0,0,1,1,UI.bg)
root.Visible=false
local profile=Config.defaultProfile
local luck="Desativada"
local g:T.Match=R.new(Config.make(profile,luck))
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
local inspectedOwner,inspectedLane=0,0
local inspection:Frame?=nil
local supportMode=false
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
 for i,q:any in ipairs(data.players) do
  local prev=g.players[i].field;local field:{[number]:T.Unit}={}
  for _,u in ipairs(q.field) do
   local existing=prev[u.lane]
   if existing and existing.id==u.id and existing.born==u.born then
    for k,v in pairs(u) do (existing :: any)[k]=v end
    field[u.lane]=existing
   else field[u.lane]=u end
  end
  q.field=field
 end
 for _,key in ipairs({"choosing","players","turn","round","lanes","winner","rev","log","cfg"}) do (g :: any)[key]=data[key] end
 endReason=data.endReason
 -- Um evento recebido, encenado ou não, nunca é encenado depois: ressincronizar não repete animações.
 if data.last then Proto.remember(proto,data.last.eventId) end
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
local bars:{[number]:Frame}={}
local captions:{[number]:TextButton}={}
local meter:TextButton?=nil
local powerBtn:TextButton?=nil
local round:TextButton?=nil
local hint:TextButton?=nil
local nav:TextButton?=nil
local prevMana=-1
local prevHP:{[number]:number}={}
local render:()->()
local choose:(number,number)->()
local botTurn:()->()
-- Chamadas com tabela literal levam ":: T.Action": sem isso o verificador acusa "union type".
local submit:(T.Action)->()
local update:(number?,boolean?)->()
local function name(i:number):string
 if online then return if i==seat then "Você" else "Rival online" end
 if solo then return if i==1 then "Você" else "Bot" end
 return if i==1 then "Jogador A" else "Jogador B"
end
local function reset()
 if inspection then inspection:Destroy();inspection=nil end
 inspectedOwner,inspectedLane=0,0
 local st=stage;if st then st.inspect(0,0);st.highlight(0,0,0) end
 slot,att=0,0;pending=Pick.new();targetPick=Alvos.new();from=nil;supportMode=false
end
local function destroyView()
 if inspection then inspection:Destroy();inspection=nil end
 inspectedOwner,inspectedLane=0,0
 local st=stage;if st then st.inspect(0,0) end
 local r=rack;if r then r.close();rack=nil end
 root:ClearAllChildren();table.clear(bars);table.clear(captions)
 meter,round,hint,nav,powerBtn=nil,nil,nil,nil,nil
end
local function release()
 local s=stage;if s then s.close();stage=nil end
end
local function leave()
 if busy then return end
 guard+=1
 release();destroyView();root.Visible=false
end
local function start(v:boolean,net:boolean?)
 online=net==true;solo=v;seat=1;chosenPower="Meteoro"
 if online then profile="Arena" end
 -- Uma partida nova (ou a fila) começa sem sessão conhecida; o primeiro snapshot define o matchId.
 Proto.reset(proto);endReason=nil
 local ok,msg,data,assigned=rpc("start",{mode=if online then "online" elseif solo then "bot" else "local",profile=profile,luck=luck})
 if not ok then notice=msg;render();return end
 if not data then page="queue";render();return end
 Proto.adopt(proto,data)
 g=R.new(Config.make(profile,luck));hydrate(data);seat=assigned or 1
 reset();guard+=1;busy=false;worldPicks={};page=if g.choosing~=0 then "worlds" else "duel";notice="Escolha uma carta e toque em uma posição iluminada."
 prevMana=-1;table.clear(prevHP);render()
end
-- Snapshot de outra sessão (partida trocada no servidor ou "Partida expirada."): recomeça a mesa do zero,
-- com estado e cena novos, em vez de misturar unidades e cena da partida anterior.
local function switchMatch(data:any,assigned:number?)
 guard+=1;busy=false;release();Proto.adopt(proto,data)
 g=R.new(Config.make(profile,luck));hydrate(data);seat=assigned or seat
 reset();worldPicks={};prevMana=-1;table.clear(prevHP)
 page=if g.winner~=0 then "result" elseif g.choosing~=0 then "worlds" else "duel"
 notice="A partida foi trocada pelo servidor.";render()
end
local function allowed():boolean return not busy and page=="duel" and g.winner==0 and (if online then g.turn==seat elseif solo then g.turn==1 else true) end
local function setNotice(msg:string)
 notice=msg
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
  local b=bars[pos];local c=captions[pos]
  local threatened=false
  for lane=1,g.lanes do
   local foe=g.players[3-id].field[lane]
   if foe and not R.defender(g,id,lane) and R.ready(g,foe) then threatened=true;break end
  end
  if not freezeHP then
   c.Text=name(id).."   "..p.hpAtual.."/"..p.hpMaximo.." HP"..(if threatened then "  ⚠" else "")
   b.BackgroundColor3=Color3.fromRGB(128,242,142)
   Tween:Create(b,TweenInfo.new(.28),{Size=UDim2.fromScale(p.hpAtual/p.hpMaximo,1)}):Play()
   if prevHP[id] and p.hpAtual<prevHP[id] then FX.pulse(c,"impact") end
   prevHP[id]=p.hpAtual
  end
 end
 local ref=g.cfg.profile=="Referência"
 local resource=if ref then 3-me.entries else me.mana
 local m=meter;if m then
  m.Text=if ref then "◆ "..resource.." entradas" else "◆ "..resource.." mana\n+"..me.granted.." / −"..me.spent
  if resource~=prevMana then FX.pulse(m,"enter");prevMana=resource end
 end
 local pb=powerBtn;if pb then
  local def=Powers.catalog[me.power]
  if def then local waitRounds=if me.powerRound==0 then 0 else math.max(0,def.cooldown-(g.round-me.powerRound));pb.Text=def.name.." · "..def.cost.." mana"..(if waitRounds>0 then "\nRecarga "..waitRounds else "") end
 end
 local rd=round;if rd then rd.Text="Rodada "..g.round.." · "..name(g.turn) end
 local h=hint;if h then h.Text=notice end
 local zoom=nav;if zoom then
  zoom.Visible=g.lanes>4
  zoom.Text=if stageNow.region()==0 then "Aproximar ▸" else "Setor "..stageNow.region().." ▸"
 end
 stageNow.highlight(slot,if supportMode then 0 else att,targetPick.target)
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
 if busy or page~="duel" then return end
 reset();notice="Seleção cancelada.";update(nil)
end
local function attackSelect(lane:number)
 if not allowed() then return end
 local u=g.players[seat].field[lane]
 if not u or not R.ready(g,u) then setNotice("Atacante indisponível.");return end
 reset();att=lane;notice="Selecione um alvo da mesma faixa.";FX.play("select");update(nil)
end
local function showInspection(owner:number,lane:number)
 reset()
 local st=stage;if not st then return end
 inspectedOwner,inspectedLane=owner,lane
 st.inspect(owner,lane)
 inspection=Inspect.open(root,g,owner,lane,seat,cancelSelection,function() attackSelect(lane) end)
 notice="Inspeção · ESC para voltar";update(nil)
end
choose=function(owner:number,lane:number)
 if busy or page~="duel" or g.winner~=0 then return end
 local u=g.players[owner].field[lane]
 if not allowed() then if u then showInspection(owner,lane) end;return end
 if supportMode then
  if owner~=seat then setNotice("O suporte atua em aliados.");return end
  if att==0 and u and Cards[u.id].category=="Suporte" and R.ready(g,u) then att=lane;setNotice("Selecione um aliado ferido.");return end
  if att>0 then submit({kind="support",lane=att,target=lane} :: T.Action);return end
  return
 end
 if att>0 then
  if owner==seat then if u then attackSelect(lane) end;return end
  local defender=R.defender(g,owner,att)
  -- Uma faixa vazia permite golpe direto; o marcador fica na posição clicada.
  if defender and defender~=lane then setNotice("A tropa da frente protege esta faixa.");return end
  local confirmed,msg=Alvos.choose(targetPick,g,seat,att,lane)
  if confirmed then submit({kind="attack",lane=att,target=lane} :: T.Action) else notice=msg;update(nil) end
  return
 end
 if slot>0 and owner==seat then
  local id=g.players[seat].hand[slot];if not id then reset();update(nil);return end
  local kind=if Cards[id].from then "evolve" elseif u then "swap" else "summon"
  local a:T.Action={kind=kind,card=slot,lane=lane}
  if u then
   local yes,msg=Pick.confirm(pending,g,a)
   if not yes then setNotice(msg);return end
  end
  submit(a);return
 end
 if u then showInspection(owner,lane) else cancelSelection() end
end
local function duelHUD()
 -- A cena é criada uma vez; "or" mantém o tipo não opcional para o verificador.
 local st:Stage=stage or Scene.open(g,seat,choose,if not online and not solo then {(Players.LocalPlayer :: Player).UserId,(Players.LocalPlayer :: Player).UserId} else userIds,attackSelect,cancelSelection)
 stage=st
 st.sync(seat)
 for pos,id in ipairs({seat,3-seat}) do
  local x=if pos==1 then .012 else .728
  local box=UI.frame(root,x,.012,.26,.076,UI.bg)
  local portrait=Instance.new("ImageLabel");portrait.Size=UDim2.fromScale(.19,1);portrait.BackgroundColor3=UI.panel;portrait.Parent=box
  local uid=userIds[id] or (if not online and not solo then (Players.LocalPlayer :: Player).UserId else nil)
  if uid then task.spawn(function()
   local ok,img=pcall(function() return Players:GetUserThumbnailAsync(uid,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150) end)
   if ok and portrait.Parent then portrait.Image=img end
  end) end
  if not uid then UI.tile(portrait,"BOT",0,0,1,1,UI.enemy,nil) end
  captions[pos]=UI.tile(box,name(id),.20,0,.80,.53,UI.panel,nil)
  local track=UI.frame(box,.20,.59,.79,.36,Color3.fromRGB(27,83,52))
  local outline=Instance.new("UIStroke");outline.Color=Color3.fromRGB(205,242,172);outline.Thickness=2;outline.Parent=track
  bars[pos]=UI.frame(track,0,0,1,1,Color3.fromRGB(128,242,142))
  local boundary=UI.frame(bars[pos],1,0,.017,1,Color3.fromRGB(240,255,215));boundary.AnchorPoint=Vector2.new(1,0)

 end
 -- O centro do topo fica livre para o rival: o placar da rodada fica embaixo do retrato do rival, ao lado de
 -- "Aproximar". A visão estratégica (EnquadramentoCamera.hud) usa a linha dos retratos (.012) como topo e
 -- reserva a barra de ações (desde .73).
 round=UI.tile(root,"",.728,.098,.124,.046,UI.panel,nil)
 meter=UI.tile(root,"",.012,.73,.14,.055,UI.ally,nil)
 hint=UI.tile(root,notice,.162,.73,.562,.055,UI.panel,nil)
 UI.tile(root,"Encerrar turno",.735,.73,.252,.055,UI.gold,function() if allowed() then submit({kind="endTurn"} :: T.Action) end end)
 UI.tile(root,"Mapa",.012,.098,.097,.046,UI.panel,leave)
 -- "Mapa" só fecha a tela: o duelo segue no servidor e reabre em "Cartas". "Desistir" encerra o duelo no
 -- servidor (leave; no online o rival vence por W.O.) e pede um segundo toque em até 3 s.
 local quit:TextButton?=nil
 local armedUntil=0
 quit=UI.tile(root,"Desistir",.115,.098,.097,.046,UI.enemy,function()
  local q=quit
  if busy or not q then return end
  if os.clock()>armedUntil then
   armedUntil=os.clock()+3;q.Text="Confirmar?"
   task.delay(3.05,function() if q.Parent and os.clock()>=armedUntil then q.Text="Desistir" end end)
   return
  end
  armedUntil=0;forfeit()
 end)
 nav=UI.tile(root,"Aproximar ▸",.862,.098,.125,.046,UI.panel,function()
  local s=stage;if s then s.frame(1);update(nil) end
 end)
 UI.tile(root,"Cancelar",.012,.151,.097,.042,UI.panel,function() if not busy then cancelSelection() end end)
 if profile=="Arena" then
 UI.tile(root,"Suporte",.012,.205,.10,.045,UI.ally,function() if allowed() then reset();supportMode=true;setNotice("Escolha um suporte pronto.") end end)
 powerBtn=UI.tile(root,"Poder · "..g.players[seat].power,.012,.26,.15,.06,UI.gold,function()
  if allowed() then local def=Powers.catalog[g.players[seat].power];if def then submit({kind="power"} :: T.Action) end end
 end)
 local grid:Frame?=nil
  local band=1
  local function showGrid()
   if grid then grid:Destroy() end
   local box=UI.frame(root,.19,.26,.62,.37,UI.bg);grid=box
   UI.tile(box,"‹",.015,.03,.10,.20,UI.panel,function() band=(band-2)%(#g.players[seat].worlds*2)+1;showGrid() end)
   UI.tile(box,"Faixa "..band.." · "..Worlds.names[g.players[seat].worlds[math.ceil(band/2)]],.12,.03,.64,.20,UI.ally,nil)
   UI.tile(box,"›",.77,.03,.10,.20,UI.panel,function() band=band%(#g.players[seat].worlds*2)+1;showGrid() end)
   UI.tile(box,"×",.88,.03,.10,.20,UI.panel,function() box:Destroy();grid=nil end)
   for row=1,2 do
    local owner=if row==1 then 3-seat else seat
    for depth=1,3 do
     local pos=Worlds.pos(band,depth)
     local u=g.players[owner].field[pos]
     UI.tile(box,Worlds.depth[depth].."\n"..(if u then Cards[u.id].name else "Livre"),.015+(depth-1)*.325,.27+(row-1)*.35,.315,.32,if row==1 then UI.enemy else UI.ally,function()
      box:Destroy();grid=nil;choose(owner,pos)
     end)
    end
   end
  end
  UI.tile(root,"Posições",.012,.325,.10,.045,UI.panel,function() if allowed() then showGrid() end end)
 end
 local dock=UI.frame(root,.012,.79,.975,.205,UI.bg);dock.BackgroundTransparency=.27
 rack=Hand.mount(dock,function(i:number,p:Vector2)
  if not allowed() then return end
  local id=g.players[seat].hand[i]
  if not id then return end
  if g.cfg.profile~="Referência" and Cards[id].cost>g.players[seat].mana then setNotice("Mana insuficiente para "..Cards[id].name..".");return end
  reset();slot=i;from=p;FX.play("select")
  notice=Cards[id].name.." · Selecione uma posição sua.";update(nil)
 end,function(i:number,j:number)
  if not allowed() then return end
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
 if busy or not root.Visible or page~="duel" then return end
 local actor=g.turn;local oldRound=g.round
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
  reset();notice=msg;update(nil);return
 end
 if a.kind=="fusion" and actor==seat and rack then rack.evolve(a.card or 0,a.second or 0) end
 hydrate(data)
 if data and data.last then a=data.last.action end
 local e:T.Event?=if data and data.last then data.last.event else nil
 local st=stage
 local delayTime=if a.kind=="attack" then .86 elseif a.kind=="endTurn" then .56 else .44
 if st then delayTime=present(st,actor,a,e,from,if a.kind=="support" then tonumber(string.match(msg,"%+(%d+)")) else nil) end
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
 update(added,a.kind=="attack" and e~=nil and st~=nil)
 local ticket=guard
 task.delay(delayTime,function()
  if ticket~=guard then return end
  busy=false
  if g.winner~=0 then
   busy=true;if st then st.ending(g.winner) end
   FX.play("victory")
   task.delay(.8,function() if ticket==guard then busy=false;page="result";release();render() end end)
   return
  end
  if not solo and not online and a.kind=="endTurn" then page="pass";render();return end
  if st then st.sync(seat);st.cancelAnimation() end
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
  UI.tile(root,"Cancelar",.30,.55,.40,.12,UI.enemy,function() rpc("leave",{});online=false;page="menu";render() end);return
 end
 if page=="worlds" then
  local actor=g.choosing
  if online and actor~=seat then UI.tile(root,"Aguardando escolha do rival",.15,.35,.70,.2,UI.panel,nil);return end
  local required=Worlds.count(g.round)
  local revision=g.rev
  local offered=g.players[actor].offered

  UI.tile(root,name(actor).." · Escolha seus mundos",.09,.09,.82,.11,UI.ally,nil)
  UI.tile(root,"Rodada "..g.round.." · Cada mundo abre duas fileiras de três posições.",.09,.22,.82,.07,UI.panel,nil)
  for i,id in ipairs(offered) do
   local rank=table.find(worldPicks,id)
   UI.tile(root,(if rank then tostring(rank).." · " else "")..Worlds.names[id],.10+((i-1)%2)*.41,.31+math.floor((i-1)/2)*.082,.39,.075,if rank then UI.gold else UI.panel,function()
    if g.rev~=revision then return end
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
    UI.tile(root,id.." · "..def.cost.." mana\n"..def.description,.09+(i-1)*.275,.66,.26,.13,if chosenPower==id then UI.gold else UI.panel,function() chosenPower=id;render() end)
   end
  end
  UI.tile(root,"Confirmar "..#worldPicks.."/"..required,.27,.82,.46,.10,if #worldPicks==required then UI.ally else UI.panel,function()
   if #worldPicks~=required then return end
   local ok,msg,data,assigned=rpc("select",{actor=actor,rev=revision,a=worldPicks[1],b=worldPicks[2],power=chosenPower})
   if not ok then
    if Proto.classify(proto,data)=="other" then switchMatch(data,assigned);return end
    notice=msg;render();return
   end
   hydrate(data);worldPicks={}
   passTo=if g.choosing~=0 then g.choosing else g.turn
   if online then page=if g.choosing~=0 then "worlds" else "duel" elseif solo then seat=1;page="duel" else page="handoff" end
   prevMana=-1;notice="Mundos abertos. Escolha uma carta e uma profundidade.";render()
  end)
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
 UI.tile(root,"ANIME CARSS",.12,.09,.76,.17,UI.ally,nil)
 UI.tile(root,"Regras · "..profile,.12,.33,.37,.1,UI.panel,function()
  profile=if profile=="Arena" then "Referência" elseif profile=="Referência" then "Progressão" else "Arena";render()
 end)
 UI.tile(root,"Sorte · "..luck,.51,.33,.37,.1,UI.panel,function()
  luck=if luck=="Desativada" then "Semente" elseif luck=="Semente" then "Aleatória" else "Desativada";render()
 end)
 UI.tile(root,"Treino contra bot",.12,.50,.37,.14,UI.ally,function() start(true) end)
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
     if st and fresh and last.actor~=seat and last.action.kind=="attack" then
      busy=true;local shown=guard;local duration=present(st,last.actor,last.action,last.event,nil,nil)
      task.delay(duration,function() if guard==shown and stage==st then busy=false;page="result";release();render() end end)
     else page="result";release();render() end
    elseif g.choosing~=0 then page="worlds";render()
    elseif oldPage~="duel" then page="duel";render()
    else
     local st=stage
     if st and fresh and last.actor~=seat and oldRound==g.round then
      local duration=present(st,last.actor,last.action,last.event,nil,if last.action.kind=="support" then tonumber(string.match(last.message or "","%+(%d+)")) else nil)
      local currentRev=g.rev;local shown=guard;busy=true
      task.delay(duration,function() if guard==shown and stage==st and g.rev==currentRev then busy=false;st.sync(seat);st.cancelAnimation();update(nil) end end)
     elseif st then st.sync(seat) end
     notice=if fresh then last.message elseif data.rev>previous+1 then "Partida ressincronizada." elseif last then last.message else "Partida atualizada."
     update(if g.round>oldRound then oldCount+1 else nil,busy and fresh and last.action.kind=="attack")
    end
   end
  end
 end
end)
local esc=Input.InputBegan:Connect(function(io,used)
 if not used and io.KeyCode==Enum.KeyCode.Escape and root.Visible and page=="duel" and not busy then cancelSelection() end
end)
local function cleanup()
 esc:Disconnect();guard+=1;release();destroyView()
end
script.Destroying:Connect(function() cleanup();gui:Destroy() end)
gui.Destroying:Connect(cleanup)
