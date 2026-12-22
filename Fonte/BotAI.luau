--!strict
local T=require(script.Parent.Types)
local R=require(script.Parent.Regras)
local C=require(script.Parent.CardCatalog).cards
local H=require(script.Parent.Habilidades)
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
  if own and R.ready(g,own) then
   local function picked(kind:string,d:T.Target,b:T.Target?,score:number)
    consider({kind=kind,lane=i,uid=own.uid,target=d.lane,targetOwner=d.owner,targetUid=d.uid,
     target2=if b then b.lane else nil,uid2=if b then b.uid else nil},score)
   end
   local function rank(d:T.Target):number
    if d.direct then return if C[own.id].atk>=rival.hpAtual then 1000 else 100+C[own.id].atk end
    local victim=rival.field[d.lane]
    return if C[own.id].atk>=victim.pv then 120+C[victim.id].atk else 80+C[own.id].atk
   end
   local options,need=R.options(g,g.turn,i,"attack")
   if #options>0 then
    table.sort(options,function(a:T.Target,b:T.Target)
     local x,y=rank(a),rank(b)
     return if x==y then a.lane<b.lane else x>y
    end)
    picked("attack",options[1],if need==2 then options[2] else nil,rank(options[1])+(if need==2 then 32 else 0))
   end
   if own.id==H.beast then
    consider({kind="transform",lane=i,uid=own.uid},148)
   elseif own.id==H.baryon then
    local targets=R.options(g,g.turn,i,"banish")
    for _,d in ipairs(targets) do
     if d.owner~=g.turn then
      local victim=rival.field[d.lane]
      picked("banish",d,nil,116+3*C[victim.id].atk+victim.pv)
     end
    end
   elseif C[own.id].heal and g.cfg.profile=="Arena" then
    local targets=R.options(g,g.turn,i,"support")
    for _,d in ipairs(targets) do
     local ally=p.field[d.lane]
     local restored=math.min(C[ally.id].pv-ally.pv,C[own.id].heal or 0)
     picked("support",d,nil,77+restored*10+C[ally.id].atk)
    end
   end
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
   consider({kind=kind,lane=i,card=slot,uid=if own then own.uid else nil},score)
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
