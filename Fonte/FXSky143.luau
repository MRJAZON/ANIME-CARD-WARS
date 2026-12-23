--!strict
-- Efeitos no pool do renderer principal. Sem task.delay, Instances, RNG,
-- dano ou alteração do relógio. Toda amostra pode ser rebobinada.
local F=require(script.Parent.Figuras)
local A=require(script.Parent.AcaoCorporal138)
local X={}
local V,cf,rot,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local pi,sin,cos=math.pi,math.sin,math.cos
local function disk(a:number):Vector3 return V(cos(a),0,sin(a)) end
type Pool={rich:boolean}
type Put=(any,string,CFrame,Vector3,Color3,number,boolean?,boolean?,Enum.PartType?,Enum.Material?)->()
local function rod(put:Put,p:any,name:string,a:Vector3,b:Vector3,width:number,col:Color3,alpha:number,solid:boolean?)
 local d=b-a
 if d.Magnitude<.002 then return end
 local c=CFrame.lookAt((a+b)*.5,b,if math.abs(d.Unit.Y)>.998 then Vector3.xAxis else Vector3.yAxis)
 put(p,name,c,V(width,width,d.Magnitude),col,alpha,false,solid)
end
local function paper(put:Put,p:any,at:CFrame,w:number,h:number,alpha:number,index:number)
 local cream=if index%3==0 then rgb(220,222,229) else rgb(243,242,235)
 local shade=if index%2==0 then rgb(128,151,173) else rgb(178,186,205)
 -- Pairs of planes bend into a continuous V crease along the paper spine.
 local angle=.18+.14*sin(index*1.7)
 put(p,"Papel · face clara",at*cf(-w*.24,0,0)*rot(0,0,-angle),V(w*.51,.025,h),cream,alpha,false,true)
 put(p,"Papel · face dobrada",at*cf(w*.24,0,0)*rot(0,0,angle),V(w*.51,.025,h),shade,alpha,false,true)
end
local function konan(put:Put,p:any,m:A.Move,s:A.Sample,r:F.Rig,t:number,dst:Vector3)
 local q=s.q;local age=t-m.plan.contact
 local hand=F.emitter(r,"RightHand")
 local side=m.side
 local charge=A.ramp(q,.08,.41)*(1-A.ramp(q,.58,.85))
 if charge>.005 then
  local n=if p.rich then 10 else 6
  for j=1,n do
   local theta=j*2*pi/n+t*4
   local at=hand+side*cos(theta)*(.15+.53*charge)+V(0,sin(theta)*(.15+.48*charge),0)+m.dir*.05
   paper(put,p,cf(at)*rot(theta*.81,t*4+j,theta),.28,.43,1-charge,j)
  end
 end
 local count=if p.rich then 28 else 16
 -- Three ribbons of distinct lengths, staggered launch, leading sheets
 -- fold edge-first then open into the target.
 for i=1,count do
  local launch=.45+((i*7)%19)*.015
  local deadline=.93+((i%3)*.035)
  local f=(q-launch)/(deadline-launch)
  if f>=0 and age<.12 and f<1.02 then
   local u=math.clamp(f,0,1)
   local speed=u*u*(2-u)
   local a=i*2.39996+t*8
   local width=(.15+.88*sin(pi*u))*((i%3)+1)/3
   local at=hand:Lerp(dst,speed)+side*cos(a)*width+V(0,sin(a)*width+.42*sin(pi*u),0)
   local frame=CFrame.lookAt(at,at+m.dir)*rot(sin(a)*.6,cos(a)*.6,a)
   paper(put,p,frame,.25+i%4*.045,.40+i%3*.07,A.ramp(age,.02,.12),i)
   if i%4==0 then rod(put,p,"Rastro de folha",at,at-m.dir*(.35+u*.64),.036,rgb(203,219,230),.18+A.ramp(age,.02,.12)) end
  end
 end
 local hit=age/.62
 if hit>=0 and hit<1 then
  local n=if p.rich then 22 else 11
  for i=1,n do
   local a=i*2.39996
   local radial=disk(a)*(.12+hit^.62*(1.25+i%5*.28))
   local pos=dst+radial+V(0,sin(hit*pi)*(.68+i%4*.28)-.55*hit,0)
   paper(put,p,cf(pos)*rot(a+hit*11,i*.56+hit*9,a-hit*5),.28+i%3*.055,.39+i%4*.064,hit^2,i)
  end
  if hit<.35 then
   for i=1,8 do
    local d=(disk(i*2.4)+V(0,(i%3-.8)*.45,0)).Unit
    rod(put,p,"Clarão de impacto",dst+d*hit*.4,dst+d*(1+hit*1.3),.085*(1-hit),rgb(230,239,247),hit/.35)
   end
  end
 end
end
local function kaguya(put:Put,p:any,m:A.Move,s:A.Sample,r:F.Rig,t:number,dst:Vector3)
 local q=s.q;local age=t-m.plan.contact
 local mint=rgb(102,255,180);local emerald=rgb(25,191,112);local white=rgb(224,255,213)
 local hand=F.emitter(r,"RightHand")
 local c=A.ramp(q,.1,.50)*(1-A.ramp(q,.65,.89))
 if c>.01 then
  for i=1,(if p.rich then 17 else 10) do
   local a=i*2.4+t*5;local z=.21+sin(a*3)*.11
   local pos=hand+disk(a)*(.29+c*.31)+V(0,z,0)
   put(p,"Chakra esmeralda",cf(pos)*rot(a,a+t*3,a),V(.08,.23,.09)*(1+.6*c),if i%3==0 then white else mint,1-c)
  end
 end
 local launch=A.ramp(q,.43,1)
 if q>.43 and age<.33 then
  local seg=if p.rich then 20 else 12
  for i=1,3 do
   local prev=hand
   for j=1,seg do
    local u=j/seg*launch
    local a=u*pi*3+t*7+i*2*pi/3
    local pos=hand:Lerp(dst,u)+m.side*cos(a)*sin(pi*u)*.34+V(0,sin(a)*sin(pi*u)*.35,0)
    rod(put,p,"Fita de chakra",prev,pos,if i==1 then .11 else .061,if i==1 then white elseif i==2 then mint else emerald,.06+A.ramp(age,0,.33)*.93)
    prev=pos
   end
  end
 end
 local f=age/.76
 if f>=0 and f<1 then
  local count=if p.rich then 22 else 13
  -- The recipient, not the source, is wrapped in widening green light.
  for i=1,3 do
   local radius=.58+f*.66+i*.12
   local hp=(i-2)*.63+f*.3
   for j=1,count do
    local a=t*2.3+i*.55+2*pi*(j-1)/count
    local b=a+2*pi/count
    local x=dst+disk(a)*radius+V(0,hp+sin(a*2)*.10,0)
    local y=dst+disk(b)*radius+V(0,hp+sin(b*2)*.10,0)
    rod(put,p,"Aura de fortalecimento",x,y,.076*(1-f*.42),if i==2 then mint else emerald,f^2+.06)
   end
  end
  for j=1,if p.rich then 18 else 10 do
   local a=j*2.4+t*3
   local pos=dst+disk(a)*(.45+f*.66)+V(0,-.92+f*2.5+(j%5)*.14,0)
   put(p,"Centelha verde",cf(pos)*rot(a,t*5,j),V(.07,.23,.07),if j%3==0 then white else mint,f)
  end
 end
end
local function shadowBar(put:Put,p:any,a:Vector3,b:Vector3,w:number,c:Color3,fade:number)
 local d=b-a
 if d.Magnitude<.002 then return end
 local at=(a+b)*.5
 -- planar dark ribbon slightly above the arena floor, no neon light.
 put(p,"Possessão das sombras",CFrame.lookAt(at,b),V(w,.026,d.Magnitude+.067),c,fade,false,true)
end
local function shikamaru(put:Put,p:any,m:A.Move,s:A.Sample,_r:F.Rig,t:number,dst:Vector3)
 local q=s.q;local age=t-m.plan.contact
 local ink=rgb(19,15,31);local middle=rgb(37,24,55);local rim=rgb(81,57,104)
 local source=m.src+V(0,.032,0)
 local dest=m.dst+V(0,.032,0)
 local reach=A.ramp(q,.39,.98)
 local fade=A.ramp(age,.16,.74)
 if reach>.01 and fade<.99 then
  local n=if p.rich then 25 else 15
  local prev=source
  for j=1,n do
   local u=j/n*reach
   -- Distinct sine arcs and offset branches, joined without overlaps that
   -- leave slits. The main trail arrives exactly at the target's feet.
   local center=source:Lerp(dest,u)+m.side*(sin(2*pi*u)*.42*sin(pi*u))
   local width=(.27+.22*sin(pi*u))*(1-.14*fade)
   shadowBar(put,p,prev,center,width*1.30,rim,fade+.22)
   shadowBar(put,p,prev+V(0,.009,0),center+V(0,.009,0),width,ink,fade)
   if j%3==0 and j<n then
    local sgn=if j%2==0 then 1 else -1
    local tip=center+m.dir*.33+m.side*sgn*(.45+.12*sin(t*7+j))
    shadowBar(put,p,center,tip,.17,middle,fade+.18)
    shadowBar(put,p,tip,tip+m.dir*.31-m.side*sgn*.23,.083,middle,fade+.27)
   end
   prev=center
  end
 end
 if age>=0 and age<.77 then
  local f=age/.77
  local count=if p.rich then 16 else 10
  local radius=.67+.21*A.ramp(f,0,.25)
  -- Radial black 'veins' creep from contact under enemy feet, plus
  -- mirrored tapered shackles up the sides; subdued violet edge.
  for i=1,count do
   local a=i*2*pi/count
   local x=dest+disk(a)*.15
   local y=dest+disk(a)*radius
   shadowBar(put,p,x,y,.22,ink,f^2+.10)
   shadowBar(put,p,y,y+disk(a+.53)*.41,.10,rim,f+.10)
  end
  for i=1,3 do
   local points=if p.rich then 12 else 8
   local h=(i-2)*.47
   for j=1,points do
    local a=i*.7+j*2*pi/points+t*.8
    local b=a+2*pi/points
    rod(put,p,"Trava de sombra",dst+disk(a)*.73+V(0,h-.24,0),dst+disk(b)*.73+V(0,h-.24,0),.052,middle,.12+f^2,true)
   end
  end
 end
end
function X.draw(put:Put,p:any,m:A.Move,s:A.Sample,r:F.Rig,t:number,targets:{Vector3}):boolean
 local k=m.key
 if k~="KonanShippuden" and k~="KaguyaOtsutsuki" and k~="ShikamaruShippuden" then return false end
 if t<0 or t>m.plan.duration then return true end
 local dst=targets[1] or m.dst+V(0,1.38,0)
 if k=="KonanShippuden" and m.kind=="attack" then konan(put,p,m,s,r,t,dst)
 elseif k=="KaguyaOtsutsuki" and m.kind=="support" then kaguya(put,p,m,s,r,t,dst)
 elseif k=="ShikamaruShippuden" and m.kind=="support" then shikamaru(put,p,m,s,r,t,dst) end
 return true
end
return X
