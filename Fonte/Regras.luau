--!strict
local T=require(script.Parent.Types)
local State=require(script.Parent.MatchState)
local Catalog=require(script.Parent.CardCatalog)
local Skills=require(script.Parent.LuckAndSkills)
local W=require(script.Parent.Mundos)
local Powers=require(script.Parent.PoderBase)
local Mana=require(script.Parent.Mana)
local Fusion=require(script.Parent.Fusao)
local Combat=require(script.Parent.Combate)
local R={ready=Combat.ready,defender=Combat.defender,options=Combat.options}
local function progress(g:T.Match):boolean
 return g.cfg.profile~="Referência"
end
local function roundStart(g:T.Match)
 if progress(g) then
  if g.cfg.profile=="Arena" then g.lanes=#g.players[1].worlds*6
  elseif g.round==3 then g.lanes=8 end
  for _,p in ipairs(g.players) do
   Mana.begin(p,g.cfg,g.round)
   if g.cfg.profile=="Arena" then
    Catalog.deal(p,g.round,g.cfg.drawOffset)
   elseif g.round>1 then
    if not g.cfg.keepHand then table.clear(p.hand) end
    local drawn=0
    local i=1
    while i<=#p.deck and drawn<g.cfg.draw do
     local id=p.deck[i]
     if Catalog.cards[id].minRound<=g.round then
      table.remove(p.deck,i)
      table.insert(p.hand,id)
      drawn+=1
     else
      i+=1
     end
    end
   end
  end
 end
 Skills.emit(g,"onRoundStart",Skills.event(g,"",g.turn,0,""))
end
local function turnEvent(g:T.Match,name:string)
 local p=g.players[g.turn]
 Skills.emit(g,name,Skills.event(g,"",g.turn,0,""))
 if not progress(g) or g.cfg.farmEvent~=name then return end
 for lane=1,g.lanes do
  local u=p.field[lane]
  if u and u.born<g.round and u.farmed~=g.round and (not g.cfg.farmUsesAction or R.ready(g,u)) then
   local amount=Catalog.cards[u.id].producer
   if amount and amount>0 and p.mana<g.cfg.cap then
    local e=Skills.event(g,"",g.turn,lane,u.id)
    e.before=p.mana
    p.mana=math.min(g.cfg.cap,p.mana+amount)
    e.after=p.mana
    u.farmed=g.round
    if g.cfg.farmUsesAction then u.acted=g.round end
    Skills.emit(g,"manaProduced",e)
   end
  end
 end
end
local function startRound(g:T.Match)
 Combat.restore(g)
 if g.cfg.profile=="Arena" and W.count(g.round)>0 then
  W.prepare(g)
 else roundStart(g);turnEvent(g,"onTurnStart") end
end
function R.selectWorlds(g:T.Match,actor:number,revision:number,a:number,b:number?,power:string?):(boolean,string)
 if g.winner~=0 or g.rev~=revision or g.choosing~=actor or actor<1 or actor>2 then return false,"Seleção expirada." end
 local p=g.players[actor]
 local hasA,hasB=false,false
 for _,id in ipairs(p.offered) do
  if id==a then hasA=true end
  if id==b then hasB=true end
 end
 local required=W.count(g.round)
 if not hasA or (required==2 and (not hasB or a==b)) then return false,"Seleção de mundos inválida." end
 if g.round==1 then
  if not power or not Powers.catalog[power] then return false,"Escolha um Poder Base." end
  p.power=power
 end
 p.picks={a};if required==2 and b then table.insert(p.picks,b) end
 g.rev+=1
 if actor==1 then g.choosing=2
 else
  for _,side in ipairs(g.players) do W.commit(side) end
  g.choosing=0;roundStart(g);turnEvent(g,"onTurnStart")
 end
 return true,"Mundos confirmados."
end
function R.new(c:T.Config,generator:(()->number)?,register:((T.Match)->())?):T.Match
 local g=State.new(c,generator)
 if register then register(g) end
 if c.profile=="Arena" then g.lanes=0 end
 startRound(g)
 return g
end
function R.check(g:T.Match,actor:number,a:T.Action):string?
 if actor~=1 and actor~=2 then return "Jogador inválido." end
 if g.winner~=0 then return "Duelo encerrado." end
 if g.choosing~=0 then return "Conclua a seleção de mundos." end
 if actor~=g.turn then return "Aguarde seu turno." end
 if a.kind=="endTurn" then return nil end
 local side=g.players[actor]
 if a.kind=="fusion" then
  local i,j=a.card or 0,a.second or 0
  if g.cfg.profile~="Arena" then return "Fusão disponível no modo Arena." end
  local result,reason=Fusion.preview(side,i,j)
  if not result then return reason or "Selecione duas cartas compatíveis." end
  return nil
 end
 if a.kind=="power" then return Powers.check(g,actor) end
 local lane=a.lane or 0
 if lane%1~=0 or lane<1 or lane>g.lanes then return "Posição indisponível." end
 local p=g.players[actor]
 local u=p.field[lane]
 if a.kind=="attack" or a.kind=="support" or a.kind=="banish" or a.kind=="transform" then
  if a.card or a.second then return "Ação sem carta." end
  return Combat.check(g,actor,a)
 end
 if p.away[lane] then return "Posição reservada até o retorno." end
 if u and Catalog.cards[u.id].exclusive then return "A transformação permanece até a morte." end
 if a.uid and (not u or a.uid~=u.uid) then return "Tropa alterada." end
 local slot=a.card or 0
 local id=p.hand[slot]
 if not id then return "Escolha uma carta da mão." end
 local c=Catalog.cards[id]
 if not c or c.exclusive then return "Forma exclusiva." end
 if g.cfg.profile=="Arena" and c.world~=p.worlds[W.world(lane)] then return "Esta carta exige o terreno "..W.names[c.world or 1].."." end
 if g.cfg.profile~="Arena" and c.minRound>g.round then return "Carta ainda bloqueada." end
 if c.from then
  if a.kind~="evolve" or not u or u.id~=c.from then return "A evolução exige "..c.from.." em campo." end
 elseif a.kind=="summon" then
  if u then return "Confirme a troca na posição ocupada." end
 elseif a.kind=="swap" then
  if not u then return "Posição livre." end
 else return "Ação desconhecida." end
 local limit:number?=3
 if progress(g) and g.round>1 then limit=g.cfg.postLimit end
 if limit and p.entries>=limit then return "Limite de entradas atingido." end
 if progress(g) and p.mana<c.cost then return "Mana insuficiente." end
 return nil
end
function R.apply(g:T.Match,actor:number,rev:number,a:T.Action):(boolean,string)
 if rev~=g.rev then return false,"A seleção expirou." end
 local problem=R.check(g,actor,a)
 if problem then return false,problem end
 g.rev+=1
 local p=g.players[actor]
 local lane=a.lane or 0
 local origin=p.field[lane]
 local ev=Skills.event(g,"action",actor,lane,if origin then origin.id else "")
 ev.action=a.kind;ev.form=if origin then origin.form else nil
 ev.origin=if origin then table.clone(origin) else nil
 ev.results={};ev.eventId=tostring(g.rev);g.lastEvent=ev
 if a.kind=="endTurn" then
  turnEvent(g,"onTurnEnd")
  g.turn=3-actor
  -- Arena alterna a iniciativa: R1 1,2; R2 2,1; R3 1,2.
  -- Cada lado ainda recebe exatamente um turno e uma compra por rodada.
  local lastActor=if g.cfg.profile=="Arena" and g.round%2==0 then 1 else 2
  if actor==lastActor then
   g.round+=1
   if g.cfg.profile=="Arena" then g.turn=actor end
   startRound(g)
  else turnEvent(g,"onTurnStart") end
  return true,"Novo turno."
 end
 if a.kind=="fusion" then
  local i,j=a.card :: number,a.second :: number
  local id=assert(Fusion.apply(p,i,j));ev.card=id;ev.form=Catalog.cards[id].form
  local beforeMana=p.mana
  p.mana=math.min(g.cfg.cap,p.mana+1)
  local fusionEvent=Skills.event(g,"",actor,0,id)
  fusionEvent.before=beforeMana;fusionEvent.after=p.mana
  Skills.emit(g,"onFusion",fusionEvent)
  return true,"Evolução: "..Catalog.cards[id].name.." · +1 mana"
 end
 if a.kind=="power" then
  ev.card=p.power
  return Powers.apply(g,actor,ev)
 end
 if a.kind=="attack" or a.kind=="support" or a.kind=="banish" or a.kind=="transform" then
  return Combat.resolve(g,actor,a,ev)
 end
 local id=table.remove(p.hand,a.card or 0) :: string
 local card=Catalog.cards[id]
 local old=p.field[lane]
 g.serial+=1
 local unit:T.Unit={uid=g.serial,form=card.form,charge=0,id=id,owner=actor,lane=lane,pv=card.pv,born=g.round,acted=0,farmed=0}
 local e=Skills.event(g,"",actor,lane,id)
 if old then e.old=old.id end
 if a.kind=="evolve" then
  unit.born,unit.acted,unit.farmed=old.born,old.acted,old.farmed
  if g.cfg.evolutionPV=="Ferimentos" then unit.pv=math.clamp(card.pv-(Catalog.cards[old.id].pv-old.pv),1,card.pv)
  elseif g.cfg.evolutionPV=="Proporção" then unit.pv=math.clamp(math.ceil(card.pv*old.pv/Catalog.cards[old.id].pv),1,card.pv) end
 end
 p.entries+=1
 if progress(g) then assert(Mana.spend(p,card.cost)) end
 p.field[lane]=unit
 if a.kind=="swap" then Skills.emit(g,"onSwap",e) end
 Skills.emit(g,if a.kind=="evolve" then "onEvolve" else "onSummon",e)
 ev.card=id;ev.form=card.form
 local placed=Combat.result(actor,lane,unit,if old then old.pv else 0,unit.pv,a.kind)
 placed.previous=if old then table.clone(old) else nil;placed.current=table.clone(unit)
 ev.results={placed}
 return true,card.name.." entrou em campo."
end
return R
