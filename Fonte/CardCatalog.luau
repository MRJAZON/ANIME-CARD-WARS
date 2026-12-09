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
-- Cada terreno oferece quatro famílias em cada nível. IDs preservam o tipo impresso.
local function cardId(world:number,tier:number,family:number):string
 return families[family].."@"..world..":"..tier
end
for world=1,8 do
 for tier=1,4 do
  for f,base in ipairs(families) do
   local c=cards[base]
   cards[cardId(world,tier,f)]={name=c.name.." "..titles[tier],role=c.role,cost=tier,
    world=world,minRound=2*tier-1,pv=c.pv+2*(tier-1),atk=c.atk+tier-1}
  end
 end
end
-- Identidade visual específica; mantém família, ID e todos os atributos originais.
cards["Akari@2:2"].name="Naruto — Modo Sábio"
cards["Akari@2:2"].visual="NarutoSage"
local maxTier=Progress.maxTier
local function deal(p:T.Side,round:number,offset:number)
 if round==1 then
  for _,world in ipairs(p.worlds) do
   for i=0,1 do table.insert(p.hand,cardId(world,1,(world+i-1)%4+1)) end
  end
 else
  local guaranteed=Progress.guaranteed(round)
  local tier=maxTier(round)
  for i=0,2 do
   local world=p.worlds[(round-2+i+offset)%#p.worlds+1]
   local level=if i<guaranteed then tier else (round+i+offset)%math.max(1,tier-(if guaranteed>0 then 1 else 0))+1
   table.insert(p.hand,cardId(world,level,(round+world+i)%4+1))
  end
 end
end
for _,c in pairs(cards) do
 c.category=if c.role=="Guardião" then "Defensiva" elseif c.role=="Sentinela" then "Suporte" else "Ofensiva"
 if c.world then c.minRound=({1,3,5,9})[c.cost] end
end
-- Resultado conserva o mundo e a família da primeira carta escolhida.
local function fusion(a:string,b:string):(string?,string?)
 local x,y=cards[a],cards[b]
 if not x or not y or not x.world or not y.world then return nil,"Cartas indisponíveis." end
 if x.cost~=y.cost then return nil,"Mesmo nível necessário." end
 if x.category~=y.category then return nil,"Mesma classe necessária." end
 if x.cost>=4 then return nil,"Tipo 4 não evolui." end
 local family=string.match(a,"^%a+")
 if not family then return nil,"Família inválida." end
 local id=family.."@"..x.world..":"..(x.cost+1)
 local result=cards[id]
 if not result or result.category~=x.category then return nil,"Evolução incompatível." end
 return id,nil
end
return {cards=cards,deal=deal,fusion=fusion,maxTier=maxTier,opening={"Akari","Goro","Rei","Yuna"}}
