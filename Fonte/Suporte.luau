--!strict
-- Efeitos de apoio são estado da instância, não da definição da carta.
local T=require(script.Parent.Types)
local C=require(script.Parent.CardCatalog).cards
local S={}
function S.owner(g:T.Match,actor:number,lane:number):number
 local u=g.players[actor].field[lane]
 return if u and C[u.id].special=="paralyze" then 3-actor else actor
end
function S.ready(g:T.Match,u:T.Unit):boolean
 local c=C[u.id]
 if u.pv<=0 or u.returnRound or u.born>=g.round or c.category~="Suporte" then return false end
 if c.special=="shield" then
  return not u.supportRound or g.round-u.supportRound>=assert(c.cooldown)
 end
 if c.special=="paralyze" and u.channelUntil and u.channelUntil>g.round then return false end
 return u.acted~=g.round
end
function S.check(g:T.Match,actor:number,lane:number,target:number,owner:number?):string?
 local p=g.players[actor];local u=p.field[lane]
 local destination=owner or S.owner(g,actor,lane)
 if destination~=S.owner(g,actor,lane) then return "Lado inválido para o apoio." end
 local ally=g.players[destination].field[target]
 if not u or not ally or u.owner~=actor or ally.owner~=destination or (actor==destination and lane==target) or not S.ready(g,u) or ally.pv<=0 or ally.returnRound then
  return "Selecione um suporte pronto e um alvo válido."
 end
 local c=C[u.id]
 if c.special=="shield" then
  if (ally.shield or 0)>0 then return "O escudo não acumula." end
 elseif c.special=="buff" then
  if C[ally.id].atk<=0 then return "O bônus exige um atacante." end
  if ally.buffUntil and ally.buffUntil>g.round then return "O bônus já está ativo." end
 elseif c.special=="paralyze" then
  if C[ally.id].atk<=0 then return "Escolha uma tropa capaz de atacar." end
  if ally.blockedRound==g.round+1 then return "A tropa já está paralisada para a próxima rodada." end
 elseif not c.heal or ally.pv>=C[ally.id].pv then
  return "Selecione um suporte pronto e um aliado ferido."
 end
 return nil
end
function S.change(id:string):string
 return C[id].special or "heal"
end
function S.attack(g:T.Match,u:T.Unit):number
 local base=C[u.id].atk
 return if u.buffUntil and u.buffUntil>g.round then base+(u.buffAttack or 0) else base
end
function S.apply(g:T.Match,actor:number,lane:number,target:number,owner:number?):(boolean,string)
 local err=S.check(g,actor,lane,target,owner);if err then return false,err end
 local u=g.players[actor].field[lane]
 local ally=g.players[owner or S.owner(g,actor,lane)].field[target]
 local c=C[u.id];local special=c.special
 if special=="shield" then
  local amount=assert(c.shieldAmount);ally.shield=amount;u.supportRound=g.round
  return true,"Escudo: +"..amount.." DEF temporária."
 elseif special=="buff" then
  local amount=assert(c.buffAttack);ally.buffAttack=amount;ally.buffUntil=g.round+assert(c.duration);u.acted=g.round
  return true,"Bônus: +"..amount.." ATK por "..assert(c.duration).." rodadas."
 elseif special=="paralyze" then
  local blocked=g.round+assert(c.duration);ally.blockedRound=blocked;u.channelUntil=blocked+1;u.channelTargetUid=ally.uid;u.acted=g.round
  return true,"Possessão das sombras: ataque bloqueado na rodada "..blocked.."."
 end
 local before=ally.pv;ally.pv=math.min(C[ally.id].pv,ally.pv+assert(c.heal));u.acted=g.round
 return true,"Suporte: +"..(ally.pv-before).." PV."
end
function S.expire(g:T.Match)
 local function expire(u:T.Unit)
  if u.buffUntil and u.buffUntil<=g.round then u.buffUntil=nil;u.buffAttack=nil end
  if u.blockedRound and u.blockedRound<g.round then u.blockedRound=nil end
  if u.channelUntil and u.channelUntil<=g.round then u.channelUntil=nil;u.channelTargetUid=nil end
 end
 for _,p in ipairs(g.players) do
  for _,u in pairs(p.field) do expire(u) end
  for _,u in pairs(p.away) do expire(u) end
 end
end
return S
