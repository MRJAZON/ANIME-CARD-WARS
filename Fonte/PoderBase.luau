--!strict
local T=require(script.Parent.Types)
local C=require(script.Parent.CardCatalog).cards
local S=require(script.Parent.LuckAndSkills)
local Mana=require(script.Parent.Mana)
local Combat=require(script.Parent.Combate)
local P={}
P.catalog={
 Meteoro={name="Meteoro",cost=8,cooldown=3,description="3 de dano a todas as tropas inimigas.",playerHP=0,troopPV=-3},
 Aurora={name="Aurora",cost=7,cooldown=3,description="Cura 9 HP e 3 PV de cada aliado.",playerHP=9,troopPV=3},
 Ruptura={name="Ruptura",cost=10,cooldown=3,description="12 de dano direto ao rival.",playerHP=-12,troopPV=0},
} :: {[string]:{name:string,cost:number,cooldown:number,description:string,playerHP:number,troopPV:number}}
function P.check(g:T.Match,actor:number):string?
 local p=g.players[actor];local def=P.catalog[p.power]
 if not def then return "Poder não equipado." end
 if p.mana<def.cost then return "Mana insuficiente para o Poder Base." end
 if p.powerRound>0 and g.round-p.powerRound<def.cooldown then return "Poder em recarga." end
 return nil
end
function P.apply(g:T.Match,actor:number,event:T.Event?):(boolean,string)
 local err=P.check(g,actor);if err then return false,err end
 local p,o=g.players[actor],g.players[3-actor];local def=P.catalog[p.power]
 assert(Mana.spend(p,def.cost));p.powerRound=g.round
 local results=if event then assert(event.results) else {}
 local healing=p.power=="Aurora"
 local side=if healing then p else o
 local owner=if healing then actor else 3-actor
 if p.power~="Meteoro" then
  local before=side.hpAtual
  side.hpAtual=math.clamp(before+def.playerHP,0,side.hpMaximo)
  if side.hpAtual==0 then g.winner=actor end
  table.insert(results,Combat.result(owner,0,nil,before,side.hpAtual,if healing then "heal" else "damage"))
 end
 if p.power~="Ruptura" then
  for i=1,g.lanes do
   local u=side.field[i]
   if u then
    local after,absorbed=Combat.damageAfter(u,u.pv,math.max(0,-def.troopPV))
    if healing then after=math.min(u.pv+def.troopPV,C[u.id].pv);absorbed=0 end
    local r=Combat.result(owner,i,u,u.pv,after,if healing then "heal" else "damage")
    if absorbed>0 then r.absorbed=absorbed;Combat.consumeShield(u,absorbed) end
    u.pv=after
    if r.removed then side.field[i]=nil else r.current=table.clone(u) end
    table.insert(results,r)
   end
  end
 end
 S.emit(g,"onPower",S.event(g,"",actor,0,p.power))
 return true,def.name.." ativado!"
end
return P
