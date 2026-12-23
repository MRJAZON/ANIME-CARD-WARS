--!strict
-- Um lote por cena. O relógio é externo, inclusive ao pausar ou voltar ao início.
local F=require(script.Parent.Figuras)
local S=require(script.Parent.Encenacao)
local C=require(script.Parent.Cinematica)
local Hair=require(script.Parent.Cabelos)
local FXWest143=require(script.Parent.FXWest143)
local FXRock143=require(script.Parent.FXRock143)
local FXSky143=require(script.Parent.FXSky143)
local FXDark143=require(script.Parent.FXDark143)
local E={}
local V,cf,rot=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos,pi=math.sin,math.cos,math.pi
local rgb=Color3.fromRGB
local gold,sand,earth=rgb(255,225,137),rgb(214,146,66),rgb(128,70,29)
local duneLight,duneShade=rgb(246,194,111),rgb(165,95,44)
local ice,mint,blue,white=rgb(132,229,255),rgb(60,255,182),rgb(47,151,255),rgb(233,254,255)
local violet,ink=rgb(229,105,255),rgb(21,12,42)
local neon,stone=Enum.Material.Neon,Enum.Material.SmoothPlastic
local ball,box,wedge=Enum.PartType.Ball,Enum.PartType.Block,Enum.PartType.Wedge
local ramp=C.ramp
type MeshSlot={part:MeshPart,key:string,dust:ParticleEmitter?}
export type Pool={parent:Instance,parts:{Part},meshes:{MeshSlot},meshN:number,meshLast:number,limit:number,rich:boolean,n:number,last:number}
function E.new(parent:Instance,limit:number):Pool
 return {parent=parent,parts={},meshes={},meshN=0,meshLast=0,limit=limit,rich=limit>=200,n=0,last=0}
end
function E.begin(p:Pool) p.n=0;p.meshN=0 end
function E.finish(p:Pool)
 for i=p.n+1,p.last do p.parts[i].Transparency=1 end
 for i=p.meshN+1,p.meshLast do
  local slot=p.meshes[i];slot.part.Transparency=1
  if slot.dust then slot.dust.Enabled=false end
 end
 p.last=p.n;p.meshLast=p.meshN
end
function E.clear(p:Pool)
 for _,piece in p.parts do piece:Destroy() end
 for _,slot in ipairs(p.meshes) do slot.part:Destroy() end
 table.clear(p.parts);table.clear(p.meshes);p.n=0;p.last=0;p.meshN=0;p.meshLast=0
end
local function put(p:Pool,name:string,c:CFrame,size:Vector3,col:Color3,a:number,round:boolean?,solid:boolean?,shape:Enum.PartType?,material:Enum.Material?)
 if a>=.995 or p.n+p.meshN>=p.limit or math.min(size.X,size.Y,size.Z)<.001 then return end
 p.n+=1
 local item=p.parts[p.n]
 if not item then
  item=F.part(p.parent,name,size,c,col)
  item.CastShadow=false;item:SetAttribute("Auxiliar",true);p.parts[p.n]=item
 end
 item.Name=name;item.CFrame=c;item.Color=col;item.Size=size
 item.Shape=shape or (if round then ball else box)
 item.Material=material or (if solid then stone else neon);item.Transparency=math.clamp(a,0,1)
end
local function putMesh(p:Pool,key:string,name:string,c:CFrame,size:Vector3,alpha:number):boolean
 if alpha>=.995 or p.n+p.meshN>=p.limit or math.min(size.X,size.Y,size.Z)<.01 then return false end
 local source=Hair.effectTemplate(key);if not source then return false end
 p.meshN+=1
 local slot=p.meshes[p.meshN]
 if not slot or slot.key~=key then
  if slot then slot.part:Destroy() end
  local part=source:Clone()
  part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.CastShadow=false
  part:SetAttribute("Auxiliar",true);part:SetAttribute("FXMesh",key);part.Parent=p.parent
  local dust:ParticleEmitter?=nil
  if key=="SandWave" or key=="SandSwirl" then
   local e=Instance.new("ParticleEmitter");e.Name="Poeira em movimento";e.Texture="rbxasset://textures/particles/smoke_main.dds"
   e.Enabled=false;e.Rate=if p.rich then 38 else 20;e.Lifetime=NumberRange.new(.27,.56);e.Speed=NumberRange.new(1.5,4.5)
   e.SpreadAngle=Vector2.new(175,50);e.Drag=2.1;e.Acceleration=V(0,2.6,0)
   e.Color=ColorSequence.new(duneShade,duneLight)
   e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.15),NumberSequenceKeypoint.new(.5,.58),NumberSequenceKeypoint.new(1,.83)})
   e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.65),NumberSequenceKeypoint.new(.25,.38),NumberSequenceKeypoint.new(1,1)})
   e.Rotation=NumberRange.new(0,360);e.RotSpeed=NumberRange.new(-75,75);e.LightEmission=.03;e.LightInfluence=.7
   e.Parent=part;dust=e
  end
  slot={part=part,key=key,dust=dust};p.meshes[p.meshN]=slot
 end
 local part=slot.part
 part.Name=name;part.CFrame=c;part.Size=size;part.Transparency=math.clamp(alpha,0,1);part.Color=white
 part.Material=Enum.Material.Sand
 if slot.dust then slot.dust.Enabled=alpha<.72 end
 return true
end
local function rod(p:Pool,n:string,x:Vector3,y:Vector3,r:number,c:Color3,a:number,solid:boolean?)
 local v=y-x;if v.Magnitude<.001 then return end
 put(p,n,CFrame.lookAt(x+v*.5,y,if math.abs(v.Unit.Y)>.999 then Vector3.xAxis else Vector3.yAxis),V(r,r,v.Magnitude),c,a,false,solid)
end
local function disk(a:number):Vector3 return V(cos(a),0,sin(a)) end
local function ring(p:Pool,x:Vector3,r:number,col:Color3,a:number,thickness:number?)
 if a>=1 or r<.02 then return end
 local n=if p.rich then 24 else 16
 for j=1,n do
  local u=x+disk((j-1)*2*pi/n)*r
  local v=x+disk(j*2*pi/n)*r
  rod(p,"Anel de pressão",u,v,thickness or .075,col,a)
 end
end
local function arc(p:Pool,x:Vector3,normal:Vector3,r:number,start:number,finish:number,col:Color3,a:number,width:number)
 if a>=.98 or r<.01 then return end
 local n=if p.rich then 14 else 9
 local axis=if math.abs(normal.Y)>.92 then Vector3.xAxis else Vector3.yAxis
 local u=normal:Cross(axis).Unit;local v=normal:Cross(u).Unit
 for j=1,n do
  local a0=start+(finish-start)*(j-1)/n;local a1=start+(finish-start)*j/n
  local aP=x+(u*cos(a0)+v*sin(a0))*r
  local bP=x+(u*cos(a1)+v*sin(a1))*r
  rod(p,"Corte de energia",aP,bP,width*(.35+.65*sin(pi*j/(n+1))),col,a)
 end
end
local function sandChunk(p:Pool,name:string,pos:Vector3,size:Vector3,dir:Vector3,color:Color3,alpha:number,angle:number?)
 local c=CFrame.lookAt(pos,pos-dir,if math.abs(dir.Unit.Y)>.995 then Vector3.xAxis else Vector3.yAxis)*rot(0,0,angle or 0)
 put(p,name,c,size,color,alpha,false,true,wedge,Enum.Material.Sand)
end
local function grit(p:Pool,x:Vector3,age:number,scale:number,dir:Vector3,count:number)
 local q=age/.72
 if q<0 or q>=1 then return end
 for i=1,count do
  local a=i*2.39996;local distance=(.55+((i*19)%11)*.19)*scale
  local y=(.4+(i%5)*.28)*sin(pi*q)*scale
  local pos=x+disk(a)*distance*(q^.65)+dir*(.8*q*scale)+V(0,y-.24*q,0)
  local size=V(.08+(i%4)*.065,.09+(i%3)*.075,.12+(i%5)*.055)*scale*(1-.30*q)
  sandChunk(p,"Grão de areia",pos,size,dir,if i%3==0 then duneShade else duneLight,q*q,a+q*4)
 end
end
local function fracture(p:Pool,x:Vector3,q:number,scale:number,color:Color3,n:number)
 if q<0 or q>=1 then return end
 for j=1,n do
  local a=j*2.4;local radial=disk(a)
  local pos=x+radial*(.21+q*(1.35+j%5*.48))*scale+V(0,scale*sin(q*pi)*(.58+(j%4)*.39),0)
  local size=V(.17+(j%3)*.12,.18+(j%4)*.09,.23+(j%5)*.055)*scale*(1-.27*q)
  put(p,"Fragmento",cf(pos)*rot(a+q*9,j,q*5),size,if j%4==0 then color:Lerp(white,.23) else color,q^3,false,true,if j%2==0 then wedge else box,Enum.Material.Slate)
 end
end
local function shock(p:Pool,x:Vector3,age:number,strength:number,col:Color3,style:string,dir:Vector3)
 if age<0 or age>.75 then return end
 local q=age/.68
 local s=math.max(.65,strength)
 local r=(.28+3.05*(1-(1-math.clamp(q,0,1))^3))*s
 local at=x-V(0,1.13,0)
 if style=="sand" then
  -- A onda da areia é massa e poeira, não um projétil luminoso.
  grit(p,at+V(0,.3,0),age,s,dir,if p.rich then 34 else 20)
  for i=1,(if p.rich then 18 else 12) do
   local a=i*2*pi/(if p.rich then 18 else 12)
   local pos=at+disk(a)*r*.82+V(0,.13+sin(pi*math.clamp(q,0,1))*.26,0)
   sandChunk(p,"Onda de dispersão",pos,V(.55,.25,.81)*s,disk(a),if i%3==0 then earth else sand,math.clamp(q,0,1),a*.13)
  end
  ring(p,at+V(0,.06,0),r,duneLight,.16+.84*math.clamp(q,0,1),.11*s)
 else
  ring(p,at+V(0,.07,0),r,col,.10+.90*math.clamp(q,0,1),.12*s)
  if q<.75 then ring(p,at+V(0,.18*s,0),r*.66,white,.12+q, .065*s) end
  -- Clarão curto no contato, seguido por raios direcionais e dissipaçao.
  if q<.23 then
   local fade=q/.23
   for i=1,(if p.rich then 10 else 7) do
    local d=(disk(i*2.39996)+V(0,.14+(i%3)*.32,0)).Unit
    local start=x+d*(.15+.40*fade)*s
    rod(p,"Raio de impacto",start,x+d*(.95+1.75*fade)*s,.18*s*(1-fade),if i%2==0 then white else col,fade)
   end
  end
  if style=="rock" then fracture(p,at,q,s,rgb(104,88,75),if p.rich then 24 else 13)
  elseif style=="ice" then fracture(p,x,q,s,rgb(115,202,245),if p.rich then 20 else 11) end
 end
end
local function burst(p:Pool,x:Vector3,q:number,col:Color3,n:number)
 if q<0 or q>=1 then return end
 for i=1,n do
  local v=disk(i*2.4)*(q*(.85+i%5*.29))+V(0,sin(q*pi)*(.37+i%3*.54)-q*.4,0)
  put(p,"Faísca",cf(x+v)*rot(q*9,i,q*7),V(.09,.21,.09)*(1-q*.8),col,q)
 end
end
local function orb(p:Pool,pos:Vector3,r:number,t:number,dark:boolean)
 local col=if dark then violet else ice
 put(p,if dark then "Núcleo escuro" else "Núcleo azul",cf(pos),Vector3.one*r*2,if dark then ink else blue,0,true,dark)
 put(p,"Halo",cf(pos),Vector3.one*r*2.48,col,.76,true)
 for j=1,6 do
  local c=cf(pos)*rot(j*1.1,t*8+j,t*2+j*.5)*cf(0,r*.94,0)
  put(p,"Órbita",c,V(1.37,.064,.085)*r,col,.14)
 end
end
local function cloud(p:Pool,pos:Vector3,scale:number,t:number,alpha:number,smoke:boolean?)
 -- Nuvem de fumaça dos clones. Areia usa a sua própria geometria abaixo.
 for j=1,11 do
  local v=disk(j*2.4+t*.57)*(.28+j%4*.2)
  put(p,"Fumaça",cf(pos+(v+V(0,.13*sin(t*6+j),0))*scale),
   V(1.03,.56+.14*(j%3),1.08)*scale,if j%3==0 then rgb(191,211,219) else white,alpha,true,true)
 end
end
local function sandVortex(p:Pool,pos:Vector3,scale:number,t:number,alpha:number,vertical:boolean?)
 if alpha<.97 and scale>.015 and putMesh(p,"SandSwirl","Espiral de areia",cf(pos+V(0,.18*scale,0))*rot(0,t*2.6,0),V(2.83,.51,2.83)*scale,alpha) then
  local levels=if vertical then 4 else 2
  for level=2,levels do
   local ratio=1-.13*(level-1)
   local y=(if vertical then level*.56 else level*.22)*scale
   putMesh(p,"SandSwirl","Espiral de areia",cf(pos+V(0,y,0))*rot(0,-t*2.05+level*1.75,0),V(2.80,.48,2.80)*scale*ratio,alpha+.07*level)
  end
  for j=1,(if p.rich then 18 else 10) do
   local a=j*2.39996+t*3.5
   local h=(if vertical then ((j+t*5)%9)*.22 else .15+.24*sin(a)^2)*scale
   local c=pos+disk(a)*scale*(.66+(j%5)*.17)+V(0,h,0)
   sandChunk(p,"Grãos espiralados",c,V(.095,.11,.19)*scale,V(-sin(a),0,cos(a)),duneShade,alpha+.12,.20*sin(a))
  end
  return
 end
 local bands=if p.rich then 4 else 3
 local count=if p.rich then 12 else 8
 for level=1,bands do
  for i=1,count do
   local a=i*2*pi/count+t*(2.3+level*.27)+level*.55
   local radius=(.58+level*.29)*scale
   local y=scale*(if vertical then level*.65+.15*sin(a*2) else .13+level*.16+.16*sin(a*3))
   local center=pos+disk(a)*radius+V(0,y,0)
   local tangent=V(-sin(a),0,cos(a))
   sandChunk(p,"Fita de areia",center,V(.40,.22+.08*level,.86)*scale,tangent,
    if (level+i)%3==0 then earth elseif i%2==0 then duneLight else sand,alpha+.08*(level-1),.18*sin(a*2))
  end
 end
end
local function wave(p:Pool,x:Vector3,y:Vector3,q:number,scale:number,side:Vector3)
 if q<0 or q>1 then return end
 local d=y-x;local dir=if d.Magnitude>.001 then d.Unit else Vector3.zAxis
 local long=if p.rich then 9 else 7
 local spread=(.72+q*.58)*scale
 local height=(.42+sin(q*pi*.66)*1.78)*scale
 local center=x:Lerp(y,q)+V(0,height*.44,0)
 local curved=putMesh(p,"SandWave","Crista esculpida de areia",CFrame.lookAt(center,center-dir),V(3.12*spread,height,1.76*scale),.02)
 if curved then
  -- Malha única contínua, com trilhas e fragmentos separados; sem dezenas de peças no núcleo.
  putMesh(p,"SandWave","Espuma de areia",CFrame.lookAt(center-dir*.93*scale-V(0,height*.27,0),center-dir*1.93*scale-V(0,height*.27,0)),V(2.35*spread,height*.48,1.42*scale),.12)
  for j=1,(if p.rich then 22 else 12) do
   local a=j*2.4
   local at=center+side*(sin(a)*1.42*spread)-dir*(.30+(.064*j))*scale+V(0,-height*.44+.12+(.07+.12*sin(q*13+j))*scale,0)
   sandChunk(p,"Veio de areia",at,V(.115,.065,.42)*scale,dir,if j%2==0 then earth else duneLight,.33,a*.07)
  end
  return
 end
 for n=1,long do
  local i=n-(long+1)/2;local edge=math.abs(i)/((long-1)/2)
  local j=math.max(0,q-edge*.07)
  local crest=(.40+(1-edge*.63)*sin(j*pi*.66)*1.61)*scale
  local at=x:Lerp(y,j)+side*i*.37*spread
  -- Três superfícies angulares encaixadas: base, rampa e borda da crista.
  sandChunk(p,"Base da onda",at-dir*.52*scale+V(0,.20*scale,0),V(.73*spread,.40*scale,2.05*scale),dir,earth,.04,edge*.10)
  sandChunk(p,"Rampa de areia",at-dir*.20*scale+V(0,crest*.43,0),V(.66*spread,crest,1.43*scale),dir,sand,.02,sin(i)*.13)
  sandChunk(p,"Lâmina da crista",at+dir*.12*scale+V(0,crest*.83+.08*scale,0),V(.61*spread,crest*.51,.71*scale),dir,duneLight,.04,-i*.06)
  if n%2==0 then
   local grain=at+dir*.12*scale+V(0,crest+.37*sin(j*9+n)*scale,0)
   sandChunk(p,"Fragmentos da crista",grain,V(.13,.14,.32)*scale,dir,earth,.12,q*2+n)
  end
  if q>.15 then rod(p,"Sulco de areia",at-dir*.94*scale+V(0,.08,0),at-dir*1.83*scale+V(0,.09,0),.13*scale,duneLight,.48,true) end
 end
end
local function pane(p:Pool,x:Vector3,normal:Vector3,alpha:number)
 local c=CFrame.lookAt(x,x+normal)
 put(p,"Espelho",c,V(1.97,2.93,.09),ice,.60+.40*alpha)
 for _,sign in {-1,1} do
  put(p,"Borda",c*cf(sign*.99,0,0),V(.084,2.94,.15),blue,alpha)
  put(p,"Borda",c*cf(0,sign*1.45,0),V(2,.09,.15),ice,alpha)
  put(p,"Reflexo",c*cf(sign*.67,.65*sign,0)*rot(0,0,-.33),V(.064,1.12,.12),white,.45+.55*alpha)
 end
end
function E.guard(p:Pool,center:Vector3,dir:Vector3,t:number,visual:string?)
 if visual=="SasoriMarionnette" then FXWest143.guard(put,p,center,dir,t);return end
 if visual=="Hashirama" then FXDark143.guard(put,p,center,dir,t);return end
 if t<-.07 or t>.47 then return end
 local x=center+dir*.81
 if t<.17 then
  pane(p,x,dir,1-ramp(t,-.07,0))
  if t>0 then
   local c=CFrame.lookAt(x,x+dir)
   for i=1,7 do
    local v=V(cos(i*2.4),sin(i*2.4),0)
    local start=c:PointToWorldSpace(V(0,0,-.09))
    local mid=start+c:VectorToWorldSpace(v)*.37
    rod(p,"Trinca",start,mid,.038,ink,0,true)
    rod(p,"Trinca",mid,mid+c:VectorToWorldSpace(v)*.36+V(0,.13,0),.025,ink,0,true)
   end
  end
 else burst(p,x,(t-.17)/.30,ice,18) end
end
function E.ambient(p:Pool,r:F.Rig,t:number,lite:boolean)
 local key=r.key
 local grains=key=="GaaraFerido" or key=="GaaraBeast"
 if not grains and key~="NarutoKurama1" and key~="NarutoBaryon" then return end
 local s=r.scale;local bag=F.emitter(r,"Bag")
 local n=if lite then 5 else 10
 for j=1,n do
  local a=j*2.4+t*(1+j%3*.36)
  local f=(t*.52+j/n)%1
  local h=if key=="GaaraFerido" then .07+.11*f else .3+2.36*f
  local xyz=r.base:PointToWorldSpace((disk(a)*(.92+.12*sin(a))+V(0,h,0))*s)
  if key=="GaaraBeast" then xyz=bag:Lerp(xyz,ramp(f,0,.46)) end
  put(p,"Órbita ambiente",cf(xyz)*rot(a,j,a),V(.067,if grains then .085 else .19,.067)*s,
   if grains then sand elseif key=="NarutoBaryon" then rgb(255,59,24) else gold,.18+f^4*.8,false,grains)
 end
end
function E.entry(p:Pool,x:Vector3,t:number,restore:boolean)
 if t<0 or t>1.20 then return end
 local q=t/1.20;local c=if restore then violet else mint
 ring(p,x+V(0,.08+q*.17,0),.22+q*1.41,c,q)
 burst(p,x+V(0,q*1.38,0),q,c,9)
end
function E.draw(p:Pool,m:S.Move,s:S.Sample,r:F.Rig,t:number,targets:{Vector3})
 if FXWest143.draw(put,p,m,s,r,t,targets) or FXRock143.draw(put,p,m,s,r,t,targets) or FXSky143.draw(put,p,m,s,r,t,targets) or FXDark143.draw(put,p,m,s,r,t,targets) then return end
 local q=s.q;local k=m.key;local kind=m.kind
 local dt=t-m.plan.contact
 local src=m.src;local dst=targets[1] or m.dst+V(0,1.38,0)
 local hand=F.emitter(r,"RightHand")
 local arm=s.base.Position;local side=m.side
 local alpha=1-ramp(q,.02,.2)+ramp(dt,.01,.35)
 local function charge(left:boolean)
  local name=if left then "Left" else "Right"
  local shoulder=r.skeleton and r.skeleton.nodes[name.."UpperArm"]
  local start=if shoulder then shoulder.world:PointToWorldSpace(shoulder.pivot) else arm+V(0,1.5,0)
  local finish=F.emitter(r,name.."Hand")
  rod(p,"Chakra",start,finish,.39*r.scale,blue,.61+.39*alpha)
  for j=1,6 do
   local v=(j/6+t*1.6)%1
   put(p,"Fluxo",cf(start:Lerp(finish,v)+disk(j*2.4+t*8)*.19),Vector3.one*.104,ice,alpha,true)
  end
 end
 if kind=="support" then
  if k=="TsunadeGuerra" and q>.24 and dt<.38 then charge(false) end
  if q>.26 and dt<.45 then arc(p,hand,Vector3.yAxis,.48+.26*q,t*8,t*8+pi*1.8,mint,.21+ramp(dt,.10,.45),.087) end
  if q>.88 and dt<.55 then
   local x=hand:Lerp(dst,ramp(dt,0,.27))
   put(p,"Contato",cf(x),Vector3.one*(.26+.84*ramp(q,.84,1)),blue,.28+.72*alpha,true)
   if dt>=0 then burst(p,x,dt/.44,mint,22)
    ring(p,dst-V(0,.94,0),.32+dt*3.2,mint,ramp(dt,0,.51),.12) end
   if dt>=0 and dt<.4 then
    for i=1,6 do
     local a=i*pi/3+dt*4
     put(p,"Recuperação",cf(dst+disk(a)*.63+V(0,dt*4-.5,0)),V(.055,.23,.055),mint,dt/.4)
    end
   end
  end
 elseif kind=="transform" then
  local spread=.38+1.03*ramp(q,.04,1)
  sandVortex(p,src,spread,t*1.5,1-ramp(q,0,.42)+ramp(dt,.12,.53),true)
  if q>.50 and dt<.11 then
   for j=1,12 do
    local a=j*pi/6+t*2;local h=2.9*ramp(q,.48,1)
    sandChunk(p,"Monólito da transformação",src+disk(a)*(1.3+.8*q)+V(0,h*.5,0),V(.7,h,.83),disk(a),duneShade,.14+.4*(1-q),.08*sin(a))
   end
  end
  shock(p,src+V(0,1.25,0),dt,1.40,sand,"sand",m.dir)
 elseif kind=="banish" then
  local grip=ramp(q,.42,.84)
  for i=1,4 do
   local from=s.base:PointToWorldSpace(V((i%2-.5)*.79,1.23,-.3))
   for j=1,8 do
    local f=j/8
    local v=dst+disk(i*1.57+f*4)*.86+V(0,1.51*(f-.5)+.72*ramp(q,.76,1),0)
    local to=arm:Lerp(v,grip)*f+s.base.Position*(1-f)+V(0,1.25*(1-f),0)
    rod(p,"Laço",from,to,.118,if j%2==0 then violet else ice,1-ramp(q,.4,.56)+ramp(dt,0,.14))
    from=to
   end
  end
  if q>.15 and q<.45 then
   local vanish=ramp(q,.15,.45)
   arc(p,src+V(0,1.45,0),m.dir,.80+vanish*.55,t*9,t*9+pi*1.75,violet,vanish,.11)
   ring(p,src+V(0,.09,0),.37+1.31*vanish,rgb(255,72,48),vanish,.095)
  end
  if q>.66 and dt<.10 then
   arc(p,dst+V(0,.05,0),m.dir,.94+q*.27,-pi*.48,pi*.9,rgb(255,89,46),ramp(dt,0,.10),.09)
  end
  shock(p,dst,dt,1.22,violet,"energy",m.dir)
  burst(p,dst,dt/.56,violet,23)
 elseif k=="NarutoBase" then
  for _,sign in {-1,1} do
   local f=(q-.035)*4.4
   if f>=0 and f<1 then cloud(p,src+side*sign*r.scale*1.7+V(0,.38+1.46*f,0),.60+f*.32,t,f,true) end
   local exit=(q-.69)/.24
   if dt<=0 and exit>=0 and exit<1 then cloud(p,src+side*sign*r.scale*1.7+V(0,.40+1.30*exit,0),.65+exit*.42,t,exit,true) end
  end
  if q>.51 and dt<0 then
   arc(p,arm+V(0,1.15,0),m.dir,.62+.31*q,-pi*.7,pi*.78,ice,.22,.10)
   for i=1,7 do
    local v=arm+side*sin(i*2.4)*.57+V(0,.2+i*.28,0)
    rod(p,"Rastro de velocidade",v,v-m.dir*(.9+i*.30),.075,ice,.12)
    rod(p,"Núcleo do rastro",v,v-m.dir*(.7+i*.21),.027,white,.04)
   end
  end
 elseif k=="NarutoKurama1" then
  for _,at in {.24,.46,.68} do
   local f=(q-at)/.19
   if f>=0 and f<1 then
    local behind=S.stage(m,(at-.04)*m.plan.contact).base
    local shift=behind*r.base:Inverse()
    for _,part in r.model:GetChildren() do
     if part:IsA("BasePart") and part.Size.Magnitude>.42 and part:GetAttribute("HairMesh")~=true then put(p,"Eco",shift*part.CFrame,part.Size,gold,.5+f*.5) end
    end
    rod(p,"Passo",behind.Position+V(0,1,0),arm+V(0,1,0),.12,gold,f)
    burst(p,behind.Position+V(0,.6,0),f,gold,12)
    ring(p,behind.Position+V(0,.08,0),.35+1.15*f,gold,f,.12)
    arc(p,arm+V(0,1.29,0),m.dir,.94,0,pi*1.6,gold,f,.08)
   end
  end
  orb(p,hand,.49*ramp(q,.68,.96)*(1-ramp(dt,0,.18)),t,false)
  if q>.56 and dt<.16 then arc(p,hand,m.dir,.80*ramp(q,.56,.90),t*10,t*10+pi*1.7,ice,.18+ramp(dt,.0,.16),.085) end
 elseif k=="NarutoBaryon" then
  for i,at in m.plan.pulses do
   local v=src+side*(i-2)*1.21+V(0,if i==2 then 3.19 else 2.07,0)+m.dir*.5
   local f=ramp(q,at-.24,at)
   local x=v:Lerp(dst,f)+V(0,sin(pi*f)*.53,0)
   if f<1 then
    orb(p,x,.48*ramp(q,.01,.21),t+i,true)
    arc(p,x,m.dir,.55,t*8+i,t*8+i+pi*1.9,rgb(255,75,42),.15,.07)
    if f>0 then rod(p,"Esteira",x,x-m.dir*1.60,.24,violet,.10)
      rod(p,"Linha escura",x,x-m.dir*1.25,.13,ink,.14) end
   else shock(p,dst,t-at*m.plan.contact,.62,violet,"energy",m.dir) end
  end
 elseif k=="GaaraShippuden" then
  if q>.12 and dt<0 then wave(p,src,m.dst,ramp(q,.12,1),1.30,side) end
  if q<.32 then sandVortex(p,src,.56,t,1-ramp(q,0,.12)+ramp(q,.20,.32)) end
 elseif k=="GaaraFerido" then
  local up=ramp(q,.12,.66)
  local close=ramp(q,.70,.95)
  local n=if p.rich then 12 else 8
  for j=1,n do
   local a=j*2*pi/n;local dir=disk(a)
   local h=up*(2.72+.22*cos(a*3))
   local origin=m.dst+dir*(1.62-.60*close)
   local wall=origin+V(0,h*.49,0)
   -- Placas verticais angulares encaixadas, com frisos escuros de compressão.
   local size=V(.88,h,.70)
   if not putMesh(p,"SandWall","Parede esculpida da prisão",CFrame.lookAt(wall,wall+dir),size,ramp(dt,0,.12)) then
    sandChunk(p,"Parede da prisão",wall,size,-dir,if j%2==0 then sand else duneShade,ramp(dt,.0,.12),.06*sin(a))
   end
   if h>.2 then
    sandChunk(p,"Aresta da prisão",wall+dir*.17,V(.32,h*.98,.34),-dir,duneLight,ramp(dt,0,.12),.1)
    for level=1,2 do
     rod(p,"Friso de compressão",origin+V(0,h*level/3,0)+side*.18,origin+V(0,h*level/3+.03,0)-side*.18,.05,earth,ramp(dt,0,.12),true)
    end
   end
  end
  if q>.55 and dt<.12 then
   for j=1,8 do
    local a=j*pi/4
    sandChunk(p,"Tampa angular",m.dst+disk(a)*(.67-.30*close)+V(0,2.7+.20*close,0),V(.65,.43,1.1),-disk(a),duneLight,ramp(dt,.0,.12),0)
   end
  end
  if q<.82 then sandVortex(p,m.dst,.52,t*2,1-ramp(q,.07,.3)) end
 elseif k=="GaaraGuerra" then
  local sky=dst+V(0,3.35,0)
  sandVortex(p,sky,1.03*ramp(q,.04,.42),t*1.7,alpha)
  for i=1,15 do
   local at=.48+.038*(i-1)
   local f=(q-at+.20)/.20
   if f>=0 and f<1 then
    local from=sky+side*(i%7-3)*.53+V(0,.18*sin(i),0)
    local tip=from:Lerp(dst+side*(i%3-1)*.26,f*f)
    local v=(from-dst).Unit
    sandChunk(p,"Espinho de areia",tip+v*.36,V(.20,.30,.85),-v,if i%3==0 then earth else duneLight,0,.21*i)
    rod(p,"Risco da chuva",tip+v*.28,tip+v*1.08,.10,sand,.27,true)
   end
  end
 elseif k=="GaaraBeast" or k=="Shukaku" then
  if k=="GaaraBeast" then sandVortex(p,arm-V(0,.18,0),1.13,t*2,1-s.act.air) end
  if k=="Shukaku" and q<.45 then sandVortex(p,src,.96,t*2.1,1-ramp(q,0,.17)+ramp(q,.29,.45),true) end
  local full=p.limit;local startCount=p.n+p.meshN;local share=math.floor((full-startCount)/math.max(1,#targets))
  for i,target in ipairs(targets) do
   p.limit=if i==#targets then full else startCount+share*i
   for j,at in m.plan.pulses do
    local f=(q-at+.207)/.207
    if f>=0 and f<=1 and dt<.04 then
     local from=S.stage(m,(at-.207)*m.plan.contact).base.Position
     wave(p,from+V(0,.82,0),target-V(0,.31,0),f,if j==3 then 1.38 else .79,side)
    elseif f>1 then shock(p,target,t-at*m.plan.contact,if j==3 then 1.18 else .55,sand,"sand",m.dir) end
   end
  end
  p.limit=full
 elseif k:sub(1,4)=="Haku" then
  if k~="HakuClassico" then
   pane(p,src+m.dir+V(0,1.45,0),m.dir,alpha)
   for i=1,#m.plan.pulses do pane(p,S.portal(m,i,#m.plan.pulses)+V(0,1.45,0),m.dir,alpha+1-ramp(q,.26,.36)) end
  end
  if k~="HakuFerida" and dt<0 then
   for _,at in m.plan.pulses do
    local f=(q-at)/(if k=="HakuEdo" then .113 else .54)+1
    if f>=0 and f<1 then
     for i=-1,1 do
      local tip=hand:Lerp(dst,f)+side*i*(.088+.37*sin(f*pi))
      rod(p,"Agulha lançada",tip,tip+(hand-dst).Unit*1.02,.075,white,0)
      rod(p,"Rastro congelado",tip,tip+(hand-dst).Unit*1.62,.035,ice,.18)
     end
    end
   end
  end
 elseif k=="TsunadeGuerra" then
  charge(false);charge(true)
  shock(p,dst,t-.68*m.plan.contact,.65,ice,"rock",m.dir)
 elseif k=="TsunadeHokage" and dt>=0 then
  for j=1,9 do
   local a=j*2.4;local x=m.dst+V(0,.045,0)
   for i=1,3 do
    local y=x+disk(a+sin(i*7+j)*.51)*.64
    rod(p,"Fissura",x,y,.084,ink,ramp(dt,.17,.64),true);x=y
   end
  end
 end
 if kind=="attack" and dt>=0 and dt<.72 then
  local sandy=k:sub(1,5)=="Gaara" or k=="Shukaku"
  local cold=k:sub(1,4)=="Haku"
  local heavy=k:sub(1,7)=="Tsunade"
  local col=if sandy then sand elseif cold then ice elseif k=="NarutoBaryon" then rgb(252,74,65) elseif k=="NarutoKurama1" then gold else ice
  local style=if sandy then "sand" elseif cold then "ice" elseif heavy then "rock" else "energy"
  local full=p.limit;local startCount=p.n+p.meshN;local share=math.floor((full-startCount)/math.max(1,#targets))
  for i,target in ipairs(targets) do
   p.limit=if i==#targets then full else startCount+share*i
   if k~="Shukaku" and k~="GaaraBeast" then shock(p,target,dt,if heavy or k=="NarutoBaryon" then 1.18 else .92,col,style,m.dir) end
   if not sandy then burst(p,target,dt/.47,col,if p.rich then 24 else 12) end
  end
  p.limit=full
 end
end
return E
