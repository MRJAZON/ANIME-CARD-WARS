--!strict
-- Geometria procedural por quadro. Nenhuma alocação de peças fora do pool,
-- nenhum Tween/loop atrasado. Pode rever a cena e usar modo de efeitos reduzido.
local F=require(script.Parent.Figuras)
local A=require(script.Parent.AcaoCorporal138)
local X={}
local V,cf,ang,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local sin,cos,pi=math.sin,math.cos,math.pi
local bark=rgb(98,55,29);local ochre=rgb(158,94,42);local lightBark=rgb(208,139,65)
local moss=rgb(80,108,54);local dirt=rgb(99,85,66)
local hot=rgb(255,221,109);local flame=rgb(249,94,23);local embers=rgb(169,35,10)
local snake=rgb(146,116,172);local scales=rgb(81,59,112);local belly=rgb(197,183,142);local eye=rgb(233,187,82)
local function aimFrame(at:Vector3,toward:Vector3):CFrame
 local delta=toward-at
 if delta.Magnitude<.0001 then return cf(at) end
 local z=-delta.Unit
 local up=if math.abs(z.Y)>.98 then Vector3.xAxis else Vector3.yAxis
 local x=up:Cross(z).Unit
 return CFrame.fromMatrix(at,x,z:Cross(x),z)
end
local function rod(put:any,p:any,name:string,x:Vector3,y:Vector3,width:number,color:Color3,a:number,solid:boolean?)
 local len=(y-x).Magnitude
 if len<.015 then return end
 put(p,name,aimFrame((x+y)*.5,y),V(width,width,len),color,a,false,solid)
end
local function dust(put:any,p:any,pos:Vector3,dir:Vector3,t:number,col:Color3,count:number)
 if t<0 or t>.58 then return end
 local side=V(dir.Z,0,-dir.X)
 local u=t/.58
 for i=1,count do
  local a=i*2.399
  local rad=math.sqrt(i/count)
  local wave=sin(pi*u)
  local q=pos+(side*cos(a)+dir*sin(a))*(.25+rad*(.2+2.3*u))+V(0,.18+wave*(.43+rad*.81),0)
  local size=(.13+.10*rad)*(1-.68*u)
  put(p,"Fragmento de impacto",cf(q)*ang(a+3*u,4*u,a*.3),V(size,size*.79,size*1.7),col,.10+.90*u,false,true,Enum.PartType.Wedge)
 end
end
local function ring(put:any,p:any,pt:Vector3,t:number,c:Color3,rad:number)
 if t<0 or t>.52 then return end
 local u=t/.52;local rr=.25+rad*A.ramp(u,0,1)
 local n=if p.rich then 18 else 12
 for i=1,n do
  local a=(i-1)*2*pi/n;local b=i*2*pi/n
  rod(put,p,"Onda de choque",pt+V(cos(a)*rr,0,sin(a)*rr),pt+V(cos(b)*rr,0,sin(b)*rr),.077*(1-u)+.012,c,.17+.83*u)
 end
end
local function root(put:any,p:any,from:Vector3,to:Vector3,r:number,opacity:number,grainSeed:number)
 local mid=from:Lerp(to,.50)
 if (to-from).Magnitude<.02 then return end
 local c=aimFrame(mid,to)
 put(p,"Casca da raiz",c,V(r*1.0,r*.85,(to-from).Magnitude),bark,opacity,false,true)
 put(p,"Face chanfrada da raiz",c*cf(0,r*.37,0)*ang(0,0,.21),V(r*.72,r*.23,(to-from).Magnitude*.98),ochre,opacity,false,true,Enum.PartType.Wedge)
 local flank=if grainSeed%2==0 then -1 else 1
 put(p,"Veio aparente",c*cf(r*.42*flank,r*.10,0),V(.034,r*.15,(to-from).Magnitude*.91),lightBark,opacity+.10,false,true)
end
function X.guard(put:any,p:any,center:Vector3,dir:Vector3,t:number)
 if t<-.16 or t>.52 then return end
 local side=V(dir.Z,0,-dir.X);local at=center+dir*.89
 local h=3.02*A.ramp(t,-.16,.055)
 local fade=A.ramp(t,.21,.52)
 if h<.02 then return end
 for j=-3,3 do
  local pos=at+side*j*.39+V(0,-1.38+h*.50,0)
  local c=aimFrame(pos,pos+dir)*ang(0,0,j*.026)
  put(p,"Prancha de Mokuton",c,V(.44,h,.41),if j%2==0 then ochre else bark,fade,false,true)
  put(p,"Alburno da barreira",c*cf(0,0,-.217),V(.27,h*.97,.045),lightBark,fade+.06,false,true)
  for i=-1,1 do
   local from=pos+side*i*.085+V(0,-h*.44,0)+dir*.225
   local to=from+V(0,h*.86,0)+side*.026*sin(j*3+i)
   rod(put,p,"Veios da madeira",from,to,.025,bark,fade+.08,true)
  end
 end
 for j=0,1 do
  local y=-1.38+h*(.24+.54*j)
  root(put,p,at+side*(-1.43)+dir*.25+V(0,y,0),at+side*1.43+dir*.25+V(0,y+.035,0),.20,fade,j)
 end
 if t>.02 then dust(put,p,at,dir,t,ochre,if p.rich then 12 else 8) end
end
local function hashirama(put:any,p:any,m:any,s:any,r:any,t:number,dst:Vector3)
 local q=s.q;local dt=t-m.plan.contact
 if q<.34 or dt>.6 then return end
 local hand=F.emitter(r,"RightHand")
 local a=m.src+V(0,.035,0);local b=m.dst+V(0,.035,0)
 local n=if p.rich then 10 else 7
 local fade=A.ramp(dt,.18,.6)
 for i=1,n do
  local along=(i-1)/n;local stop=i/n
  local grow=A.ramp(q,.39+.48*along,.48+.48*stop)
  if grow<.005 then continue end
  local x=a:Lerp(b,along)
  local y=a:Lerp(b,stop)
  local sgn=if i%2==0 then 1 else -1
  local mid=x:Lerp(y,.5)+m.side*sgn*(.16+.32*sin(i*1.96)^2)+V(0,(.30+.76*sin(i*2.67)^2)*grow,0)
  root(put,p,x,mid,.42*(.6+.4*grow),fade,i)
  root(put,p,mid,y,.34,fade,i+1)
  local branch=mid+m.side*sgn*.53*grow+V(0,.47*grow,0)
  root(put,p,mid,branch,.20,fade,i)
  if p.rich then
   put(p,"Broto de Mokuton",cf(branch)*ang(.7,0,sgn*.8),V(.09,.27,.46),moss,fade,false,true,Enum.PartType.Wedge)
  end
  if q>.48+.48*along then
   dust(put,p,x,m.dir,(q-.48-.48*along)*m.plan.contact,dirt,if p.rich then 3 else 1)
  end
 end
 if q<.54 then
  root(put,p,a,hand,.14,1-A.ramp(q,.35,.42)+A.ramp(q,.47,.54),1)
 end
 local final=A.ramp(q,.79,1)
 if final>.002 then
  local p0=m.dst-m.dir*.38
  local tip=p0:Lerp(dst+V(0,.45,0)+m.dir*.12,final)
  root(put,p,p0,tip,.62,fade,3)
  local c=aimFrame(tip+m.dir*.04,tip+m.dir*.05+V(0,1,0))
  put(p,"Ponta aguda da raiz",c*ang(0,0,.16),V(.52,.84,.59)*final,lightBark,fade,false,true,Enum.PartType.Wedge)
  for j=1,3 do
   local start=p0+m.side*(j-2)*.26
   local endp=start:Lerp(tip+m.side*(j-2)*.38,final*.72)
   root(put,p,start,endp,.20,fade,j)
  end
 end
 ring(put,p,m.dst+V(0,.08,0),dt,lightBark,2.10)
 dust(put,p,dst-V(0,.6,0),m.dir,dt,ochre,if p.rich then 16 else 10)
end
local function madara(put:any,p:any,m:any,s:any,r:any,t:number,dst:Vector3)
 local q=s.q;local dt=t-m.plan.contact
 if q<.43 or dt>.66 then return end
 local face=s.base.Position+V(0,2.06*r.scale,0)+m.dir*.40*r.scale
 local mouth=face+V(0,-.19,0)
 local release=A.ramp(q,.55,.72)
 local flight=A.ramp(q,.66,1)
 local center=mouth:Lerp(dst,flight)
 local size=(.19+.77*A.ramp(q,.50,.92))*(1+.40*A.ramp(dt,0,.14))*(1-A.ramp(dt,.15,.66))
 local fade=A.ramp(dt,.08,.63)
 local orient=aimFrame(center,center+m.dir)
 -- White-hot core surrounded by uneven, animated tongues rather than a flat sphere.
 put(p,"Núcleo Katon",orient,V(size*1.27,size*1.12,size*1.31),hot,fade,false,false,Enum.PartType.Ball)
 put(p,"Corona fundida",orient,V(size*1.72,size*1.50,size*1.84),flame,.30+.70*fade,true)
 for i=1,(if p.rich then 18 else 11) do
  local a=i*2.399+t*9;local b=i%4
  local radial=m.side*cos(a)+V(0,sin(a),0)
  local offset=radial*size*(.65+.15*sin(t*13+i))-m.dir*size*(.14+b*.27)
  local pos=center+offset
  local tail=pos-m.dir*size*(.85+.36*sin(i*3.1+t*17))+radial*size*.34
  local c=aimFrame(pos:Lerp(tail,.5),tail)*ang(0,0,a)
  put(p,"Língua de fogo",c,V(size*.41,size*.57,(tail-pos).Magnitude),if i%3==0 then hot elseif i%2==0 then flame else embers,.06+.94*fade,false,false,Enum.PartType.Wedge)
  if p.rich then rod(put,p,"Filamento quente",pos,tail,size*.055,hot,.25+.75*fade) end
 end
 if q<.86 and release>.05 then
  for i=1,5 do
   local point=mouth:Lerp(center,i/5)
   local taper=(.08+.15*i/5)*release
   put(p,"Rastro de expulsão",cf(point),V(taper,taper,taper*1.5),if i%2==0 then flame else hot,.24+.76*fade,true)
  end
 end
 if dt>=0 then
  ring(put,p,m.dst+V(0,.12,0),dt,flame,2.40)
  dust(put,p,dst,m.dir,dt,hot,if p.rich then 24 else 13)
  dust(put,p,dst,m.dir,dt,embers,if p.rich then 12 else 8)
 end
end
local function orochimaru(put:any,p:any,m:any,s:any,r:any,t:number,dst:Vector3)
 local q=s.q;local dt=t-m.plan.contact
 if q<.42 or dt>.47 then return end
 local hand=F.emitter(r,"RightHand")
 local extension=A.ramp(q,.43,1)*(1-A.ramp(dt,.09,.43))
 if extension<.005 then return end
 local head=hand:Lerp(dst,extension)
 local n=if p.rich then 20 else 13
 local before=hand
 local width=.31*r.scale
 local fade=A.ramp(dt,.26,.47)
 -- Undulation decays near both endpoints, so this continuous limb starts
 -- precisely at the rig hand and reaches exactly the target at contact.
 for j=1,n do
  local u=j/n
  local wave=sin(u*pi)*(1-.27*u)
  local pt=hand:Lerp(head,u)+m.side*(sin(u*11.3-t*7.9)*wave*.57*extension)+V(0,.42*wave*extension+.10*sin(u*13-t*6.2)*wave,0)
  local w=width*(1-.20*u)
  local c=aimFrame((before+pt)*.5,pt)
  local len=(before-pt).Magnitude
  if len>.01 then
   put(p,"Corpo da serpente",c,V(w,w*.79,len*1.08),if j%2==0 then snake else scales,fade,true,true)
   put(p,"Escamas ventrais",c*cf(0,-w*.31,0),V(w*.60,w*.26,len*.99),belly,fade,false,true)
   if p.rich then
    for _,side in ipairs({-1,1}) do
     put(p,"Sulco da escama",c*cf(side*w*.37,w*.17,0)*ang(0,0,side*.60),V(.034,w*.23,len*.7),scales,fade+.10,false,true)
    end
   end
  end
  before=pt
 end
 local direction=head-hand;if direction.Magnitude<.01 then return end
 local c=aimFrame(head,head+direction.Unit)
 put(p,"Cabeça da serpente",c,V(width*1.61,width*.98,width*2.14),snake,fade,false,true,Enum.PartType.Wedge)
 put(p,"Mandíbula inferior",c*cf(0,-width*.22,-width*.14),V(width*1.22,width*.35,width*1.67),belly,fade,false,true)
 for _,sg in ipairs({-1,1}) do
  put(p,"Olho da serpente",c*cf(sg*width*.68,width*.13,-width*.24),V(width*.16,width*.24,width*.18),eye,fade,true,true)
  put(p,"Pupila",c*cf(sg*width*.755,width*.13,-width*.25),V(width*.032,width*.18,width*.065),scales,fade,false,true)
 end
 ring(put,p,m.dst+V(0,.08,0),dt,snake,1.45)
 dust(put,p,dst,m.dir,dt,scales,if p.rich then 14 else 8)
end
function X.draw(put:any,p:any,m:any,s:any,r:any,t:number,targets:{Vector3}):boolean
 local key=m.key
 if key~="Hashirama" and key~="MadaraUchiha" and key~="Orochimaru" then return false end
 if m.kind~="attack" then return false end
 local dst=targets[1] or m.dst+V(0,1.38,0)
 if key=="Hashirama" then hashirama(put,p,m,s,r,t,dst)
 elseif key=="MadaraUchiha" then madara(put,p,m,s,r,t,dst)
 else orochimaru(put,p,m,s,r,t,dst) end
 return true
end
return X
