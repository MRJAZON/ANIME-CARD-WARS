--!strict
local T=require(script.Parent.Types)
local catalog=require(script.Parent.CardCatalog)
local function side(c:T.Config):T.Side
 local opening=catalog.opening
 if c.profile=="Arena" then opening={} end
 return {worlds={},offered={},unseen={1,2,3,4,5,6,7,8},picks={},hpAtual=c.hp,hpMaximo=c.hpMax,mana=0,granted=0,entries=0,spent=0,power="",powerRound=0,
 hand=table.clone(opening),deck=table.clone(c.deck),field={},away={}}
end
local function new(c:T.Config, generator:(()->number)?):T.Match
 assert(c.hp>0 and c.hp<=c.hpMax and #c.grants>0,"Configuração de partida inválida")
 local seed=c.seed%2147483646+1
 if c.luck=="Aleatória" then seed=math.random(1,2147483646) end
 -- Park-Miller: uma sequência privada por partida, independente das animações.
 local function roll():number
  seed=(seed*16807)%2147483647
  return (seed-1)/2147483646
 end
 return {serial=0,choosing=0,players={side(c),side(c)},turn=1,round=1,lanes=4,winner=0,rev=0,cfg=c,
 log={},rng=generator or roll,hooks={}}
end
return {new=new}
