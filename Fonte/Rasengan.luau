--!strict
-- Chakra em camadas, filamentos tridimensionais e onda de impacto; nenhum dano local.
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local Cine=require(script.Parent.Cinematica)
local V=Vector3.new
local density=if game:GetService("UserInputService").TouchEnabled then .48 else 1
local rgb=Color3.fromRGB
local R={}
export type Effect={model:Model,core:Part,inner:Part,orbits:{Part},filaments:{Part},emitter:ParticleEmitter,radius:number}
local function ball(parent:Instance,name:string,color:Color3,size:number):Part
 local p=Instance.new("Part");p.Name=name;p.Shape=Enum.PartType.Ball;p.Size=V(size,size,size);p.Color=color;p.Material=Enum.Material.Neon
 p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false;p:SetAttribute("Auxiliar",true);p.Parent=parent;return p
end
local function segment(parent:Instance,name:string,color:Color3):Part
 local p=ball(parent,name,color,.025);p.Shape=Enum.PartType.Block;return p
end
local function line(p:Part,a:Vector3,b:Vector3,width:number)
 local d=(b-a).Magnitude
 if d<.001 then p.Transparency=1;return end
 p.Size=V(width,width,d);p.CFrame=CFrame.lookAt((a+b)*.5,b)
end
function R.create(parent:Instance,pos:Vector3,height:number?):Effect
 local m=Instance.new("Model");m.Name="Rasengan";m.Parent=parent
 local core=ball(m,"Chakra",rgb(40,145,248),.025);core.Position=pos;core.Transparency=1
 local inner=ball(m,"Núcleo",rgb(218,249,255),.025);inner.Position=pos;inner.Transparency=1
 local orbits:{Part}={};for i=1,12 do local p=ball(m,"Fluxo",if i%2==0 then rgb(128,222,255) else rgb(239,250,255),.045);p.Position=pos;p.Transparency=1;table.insert(orbits,p) end
 local filaments:{Part}={};for i=1,36 do local p=segment(m,"Filamento",if i%3==0 then rgb(110,205,255) else rgb(220,250,255));p.Transparency=1;table.insert(filaments,p) end
 local a=Instance.new("Attachment");a.Parent=core
 local e=Instance.new("ParticleEmitter");e.Color=ColorSequence.new(rgb(65,165,255),rgb(239,250,255));e.Rate=12*density*math.clamp(Cine.intensity,0,1);e.Lifetime=NumberRange.new(.16,.35);e.Speed=NumberRange.new(.2,.8);e.SpreadAngle=Vector2.new(180,180);e.LightEmission=.5;e.Size=NumberSequence.new(.06,0);e.Enabled=false;e.Parent=a
 return {model=m,core=core,inner=inner,orbits=orbits,filaments=filaments,emitter=e,radius=(height or 2.6)*.15}
end
function R.update(f:Effect,pos:Vector3,age:number)
 if not f.model.Parent then return end
 local strength=Cine.sample(age).charge;local radius=math.max(.012,f.radius*strength)
 f.core.Size=V(2,2,2)*radius;f.inner.Size=V(.9,.9,.9)*radius;f.core.Position=pos;f.inner.Position=pos
 f.core.Transparency=1-.68*strength;f.inner.Transparency=1-.94*strength
 f.emitter.Enabled=strength>.08 and age<Cine.impact
 for i,p in ipairs(f.orbits) do
  local angle=age*13+i*math.pi/6;local axis=CFrame.Angles(i%3*.8,0,i%2*.9)
  -- Durante a formação, pontos externos convergem para o centro.
  local dist=radius*1.24+(1-strength)*f.radius*.65
  p.Position=pos+axis:VectorToWorldSpace(V(math.cos(angle)*dist,0,math.sin(angle)*dist));p.Transparency=1-strength*.9;p.Size=V(.05,.05,.05)*math.max(.2,strength)
 end
 for i,p in ipairs(f.filaments) do
  local band=math.floor((i-1)/12);local step=(i-1)%12;local a=age*(if band==1 then -8 else 11)+step*.24
  local axis=CFrame.Angles(band*.85,age*.85,band*.7)
  local function point(theta:number):Vector3 return pos+axis:VectorToWorldSpace(V(math.cos(theta),.15*math.sin(theta*2),math.sin(theta))*radius*1.03) end
  line(p,point(a),point(a+.23),math.max(.012,radius*.065));p.Transparency=1-strength*.85
 end
end
function R.impact(parent:Instance,pos:Vector3)
 local m=Instance.new("Model");m.Name="Onda de chakra";m.Parent=parent
 local p=ball(m,"Impacto Rasengan",rgb(90,181,255),.45);p.Position=pos;p.Transparency=.40
 local e=Instance.new("ParticleEmitter");e.Rate=0;e.Color=ColorSequence.new(rgb(70,155,255),rgb(245,252,255));e.Lifetime=NumberRange.new(.25,.60);e.Speed=NumberRange.new(3,7);e.SpreadAngle=Vector2.new(180,180);e.LightEmission=.65;e.Size=NumberSequence.new(.18,0);e.Parent=p;e:Emit(math.floor(30*density*math.clamp(Cine.intensity,0,1)))
 Tween:Create(p,TweenInfo.new(.38,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=V(2.3,2.3,2.3),Transparency=1}):Play()
 for i=1,20 do
  local q=segment(m,"Onda",rgb(150,230,255));local a=i*math.pi*2/20;local direction=V(math.cos(a),.06,math.sin(a));local start=pos+direction*.4
  q.CFrame=CFrame.lookAt(start,start+direction);q.Size=V(.035,.035,.22);q.Transparency=.1
  Tween:Create(q,TweenInfo.new(.46,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=pos+direction*2.4,Transparency=1,Size=V(.02,.02,.65)}):Play()
 end
 Debris:AddItem(m,.70)
end
function R.destroy(f:Effect?) if f then f.model:Destroy() end end
return R
