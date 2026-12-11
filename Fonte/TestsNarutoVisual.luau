--!strict
-- Execute apenas no cliente de um Play no Studio. Usa o asset real, não um mock.
local F=require(script.Parent.Figuras)
local A=require(script.Parent.TropasAnime)
local V=Vector3.new
local Framing=require(script.Parent.EnquadramentoCamera)
local Chakra=require(script.Parent.Rasengan)
local Retrato=require(script.Parent.Retrato3D)
local M={}
function M.run():{string}
 local id="Akari@2:2";assert(A.template(id),"Naruto_Sage_R6 não foi encontrado")
 local model=Instance.new("Model");model.Name="TesteNaruto";model.Parent=workspace
 local ok,result=pcall(function()
  local rig=F.make(model,id,1,false);local a=assert(rig.anime);assert(a.available)
  local r2=F.make(model,id,1,false);assert(r2.anime and r2.model~=rig.model)
  local base=CFrame.new(0,100,0);F.pose(rig,base,0,0,0,0)
  local origin=a.root.Position
  for _,age in ipairs({0,.45,1.10,2.10,2.65,3.20,3.65,4.25,4.50}) do F.pose(rig,base,age,0,0,0,age);assert((a.root.Position-origin).Magnitude<.001) end
  local fx=Chakra.create(model,A.hand(a));Chakra.update(fx,A.hand(a),2.1);Chakra.destroy(fx);assert(not fx.model.Parent)
  assert(rig.model:FindFirstChild("AnimeCardsOutline"));assert(#Framing.corners(rig.model)>0)
  local status=a.status;rig.model:Destroy();assert(r2.model.Parent==model)
  return {"Asset real clonado", "Duas instâncias independentes", "Raiz fixa nas nove amostras", "Efeito removido",status}
 end)
 model:Destroy();if not ok then error(result) end;return result
end
-- Composição sem texto/moldura para captura manual da arte usando o modelo aprovado.
function M.preview():ScreenGui
 local players=game:GetService("Players");local pg=(players.LocalPlayer :: Player):WaitForChild("PlayerGui")
 local old=pg:FindFirstChild("NarutoCardCapture");if old then old:Destroy() end
 local gui=Instance.new("ScreenGui");gui.Name="NarutoCardCapture";gui.IgnoreGuiInset=true;gui.DisplayOrder=999;gui.Parent=pg
 local vp=Instance.new("ViewportFrame");vp.AnchorPoint=Vector2.new(.5,.5);vp.Position=UDim2.fromScale(.5,.5);vp.Size=UDim2.fromOffset(300,400);vp.BackgroundColor3=Color3.fromRGB(33,57,74);vp.Ambient=Color3.fromRGB(182,195,213);vp.LightColor=Color3.fromRGB(255,225,180);vp.LightDirection=V(-1,-1,-1);vp.Parent=gui
 local gradient=Instance.new("UIGradient");gradient.Rotation=35;gradient.Color=ColorSequence.new(Color3.fromRGB(75,111,145),Color3.fromRGB(24,38,58));gradient.Parent=vp
 local world=Instance.new("WorldModel");world.Parent=vp;local r=F.make(world,"Akari@2:2",1,false)
 local a=r.anime;if not a or not a.available then gui:Destroy();error("Importe o modelo aprovado antes de capturar") end
 F.pose(r,CFrame.new(),0,0,0,0)
 local camera=Instance.new("Camera");camera.FieldOfView=32;Retrato.fit(r,camera,Vector2.new(300,400));camera.Parent=vp;vp.CurrentCamera=camera
 return gui
end
return M
