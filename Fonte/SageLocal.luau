--!strict
-- Opcional. Cria uma única matriz de 12 MeshParts no cliente. As cartas clonam o mesmo conteúdo.
-- O modelo do lugar sempre tem prioridade. Não há upload nem dependência de ID de conta.
local data=require(script.Parent.SageDados)
local service=game:GetService("AssetService")
local L={}
type Record={nome:string,junta:string,centro:{number},n:number,dados:string}
local decode:{[number]:number}={}
local alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
for i=1,#alphabet do decode[string.byte(alphabet,i)]=i-1 end
local function bytes(s:string):buffer
 local n=#s*3/4-(if s:sub(-2)=="==" then 2 elseif s:sub(-1)=="=" then 1 else 0)
 local buf=buffer.create(n)
 for j=1,#s,4 do
  local a,b,c,d=string.byte(s,j,j+3)
  local z=decode[a]*262144+decode[b]*4096+(decode[c] or 0)*64+(decode[d] or 0)
  local k=(j-1)*.75
  for shift=0,2 do
   if k+shift<n then buffer.writeu8(buf,k+shift,bit32.extract(z,16-shift*8,8)) end
  end
 end
 return buf
end
function L.geometry(record:Record):({Vector3},buffer)
 local buf=bytes(record.dados)
 local points:{Vector3}={}
 for k=0,record.n-1 do
  local at=k*6
  points[k+1]=Vector3.new(buffer.readi16(buf,at),buffer.readi16(buf,at+2),buffer.readi16(buf,at+4))/8192
 end
 return points,buf
end
local function build(mesh:EditableMesh,r:Record):MeshPart
 local points,buf=L.geometry(r)
 local vertices:{number}={};local colors:{[number]:number}={}
 for i,p in ipairs(points) do vertices[i]=mesh:AddVertex(p) end
 for k=r.n*6,buffer.len(buf)-1,7 do
  local a,b,c=buffer.readu16(buf,k)+1,buffer.readu16(buf,k+2)+1,buffer.readu16(buf,k+4)+1
  local index=buffer.readu8(buf,k+6)
  local face=mesh:AddTriangle(vertices[a],vertices[b],vertices[c])
  if not colors[index] then colors[index]=mesh:AddColor(Color3.fromHex(data.cores:sub(6*index+1,6*index+6)),1) end
  local id=colors[index]
  local normal=mesh:AddNormal((points[b]-points[a]):Cross(points[c]-points[a]).Unit)
  mesh:SetFaceColors(face,{id,id,id});mesh:SetFaceNormals(face,{normal,normal,normal})
 end
 mesh:RemoveUnused()
 local part=service:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
 part.Name=r.nome;part.Color=Color3.new(1,1,1);part.Material=Enum.Material.SmoothPlastic
 part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false
 part.CFrame=CFrame.new(r.centro[1],r.centro[2],r.centro[3]);part:SetAttribute("AnimeJoint",r.junta)
 return part
end
local held:{EditableMesh}={}
local model:Model?=nil
local state="não iniciado"
function L.status():string return state end
function L.get():Model? return model end
function L.load()
 if state~="não iniciado" then return end
 state="carregando"
 local m=Instance.new("Model");m.Name="Naruto_Sage_R6";m.WorldPivot=CFrame.identity
 m:SetAttribute("AnimeYawDegrees",0);m:SetAttribute("AnimeCapeClearance",true)
 local ok,why=pcall(function()
  for _,record in ipairs(data.partes) do
   local mesh=assert(service:CreateEditableMesh(),"orçamento de malhas esgotado")
   table.insert(held,mesh)
   local part=build(mesh,record);part.Parent=m
  end
 end)
 if ok then model=m;state="malha local";return end
 m:Destroy()
 for _,mesh in ipairs(held) do mesh:Destroy() end
 table.clear(held)
 state="falha ao carregar malha local"
 warn("[ANIME] NarutoSage: importe Naruto_Sage_R6_Studio.glb em ReplicatedStorage/Assets/Troops/NarutoSage/Model/Naruto_Sage_R6. "..tostring(why))
end
return L
