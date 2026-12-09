--!strict
-- Réplicas locais dos avatares: nunca move ou modifica o personagem original do mapa.
local Players=game:GetService("Players")
local F=require(script.Parent.Figuras)
local A={}
export type Avatar={model:Model?,fallback:F.Rig,arms:{Motor6D},height:number}
function A.make(parent:Instance,id:number?,name:string):Avatar
 local fallback=F.make(parent,name,2.35,true)
 local result:Avatar={model=nil,fallback=fallback,arms={},height=3}
 if not id or id<=0 then return result end
 task.spawn(function()
  local ok,m=pcall(function() return Players:CreateHumanoidModelFromUserIdAsync(id) end)
  if not ok or not m then return end
  if not parent.Parent or not fallback.model.Parent then m:Destroy();return end
  local root=m:FindFirstChild("HumanoidRootPart")
  if not root or not root:IsA("BasePart") then m:Destroy();return end
  for _,obj in ipairs(m:GetDescendants()) do
   if obj:IsA("BaseScript") then obj:Destroy()
   elseif obj:IsA("BasePart") then obj.Anchored=obj==root;obj.CanCollide=false;obj.CanTouch=false;obj.CanQuery=false;obj.Massless=true
   elseif obj:IsA("Motor6D") and (string.find(obj.Name,"Shoulder") or string.find(obj.Name,"Elbow")) then table.insert(result.arms,obj) end
  end
  local h=m:FindFirstChildOfClass("Humanoid")
  if h then h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None;h.AutoRotate=false end
  m.Name=name.."_Avatar";m.PrimaryPart=root;m:ScaleTo(1.65)
  local hand=m:FindFirstChild("RightHand") or m:FindFirstChild("Right Arm")
  if hand and hand:IsA("BasePart") then
   for i=-1,1 do
    local card=F.part(m,"Carta física "..(i+2),Vector3.new(.48,.7,.055),hand.CFrame*CFrame.new(i*.18,-.18,-.30)*CFrame.Angles(0,0,i*.25),Color3.fromRGB(249,211,116))
    card.Anchored=false;card.Massless=true
    local weld=Instance.new("WeldConstraint");weld.Part0=hand;weld.Part1=card;weld.Parent=card
   end
  end
  local box,size=m:GetBoundingBox();result.height=root.Position.Y-(box.Position.Y-size.Y/2)
  m:PivotTo(fallback.model:GetPivot()*CFrame.new(0,result.height,0)*CFrame.Angles(0,math.pi,0));m.Parent=parent
  result.model=m;fallback.model:Destroy()
 end)
 return result
end
function A.pose(a:Avatar,base:CFrame,t:number,gesture:number,recoil:number)
 local m=a.model
 if not m then F.pose(a.fallback,base,t,gesture,recoil,0);return end
 m:PivotTo(base*CFrame.new(0,a.height+math.sin(t*1.8)*.035,0)*CFrame.Angles(-recoil*.09,math.pi,math.sin(t)*.012))
 for _,joint in ipairs(a.arms) do
  local elbow=string.find(joint.Name,"Elbow")~=nil
  joint.Transform=CFrame.Angles(if elbow then -.65 else -.48-gesture*.22+math.sin(t*1.8)*.025,0,0)
 end
end
return A
