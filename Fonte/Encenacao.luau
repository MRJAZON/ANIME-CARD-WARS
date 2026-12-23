--!strict
-- Percurso amostrado em tempo absoluto, comum à partida e ao laboratório.
local M=require(script.Parent.Movimentos)
local C=require(script.Parent.Cinematica)
local Camera=require(script.Parent.CameraAtaque)
local G=require(script.Parent.Gestos)
local F=require(script.Parent.Figuras)
local V=Vector3.new
local cf=CFrame.new
local rot=CFrame.Angles
local sin,pi=math.sin,math.pi
local ramp=C.ramp
local S={}
export type Move={key:string,kind:string,plan:M.Timeline,src:Vector3,dst:Vector3,normal:Vector3,dir:Vector3,side:Vector3,short:boolean}
export type Sample={base:CFrame,alpha:number,act:G.Action,phase:string,q:number,returning:number,weight:number}
local function pulse(q:number,at:number,width:number):number
 return 1-C.smooth(math.abs(q-at)/width)
end
local function flat(v:Vector3,default:Vector3):Vector3
 local u=V(v.X,0,v.Z)
 return if u.Magnitude>.001 then u.Unit else default
end
local function facing(at:Vector3,dir:Vector3):CFrame
 return cf(at)*rot(0,math.atan2(dir.X,dir.Z),0)
end
function S.new(key:string,kind:string,src:Vector3,dst:Vector3,normal:Vector3,count:number,short:boolean):Move
 local dir=flat(dst-src,normal)
 local plan=M.plan(key,kind,count,short,key=="NarutoSage")
 return {key=key,kind=kind,src=src,dst=dst,normal=normal,dir=dir,side=V(dir.Z,0,-dir.X),plan=plan,short=short}
end
function S.portal(m:Move,index:number,total:number):Vector3
 return m.dst+m.dir*1.53+m.side*(index-(total+1)*.5)*1.76
end

-- v138: families individually authored. Approved poses bypass this map.
local AnimNaruto138=require(script.Parent.AnimNaruto138)
local AnimGaara138=require(script.Parent.AnimGaara138)
local AnimHaku138=require(script.Parent.AnimHaku138)
local AnimTsunade138=require(script.Parent.AnimTsunade138)
local AnimShukaku138=require(script.Parent.AnimShukaku138)
local AnimWest143=require(script.Parent.AnimWest143)
local AnimRock143=require(script.Parent.AnimRock143)
local AnimSky143=require(script.Parent.AnimSky143)
local AnimDark143=require(script.Parent.AnimDark143)
local novos:{[string]:{stage:(Move,Sample,number)->Sample}}={
 NarutoKurama1=AnimNaruto138,NarutoBaryon=AnimNaruto138,
 GaaraFerido=AnimGaara138,GaaraGuerra=AnimGaara138,GaaraBeast=AnimGaara138,
 HakuClassico=AnimHaku138,HakuFerida=AnimHaku138,HakuEdo=AnimHaku138,
 TsunadeSenju=AnimTsunade138,TsunadeHokage=AnimTsunade138,TsunadeGuerra=AnimTsunade138,
 Shukaku=AnimShukaku138,
 TeuchiIchiraku=AnimWest143,SasoriMarionnette=AnimWest143,KillerBeeShippuden=AnimWest143,
 JirayaClassico=AnimRock143,SasukeShippuden=AnimRock143,Tobi=AnimRock143,
 KonanShippuden=AnimSky143,KaguyaOtsutsuki=AnimSky143,ShikamaruShippuden=AnimSky143,
 Hashirama=AnimDark143,MadaraUchiha=AnimDark143,Orochimaru=AnimDark143,

}
function S.stage(m:Move,t:number):Sample
 local key,kind=m.key,m.kind
 local x,y=m.src,m.dst
 local plan=m.plan
 local q=math.clamp(t/plan.contact,0,1)
 local back=ramp(t,plan.release,plan.duration)
 local weight=ramp(t,0,plan.prepare+.14)*(1-back)
 local dir,side=m.dir,m.side
 local hit=pulse(q,1,.20)*(1-back)
 local other=0
 local pos=x;local tilt=0;local air=0;local squat=0;local reach=0;local opacity=0
 local angle=math.atan2(m.normal.X,m.normal.Z)
 local function turn(v:Vector3)
  local target=math.atan2(v.X,v.Z)
  angle+=math.atan2(sin(target-angle),math.cos(target-angle))*weight
 end
 local face=dir
 local distance=V(y.X-x.X,0,y.Z-x.Z).Magnitude
 local goal=x+dir*math.max(0,distance-1.08)
 local function leap(lift:number,start:number,finish:number)
  squat=pulse(q,start,.19)*(1-back)
  local flight=ramp(q,start,finish)
  air=sin(pi*flight)*(1-back)+sin(pi*back)*.55
  pos=x:Lerp(goal,flight*(1-back))+V(0,lift*air,0)
 end
 if m.short then
  pos=if key=="GaaraShippuden" then x else x+dir*.14*hit
 elseif kind=="support" then
  leap(math.min(2.6,.7+distance*.23),.23,.94)
  reach=ramp(q,.56,.97)*(1-back)
 elseif kind=="transform" then
  squat=ramp(q,.22,.82)*(1-back);opacity=ramp(q,.7,1)*(1-ramp(back,0,.4))
 elseif kind=="banish" then
  local hide=ramp(q,.15,.27)*(1-ramp(q,.32,.45))
  face=if q>.29 then -dir else dir
  pos=if q>.29 then (y+dir*1.29):Lerp(x,ramp(back,.32,.64)) else x
  opacity=math.max(hide,ramp(back,.18,.32)*(1-ramp(back,.64,.84)))
  reach=ramp(q,.5,.72)*(1-back)
 elseif key=="NarutoSage" then
  pos=Camera.travel(x,y,t)
  weight=ramp(t,C.prepare,C.open)*(1-ramp(t,C.impactEnd,C.recover))
 elseif key=="NarutoBase" then
  -- v137: clone-assisted launch, a true arcing flight, hit-stop, landing
  -- at the target and spring back home. No linear sliding on the floor.
  local launch,land,retreat=.54,2.035,2.13
  if t<launch then
   pos=x;squat=ramp(t,.05,.34)*(1-ramp(t,.43,launch))
  elseif t<plan.contact then
   local u=math.clamp((t-launch)/(plan.contact-launch),0,1)
   local travel=C.smooth(u)
   air=sin(pi*u)
   pos=x:Lerp(goal,travel)+V(0,1.72*air+.20*travel,0)+side*(.34*sin(pi*u)*sin(pi*u))
  elseif t<plan.release then
   pos=goal+V(0,.20,0)
  elseif t<land then
   pos=goal+V(0,.20*(1-ramp(t,plan.release,land)),0)
  elseif t<retreat then pos=goal
  else
   local u=math.clamp((t-retreat)/(plan.duration-retreat),0,1)
   air=sin(pi*u)
   pos=goal:Lerp(x,C.smooth(u))+V(0,.72*air,0)
  end
  reach=ramp(t,1.47,plan.contact)*(1-ramp(t,plan.release,land))
 elseif key=="NarutoKurama1" then
  local step=0
  for _,at in ipairs({.24,.46,.68}) do
   if q>=at then step+=1 end
   opacity=math.max(opacity,pulse(q,at,.06))
  end
  local progress=step*.30+.10*ramp(q,.78,1)
  pos=x:Lerp(goal,progress*(1-back))
  reach=ramp(q,.77,.97)*(1-back)
 elseif key=="GaaraBeast" then
  local start=ramp(q,.20,.46)
  local orbit=ramp(q,.45,.96)*2*pi
  local radius=math.clamp(distance*.49,1.52,2.78)
  local circling=y-dir*(math.cos(orbit)*radius)+side*(sin(orbit)*radius)
  air=ramp(q,.04,.28)*(1-ramp(back,.51,1))
  pos=x:Lerp(circling,start*(1-back))+V(0,2.05*air,0)
  face=flat(y-pos,dir)
  if start>0 and back<.1 then angle=math.atan2(dir.X,dir.Z)-orbit end
 elseif key=="Shukaku" then
  squat=pulse(q,.16,.16);air=ramp(q,.19,.45)*(1-ramp(back,.04,.82))
  pos=x+V(0,air*3.08,0)+dir*(air*.42)
 elseif key=="HakuFerida" or key=="HakuEdo" then
  local count=#plan.pulses
  pos=x+dir*ramp(q,.06,.27)
  opacity=ramp(q,.16,.29)
  hit=0
  for i,at in ipairs(plan.pulses) do
   local approach=if count==1 then .42 else at-.19
   local endAt=if i==count then 1.23 else at+.029
   if q>=approach and q<endAt then
    local door=S.portal(m,i,count)
    face=flat(y-door,-dir)
    pos=door+face*(ramp(q,approach,at)*.62)
    hit=pulse(q,at,.099)*(1-back)
    opacity=1-ramp(q,approach,approach+.038)*(1-ramp(q,at,endAt))
    if count==1 then reach=hit end
    break
   end
  end
  if back>0 then
   opacity=math.max(opacity,ramp(back,0,.26))*(1-ramp(back,.54,.88))
   if back>.4 then pos=x;face=dir end
  end
 elseif key=="TsunadeHokage" then
  leap(3.32,.23,1)
  tilt=-.34*air+.24*hit
 elseif key=="TsunadeGuerra" then
  leap(1.81,.22,.67)
  hit=pulse(q,.68,.133);other=pulse(q,1,.153)*(1-back)
  reach=math.max(hit,other)
  pos+=dir*.14*reach+side*((hit-other)*.17)
 elseif key=="GaaraGuerra" then
  hit=pulse(q,.68,.32)*(1-back)
 elseif key=="HakuClassico" then
  hit=pulse(q,.49,.18)
 elseif key=="GaaraFerido" or key=="GaaraShippuden" or key=="NarutoBaryon" then
  hit=math.max(hit,pulse(q,.49,.23))
 else
  pos=x:Lerp(goal,ramp(q,.28,.95)*(1-back))
  reach=hit
 end
 -- Gaara mantém a base plantada; mira pelo quadril, tórax e ombro.
 if key=="NarutoBase" and kind=="attack" and not m.short then
  local targetAngle=math.atan2(dir.X,dir.Z)
  local turnIn=ramp(t,.54,.76)*(1-ramp(t,2.20,2.65))
  angle+=math.atan2(sin(targetAngle-angle),math.cos(targetAngle-angle))*turnIn
 elseif key~="GaaraShippuden" then turn(face) end
 local target=y+V(0,1.38,0)
 local action:G.Action={key=key,kind=kind,t=t,weight=weight,returning=back,strike=hit,other=other,air=air,squat=squat,goal=target,reach=reach,progress=q,reduced=m.short}
 local phase=M.sample(plan,t)
 local sample:Sample={base=cf(pos)*rot(0,angle,0)*rot(tilt,0,0),alpha=opacity,act=action,phase=phase,q=q,returning=back,weight=weight}
 local family=novos[key]
 if family and not m.short then return family.stage(m,sample,t) end
 return sample
end
-- Contexto exclusivamente visual da revisão v136. A entrada, morte e
-- retorno já têm percurso/fade; Gaara recebe também pose corporal por idade.
function S.lifecycle(key:string?,kind:string,t:number,reduced:boolean):G.Action?
 if key==nil or (key~="GaaraShippuden" and key~="NarutoBase" and not novos[key]) or reduced or t<0 then return nil end
 return {key=key,kind=kind,t=t,weight=0,returning=0,strike=0,other=0,air=0,squat=0,reach=0,reduced=reduced}
end
function S.hurt(t:number,strength:number,die:boolean,banish:boolean,reduced:boolean):(number,number,number,number)
 local knock=sin(pi*math.clamp(t/.43,0,1))*math.clamp(strength,.25,1.32)
 local death=if die then ramp(t,.12,.78) else 0
 local flight=if banish then ramp(t,0,.76) else 0
 local dist=if reduced then .06*knock else knock*.80+flight*6.25
 local dy=if reduced then 0 else 3.05*sin(pi*flight)-.12*knock-.59*death
 return knock,death,dist,dy
end
function S.fade(model:Model,value:number)
 local old=tonumber(model:GetAttribute("AnimeFade")) or 0
 value=math.clamp(value,0,1)
 if value==old then return end
 model:SetAttribute("AnimeFade",value)
 for _,part in ipairs(model:GetDescendants()) do
  if part:IsA("BasePart") then part.LocalTransparencyModifier=value
  elseif part:IsA("Highlight") then part.OutlineTransparency=value end
 end
end
export type Copies={F.Rig}
function S.twins(parent:Instance,id:string,scale:number,training:boolean):Copies
 local result:Copies={}
 for i=1,2 do
  local rig=if training then F.training(parent,0) else F.make(parent,id,scale,false)
  rig.model.Name="Duplo visual "..i;rig.model:SetAttribute("Auxiliar",true)
  for _,part in rig.model:GetDescendants() do
   if part:IsA("BasePart") then part.CanQuery=false;part.CanTouch=false;part.CanCollide=false end
  end
  table.insert(result,rig)
 end
 return result
end
function S.lift(m:Move,s:Sample,copies:Copies,clock:number)
 local q=s.q
 for i,rig in ipairs(copies) do
  local sign=if i==1 then 1 else -1
  local lift=table.clone(s.act);lift.kind="lift";lift.weight=ramp(q,.27,.53)*(1-ramp(q,.68,.85));lift.squat=pulse(q,.25,.19);lift.reach=ramp(q,.24,.4)*(1-ramp(q,.58,.72))
  if m.key=="NarutoBase" then
   lift.weight=ramp(lift.t,.14,.39)*(1-ramp(lift.t,.58,.75))
   lift.squat=pulse(lift.t,.37,.20)
   lift.reach=ramp(lift.t,.23,.42)*(1-ramp(lift.t,.54,.68))
  end
  local grip=s.base.Position+m.side*sign*.30*rig.scale+V(0,rig.scale*.84,0)
  lift.goal=grip;lift.goalLeft=grip+m.dir*.22*rig.scale;lift.goalRight=grip-m.dir*.22*rig.scale
  local distance=if m.key=="NarutoBase" then 1.18*rig.scale else (1.70-.28*pulse(q,.45,.26))*rig.scale
  F.pose(rig,facing(m.src+m.side*distance*sign,-m.side*sign),clock+i*.51,0,0,0,nil,lift)
  S.fade(rig.model,math.max(1-ramp(q,.08,.19),ramp(q,.69,.91)))
 end
end
return S
