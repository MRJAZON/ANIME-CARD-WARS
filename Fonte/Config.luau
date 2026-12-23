--!strict
local T=require(script.Parent.Types)
-- Arena é o padrão do menu. Referência e Progressão conservam as configurações anteriores.
local function make(profile:string, luck:string?):T.Config
 local c:T.Config={drawOffset=0,profile=profile,hp=12,hpMax=12,luck=luck or "Desativada",seed=71,dodge=0.10,
 critical=0.15,multiplier=2,variation=0.15,cap=10,carry=true,grants={3,3,5},
 draw=1,keepHand=true,postLimit=nil,farmEvent="onTurnEnd",farmUsesAction=false,evolutionPV="Ferimentos",
 deck={"AkariAsc","Yuna","Rei","Goro","Akari","Yuna"}}
 if profile=="Arena" then
  -- Ajuste temporário para alongar as partidas da Arena; os perfis legados ficam em 12.
  c.hp=40;c.hpMax=c.hp
  c.cap=math.huge
  c.grants={3,3,3,3,5,3,7,3,9,3}
  c.draw=3
  c.farmEvent=""
 end
 return c
end
return {make=make,defaultProfile="Arena"}
