--!strict
local T=require(script.Parent.Types)
local R=require(script.Parent.Regras)
local C=require(script.Parent.CardCatalog).cards
local function choose(g:T.Match):T.Action
 local p=g.players[g.turn]
 local rival=g.players[3-g.turn]
 local best:T.Action={kind="endTurn"}
 local high=0
 -- Empate mantém o primeiro candidato: fileira menor, ataque e depois ordem da mão.
 local function consider(a:T.Action,score:number)
  if score>high and R.check(g,g.turn,a)==nil then high,best=score,a end
 end
 if g.cfg.profile=="Arena" then
  local score=0
  if p.power=="Ruptura" and rival.hpAtual<=4 then score=1200
  elseif p.power=="Meteoro" then for _,enemy in pairs(rival.field) do score+=if enemy.pv<=3 then 38 else 16 end
  elseif p.power=="Aurora" and p.hpAtual<=p.hpMaximo-4 then score=105 end
  consider({kind="power"},score)
 end
 for i=1,g.lanes do
  local own=p.field[i]
  local target=R.defender(g,3-g.turn,i) or i
  local enemy=rival.field[target]
  if g.cfg.profile=="Arena" and own and C[own.id].category=="Suporte" then
   for lane,ally in pairs(p.field) do
    consider({kind="support",lane=i,target=lane},if ally.pv<C[ally.id].pv then 40+C[ally.id].atk else 0)
   end
  end
  if own then
   local dmg=C[own.id].atk
   local score=80+dmg
   if not enemy and dmg>=rival.hpAtual then score=1000
   elseif enemy and dmg>=enemy.pv then score=120+C[enemy.id].atk
   elseif not enemy then score=100+dmg end
   consider({kind="attack",lane=i,target=target},score)
  end
  for slot,id in ipairs(p.hand) do
   local card=C[id]
   local kind=if card.from then "evolve" elseif own then "swap" else "summon"
   local score=card.atk*2+card.pv
   if enemy then
    score+=card.pv+C[enemy.id].atk
    if not own then score+=45 end
    if not own and C[enemy.id].atk>=p.hpAtual then score+=180 end
   end
   if own then
    if card.from then score=28+card.atk
    else score-=25+own.pv end
   end
   if g.cfg.profile=="Referência" and p.entries==2 and not enemy then score-=15 end
   consider({kind=kind,lane=i,card=slot},score)
  end
 end
 if g.cfg.profile=="Arena" and #p.hand>=5 then
  for i=1,#p.hand-1 do
   for j=i+1,#p.hand do consider({kind="fusion",card=i,second=j},3) end
  end
 end
 return best
end
return {choose=choose}
