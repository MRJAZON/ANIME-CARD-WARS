--!strict
-- Linha de tempo compartilhada: tempo de apresentação nunca altera as regras.
local C={duration=4.50,prepare=.45,open=1.10,charge=2.10,hold=2.65,dash=3.20,impact=3.20,impactEnd=3.65,recover=4.25,camera=true,intensity=1,speed=1}
function C.smooth(x:number):number
 local v=math.clamp(x,0,1);return v*v*(3-2*v)
end
function C.ramp(t:number,a:number,b:number):number
 return C.smooth((t-a)/(b-a))
end
function C.rate():number return math.clamp(C.speed,.5,3) end
function C.sample(t:number)
 return {
  arms=C.ramp(t,C.prepare,C.open)*(1-C.ramp(t,C.impactEnd,C.recover)),
  thrust=C.ramp(t,C.hold,C.dash)*(1-C.ramp(t,C.impactEnd,C.recover)),
  travel=C.ramp(t,C.hold,C.dash)*(1-C.ramp(t,C.impactEnd,C.recover)),
  charge=C.ramp(t,C.open,C.charge)*(1-C.ramp(t,C.impact,C.impactEnd)),
  close=C.ramp(t,0,C.prepare)*(1-C.ramp(t,C.recover,C.duration)),
  wide=C.ramp(t,C.charge,C.hold),
 }
end
return C
