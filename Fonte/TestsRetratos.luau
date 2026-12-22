--!strict
-- Play, cliente, mesa fechada. Nenhuma requisição ao servidor ou alteração na partida.
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local UI=require(script.Parent.AnimeUI)
local Hand=require(script.Parent.Mao3D)
local Portrait=require(script.Parent.Retrato3D)
local Anime=require(script.Parent.TropasAnime)
local I=require(script.Parent.Inspecao)
local R=require(script.Parent.Regras)
local Config=require(script.Parent.Config)
local H=require(script.Parent.Habilidades)
local M={}
function M.run():{string}
 assert(Run:IsStudio() and Run:IsClient(),"Abra Play no cliente")
 local initial=Portrait.count()
 assert(initial==0,"Feche a mesa antes de medir")
 Anime.preload()
 local deadline=os.clock()+15
 repeat task.wait(.1) until not Anime.loading("Akari@2:2") or os.clock()>deadline
 local id="Akari@2:2"
 assert(Anime.template(id),Anime.diagnose(id))
 local gui=Instance.new("ScreenGui");gui.Name="TesteRetratos";gui.DisplayOrder=80;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
 gui.Parent=(Players.LocalPlayer :: Player):WaitForChild("PlayerGui")
 local parent=UI.frame(gui,0,0,1,1,UI.bg)
 local dock=UI.frame(parent,.01,.65,.98,.34,UI.bg)
 local rack=Hand.mount(dock,function() end)
 local log:{string}={}
 local ok,err=pcall(function()
  local hand:{string}={id,id}
  for _,v in ipairs(require(script.Parent.Elenco)) do
   if not v.exclusive and #hand<14 then table.insert(hand,v.id) end
  end
  rack.set(hand,44,0,false,true,nil)
  task.wait(.7)
  local count=Portrait.count()
  assert(count>=2 and count<=14 and rack.phase(1)~=rack.phase(2))
  local heads:{BasePart}={}
  for _,o in ipairs(dock:GetDescendants()) do
   if o:IsA("ViewportFrame") and o.ZIndex==2 then
    local rig=o:FindFirstChild(id,true)
    if rig then
     local head=rig:FindFirstChild("Head",true)
     if head and head:IsA("BasePart") then table.insert(heads,head) end
    end
   end
  end
  local a,b=heads[1],heads[2]
  assert(a and b and a~=b,"Use o R6 fornecido com Head separado")
  local prev,other=a.CFrame,b.CFrame
  local n,changes,changes2=0,0,0
  local start=os.clock()
  while os.clock()-start<10 do
   Run.RenderStepped:Wait();n+=1
   if prev~=a.CFrame then prev=a.CFrame;changes+=1 end
   if other~=b.CFrame then other=b.CFrame;changes2+=1 end
  end
  assert(changes>10 and changes2>10 and prev~=other,"Sem movimento independente no repouso")
  table.insert(log,string.format("Mão de 14, %d visíveis, %d quadros em %.2f s, %d e %d atualizações em duas cópias",count,n,os.clock()-start,changes,changes2))
  rack.set(hand,44,1,false,true,nil)
  local detail=Hand.inspect(parent,id,rack.phase(1),function() end)
  task.wait(.6);assert(detail:FindFirstChild(id,true));detail:Destroy()
  local g=R.new(Config.make("Arena"));g.choosing=0;g.round=12
  g.players[1].field[1]={id=H.shukaku,owner=1,lane=1,uid=17,pv=14,born=12,acted=12,farmed=0}
  local view=assert(I.open(parent,g,1,1,1,function() end,function() end))
  task.wait(.5)
  if Anime.template(H.shukaku) then
   assert(view:FindFirstChild(H.shukaku,true));table.insert(log,"Réplica da forma transformada na inspeção")
  else
   local diagnostic=false
   for _,obj in ipairs(view:GetDescendants()) do
    if obj:IsA("TextLabel") and obj.Text=="Modelo pendente" and obj.Visible then diagnostic=true end
   end
   assert(diagnostic);table.insert(log,"Shukaku em inspeção com diagnóstico de material ausente")
  end
  view:Destroy()
 end)
 rack.close();gui:Destroy();task.wait(.15)
 assert(Portrait.count()==initial,"Restaram assinaturas de atualização")
 if not ok then error(err) end
 return log
end
return M
