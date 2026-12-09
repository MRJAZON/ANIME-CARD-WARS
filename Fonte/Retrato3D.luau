--!strict
local F=require(script.Parent.Figuras)
local E=require(script.Parent.EnquadramentoCamera)
local Anime=require(script.Parent.TropasAnime)
local R={}
function R.fit(rig:F.Rig, camera:Camera,size:Vector2)
 local a=rig.anime;if not a or not a.available then return end
 local front=Anime.front(a)
 local dir=CFrame.Angles(0,math.rad(12),0):VectorToWorldSpace(front)+Vector3.new(0,.055,0)
 local pts=E.corners(rig.model)
 if #pts==0 then return end
 -- Retrato de cabeça, torso e braços, não pernas; mantém todos os vértices superiores.
 local ground=a.base.Position.Y;local minY=ground+a.height*.37
 local cropped:{Vector3}={}
 for _,pt in ipairs(pts) do table.insert(cropped,Vector3.new(pt.X,math.max(minY,pt.Y),pt.Z)) end
 camera.FieldOfView=31
 camera.CFrame=E.fit(cropped,dir,size,31,{left=.04,right=.96,top=.035,bottom=.965},.93)
end
return R
