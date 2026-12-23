--!strict
-- Lote reversível por tempo absoluto. Usa orçamento comum do Efeitos3D;
-- cada brilho desaparece naturalmente mesmo ao arrastar o relógio.
local A=require(script.Parent.AcaoCorporal138)
local Rig=require(script.Parent.RigTropa)
local V,cf,rot=Vector3.new,CFrame.new,CFrame.Angles
local rgb=Color3.fromRGB
local sin,cos,pi=math.sin,math.cos,math.pi
local ramp=A.ramp
local FX={}
local blue,ice,white=rgb(48,124,222),rgb(127,220,255),rgb(236,248,255)
local dark,lavender,amber=rgb(38,21,55),rgb(113,66,153),rgb(248,149,52)
local gray,tan=rgb(100,119,139),rgb(139,111,75)
type Put=(any,string,CFrame,Vector3,Color3,number,boolean?,boolean?,Enum.PartType?,Enum.Material?)->()
local function ring(put:Put,p:any,name:string,center:Vector3,normal:Vector3,r:number,from:number,to:number,tone:Color3,alpha:number,width:number,n:number)
 local axis=if math.abs(normal.Y)>.92 then Vector3.xAxis else Vector3.yAxis
 local u=normal:Cross(axis).Unit;local v=normal:Cross(u).Unit
 for i=1,n do
  local a=from+(to-from)*(i-1)/n;local b=from+(to-from)*i/n
  local x=center+(u*cos(a)+v*sin(a))*r;local y=center+(u*cos(b)+v*sin(b))*r
  local delta=y-x
  if delta.Magnitude>.001 then
   put(p,name, CFrame.lookAt(x:Lerp(y,.5),y,if math.abs(delta.Unit.Y)>.997 then Vector3.xAxis else Vector3.yAxis),V(width,width,delta.Magnitude),tone,alpha,false,false)
  end
 end
end
local function rod(put:Put,p:any,name:string,x:Vector3,y:Vector3,width:number,col:Color3,alpha:number,solid:boolean?)
 local v=y-x
 if v.Magnitude>.001 then
  put(p,name,CFrame.lookAt(x:Lerp(y,.5),y,if math.abs(v.Unit.Y)>.997 then Vector3.xAxis else Vector3.yAxis),
   V(width,width,v.Magnitude),col,alpha,false,solid)
 end
end
local function hand(r:any,s:any,name:string):Vector3
 local sk=r.skeleton
 if sk then
  local pt=Rig.point(sk,name)
  if pt then return pt end
 end
 return s.base:PointToWorldSpace(V(if name=="RightHand" then -.48 else .48,1.3,.4)*r.scale)
end
local function discharge(put:Put,p:any,x:Vector3,y:Vector3,count:number,phase:number,col:Color3,fade:number,width:number)
 local dir=y-x;if dir.Magnitude<.002 then return end
 dir=dir.Unit
 local u=dir:Cross(if math.abs(dir.Y)>.92 then Vector3.xAxis else Vector3.yAxis).Unit;local v=dir:Cross(u).Unit
 local last=x
 for j=1,count do
  local f=j/count
  local wobble=sin(pi*f)*(.10+.12*cos(j*1.7+phase))*math.min((y-x).Magnitude,2)
  local pt=x:Lerp(y,f)+(u*sin(j*5.19+phase)+v*cos(j*3.47-phase))*wobble
  rod(put,p,"Raikiri · arco elétrico",last,pt,width,col,fade)
  if j%3==2 then
   local branch=pt+u*sin(phase+j)*.4+v*cos(j*2.7-phase)*.3-dir*.13
   rod(put,p,"Raikiri · ramificação",pt,branch,width*.6,col,math.min(.94,fade+.18))
  end
  last=pt
 end
end
local function sparkBurst(put:Put,p:any,center:Vector3,age:number,col:Color3,n:number)
 if age<0 or age>=.72 then return end
 local q=age/.72
 local rad=.22+2.6*(1-(1-q)^2)
 for i=1,n do
  local a=i*2.39996
  local d=V(cos(a),.14+(i%4)*.19,sin(a)).Unit
  local x=center+d*rad
  rod(put,p,"Faísca de contato",x,x+d*(.20+.34*(1-q)),.065*(1-q*.75),if i%3==0 then white else col,q)
 end
end
local function dust(put:Put,p:any,center:Vector3,age:number,n:number)
 if age<0 or age>.38 then return end
 local q=age/.38
 for i=1,n do
  local a=i*2.39996
  local x=center+V(cos(a)*(.18+q*.8),.06+sin(pi*q)*.29,sin(a)*(.18+q*.8))
  put(p,"Poeira da passada",cf(x)*rot(a,q*3,a+q*2),V(.18,.09,.13)*(1+q*.42),if i%2==0 then tan else gray,q,false,true,Enum.PartType.Wedge)
 end
end
local function whirlwind(put:Put,p:any,center:Vector3,normal:Vector3,amount:number,t:number,reverse:boolean)
 local n=if p.rich then 22 else 13
 if amount<=.001 then return end
 local axis=if math.abs(normal.Y)>.95 then Vector3.xAxis else Vector3.yAxis
 local u=normal:Cross(axis).Unit;local v=normal:Cross(u).Unit
 for band=1,2 do
  local last:Vector3?=nil
  for i=0,n do
   local q=i/n
   local a=(if reverse then -1 else 1)*q*pi*2.15+t*5+band*pi
   local radius=(1-q*.85)*(.65+.66*amount)
   local pt=center+(u*cos(a)+v*sin(a))*radius+normal*(q-.5)*.36
   if last then rod(put,p,"Kamui · espiral",last,pt,.035+(.10*(1-q)*amount),if band==1 then dark else lavender,.12+(1-amount)*.72+q*.08) end
   last=pt
  end
 end
end
function FX.draw(put:Put,p:any,m:any,s:any,r:any,t:number,targets:{Vector3}):boolean
 local key=m.key
 if key~="JirayaClassico" and key~="SasukeShippuden" and key~="Tobi" then return false end
 if m.kind~="attack" then return false end
 local dt=t-m.plan.contact;local dest=targets[1] or m.dst+V(0,1.38,0)
 local right=hand(r,s,"RightHand");local left=hand(r,s,"LeftHand")
 if m.short then
  if dt>=0 and dt<.33 then
   ring(put,p,"Contato breve",dest-V(0,1.22,0),Vector3.yAxis,.28+dt*3,0,2*pi,if key=="Tobi" then lavender else ice,dt/.34,.065,12)
   sparkBurst(put,p,dest,dt,ice,7)
  end
  return true
 end
 if key=="JirayaClassico" then
  -- Três passos com poeira curta e uma esfera volumétrica gerada na mão.
  local goal=m.src+m.dir*math.max(0,V(m.dst.X-m.src.X,0,m.dst.Z-m.src.Z).Magnitude-1.16)
  local lat=math.min(1.04,(m.dst-m.src).Magnitude*.17)
  for i,at in ipairs({.36,.83,1.29,1.76}) do
   local point=if i==1 then m.src elseif i==2 then m.src:Lerp(goal,.33)-m.side*lat elseif i==3 then m.src:Lerp(goal,.67)+m.side*lat else goal
   dust(put,p,point,t-at,if p.rich then 12 else 7)
  end
  local power=ramp(t,1.44,1.87)
  local fade=ramp(dt,.06,.30)
  if power>.005 and fade<.98 then
   local pos=(right+left)*.5+s.base:VectorToWorldSpace(V(0,.025,.24))*r.scale
   local radius=(.13+.36*power)*r.scale
   put(p,"Rasengan · núcleo",cf(pos),Vector3.one*radius*1.65,blue,.08+.92*fade,true,false)
   put(p,"Rasengan · centro de pressão",cf(pos),Vector3.one*radius*.88,white,.12+.88*fade,true,false)
   put(p,"Rasengan · halo",cf(pos),Vector3.one*radius*2.2,ice,.69+.31*fade,true,false)
   local n=if p.rich then 12 else 8
   for j=1,3 do
    local axis=V(cos(j*1.7+t*5),sin(j*2.1-t*3),cos(j*2.7+t*7)).Unit
    ring(put,p,"Rasengan · fluxo helicoidal",pos,axis,radius,t*12+j,t*12+j+pi*1.65,if j==1 then white else ice,.11+.89*fade,.038*r.scale,n)
   end
  end
  if dt>=0 and dt<.7 then
   sparkBurst(put,p,dest,dt,ice,if p.rich then 21 else 12)
   ring(put,p,"Pressão Rasengan",dest-V(0,1.28,0),Vector3.yAxis,.36+dt*3.4,0,2*pi,ice,dt/.72,.09,if p.rich then 24 else 16)
   ring(put,p,"Corte espiral",dest,m.dir,.26+dt*2.8,t*8,t*8+pi*1.68,white,dt/.70,.06,16)
  end
 elseif key=="SasukeShippuden" then
  local charge=ramp(t,.20,.49)*(1-ramp(dt,.04,.26))
  if charge>.004 then
   put(p,"Raikiri · núcleo",cf(right),Vector3.one*(.24+.37*charge)*r.scale,white,.12+.88*(1-charge),true,false)
   put(p,"Raikiri · corona",cf(right),Vector3.one*(.48+.40*charge)*r.scale,ice,.68+.32*(1-charge),true,false)
   local sk=r.skeleton
   local node=sk and sk.nodes.RightUpperArm
   local shoulder=if node then node.world:PointToWorldSpace(node.pivot) else s.base.Position+V(0,1.4,0)
   discharge(put,p,shoulder,right,6,t*14,ice,.14+.86*(1-charge),.065)
   for i=1,(if p.rich then 9 else 5) do
    local a=i*2.39996+t*7
    local v=s.base:VectorToWorldSpace(V(cos(a),sin(a*1.2),sin(a))).Unit
    discharge(put,p,right+v*.18,right+v*(.54+.36*charge),5,t*16+i,if i%3==0 then blue else ice,.12+.88*(1-charge),.038)
   end
   if t>.47 and t<1.27 then
    local along=s.base.Position-m.dir*.24+V(0,.12,0)
    for i=1,(if p.rich then 9 else 5) do
     local loc=along+m.side*(i%2-.5)*.94+V(0,.07*(i%4),0)-m.dir*i*.2
     rod(put,p,"Corte de velocidade",loc,loc-m.dir*(.48+i*.09),.041,if i%2==0 then blue else white,.34+i*.055)
    end
   end
  end
  if dt>=0 and dt<.63 then
   local q=dt/.63
   for i=1,(if p.rich then 8 else 5) do
    local a=i*2.39996
    local v=V(cos(a),.20+(i%4)*.36,sin(a)).Unit
    discharge(put,p,dest,dest+v*(.68+2.9*q),5,t*11+i,if i%2==0 then white else blue,q,.055*(1-q*.8))
   end
   sparkBurst(put,p,dest,dt,ice,if p.rich then 24 else 12)
   ring(put,p,"Raikiri · onda no solo",dest-V(0,1.2,0),Vector3.yAxis,.25+dt*4.1,0,2*pi,white,q,.07,if p.rich then 22 else 14)
  end
 else
  local first=ramp(t,.18,.65)*(1-ramp(t,.75,1.0))
  local second=ramp(t,.74,1.04)*(1-ramp(t,1.54,1.77))
  local center=m.src+V(0,1.45,0)
  local behind=m.dst+m.dir*1.08+V(0,1.45,0)
  whirlwind(put,p,center,m.dir,first,t,false)
  whirlwind(put,p,behind,-m.dir,second,t,true)
  local returnAmt=ramp(t,2.05,2.25)*(1-ramp(t,2.55,2.82))
  whirlwind(put,p,behind,-m.dir,returnAmt,t,false)
  whirlwind(put,p,center,m.dir,returnAmt,t,true)
  -- Braço materializa antes do corpo; clona só segmentos durante o fade.
  if t>.86 and t<1.50 and r.skeleton then
   local armAlpha=1-ramp(t,.86,1.09)
   for _,name in {"RightUpperArm","RightLowerArm","RightHand"} do
    local node=r.skeleton.nodes[name]
    if node then
     for _,item in node.items do
      local part=item.part
      if part.Transparency<.95 then
       put(p,"Kamui · segmento materializado",part.CFrame,part.Size,part.Color,math.max(armAlpha,1-s.alpha),false,true,part.Shape,part.Material)
      end
     end
    end
   end
  end
  if dt>=-.12 and dt<.46 then
   local alpha=ramp(dt,.02,.46)
   ring(put,p,"Golpe Kamui",dest,m.dir,.47+math.max(0,dt)*2.8,t*8,t*8+pi*1.8,amber,alpha,.09,if p.rich then 19 else 12)
   whirlwind(put,p,dest,m.dir,(1-alpha)*ramp(dt,-.12,0),t,true)
   sparkBurst(put,p,dest,dt,lavender,if p.rich then 15 else 8)
  end
 end
 return true
end
return FX
