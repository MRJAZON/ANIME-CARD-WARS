--!strict
-- Ferramentas puramente visuais: tempo absoluto, poses, IK e apoio. Não depende
-- de Gestos/Encenacao; as famílias compartilham o contrato sem ciclo de require.
local Rig=require(script.Parent.RigTropa)
local M=require(script.Parent.Movimentos)
local C=require(script.Parent.Cinematica)
local A={}
local V=Vector3.new
local cf=CFrame.new
export type Action={key:string,kind:string,t:number,weight:number,returning:number,strike:number,other:number,air:number,squat:number,goal:Vector3?,reach:number,progress:number?,goalLeft:Vector3?,goalRight:Vector3?,reduced:boolean?}
export type Move={key:string,kind:string,plan:M.Timeline,src:Vector3,dst:Vector3,normal:Vector3,dir:Vector3,side:Vector3,short:boolean}
export type Sample={base:CFrame,alpha:number,act:Action,phase:string,q:number,returning:number,weight:number}
export type Track={{number}}
function A.track(keys:Track,t:number):{number}
 local last=#keys
 local i=1
 while i<last-1 and t>keys[i+1][1] do i+=1 end
 local left,right=keys[i],keys[i+1]
 local d=right[1]-left[1]
 local u=math.clamp((t-left[1])/d,0,1)
 local u2,u3=u*u,u*u*u
 local out:{number}={}
 local function slope(j:number,c:number):number
  if j<=1 or j>=last then return 0 end
  local before,now,after=keys[j-1],keys[j],keys[j+1]
  local h1,h2=now[1]-before[1],after[1]-now[1]
  local v1,v2=(now[c]-before[c])/h1,(after[c]-now[c])/h2
  if v1*v2<=0 then return 0 end
  local w1,w2=2*h2+h1,h2+2*h1
  return (w1+w2)/(w1/v1+w2/v2)
 end
 for c=2,#left do
  out[c-1]=(2*u3-3*u2+1)*left[c]+(u3-2*u2+u)*d*slope(i,c)+(-2*u3+3*u2)*right[c]+(u3-u2)*d*slope(i+1,c)
 end
 return out
end
function A.ramp(t:number,a:number,b:number):number return C.ramp(t,a,b) end
function A.pulse(t:number,at:number,width:number):number return 1-C.smooth(math.abs(t-at)/width) end
function A.angles(x:number,y:number,z:number):CFrame return CFrame.Angles(math.rad(x),math.rad(y),math.rad(z)) end
function A.facing(pos:Vector3,dir:Vector3):CFrame return cf(pos)*CFrame.Angles(0,math.atan2(dir.X,dir.Z),0) end
function A.align(from:Vector3,to:Vector3):CFrame
 if from.Magnitude<1e-6 or to.Magnitude<1e-6 then return cf() end
 local u,v=from.Unit,to.Unit
 local dot=math.clamp(u:Dot(v),-1,1)
 local cross=u:Cross(v)
 if cross.Magnitude>1e-6 then return CFrame.fromAxisAngle(cross.Unit,math.acos(dot)) end
 if dot>0 then return cf() end
 local axis=u:Cross(if math.abs(u.X)<.9 then V(1,0,0) else V(0,0,1))
 return CFrame.fromAxisAngle(axis.Unit,math.pi)
end
-- Resolve a cadeia de duas pernas por comprimentos reais. O alvo opcional
-- é o tornozelo em coordenadas do repouso, útil para passada deliberada.
function A.plant(r:Rig.Rig,side:string,root:CFrame,targetAnkle:Vector3?):Rig.Pose
 local p:Rig.Pose={}
 local upper,lower,foot=r.nodes[side.."UpperLeg"],r.nodes[side.."LowerLeg"],r.nodes[side.."Foot"]
 if not upper or not lower or not foot then return p end
 local hip,knee,ankle=upper.pivot,lower.pivot,foot.pivot
 local u,l=knee-hip,ankle-knee
 local len1,len2=u.Magnitude,l.Magnitude
 local delta=root:PointToObjectSpace(targetAnkle or ankle)-hip
 if math.min(len1,len2,delta.Magnitude)<1e-5 then return p end
 local axis=delta.Unit
 local d=math.clamp(delta.Magnitude,math.abs(len1-len2)+1e-6,len1+len2)
 local along=(len1*len1-len2*len2+d*d)/(2*d)
 local depth=math.sqrt(math.max(0,len1*len1-along*along))
 local forward=root:VectorToObjectSpace(V(0,0,1))
 local pole=forward-axis*forward:Dot(axis)
 if pole.Magnitude<1e-5 then pole=V(1,0,0)-axis*axis.X end
 local newKnee=hip+axis*along+pole.Unit*depth
 local reached=hip+axis*d
 local hipRot=A.align(u,newKnee-hip)
 local kneeRot=A.align(l,hipRot:VectorToObjectSpace(reached-newKnee))
 p[upper.name]=hipRot;p[lower.name]=kneeRot
 p[foot.name]=(hipRot*kneeRot):Inverse()*root.Rotation:Inverse()
 return p
end
function A.leg(r:Rig.Rig,p:Rig.Pose,side:string,root:CFrame,upper:CFrame,lower:CFrame,foot:CFrame,flight:number,targetAnkle:Vector3?)
 local planted=A.plant(r,side,root,targetAnkle)
 local u,k,f=side.."UpperLeg",side.."LowerLeg",side.."Foot"
 p[u]=(planted[u] or cf()):Lerp(upper,math.clamp(flight,0,1))
 p[k]=(planted[k] or cf()):Lerp(lower,math.clamp(flight,0,1))
 p[f]=(planted[f] or cf()):Lerp(foot,math.clamp(flight,0,1))
end
-- Corrige apenas penetração no piso pelas solas; não desloca horizontalmente.
function A.apply(r:Rig.Rig,base:CFrame,p:Rig.Pose,ground:number?)
 Rig.apply(r,base,p)
 if ground==nil then return end
 local minY=math.huge
 for _,side in {"Right","Left"} do
  local node=r.nodes[side.."Foot"]
  if node then for _,item in node.items do
   local c=item.part.CFrame;local half=item.part.Size*.5
   local y=c.Position.Y-(math.abs(c.RightVector.Y)*half.X+math.abs(c.UpVector.Y)*half.Y+math.abs(c.LookVector.Y)*half.Z)
   minY=math.min(minY,y)
  end end
 end
 if minY<ground-.001 then Rig.apply(r,base+V(0,ground-minY,0),p) end
end
function A.ground(act:Action?):number?
 return if act and act.goal then act.goal.Y-1.38 else nil
end
function A.bodyRoot(r:Rig.Rig,offset:Vector3,turn:CFrame):CFrame
 local right,left=r.nodes.RightUpperLeg,r.nodes.LeftUpperLeg
 local pivot=if right and left then (right.pivot+left.pivot)*.5 else V(0,r.height*.34,0)
 return cf(offset)*cf(pivot)*turn*cf(-pivot)
end
return A
