--!strict
-- Teste exaustivo de pares do catálogo de Arena e mutação atômica da mão.
local C=require(script.Parent.CardCatalog)
local F=require(script.Parent.Fusao)
local R=require(script.Parent.Regras)
local Config=require(script.Parent.Config)
local function run():{string}
 local ids:{string}={}
 for id,c in pairs(C.cards) do if c.world then table.insert(ids,id) end end
 assert(#ids==128)
 local accepted,rejected=0,0
 for _,a in ipairs(ids) do for _,b in ipairs(ids) do
  local x,y=C.cards[a],C.cards[b]
  local result,reason=C.fusion(a,b)
  local valid=x.cost==y.cost and x.cost<4 and x.category==y.category
  assert((result~=nil)==valid)
  if result then
   local z=C.cards[result];assert(z.category==x.category and z.cost==x.cost+1 and z.world==x.world);accepted+=1
  else assert(reason~=nil);rejected+=1 end
 end end
 local g=R.new(Config.make("Arena"))
 for i=1,2 do assert(R.selectWorlds(g,i,g.rev,1,2,"Meteoro")) end
 local p=g.players[1];p.hand={"Akari@1:1","Goro@2:1","Rei@2:1","Yuna@1:4","Yuna@2:4"}
 local rev=g.rev;local balance=p.mana;local original=table.concat(p.hand,"|")
 assert(not R.apply(g,1,rev,{kind="fusion",card=1,second=2}))
 assert(not R.apply(g,1,rev,{kind="fusion",card=1,second=1}))
 assert(not R.apply(g,1,rev,{kind="fusion",card=4,second=5}))
 assert(not R.apply(g,1,rev,{kind="fusion",card=1,second=99}))
 assert(g.rev==rev and p.mana==balance and table.concat(p.hand,"|")==original)
 assert(R.apply(g,1,rev,{kind="fusion",card=1,second=3}))
 assert(#p.hand==4 and p.hand[4]=="Akari@1:2" and p.mana==balance)
 assert(not R.apply(g,1,rev,{kind="fusion",card=1,second=3}))
 return {"Pares aceitos: "..accepted,"Pares recusados: "..rejected,"Fusão autoritativa, sem perda e sem repetição de revisão"}
end
return {run=run}
