--!strict
local T=require(script.Parent.Types)
local C=require(script.Parent.CardCatalog)
local F={}
function F.preview(p:T.Side,i:number,j:number):(string?,string?)
 if i==j or i%1~=0 or j%1~=0 then return nil,"Selecione duas cartas distintas." end
 local a,b=p.hand[i],p.hand[j]
 if not a or not b then return nil,"Cartas indisponíveis." end
 return C.fusion(a,b)
end
function F.apply(p:T.Side,i:number,j:number):string?
 local result=F.preview(p,i,j);if not result then return nil end
 table.remove(p.hand,math.max(i,j));table.remove(p.hand,math.min(i,j));table.insert(p.hand,result)
 return result
end
return F
