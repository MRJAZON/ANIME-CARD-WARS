--!strict
-- Executar na Command Bar do CLIENTE durante Play, antes de abrir Cartas.
local R=require(script.Parent.Regras)
local Config=require(script.Parent.Config)
local Scene=require(script.Parent.Mesa3D)
local Hand=require(script.Parent.Mao3D)
local Run=game:GetService("RunService")
local function run():{string}
 assert(Run:IsClient(),"Use a Command Bar do cliente")
 assert(not workspace:FindFirstChild("AnimeCarss_MesaLocal"),"Feche a mesa antes de iniciar o teste")
 local camera=assert(workspace.CurrentCamera)
 local old=camera.CameraType
 local p=game:GetService("Players").LocalPlayer :: Player
 local ui=Instance.new("ScreenGui");ui.Parent=p:WaitForChild("PlayerGui")
 local container=Instance.new("Frame");container.Size=UDim2.fromOffset(380,140);container.Parent=ui
 local g=R.new(Config.make("Arena"))
 local function pick()
  for actor=1,2 do
   local offer=g.players[actor].offered
   assert(R.selectWorlds(g,actor,g.rev,offer[1],if g.round==1 then offer[2] else nil,"Meteoro"))
  end
 end
 pick()
 local cardId=g.players[1].hand[1]
 local rack=Hand.mount(container,function(_i:number,_v:Vector2) end)
 local scene=Scene.open(g,1,function(_s:number,_i:number) end)
 local ok,err=pcall(function()
  rack.set(g.players[1].hand,3,0,false,true,1)
  task.wait(.2)
  local mesa=assert(workspace:FindFirstChild("AnimeCarss_MesaLocal"))
  local rival=assert(mesa:FindFirstChild("Rival_Avatar") or mesa:FindFirstChild("Rival"))
  local count=0
  for _,obj in ipairs(rival:GetDescendants()) do
   if obj:IsA("BasePart") and string.match(obj.Name,"^Carta física") then count+=1 end
  end
  assert(count==3 and camera.CameraType==Enum.CameraType.Scriptable)
  local head=rival:FindFirstChild("Head",true) or rival:FindFirstChild("Cabeça",true)
  assert(head and head:IsA("BasePart"))
  local first=head.CFrame;task.wait(.15);if head.Parent then assert(first~=head.CFrame) end
  local viewport=container:FindFirstChildWhichIsA("ViewportFrame",true)
  assert(viewport and viewport.CurrentCamera and viewport:FindFirstChildOfClass("WorldModel"))
  assert(R.apply(g,1,g.rev,{kind="summon",card=1,lane=3}))
  scene.sync(1);scene.highlight(1,0)
  local unit=assert(mesa:FindFirstChild(cardId)) :: Model
  assert(not mesa:FindFirstChild("Atributos",true))
  for _,item in ipairs(mesa:GetDescendants()) do
   if item:IsA("BasePart") and item:GetAttribute("Coluna") then
    if item:GetAttribute("SlotArena")==true then assert(item.Material~=Enum.Material.Neon) end
   end
  end
  scene.inspect(1,3);task.wait(.8)
  local near=(camera.CFrame.Position-unit:GetPivot().Position).Magnitude
  local E=require(script.Parent.EnquadramentoCamera)
  for _,point in ipairs(E.corners(unit :: Model)) do
   local pixel,visible=camera:WorldToViewportPoint(point)
   assert(visible and pixel.X>camera.ViewportSize.X*.13 and pixel.X<camera.ViewportSize.X*.70 and pixel.Y>camera.ViewportSize.Y*.16 and pixel.Y<camera.ViewportSize.Y*.79,"Modelo cortado")
  end
  assert(mesa:FindFirstChild("Bioma1",true) and not mesa:FindFirstChild("Ilustração",true))
  scene.inspect(0,0);task.wait(.8)
  assert((camera.CFrame.Position-unit:GetPivot().Position).Magnitude>near)
  g.players[1].field[3].born=0
  scene.highlight(0,3,3)
  local function picked():number
   local n=0
   for _,o in ipairs(mesa:GetDescendants()) do if o:GetAttribute("Escolhido") then n+=1 end end
   return n
  end
  assert(picked()==1)
  scene.highlight(0,0,0)
  assert(picked()==0)
  while g.round<9 do
   assert(R.apply(g,g.turn,g.rev,{kind="endTurn"}))
   if g.choosing~=0 then pick() end
   scene.sync(1)
  end
  task.wait(.8)
  assert(mesa:FindFirstChild(cardId)==unit)
  assert(mesa:FindFirstChild("Mundo 4") and g.lanes==24)
  scene.frame(1);assert(scene.region()==1)
 end)
 scene.close();rack.close();ui:Destroy()
 assert(camera.CameraType==old and not workspace:FindFirstChild("AnimeCarss_MesaLocal"))
 assert(ok,tostring(err))
 return {"Rival com três cartas físicas e repouso ativo","ViewportFrame, WorldModel e câmera",
 "Personagem preservado até o quarto mundo","Foco regional, descarte da mesa e restauração de câmera"}
end
return {run=run}
