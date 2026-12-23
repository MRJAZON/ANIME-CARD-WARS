-- Importação do v143.3: localiza pelo nome das malhas e organiza o conjunto.
-- Inserido pelo empacotador ANTES de modificar as fontes.
local function stageHair1433()
 local rs=game:GetService("ReplicatedStorage")
 local world=game:GetService("Workspace")
 local keys={"KillerBeeShippuden","JirayaClassico","KaguyaOtsutsuki","SasukeShippuden","KonanShippuden","ShikamaruShippuden","Hashirama","MadaraUchiha","Orochimaru"}
 local nodes={"ACW1433_Origin","ACW1433_Front","ACW1433_Up","ACW1433_Right"}
 for _,k in ipairs(keys) do table.insert(nodes,"ACW1433_Hair_"..k) end
 local function norm(s) return (string.lower(s):gsub("[^%w]","")) end
 local function matches(actual,name)
  local a,w=norm(actual),norm(name)
  return a==w or a==w.."mesh" or a==w.."node" or a==w.."nodemesh" or a==w.."001" or a==w.."mesh001" or a==w.."node001"
 end
 local function collect(root)
  local found,duplicate={},{}
  for _,p in ipairs(root:GetDescendants()) do
   if not p:IsA("BasePart") then continue end
   for _,n in ipairs(nodes) do
    if matches(p.Name,n) or (p.Parent and p.Parent:IsA("Model") and matches(p.Parent.Name,n)) then
     if found[n] and found[n]~=p then duplicate[n]=true else found[n]=p end
     break
    end
   end
  end
  local missing={}
  for _,k in ipairs(keys) do
   local n="ACW1433_Hair_"..k
   if not found[n] or duplicate[n] or not found[n]:IsA("MeshPart") then table.insert(missing,k) end
  end
  return found,duplicate,missing
 end
 local canonical=rs:FindFirstChild("AnimeCarssCabelosV1433")
 local found,dupe,missing=collect(canonical or rs)
 local fromWorld=false
 if #missing>0 and canonical then found,dupe,missing=collect(rs) end
 if #missing>0 then
  local other,duplicates,absent=collect(world)
  if #absent==0 then found,dupe,missing=other,duplicates,absent;fromWorld=true end
 end
 assert(#missing==0,"[ACW] Importe AnimeCarss-Cabelos-v1433.glb como MODELO, sem unir as malhas. Faltam: "..table.concat(missing,", ")..". Nenhuma fonte alterada.")
 local function validMarker(n) return found[n] and not dupe[n] end
 local function orthogonal(x,y,z)
  return math.min(x.Magnitude,y.Magnitude,z.Magnitude)>.001 and math.abs(x.Unit:Dot(y.Unit))<.035 and math.abs(y.Unit:Dot(z.Unit))<.035 and math.abs(x.Unit:Dot(z.Unit))<.035
 end
 local o,f,u,r=found.ACW1433_Origin,found.ACW1433_Front,found.ACW1433_Up,found.ACW1433_Right
 local orientation= o and f and u and r and validMarker("ACW1433_Origin") and validMarker("ACW1433_Front") and validMarker("ACW1433_Up") and validMarker("ACW1433_Right") and orthogonal(r.CFrame.Position-o.CFrame.Position,u.CFrame.Position-o.CFrame.Position,f.CFrame.Position-o.CFrame.Position)
 if not orientation then
  local a,b,c=found.ACW1433_Hair_KillerBeeShippuden,found.ACW1433_Hair_JirayaClassico,found.ACW1433_Hair_KonanShippuden
  local x,z=b.CFrame.Position-a.CFrame.Position,c.CFrame.Position-a.CFrame.Position
  orientation=z.Magnitude>.001 and math.abs(x.Magnitude/z.Magnitude-2)<.16 and orthogonal(x,z:Cross(x),z)
 end
 assert(orientation,"[ACW] As malhas foram encontradas, mas chegaram sem referências de orientação. Reimporte o GLB inteiro, sem mover as peças separadamente. Nenhuma fonte alterada.")
 local textures=0
 for _,k in ipairs(keys) do
  local p=found["ACW1433_Hair_"..k]
  local yes=p.TextureID~=""
  local surface=p:FindFirstChildWhichIsA("SurfaceAppearance",true)
  if surface then local ok,map=pcall(function() return surface.ColorMap end);yes=yes or not ok or (typeof(map)=="string" and map~="") end
  if yes then textures+=1 end
 end
 assert(textures==9,"[ACW] Foram reconhecidas "..textures.."/9 texturas. Reimporte o GLB com os materiais/texturas habilitados. Nenhuma fonte alterada.")
 -- Preserva o conjunto e todos os SurfaceAppearance. Não apaga os antigos.
 if fromWorld and canonical then
  -- Uma importação anterior parcial é preservada, fora da pasta ativa.
  local preserved="AnimeCarssCabelosV1433_Preservado";local i=1
  while rs:FindFirstChild(preserved..i) do i+=1 end
  canonical.Name=preserved..i;canonical=nil
 end
 if not canonical then canonical=Instance.new("Folder");canonical.Name="AnimeCarssCabelosV1433";canonical.Parent=rs end
 for _,n in ipairs(nodes) do
  local p=found[n]
  if p and not dupe[n] then
   if p.Parent~=canonical then p.Parent=canonical end
   p.Name=n;p.Archivable=true;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false
  end
 end
 print("[ACW] 9/9 cabelos esculpidos; orientação confirmada; "..textures.."/9 texturas."..(if fromWorld then " Movidos para ReplicatedStorage." else ""))
end
stageHair1433()
