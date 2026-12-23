--!strict
-- Previsão somente de leitura: não chama Regras.apply, hooks ou RNG.
local R=require(script.Parent.Regras)
local T=require(script.Parent.Types)
local C=require(script.Parent.CardCatalog).cards
local H=require(script.Parent.Habilidades)
local Support=require(script.Parent.Suporte)
local P={}
export type Estimate={text:string,minimum:number?,maximum:number?,uncertain:boolean}
local function damage(n:number,factor:number,before:number):number
 return math.min(before,math.max(0,math.floor(n*factor+.5)))
end
function P.describe(g:T.Match,actor:number,lane:number,kind:string,target:T.Target?):Estimate?
 local options,need,err=R.options(g,actor,lane,kind)
 if err then return nil end
 local u=g.players[actor].field[lane]
 if not u then return nil end
 if kind=="transform" and need==0 then return {text="Shukaku · "..C[H.shukaku].pv.." DEF",uncertain=false} end
 if not target then return nil end
 local d:T.Target?=nil
 for _,choice in ipairs(options) do
  if choice.owner==target.owner and choice.lane==target.lane and choice.uid==target.uid then d=choice;break end
 end
 if not d then return nil end
 local victim=g.players[d.owner].field[d.lane]
 if kind=="banish" then return {text="Retorna R"..(g.round+H.absence),uncertain=false} end
 if kind=="support" and victim then
  local card=C[u.id]
  if card.special=="shield" then return {text="+"..assert(card.shieldAmount).." ESCUDO",uncertain=false} end
  if card.special=="buff" then return {text="+"..assert(card.buffAttack).." ATK · 2 R",uncertain=false} end
  if card.special=="paralyze" then return {text="Sem ataque · R"..(g.round+1),uncertain=false} end
  local gain=math.max(0,math.min(C[victim.id].pv-victim.pv,C[u.id].heal or 0))
  return {text="+"..gain.." PV",minimum=gain,maximum=gain,uncertain=false}
 end
 if kind~="attack" then return nil end
 local base=Support.attack(g,u)
 local before=if d.direct then g.players[d.owner].hpAtual elseif victim then victim.pv else 0
 local shield=if victim then victim.shield or 0 else 0
 local suffix=if d.direct then " PV · direto" elseif shield>0 then " total · escudo "..shield else " DEF"
 before+=shield
 if #(g.hooks.onBeforeDamage or {})>0 or #(g.hooks.onAttackDeclared or {})>0 then
  return {text="Base "..base..suffix.."*",uncertain=true}
 end
 if g.cfg.luck=="Desativada" then
  local n=damage(base,1,before)
  return {text="−"..n..suffix,minimum=n,maximum=n,uncertain=false}
 end
 local cfg=g.cfg
 local low=damage(base,(1-cfg.variation)*(if cfg.critical>=1 then cfg.multiplier else 1),before)
 local high=damage(base,(1+cfg.variation)*(if cfg.critical>0 then cfg.multiplier else 1),before)
 local result=if low==high then "−"..low else "−"..low.."–"..high
 if cfg.dodge>=1 then return {text="Esquiva · 0",minimum=0,maximum=0,uncertain=true} end
 return {text=result..suffix..(if cfg.dodge>0 then " · esquiva possível" else " · sorte"),minimum=if cfg.dodge>0 then 0 else low,maximum=high,uncertain=true}
end
return P
