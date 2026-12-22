--!strict
local E=require(script.Parent.EnquadramentoCamera)
local S=require(script.Parent.Encenacao)
local C=require(script.Parent.Cinematica)
local D={}
local V=Vector3.new
local ramp=C.ramp
function D.frame(m:S.Move,s:S.Sample,targets:{Vector3},t:number,viewport:Vector2,normal:CFrame,studio:boolean):(CFrame,Vector3,number)
 local k=m.key;local p=m.plan;local q=s.q;local back=s.returning
 local weight=ramp(t,0,p.prepare)*(1-ramp(back,.30,1))
 local punch=0
 local shake=0
 for i,at in ipairs(p.pulses) do
  local ago=t-at*p.contact
  if ago>=-.030 and ago<.24 then
   local force=(if i==#p.pulses then 1 else .52)*ramp(ago,-.03,.01)*(1-ramp(ago,.025,.24))
   punch=math.max(punch,force)
   shake+=math.sin(ago*45)*.19*force
  end
 end
 local fov=42-weight*(1.54+1.15*ramp(q,.77,1)*(1-back))-2.1*punch*weight
 local points:{Vector3}={}
 local function box(x:Vector3,w:number,b:number,h:number)
  for _,u in {-w,w} do
   for _,v in {-w,w} do
    table.insert(points,x+V(u,b,v));table.insert(points,x+V(u,h,v))
   end
  end
 end
 local aerial=k=="GaaraBeast" or k=="Shukaku" or k=="TsunadeHokage" or k=="GaaraGuerra"
 local portal=k=="HakuFerida" or k=="HakuEdo" or m.kind=="banish"
 local ranged=k=="NarutoBaryon" or k:sub(1,5)=="Gaara" or k=="HakuClassico"
 local track=if m.kind=="transform" then 0 else ramp(q,.11,if portal then .36 else .49)
 local pos=s.base.Position
 if portal or k=="NarutoKurama1" then
  pos=m.src:Lerp(m.dst,ramp(q,.18,if portal then .53 else .86)*(1-back))
 elseif k=="GaaraBeast" and m.kind=="attack" then
  pos=m.src:Lerp(m.dst,ramp(q,.2,.49)*(1-back))+V(0,s.act.air*1.48,0)+m.side*(pos-m.dst):Dot(m.side)*.14*s.act.air
 end
 if ranged and m.kind=="attack" and k~="GaaraBeast" then pos=pos:Lerp(m.dst,.79*ramp(q,.56,1)*(1-back)) end
 local width=if k=="NarutoBase" then 2.68-1.25*ramp(q,.48,.84) elseif k=="GaaraBeast" then 3.6 elseif k:sub(1,5)=="Gaara" or k=="Shukaku" then 2.68 else 1.94
 box(pos,width,-.2,if k=="Shukaku" then 4.32 else 3.98)
 for _,dest in ipairs(targets) do
  box((pos+V(0,1.4,0)):Lerp(dest,track),if portal then 2.96 elseif k:sub(1,5)=="Gaara" or k=="Shukaku" then 2.70 else 1.94,-1.66,if k=="GaaraGuerra" then 4.78 else 2.88)
 end
 local side=if m.side:Dot(normal.ZVector)<-.01 then -m.side else m.side
 local ray=(side+V(0,if aerial then .53 else .31,0)+m.dir*(.64-.48*track+.14*math.sin(q*math.pi))).Unit
 local area=if studio then {left=.24,right=.77,top=.11,bottom=.88} else {left=.14,right=.91,top=.18,bottom=.71}
 local shot,center=E.fitEdges(points,ray,viewport,fov,area,.91)
 return normal:Lerp(shot,weight)*CFrame.new(shake,shake*.46,0),center,fov
end
return D
