"""Exercise unchanged v138 choreographies on v139's much larger actual slots."""
from bancada import run
print(run(r'''
local S=require("./Encenacao")
local P=require("./PosicoesArena")
local C=require("./CardCatalog").cards
local FX=require("./Efeitos3D")
local count,frames,peak=0,0,0
local forms=require("./Elenco")
for _,entry in forms do
 if entry.key=="NarutoSage" then continue end
 local r=F.make(target,entry.id,P.troopScale*(1+.065*math.max(0,C[entry.id].cost-1)),false)
 local actions={}
 if entry.atk>0 then table.insert(actions,"attack") end
 if entry.heal then table.insert(actions,"support") end
 if entry.key=="GaaraBeast" then table.insert(actions,"transform") end
 if entry.key=="NarutoBaryon" then table.insert(actions,"banish") end
 for _,kind in actions do
  for _,side in {1,2} do
   local px,pz=P.offset(1,3,side)
   local source=V(px,0,pz)
   local normal=V(0,0,if side==1 then -1 else 1)
   local qx,qz=P.offset(2,3,if kind=="support" then side else 3-side)
   local dest=if kind=="transform" then source else V(qx,0,qz)
   local ds={dest+V(0,1.38,0)}
   if entry.exclusive then table.insert(ds,dest+V(-P.x,1.38,0)) end
   local m=S.new(entry.key,kind,source,dest,normal,#ds,false)
   local pool=FX.new(target,242)
   for i=0,math.ceil(m.plan.duration*30) do
    local t=math.min(i/30,m.plan.duration)
    local sample=S.stage(m,t)
    F.pose(r,sample.base,t,0,0,0,nil,sample.act)
    for _,part in r.model:GetDescendants() do
     if part:IsA("BasePart") then
      for _,x in {part.CFrame:GetComponents()} do assert(x==x and math.abs(x)<500,entry.key..kind) end
     end
    end
    FX.begin(pool);FX.draw(pool,m,sample,r,t,ds);FX.finish(pool)
    assert(pool.n<=242)
    peak=math.max(peak,pool.n)
    frames+=1
   end
   local last=S.stage(m,m.plan.duration)
   assert((last.base.Position-source).Magnitude<.01,entry.key..kind.." retorno")
   assert(S.stage(m,m.plan.contact).phase=="IMPACT")
   FX.clear(pool)
   count+=1
  end
 end
 r.model:Destroy()
end
print(string.format("%d percursos reais de posições distantes nos dois lados; %d poses/FX finitos, contato e retorno confirmados; pico %d",count,frames,peak))
'''))
