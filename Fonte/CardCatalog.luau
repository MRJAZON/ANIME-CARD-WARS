--!strict
local T=require(script.Parent.Types)
local Progress=require(script.Parent.Progressao)
local cards:{[string]:T.Card}={
 Akari={name="Akari",role="Duelista",atk=4,pv=2,cost=1,minRound=1},
 Goro={name="Goro",role="Guardião",atk=1,pv=6,cost=1,minRound=1},
 Rei={name="Rei",role="Espadachim",atk=3,pv=3,cost=1,minRound=1},
 Yuna={name="Yuna",role="Sentinela",atk=2,pv=5,cost=1,minRound=1,producer=1},
 AkariAsc={name="Akari Ascendente",role="Duelista",atk=5,pv=4,cost=2,minRound=2,from="Akari"}
}
-- Variantes provisórias: cada par de rodadas entrega três cartas do tipo atual.
local families={"Akari","Goro","Rei","Yuna"}
local titles={"","Solar","Astral","Dimensional"}
for tier=2,4 do
 for _,base in ipairs(families) do
  local c=cards[base]
  cards[base..tier]={name=c.name.." "..titles[tier],role=c.role,atk=c.atk+tier-1,
   pv=c.pv+2*(tier-1),cost=tier,minRound=tier*2-1}
 end
end
-- Matriz de famílias do legado, antes de aplicar o elenco e as duas exceções T4.
local function cardId(world:number,tier:number,family:number):string
 return families[family].."@"..world..":"..tier
end
for world=1,8 do
 for tier=1,4 do
  for f,base in ipairs(families) do
   local c=cards[base]
   cards[cardId(world,tier,f)]={name=c.name.." "..titles[tier],role=c.role,cost=tier,
    series="Legado",family=base,form=titles[tier],world=world,minRound=2*tier-1,pv=c.pv+2*(tier-1),atk=c.atk+tier-1}
  end
 end
end
-- Retira só os dois destinos provisórios sem forma aprovada.
cards["Goro@6:4"]=nil
cards["Yuna@5:4"]=nil
local roster=require(script.Parent.Elenco)
local H=require(script.Parent.Habilidades)
local featured:{[number]:number}={}
local previous:{[string]:T.Card}={}
local function category(c:T.Card):string
 return if c.role=="Guardião" then "Defensiva" elseif c.role=="Sentinela" then "Suporte" else "Ofensiva"
end
for _,v in ipairs(roster) do
 if v.exclusive then
  cards[v.id]={name=v.form,role="Duelista",atk=v.atk,pv=v.def,cost=0,minRound=9,world=1,exclusive=true}
 end
 local c=cards[v.id]
 c.series="Naruto";c.family=v.family;c.form=v.form;c.visual=v.key
 c.name=if v.exclusive then v.form elseif v.key=="NarutoSage" then "Naruto — Modo Sábio" else v.family.." "..v.form
 c.atk=v.atk;c.pv=v.def;c.heal=v.heal
 if not v.exclusive then
  local prior=previous[v.family]
  if prior then
   assert(prior.world==c.world and prior.cost+1==c.cost)
   prior.nextId=v.id
  end
  previous[v.family]=c
  local world=assert(c.world)
  for f=1,#families do if cardId(world,c.cost,f)==v.id then featured[world]=f end end
 end
end
for _,c in pairs(cards) do
 c.category=category(c)
 if c.category=="Suporte" then c.heal=c.heal or H.legacyHeal end
 if c.world and not c.exclusive then
  c.minRound=({1,3,5,9})[c.cost]
  if c.series=="Legado" and c.cost<4 then
   local nextId=assert(c.family).."@"..c.world..":"..(c.cost+1)
   if cards[nextId] and cards[nextId].family==c.family then c.nextId=nextId end
  end
 end
 table.freeze(c)
end
-- Rodízio determinístico. Em um marco, tenta primeiro a família em destaque.
-- Se ela termina antes do nível garantido, percorre as outras do mesmo mundo.
local function eligible(world:number,tier:number,start:number):string
 for n=0,#families-1 do
  local id=cardId(world,tier,(start-1+n)%#families+1)
  if cards[id] and not cards[id].exclusive then return id end
 end
 error("Catálogo sem família elegível para "..world.." / T"..tier)
end
local maxTier=Progress.maxTier
local function deal(p:T.Side,round:number,offset:number)
 if round==1 then
  for _,world in ipairs(p.worlds) do
   local f=featured[world] or (world-1)%4+1
   table.insert(p.hand,eligible(world,1,f))
   table.insert(p.hand,eligible(world,1,if f==1 then 3 else f%4+1))
  end
  return
 end
 local guaranteed=Progress.guaranteed(round)
 local tier=maxTier(round)
 for i=0,2 do
  local world=p.worlds[(round-2+i+offset)%#p.worlds+1]
  local level=if i<guaranteed then tier else (round+i+offset)%math.max(1,tier-(if guaranteed>0 then 1 else 0))+1
  local family=if i<guaranteed then featured[world] else nil
  table.insert(p.hand,eligible(world,level,family or ((math.floor(round/4)+world+i+offset)%4+1)))
 end
end
local function fusion(a:string,b:string):(string?,string?)
 local x,y=cards[a],cards[b]
 if not x or not y or not x.world or not y.world or x.exclusive or y.exclusive then return nil,"Cartas indisponíveis." end
 if x.cost~=y.cost then return nil,"Mesmo nível necessário." end
 if x.category~=y.category then return nil,"Mesma classe necessária." end
 if not x.nextId then return nil,"Esta forma não tem evolução." end
 local result=cards[x.nextId]
 if not result or result.exclusive or result.family~=x.family or result.world~=x.world or result.category~=x.category then
  return nil,"Evolução incompatível."
 end
 return x.nextId,nil
end
return {cards=table.freeze(cards),deal=deal,fusion=fusion,maxTier=maxTier,opening={"Akari","Goro","Rei","Yuna"}}
