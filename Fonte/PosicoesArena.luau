--!strict
-- Índices lógicos e dimensões desacoplados. A origem do pad não é a altura do piso.
-- v139: mesmos índices e ordem, agora há corredor livre entre miniaturas.
-- A escala da escultura não segue o tamanho da mesa: as animações existentes
-- e seus efeitos mantêm suas proporções originais.
local spacing,halfDepth=24,21
local scale=spacing/12
local depthScale=halfDepth/10.3
local P={spacing=spacing,halfDepth=halfDepth,scale=scale,depthScale=depthScale,
 width=spacing-.2*scale,x=3.9,first=3.6,step=6.9,
 slotWidth=6.6,slotDepth=6.4,radius=2.45,top=.25,
 height=5.25,troopScale=1.25,baseY=.13,padY=.16,ringY=.19}
function P.offset(row:number,depth:number,side:number):(number,number)
 assert(row>=1 and row<=2 and depth>=1 and depth<=3 and (side==1 or side==2))
 return (row*2-3)*P.x,(P.first+(depth-1)*P.step)*(if side==1 then 1 else -1)
end
function P.name(row:number,depth:number):string
 return tostring((row-1)*3+depth)
end
return P
