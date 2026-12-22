--!strict
local Tween=game:GetService("TweenService")
local Audio=game:GetService("SoundService")
local Debris=game:GetService("Debris")
local F={}
F.ids={} :: {[string]:string}
function F.play(kind:string)
 local assets=game:GetService("ReplicatedStorage"):FindFirstChild("AnimeCardWarsAudio")
 local source=assets and assets:FindFirstChild(kind)
 local id=if source and source:IsA("Sound") then source.SoundId else F.ids[kind]
 if not id or id=="" then return end
 local sound=Instance.new("Sound")
 sound.SoundId=id
 sound.Volume=.23
 sound.Parent=Audio
 sound:Play()
 Debris:AddItem(sound,8)
end
function F.pulse(box:GuiObject,kind:string)
 local scale=Instance.new("UIScale")
 scale.Scale=if kind=="exit" then 1 else 0.92
 scale.Parent=box
 local goal=if kind=="exit" then 0.7 else 1
 Tween:Create(scale,TweenInfo.new(0.16,Enum.EasingStyle.Quad),{Scale=goal}):Play()
 if kind=="impact" then
  local original=box.BackgroundColor3
  box.BackgroundColor3=Color3.fromRGB(255,111,110)
  Tween:Create(box,TweenInfo.new(0.20),{BackgroundColor3=original}):Play()
 end
 Debris:AddItem(scale,0.24)
end
return F
