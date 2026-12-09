--!strict
local T=require(script.Parent.Types)
local State=require(script.Parent.MatchState)
local Catalog=require(script.Parent.CardCatalog)
local Skills=require(script.Parent.LuckAndSkills)
local W=require(script.Parent.Mundos)
local Powers=require(script.Parent.PoderBase)
local Mana=require(script.Parent.Mana)
local Fusion=require(script.Parent.Fusao)
local Support=require(script.Parent.Suporte)
local R={}
function R.ready(g:T.Match,u:T.Unit):boolean
 return u.born<g.round and u.acted~=g.round
end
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
function R.defender(g:T.Match,owner:number,origin:number):number?
 if g.cfg.profile=="Arena" then
  for depth=1,3 do
   local pos=W.pos(W.faixa(origin),depth)
   if g.players[owner].field[pos] then return pos end
  end
 elseif g.players[owner].field[origin] then return origin end
 return nil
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
 if a.kind=="support" then
  if g.cfg.profile~="Arena" then return "Suporte disponível no modo Arena." end
  return Support.check(g,actor,a.lane or 0,a.target or 0)
 end
 local lane=a.lane or 0
 if lane%1~=0 or lane<1 or lane>g.lanes then return "Fileira indisponível." end
 local p=g.players[actor]
 local u=p.field[lane]
 if a.kind=="attack" then
  local target=a.target or 0
  if target%1~=0 or target<1 or target>g.lanes then return "Alvo inválido." end
  if g.cfg.profile=="Arena" then
   if W.faixa(lane)~=W.faixa(target) then return "Escolha a mesma faixa." end
  elseif target~=lane then return "Escolha a mesma fileira." end
  local guard=R.defender(g,3-actor,lane)
  if guard and guard~=target then
   return Catalog.cards[g.players[3-actor].field[guard].id].name.." protege esta faixa ("..W.depth[(guard-1)%3+1]..")."
  end
  if not u or not R.ready(g,u) then return "Atacante indisponível." end
  return nil
 end
 local slot=a.card or 0
 local id=p.hand[slot]
 if not id then return "Escolha uma carta da mão." end
 local c=Catalog.cards[id]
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
 local other=g.players[3-actor]
 local lane=a.lane or 0
 if a.kind=="endTurn" then
  turnEvent(g,"onTurnEnd")
  g.turn=3-actor
  if actor==2 then g.round+=1;startRound(g) else turnEvent(g,"onTurnStart") end
  return true,"Novo turno."
 end
 if a.kind=="fusion" then
  local i,j=a.card :: number,a.second :: number
  local id=assert(Fusion.apply(p,i,j))
  Skills.emit(g,"onFusion",Skills.event(g,"",actor,0,id))
  return true,"Evolução: "..Catalog.cards[id].name
 end
 if a.kind=="power" then return Powers.apply(g,actor) end
 if a.kind=="support" then
  return Support.apply(g,actor,lane,a.target :: number)
 end
 if a.kind=="attack" then
  local u=p.field[lane]
  local target=R.defender(g,3-actor,lane) or lane
  local defender=other.field[target]
  local e=Skills.event(g,"",actor,lane,u.id)
  e.base=Catalog.cards[u.id].atk
  e.target=if defender then defender.id else "Jogador "..(3-actor)
  e.before=if defender then defender.pv else other.hpAtual
  u.acted=g.round
  Skills.emit(g,"onAttackDeclared",e)
  Skills.damage(g,e)
  e.after=math.max(0,e.before-e.final)
  if defender then
   defender.pv=e.after
   if defender.pv==0 then other.field[target]=nil end
  else
   other.hpAtual=e.after
   if e.after==0 then g.winner=actor end
  end
  Skills.emit(g,"onAfterDamage",e)
  if not defender then Skills.emit(g,"onDirectHit",e) end
  if g.winner~=0 then Skills.emit(g,"victory",e) end
  local sourceCard=Catalog.cards[u.id];local targetCard=Catalog.cards[e.target]
  return true,string.format("%s → %s | %d de dano · %d → %d %s",if sourceCard.visual then sourceCard.name else u.id,if targetCard and targetCard.visual then targetCard.name else e.target,e.final,e.before,e.after,if defender then "PV" else "HP")
 end
 local id=table.remove(p.hand,a.card or 0) :: string
 local card=Catalog.cards[id]
 local old=p.field[lane]
 local unit:T.Unit={id=id,owner=actor,lane=lane,pv=card.pv,born=g.round,acted=0,farmed=0}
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
 return true,card.name.." na fileira "..lane.."."
end
return R
