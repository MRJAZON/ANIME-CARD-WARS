--!strict
-- Contrato de destino: posição, dono e instância. uid 0 é exclusivamente o jogador.
local T=require(script.Parent.Types)
local W=require(script.Parent.Mundos)
local C=require(script.Parent.CardCatalog).cards
local H=require(script.Parent.Habilidades)
local Support=require(script.Parent.Suporte)
local Mana=require(script.Parent.Mana)
local Skills=require(script.Parent.LuckAndSkills)
local B={}
function B.ready(g:T.Match,u:T.Unit):boolean
 return u.pv>0 and not u.returnRound and u.born<g.round and u.acted~=g.round
end
function B.defender(g:T.Match,owner:number,origin:number):number?
 if g.cfg.profile=="Arena" then
  for depth=1,3 do
   local pos=W.pos(W.faixa(origin),depth)
   if g.players[owner].field[pos] then return pos end
  end
 elseif g.players[owner].field[origin] then return origin end
 return nil
end
function B.restore(g:T.Match)
 Support.expire(g)
 for _,side in ipairs(g.players) do
  for lane,u in pairs(side.away) do
   if u.returnRound and u.returnRound<=g.round then
    assert(not side.field[lane]);side.away[lane]=nil;u.returnRound=nil;side.field[lane]=u
   end
  end
 end
end
function B.options(g:T.Match,actor:number,lane:number,kind:string):({T.Target},number,string?)
 local list:{T.Target}={}
 if actor~=g.turn or g.winner~=0 or g.choosing~=0 then return list,0,"Aguarde seu turno." end
 local p=g.players[actor];local u=p.field[lane];local foe=3-actor
 if not u or u.owner~=actor or u.lane~=lane or (if kind=="support" then not Support.ready(g,u) else not B.ready(g,u)) then return list,0,"Tropa indisponível." end
 local function add(owner:number,i:number)
  local target=g.players[owner].field[i]
  if target and target.pv>0 and not target.returnRound and target.owner==owner and target.lane==i then
   table.insert(list,{owner=owner,lane=i,uid=target.uid or -1})
  end
 end
 if kind~="attack" and g.cfg.profile~="Arena" then return list,0,"Ação exclusiva da Arena." end
 if kind=="attack" then
  if C[u.id].atk<=0 then return list,0,"Esta tropa não pode atacar." end
  if u.blockedRound==g.round then return list,0,"Ataque paralisado nesta rodada." end
  if u.id==H.shukaku then
   for i=1,g.lanes,3 do
    local guard=B.defender(g,foe,i)
    if guard then add(foe,guard) end
   end
   if #list>0 then return list,math.min(H.maxTargets,#list),nil end
  else
   local guard=B.defender(g,foe,lane)
   if guard then add(foe,guard);return list,1,nil end
  end
  -- O toque em qualquer casa da faixa vazia confirma o mesmo golpe direto.
  local start=if g.cfg.profile=="Arena" then W.pos(W.faixa(lane),1) else lane
  for i=start,if g.cfg.profile=="Arena" then start+2 else start do
   table.insert(list,{owner=foe,lane=i,uid=0,direct=true})
  end
 elseif kind=="support" then
  local owner=Support.owner(g,actor,lane)
  for i=1,g.lanes do if not Support.check(g,actor,lane,i,owner) then add(owner,i) end end
  if #list==0 then return list,0,"Nenhum alvo de apoio válido." end
 elseif kind=="banish" then
  if u.id~=H.baryon or (u.charge or 0)<H.charge then return list,0,"Especial sem carga." end
  for owner=1,2 do for i=1,g.lanes do
   if owner~=actor or lane~=i then add(owner,i) end
  end end
  if #list==0 then return list,0,"Não há outra tropa em campo." end
 elseif kind=="transform" then
  if u.id~=H.beast then return list,0,"Transformação indisponível." end
  if p.mana<H.transform then return list,0,"Faltam "..(H.transform-p.mana).." de mana." end
  return list,0,nil
 else return list,0,"Ação desconhecida." end
 return list,1,nil
end
function B.check(g:T.Match,actor:number,a:T.Action):string?
 local lane=a.lane or 0
 local list,need,err=B.options(g,actor,lane,a.kind)
 if err then return err end
 local u=g.players[actor].field[lane]
 if a.uid~=nil and a.uid~=u.uid then return "A origem mudou." end
 if need==0 then
  if a.target or a.target2 or a.targetOwner or a.targetUid or a.uid2 or a.ally then return "Ação sem alvo." end
  return nil
 end
 local owner=a.targetOwner or (if a.kind=="support" then Support.owner(g,actor,lane) else 3-actor)
 if (need==2)~=(a.target2~=nil) or (need==1 and a.uid2) or a.target==a.target2 then return "Escolha a quantidade correta de alvos distintos." end
 if a.kind=="banish" and owner==actor and not a.ally then return "Confirme o banimento da aliada." end
 if a.ally and (a.kind~="banish" or owner~=actor) then return "Confirmação inválida." end
 local function valid(i:number?,uid:number?):boolean
  for _,d in ipairs(list) do
   if d.owner==owner and i==d.lane and (uid==nil or uid==d.uid) then return true end
  end
  return false
 end
 if not valid(a.target,a.targetUid) or (need==2 and not valid(a.target2,a.uid2)) then return "Alvo protegido, ausente ou alterado." end
 return nil
end
function B.result(owner:number,lane:number,u:T.Unit?,before:number,after:number,change:string):T.Result
 return {owner=owner,lane=lane,uid=if u then u.uid else 0,id=if u then u.id else "Jogador "..owner,
  form=if u then u.form else nil,direct=not u,before=before,after=after,removed=after==0,
  change=change,previous=if u then table.clone(u) else nil}
end
-- Consome a proteção antes de PV (o excedente atravessa).
function B.damageAfter(u:T.Unit?,before:number,damage:number):(number,number)
 local absorbed=if u then math.min(u.shield or 0,damage) else 0
 return math.max(0,before-damage+absorbed),absorbed
end
function B.consumeShield(u:T.Unit,absorbed:number)
 if absorbed<=0 then return end
 local remaining=(u.shield or 0)-absorbed
 u.shield=if remaining>0 then remaining else nil
end
function B.resolve(g:T.Match,actor:number,a:T.Action,ev:T.Event):(boolean,string)
 local lane=a.lane :: number
 local p=g.players[actor];local u=p.field[lane]
 local results=assert(ev.results)
 local target=a.target or 0
 if a.kind=="transform" then
  assert(Mana.spend(p,H.transform))
  local nextCard=C[H.shukaku]
  local r=B.result(actor,lane,u,u.pv,nextCard.pv,"transform")
  u.id=H.shukaku;u.form=nextCard.form;u.pv=nextCard.pv;u.acted=g.round
  r.current=table.clone(u);table.insert(results,r)
  return true,"Shukaku · "..u.pv.."/"..u.pv.." DEF até morrer."
 elseif a.kind=="banish" then
  local owner=a.targetOwner or 3-actor
  local side=g.players[owner];local victim=side.field[target]
  local r=B.result(owner,target,victim,victim.pv,victim.pv,"banish")
  victim.returnRound=g.round+H.absence;side.field[target]=nil;side.away[target]=victim
  r.returnRound=victim.returnRound;r.removed=true;r.current=table.clone(victim);table.insert(results,r)
  u.charge=0;u.acted=g.round
  return true,C[victim.id].name.." retorna na rodada "..tostring(victim.returnRound).."."
 elseif a.kind=="support" then
  local owner=a.targetOwner or Support.owner(g,actor,lane)
  local ally=g.players[owner].field[target]
  local r=B.result(owner,target,ally,ally.pv,ally.pv,Support.change(u.id))
  local ok,msg=Support.apply(g,actor,lane,target,owner)
  r.after=ally.pv;r.current=table.clone(ally);table.insert(results,r)
  return ok,msg
 end
 -- Fase de cálculo: todos os modificadores observam a mesma mesa anterior.
 local owner=3-actor;local enemy=g.players[owner]
 local strikes:{T.Event}={}
 local lanes={target};if a.target2 then table.insert(lanes,a.target2) end
 for _,i in ipairs(lanes) do
  local victim=enemy.field[i]
  local strike=Skills.event(g,"",actor,lane,u.id)
  strike.base=Support.attack(g,u);strike.target=if victim then victim.id else "Jogador "..owner
  strike.before=if victim then victim.pv else enemy.hpAtual
  if #strikes==0 then Skills.emit(g,"onAttackDeclared",strike) end
  Skills.damage(g,strike)
  local after,absorbed=B.damageAfter(victim,strike.before,strike.final);strike.after=after
  table.insert(strikes,strike)
  local result=B.result(owner,i,victim,strike.before,strike.after,"damage")
  result.crit=strike.crit;result.dodged=strike.dodged
  if absorbed>0 then result.absorbed=absorbed end
  table.insert(results,result)
 end
 u.acted=g.round
 if u.id==H.baryon then u.charge=math.min(H.charge,(u.charge or 0)+1) end
 local lines:{string}={}
 for _,r in ipairs(results) do
  if r.direct then
   enemy.hpAtual=r.after;if r.after==0 then g.winner=actor end
  else
   local victim=enemy.field[r.lane];B.consumeShield(victim,r.absorbed or 0);victim.pv=r.after
   if r.removed then enemy.field[r.lane]=nil else r.current=table.clone(victim) end
  end
  table.insert(lines,(if r.direct then "Jogador" else C[r.id].name).." −"..(r.before-r.after)..(if r.absorbed then " (escudo −"..r.absorbed..")" else ""))
 end
 for i,strike in ipairs(strikes) do
  Skills.emit(g,"onAfterDamage",strike)
  if results[i].direct then Skills.emit(g,"onDirectHit",strike) end
  if g.winner~=0 then Skills.emit(g,"victory",strike) end
 end
 local first=strikes[1]
 ev.before=first.before;ev.after=first.after;ev.final=first.before-first.after;ev.target=first.target
 ev.base=first.base;ev.crit=first.crit;ev.dodged=first.dodged;ev.bonus=first.bonus;ev.factor=first.factor
 return true,C[u.id].name.." → "..table.concat(lines," · ")
end
return B
