--!strict
-- Uma única geometria para os seis pontos por mundo; não altera os índices do servidor.
local P={width=11.8,spacing=12.0,halfDepth=10.3,x=2.1,first=1.75,step=3.2,slotWidth=3.55,slotDepth=2.86}
function P.offset(row:number,depth:number,side:number):(number,number)
 assert(row>=1 and row<=2 and depth>=1 and depth<=3 and (side==1 or side==2))
 return (row*2-3)*P.x,(P.first+(depth-1)*P.step)*(if side==1 then 1 else -1)
end
function P.name(row:number,depth:number):string
 return (if row==1 then "A" else "B")..depth
end
return P
