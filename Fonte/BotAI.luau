--!strict
local T=require(script.Parent.Types)
local R=require(script.Parent.Regras)
local C=require(script.Parent.CardCatalog).cards
local H=require(script.Parent.Habilidades)
local Fusion=require(script.Parent.Fusao)
local Powers=require(script.Parent.PoderBase)
local Support=require(script.Parent.Suporte)
export type Difficulty="facil"|"normal"|"dificil"
local HAND_LIMIT=64
local FUSION_LIMIT=24
local function choose(g:T.Match,difficulty:Difficulty?):T.Action
 local easy=difficulty=="facil"
 local hard=difficulty=="dificil"
 local p=g.players[g.turn]
 local rival=g.players[3-g.turn]
 local handLimit=math.min(#p.hand,HAND_LIMIT)
 local best:T.Action={kind="endTurn"}
 local high=0
 -- Empate mantém o primeiro candidato: fileira menor, ataque e depois ordem da mão.
 local function consider(a:T.Action,score:number)
  if score>high and R.check(g,g.turn,a)==nil then high,best=score,a end
 end
 if easy then
  -- Treino de iniciante: limita o volume de decisões, não as regras do
  -- jogo. Guarda mana e deixa algumas oportunidades de ataque passarem.
  local entryBudget=if g.round<5 then 2 else 3
  local attackBudget=if g.round<4 then 2 elseif g.round<7 then 3 else 5
  local acted=0
  for _,unit in pairs(p.field) do if unit.acted==g.round then acted+=1 end end
  -- Desenvolvimento simples: primeiro espaço livre, primeira carta compatível.
  if g.cfg.profile~="Arena" or p.entries<entryBudget then
   for lane=1,g.lanes do
    if not p.field[lane] then
     for slot=1,math.min(8,handLimit) do
      local a:T.Action={kind="summon",lane=lane,card=slot}
      if R.check(g,g.turn,a)==nil then return a end
     end
    end
   end
  end
  if g.cfg.profile=="Arena" and acted>=attackBudget then return best end
  for lane=1,g.lanes do
   local u=p.field[lane]
   if u then
    local options,need=R.options(g,g.turn,lane,"attack")
    local a,b=options[1],options[2]
    if a then
     local intent:T.Action={kind="attack",lane=lane,uid=u.uid,target=a.lane,targetOwner=a.owner,targetUid=a.uid,target2=if need==2 and b then b.lane else nil,uid2=if need==2 and b then b.uid else nil}
     if R.check(g,g.turn,intent)==nil then return intent end
    end
    if g.cfg.profile=="Arena" then
     local targets=R.options(g,g.turn,lane,"support")
     local d=targets[1]
     if d and (C[u.id].special or C[u.id].heal) then
      local intent:T.Action={kind="support",lane=lane,uid=u.uid,target=d.lane,targetOwner=d.owner,targetUid=d.uid}
      if R.check(g,g.turn,intent)==nil then return intent end
     end
    end
   end
  end
  return best
 end
 local reserve=0
 local supportNeeded=false
 if hard and g.cfg.profile=="Arena" then
  local danger=0
  for lane=1,g.lanes do
   local ally=p.field[lane]
   if ally and ally.pv<C[ally.id].pv then supportNeeded=true end
   local u=rival.field[lane]
   if u and not R.defender(g,g.turn,lane) then danger+=C[u.id].atk end
  end
  local power=Powers.catalog[p.power]
  if power and (danger>=p.hpAtual/2 or (p.power=="Ruptura" and rival.hpAtual<=-power.playerHP+3)) then reserve=power.cost end
 end
 if g.cfg.profile=="Arena" then
  local score=0
  local def=Powers.catalog[p.power]
  if p.power=="Ruptura" and def then
   local damage=-def.playerHP
   score=if rival.hpAtual<=damage then 1200 else 85
  elseif p.power=="Meteoro" then for _,enemy in pairs(rival.field) do score+=if enemy.pv<=3 then 38 else 16 end
  elseif p.power=="Aurora" and p.hpAtual<=p.hpMaximo-assert(def).playerHP then score=105 end
  if hard then
   if p.power=="Aurora" then
    if p.hpAtual<=8 then score+=105 end
    for lane=1,g.lanes do
     local u=p.field[lane]
     if u and u.pv<C[u.id].pv then score+=math.min(assert(def).troopPV,C[u.id].pv-u.pv)*12 end
    end
   elseif p.power=="Meteoro" then
    for lane=1,g.lanes do
     local u=rival.field[lane];if u and u.pv<=3 then score+=C[u.id].atk*7 end
    end
   end
  end
  consider({kind="power"},score)
 end
 for i=1,g.lanes do
  local own=p.field[i]
  local target=R.defender(g,3-g.turn,i) or i
  local enemy=rival.field[target]
  if own and (R.ready(g,own) or Support.ready(g,own)) then
   local function picked(kind:string,d:T.Target,b:T.Target?,score:number)
    consider({kind=kind,lane=i,uid=own.uid,target=d.lane,targetOwner=d.owner,targetUid=d.uid,
     target2=if b then b.lane else nil,uid2=if b then b.uid else nil},score)
   end
   local function rank(d:T.Target):number
    if d.direct then return if Support.attack(g,own)>=rival.hpAtual then 1000 else 100+Support.attack(g,own) end
    local victim=rival.field[d.lane]
    local effective=victim.pv+(victim.shield or 0)
    local lethal=Support.attack(g,own)>=effective
    local waste=0
    if hard and lethal then
     -- Poupe o golpe forte se outro atacante pronto da mesma frente consegue romper a guarda.
     local myAttack=Support.attack(g,own)
     local first=math.floor((i-1)/3)*3+1
     for lane=first,math.min(g.lanes,first+2) do
      local ally=p.field[lane]
      if ally and ally~=own and R.ready(g,ally) then
       local attack=Support.attack(g,ally)
       if ally.blockedRound~=g.round and attack>=effective and attack<myAttack then waste=math.max(waste,myAttack-attack) end
      end
     end
    end
    return (if lethal then 120+C[victim.id].atk else 80+Support.attack(g,own))
     +(if hard then (if lethal then 5*C[victim.id].atk-10*waste else C[victim.id].atk) else 0)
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
   elseif (C[own.id].heal or C[own.id].special) and g.cfg.profile=="Arena" then
    local targets=R.options(g,g.turn,i,"support")
    for _,d in ipairs(targets) do
     local destination=g.players[d.owner].field[d.lane]
     local special=C[own.id].special
     local score=if special=="shield" then 105+C[destination.id].atk+math.max(0,5-destination.pv)*3
      elseif special=="buff" then 115+C[destination.id].atk
      elseif special=="paralyze" then 100+Support.attack(g,destination)*8
      else 77+math.min(C[destination.id].pv-destination.pv,C[own.id].heal or 0)*10+C[destination.id].atk
     picked("support",d,nil,score)
    end
   end
  end
  for slot=1,handLimit do
   local card=C[p.hand[slot]]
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
   if hard then
    if not own then
     -- Compre presença por mana: encher posições livres ganha ações nos próximos turnos.
     score+=70+8*(card.atk+card.pv)/card.cost-(card.atk+card.pv)*2
    end
    if enemy and not own then score+=C[enemy.id].atk*4 end
    if card.heal and not own and supportNeeded then score+=7 end
    if p.mana-card.cost<reserve and not (enemy and not own) then score-=6 end
   end
   if g.cfg.profile=="Referência" and p.entries==2 and not enemy then score-=15 end
   consider({kind=kind,lane=i,card=slot,uid=if own then own.uid else nil},score)
  end
 end
 if g.cfg.profile=="Arena" and #p.hand>=5 then
  local n=math.min(handLimit,FUSION_LIMIT)
  for i=1,n-1 do
   for j=i+1,n do
    local score=3
    if hard then
     local id=Fusion.preview(p,i,j)
     if id then
      local result=C[id];local input=C[p.hand[i]]
      if result.cost<=p.mana-reserve and result.world then
       local world=table.find(p.worlds,result.world)
       if world then
        local opening=false
        for lane=(world-1)*6+1,world*6 do if not p.field[lane] then opening=true;break end end
        if opening then score+=math.max(0,result.atk-input.atk)*2+math.max(0,result.pv-input.pv) end
       end
      end
     end
    end
    consider({kind="fusion",card=i,second=j},score)
   end
  end
 end
 return best
end
return {choose=choose}
