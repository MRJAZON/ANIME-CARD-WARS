--!strict
local T=require(script.Parent.Types)
local C=require(script.Parent.CardCatalog).cards
local S=require(script.Parent.LuckAndSkills)
local Mana=require(script.Parent.Mana)
local P={}
P.catalog={
 Meteoro={name="Meteoro",cost=8,cooldown=3,description="3 de dano a todas as tropas inimigas."},
 Aurora={name="Aurora",cost=7,cooldown=3,description="Cura 4 HP e 2 PV de cada aliado."},
 Ruptura={name="Ruptura",cost=10,cooldown=3,description="4 de dano direto ao rival."},
} :: {[string]:{name:string,cost:number,cooldown:number,description:string}}
function P.check(g:T.Match,actor:number):string?
 local p=g.players[actor];local def=P.catalog[p.power]
 if not def then return "Poder não equipado." end
 if p.mana<def.cost then return "Mana insuficiente para o Poder Base." end
 if p.powerRound>0 and g.round-p.powerRound<def.cooldown then return "Poder em recarga." end
 return nil
end
function P.apply(g:T.Match,actor:number):(boolean,string)
 local err=P.check(g,actor);if err then return false,err end
 local p,o=g.players[actor],g.players[3-actor];local def=P.catalog[p.power]
 assert(Mana.spend(p,def.cost));p.powerRound=g.round
 if p.power=="Meteoro" then
  for lane,u in pairs(o.field) do u.pv=math.max(0,u.pv-3);if u.pv==0 then o.field[lane]=nil end end
 elseif p.power=="Aurora" then
  p.hpAtual=math.min(p.hpMaximo,p.hpAtual+4)
  for _,u in pairs(p.field) do u.pv=math.min(C[u.id].pv,u.pv+2) end
 elseif p.power=="Ruptura" then
  o.hpAtual=math.max(0,o.hpAtual-4);if o.hpAtual==0 then g.winner=actor end
 end
 S.emit(g,"onPower",S.event(g,"",actor,0,p.power))
 return true,def.name.." ativado!"
end
return P
