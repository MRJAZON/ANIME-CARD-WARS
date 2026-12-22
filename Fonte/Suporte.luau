--!strict
local T=require(script.Parent.Types)
local C=require(script.Parent.CardCatalog).cards
local S={}
function S.check(g:T.Match,actor:number,lane:number,target:number):string?
 local p=g.players[actor];local u=p.field[lane];local ally=p.field[target]
 if lane==target or not u or not ally or u.owner~=actor or ally.owner~=actor or u.pv<=0 or ally.pv<=0 or u.returnRound or ally.returnRound or not C[u.id].heal or C[u.id].category~="Suporte" or u.born>=g.round or u.acted==g.round or ally.pv>=C[ally.id].pv then
  return "Selecione um suporte pronto e um aliado ferido."
 end
 return nil
end
function S.apply(g:T.Match,actor:number,lane:number,target:number):(boolean,string)
 local err=S.check(g,actor,lane,target);if err then return false,err end
 local p=g.players[actor];local u,ally=p.field[lane],p.field[target]
 local before=ally.pv;ally.pv=math.min(C[ally.id].pv,ally.pv+assert(C[u.id].heal));u.acted=g.round
 return true,"Suporte: +"..(ally.pv-before).." PV."
end
return S
