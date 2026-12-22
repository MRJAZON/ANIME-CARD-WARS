--!strict
-- Único adaptador Roblox. A sessão e as transições não dependem do cliente.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local HttpService=game:GetService("HttpService")
local MatchRPC=require(script.Parent.MatchRPC)
local name="AnimeCarssV11RPC"
if RS:FindFirstChild(name) then
 warn("[Anime Card Wars] Já existe um servidor de duelo instalado. Remova a cópia antiga.")
 return
end
require(script.Parent.PrepararTropas).prepare()
-- Não há comando RPC de depuração. O atributo só é consultado pelo servidor no Studio.
local studio=game:GetService("RunService"):IsStudio() and script:GetAttribute("CenarioLocal")==true
local service=MatchRPC.new(os.clock,function() return HttpService:GenerateGUID(false) end,
 if studio then require(script.Parent.CenarioLocal).prepare else nil)
Players.PlayerRemoving:Connect(function(p) service.disconnect(p.UserId) end)
local remote=Instance.new("RemoteFunction")
remote.Name=name
remote.OnServerInvoke=function(p:Player,cmd:any,args:any)
 if p.Parent~=Players then return false,"Jogador desconectado." end
 return service.invoke(p.UserId,cmd,args)
end
remote.Parent=RS
