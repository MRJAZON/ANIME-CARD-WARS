--!strict
-- Índices lógicos e dimensões desacoplados. A origem do pad não é a altura do piso.
local spacing,halfDepth=15,12.9
local scale=spacing/12
local depthScale=halfDepth/10.3
local P={spacing=spacing,halfDepth=halfDepth,scale=scale,depthScale=depthScale,
 width=spacing-.2*scale,x=2.1*scale,first=1.75*depthScale,step=3.2*depthScale,
 slotWidth=3.55*scale,slotDepth=2.86*depthScale,radius=1.15*scale,top=.25,
 height=4.25,baseY=.13,padY=.16,ringY=.19}
function P.offset(row:number,depth:number,side:number):(number,number)
 assert(row>=1 and row<=2 and depth>=1 and depth<=3 and (side==1 or side==2))
 return (row*2-3)*P.x,(P.first+(depth-1)*P.step)*(if side==1 then 1 else -1)
end
function P.name(row:number,depth:number):string
 return tostring((row-1)*3+depth)
end
return P
