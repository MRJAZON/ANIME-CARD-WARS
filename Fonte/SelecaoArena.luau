--!strict
-- Seleção geométrica pura. Um raio de tela deve apontar para uma casa ou
-- uma tropa existente; decoração e objetos sem contrato não são selecionáveis.
local B={}
export type Box={at:CFrame,size:Vector3}
export type Candidate={pad:BasePart,model:Model?,sword:Model?}
function B.box(origin:Vector3,direction:Vector3,at:CFrame,size:Vector3,limit:number):number?
 local start=at:PointToObjectSpace(origin)
 local d=at:VectorToObjectSpace(direction)
 local h=size*.5
 local a,c=0,limit
 local p,v,e={start.X,start.Y,start.Z},{d.X,d.Y,d.Z},{h.X,h.Y,h.Z}
 for i=1,3 do
  if math.abs(v[i])<1e-7 then
   if math.abs(p[i])>e[i] then return nil end
  else
   local lo=(-e[i]-p[i])/v[i];local hi=(e[i]-p[i])/v[i]
   a=math.max(a,math.min(lo,hi));c=math.min(c,math.max(lo,hi))
   if a>c then return nil end
  end
 end
 return a
end
function B.ring(origin:Vector3,dir:Vector3,center:Vector3,radius:number,limit:number):number?
 if math.abs(dir.Y)<1e-7 then return nil end
 local t=(center.Y-origin.Y)/dir.Y
 if t<0 or t>limit then return nil end
 local p=origin+dir*t-center
 return if p.X*p.X+p.Z*p.Z<=radius*radius then t else nil
end
function B.visible(part:BasePart):boolean
 return part.Transparency<.95 and part.LocalTransparencyModifier<.95 and part:GetAttribute("Auxiliar")~=true and part.Name~="HumanoidRootPart"
end
-- Intersect only visible geometry. CanQuery can be false for imported hair,
-- model replacements and mesh wrappers; it must not invalidate selection.
function B.parts(model:Model,origin:Vector3,dir:Vector3,maxDistance:number,nonQueryableOnly:boolean?):number?
 local nearest=maxDistance;local found=false
 for _,p in model:GetDescendants() do
  if p:IsA("BasePart") and B.visible(p) and (not nonQueryableOnly or not p.CanQuery) then
   local t=B.box(origin,dir,p.CFrame,p.Size,nearest)
   if t and t<nearest then nearest=t;found=true end
  end
 end
 return if found then nearest else nil
end
return B
