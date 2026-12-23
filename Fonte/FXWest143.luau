--!strict
-- Efeitos de apresentação v143. A memória de Parts pertence a Efeitos3D;
-- formas montadas a cada amostra, sem instâncias/tarefas ou estado acumulado.
local F=require(script.Parent.Figuras)
local X={}
local V,cf,rot,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local sin,cos,pi=math.sin,math.cos,math.pi
local wedge,box,cyl,ball=Enum.PartType.Wedge,Enum.PartType.Block,Enum.PartType.Cylinder,Enum.PartType.Ball
local ceramic=rgb(233,207,166)
local lacquer=rgb(150,49,46)
local noodle=rgb(234,191,112)
local broth=rgb(163,95,43)
local steel=rgb(169,161,157)
local darkSteel=rgb(77,72,77)
local bone=rgb(221,215,202)
local silver=rgb(239,247,238)
local aqua=rgb(159,229,240)
local dust=rgb(145,126,105)
local amber=rgb(255,204,113)
local function smooth(x:number,a:number,b:number):number
 local q=math.clamp((x-a)/(b-a),0,1);return q*q*(3-2*q)
end
local function disk(a:number):Vector3 return V(cos(a),0,sin(a)) end
local function rod(put:any,p:any,n:string,a:Vector3,b:Vector3,w:number,color:Color3,alpha:number,solid:boolean?)
 if (b-a).Magnitude<.003 then return end
 local d=(b-a).Unit
 put(p,n,cf(a:Lerp(b,.5),b,if math.abs(d.Y)>.98 then Vector3.xAxis else Vector3.yAxis),V(w,w,(b-a).Magnitude),color,alpha,false,solid)
end
local function ring(put:any,p:any,name:string,x:Vector3,r:number,col:Color3,alpha:number,width:number)
 local count=if p.rich then 26 else 15
 for i=1,count do
  rod(put,p,name,x+disk(2*pi*(i-1)/count)*r,x+disk(2*pi*i/count)*r,width,col,alpha)
 end
end
local function shatter(put:any,p:any,at:Vector3,age:number,dir:Vector3,col:Color3,amount:number)
 if age<0 or age>.74 then return end
 local q=age/.74;local n=if p.rich then amount else math.ceil(amount*.59)
 for i=1,n do
  local a=i*2.39996;local offset=disk(a)*(q^.62)*(.8+(i%7)*.32)+V(0,sin(pi*q)*(.38+(i%4)*.44)-.2*q,0)
  local s=(.12+(i%4)*.055)*(1-.30*q)
  put(p,"Estilhaço",cf(at+offset+dir*q*.34)*rot(i+q*7,a+q*4,i*.35+q*8),V(s,s*.79,s*.63),col:Lerp(if i%2==0 then bone else darkSteel,.35),q^2,false,true,if i%3==0 then wedge else box)
 end
end
local function burst(put:any,p:any,at:Vector3,age:number,col:Color3,dir:Vector3)
 if age<0 or age>.55 then return end
 local q=age/.55
 local n=if p.rich then 17 else 10
 for i=1,n do
  local a=i*2*pi/n;local d=disk(a)
  local from=at+d*(.42+q*2)+V(0,.2*sin(a*4)+q*.25,0)
  local to=from+d*(.10+.89*(1-q))+dir*.14
  rod(put,p,"Raio de contato",from,to,.045*(1-q)+.014,col,q^1.45)
 end
end
local function bowl(put:any,p:any,x:Vector3,q:number)
 local c=cf(x)*rot(.23*sin(q*2*pi),q*4*pi,.16*sin(q*pi))
 local function plate(name:string,y:number,h:number,d:number,col:Color3)
  put(p,name,c*cf(0,y,0)*rot(0,0,pi/2),V(h,d,d),col,0,false,true,cyl)
 end
 plate("Pé da tigela",-.08,.06,.24,lacquer)
 plate("Tigela Ichiraku",0,.14,.39,lacquer)
 plate("Aro cerâmica",.083,.044,.44,ceramic)
 plate("Caldo",.10,.012,.37,broth)
 for j=1,7 do
  local a=j*2*pi/7
  put(p,"Fio de macarrão",c*cf(.105*cos(a),.115,.105*sin(a))*rot(0,a,0),V(.09,.018,.023),noodle,0,false,true)
 end
 put(p,"Nori",c*cf(.11,.145,-.10)*rot(-.35,0,0),V(.09,.14,.016),rgb(54,73,46),0,false,true)
 for i=1,2 do
  put(p,"Hashi",c*cf(-.045+i*.035,.14,-.03)*rot(1.15,0,-.33),V(.018,.40,.018),rgb(196,155,109),0,false,true)
 end
 put(p,"Ovo",c*cf(-.08,.124,.068),V(.10,.025,.075),ceramic,0,true,true)
 put(p,"Gema",c*cf(-.08,.14,.068),V(.043,.020,.043),amber,0,true,true)
end
local function shield(put:any,p:any,dst:Vector3,age:number)
 if age<0 or age>.72 then return end
 local q=age/.72
 local h=1.40
 local alpha=.62+.38*q^2
 local n=if p.rich then 8 else 6
 for i=1,n do
  local a=i*2*pi/n
  local c=cf(dst+disk(a)*(.55+.19*q)+V(0,.14*sin(a*2),0))*rot(0,-a+pi/2,0)
  put(p,"Sobrevida • escudo",c,V(.69,h*(1-.24*q),.034),amber,alpha,false,false,box)
  put(p,"Borda protetora",c*cf(0,0,.025),V(.033,h,.033),bone,.13+.87*q^2)
 end
 ring(put,p,"Escudo anel dourado",dst+V(0,-.61,0),.58+q*.67,amber,alpha,.068)
end
local function metalLink(put:any,p:any,from:Vector3,to:Vector3,i:number,alpha:number)
 local v=to-from;if v.Magnitude<.005 then return end
 local c=cf((from+to)*.5,to,if math.abs(v.Unit.Y)>.98 then Vector3.xAxis else Vector3.yAxis)
 put(p,"Hiruko • elo metálico",c,V(.23,.20,v.Magnitude*.84),if i%3==0 then bone else steel,alpha,false,true)
 put(p,"Hiruko • núcleo",c,V(.16,.14,v.Magnitude*1.12),darkSteel,alpha,false,true)
 put(p,"Hiruko • face superior",c*cf(0,.108,0),V(.15,.032,v.Magnitude*.74),bone,alpha,false,true)
end
function X.draw(put:any,p:any,m:any,s:any,r:any,t:number,targets:{Vector3}):boolean
 local k=m.key
 if k~="TeuchiIchiraku" and k~="SasoriMarionnette" and k~="KillerBeeShippuden" then return false end
 local contact=m.plan.contact;local dt=t-contact
 local q=math.clamp(t/contact,0,1)
 local dst=targets[1] or m.dst+V(0,1.38,0)
 local hand=F.emitter(r,"RightHand")
 if k=="TeuchiIchiraku" then
  if m.kind=="support" or m.kind=="attack" then
   local cast=contact*.55;local a=smooth(t,cast,contact)
   local from=m.src+V(0,1.35,0)+m.dir*.62
   if hand and (hand-from).Magnitude<2.5 then from=hand end
   if t>=cast and t<contact then
    local path=from:Lerp(dst,a)+V(0,.90*sin(pi*a),0)
    if m.kind=="support" then
     bowl(put,p,path,a)
     for i=1,(if p.rich then 9 else 5) do
      local f=math.max(0,a-i*.035);local at=from:Lerp(dst,f)+V(0,.90*sin(pi*f),0)
      put(p,"Vapor de ramen",cf(at+V(0,i*.016,0)),V(.06,.08,.06)*(1+i*.13),ceramic,i*.07+.17,true,true)
     end
    else
     put(p,"Pedra arremessada",cf(path)*rot(a*7,a*8,a*12),V(.39,.36,.36),rgb(108,101,92),0,false,true,wedge,Enum.Material.Slate)
     put(p,"Pedra face clara",cf(path)*rot(a*7,a*8,a*12)*cf(0,.12,0),V(.29,.20,.24),rgb(156,146,127),0,false,true,wedge,Enum.Material.Slate)
     put(p,"Pedra face escura",cf(path)*rot(a*7,a*8,a*12)*cf(0,-.1,.02),V(.28,.18,.33),rgb(71,69,65),0,false,true,wedge,Enum.Material.Slate)
    end
   end
   if m.kind=="support" then
    shatter(put,p,dst,dt,m.dir,ceramic,22)
    shield(put,p,dst,dt)
    burst(put,p,dst,dt,amber,m.dir)
   else
    shatter(put,p,dst,dt,m.dir,rgb(128,113,94),23)
    burst(put,p,dst,dt,silver,m.dir)
    if dt>=0 and dt<.51 then ring(put,p,"Pressão da pedra",dst-V(0,1.02,0),.32+dt*3.4,dust,dt/.51,.08) end
   end
  end
 elseif k=="SasoriMarionnette" then
  local start=.32
  if q>start and dt<.19 then
   local alpha=smooth(dt,.02,.19)
   local grip=smooth(q,start,.60)
   local tip=s.base.Position+V(0,.34,0)-m.dir*.31
   if r.skeleton and r.skeleton.nodes.Tail1_5 then
    local node=r.skeleton.nodes.Tail1_5
    tip=node.world:PointToWorldSpace(node.pivot)
   end
   local lift=2.25*smooth(q,.50,.75)*(1-smooth(q,.79,1))
   local center=dst+V(0,lift,0)
   local last=tip
   local count=if p.rich then 24 else 18
   for j=1,count do
    local f=j/count
    local angle=f*pi*3.8+q*pi
    local at=center+disk(angle)*(.83-.14*f)+V(0,(f-.62)*1.52,0)
    if f<.35 then at=tip:Lerp(center+disk(.35*pi*3.8+q*pi)*.79+V(0,-.4,0),f/.35) end
    local next=tip:Lerp(at,grip)
    metalLink(put,p,last,next,j,alpha);last=next
   end
   put(p,"Ferrão Hiruko",cf(last)*rot(1.2,q*6,0),V(.13,.52,.19),bone,alpha,false,true,wedge)
  end
  if dt>=0 and dt<.63 then
   ring(put,p,"Pressão do arremesso",dst-V(0,1.25,0),.40+dt*5.4,amber,dt/.63,.10)
   burst(put,p,dst,dt,bone,m.dir)
   shatter(put,p,dst-V(0,1.2,0),dt,m.dir,dust,25)
  end
 elseif k=="KillerBeeShippuden" then
  local spinFrom=contact*.57
  if t>=spinFrom and dt<.15 then
   local pos=s.base.Position+V(0,1.15,0)
   local progress=smooth(t,spinFrom,contact)
   local faded=smooth(dt,.02,.15)
   local n=if p.rich then 7 else 5
   for j=1,n do
    local a=progress*pi*4+j*pi*2/n
    local radius=.85+(j%3)*.33
    local up=V(0,.23*cos(a+j),0)
    local pa=pos+disk(a-.7)*radius+up
    for ix=1,7 do
     local b=a-.7+ix*.18
     local pb=pos+disk(b)*radius+V(0,.23*cos(b+j),0)
     rod(put,p,"Rastro de lâmina",pa,pb,.145*(ix/7)+.025,if j%2==0 then silver else aqua,.14+.81*faded)
     pa=pb
    end
    local a0=pos+disk(a)*.49+up
    local a1=pos+disk(a)*1.66+up
    rod(put,p,"Espada em giro",a0,a1,.074,steel,faded,true)
   end
  end
  for _,fraction in { .60,.80,1 } do
   local age=t-contact*fraction
   if age>=0 and age<.42 then
    burst(put,p,dst+V(0,(1-fraction)*.75,0),age,silver,m.dir)
    ring(put,p,"Corte em espiral",dst+V(0,1.1-fraction,.0),.45+age*3.4,aqua,.11+.89*age/.42,.07)
   end
  end
  if dt>=0 then shatter(put,p,dst-V(0,1,0),dt,m.dir,dust,19) end
 end
 return true
end

-- Defensive decoy: Third Kazekage puppet, physical segmented dark hair,
-- broad brown robe and outstretched sleeves. The pose advances through
-- opponent's approach and dissolves into dust; no hitbox, no damage change.
function X.guard(put:any,p:any,center:Vector3,dir:Vector3,t:number)
 if t<0 or t>.63 then return end
 local age=t/.63
 local alpha=.99*(1-smooth(age,0,.13))+.99*smooth(age,.57,1)
 local side=V(dir.Z,0,-dir.X)
 local pos=center+side*(1.14*(1-smooth(age,0,.38)))+dir*(.71*smooth(age,0,.38))
 local c=cf(pos,pos-dir)*rot(-.11+.16*sin(pi*age),0,0)
 local coat=rgb(89,73,68);local fold=rgb(58,52,51);local skin=rgb(168,132,102)
 local function b(n:string,x:number,y:number,z:number,w:number,h:number,d:number,col:Color3,rx:number?,rz:number?,shape:Enum.PartType?)
  put(p,n,c*cf(x,y,z)*rot(rx or 0,0,rz or 0),V(w,h,d),col,alpha,false,true,shape or box)
 end
 b("Kazekage • manto",0,-.10,0,1.22,1.42,.65,coat)
 b("Kazekage • dobra",0,-.38,-.14,1.08,.68,.35,fold)
 b("Kazekage • torso",0,.54,0,1.19,.75,.59,coat)
 b("Kazekage • cabeça",0,1.14,0,.62,.59,.54,skin)
 b("Kazekage • gola",0,.73,0,.71,.21,.55,fold)
 for i=-3,3 do
  b("Kazekage • cabelo",i*.107,1.48-math.abs(i)*.025,-.025,.15,.29,.57,if i%2==0 then rgb(36,39,53) else rgb(51,52,62),-.32,i*.18,wedge)
  b("Kazekage • nuca",i*.104,1.19,-.27,.14,.43,.19,rgb(30,33,45),.17,i*.11,wedge)
 end
 for _,sg in {-1,1} do
  b("Kazekage • manga",sg*.9,.55,.02,.67,.54,.57,coat,-.11,-sg*.45)
  b("Kazekage • manga sombra",sg*1.16,.27,.08,.42,.43,.53,fold,-.29,-sg*.26)
  b("Kazekage • mão",sg*1.28,.14,.10,.31,.33,.27,skin,-.2,-sg*.16)
 end
 b("Kazekage • proteção",0,.70,.30,.23,.94,.07,fold,.02,0)
 if age>.29 then burst(put,p,center+dir*.62,t-.19,steel,dir) end
end
return X
