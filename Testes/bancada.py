"""Bancada Lune. Exercita os módulos com um robô próprio, sem simular personagens ausentes."""
from offline import ROOT,run_luau
from fixture_r6 import prefix,script
import json,subprocess
env=prefix+'''
local workspace=Instance.new("Folder")
local UDim2,NumberRange,ColorSequence,NumberSequence=rb.UDim2,rb.NumberRange,rb.ColorSequence,rb.NumberSequence
local ColorSequenceKeypoint,NumberSequenceKeypoint=rb.ColorSequenceKeypoint,rb.NumberSequenceKeypoint
game.GetService=function(_,name) if name=="UserInputService" then return {TouchEnabled=false} end return workspace end
'''
init=script[:script.index("local L=require")]+'''
local F=require("./Figuras")
local target=Instance.new("Folder")
local bot=F.training(target,0)
local V=Vector3.new
local home=CFrame.identity
local function exportPose(r)
 local parts={}
 for _,p in ipairs(r.model:GetDescendants()) do
  if p:IsA("BasePart") and p.Transparency<.95 then
   table.insert(parts,{name=p.Name,joint=p:GetAttribute("AnimeJoint"),shape=p.Shape.Name,
     cf={p.CFrame:GetComponents()},size={p.Size.X,p.Size.Y,p.Size.Z},rgb={p.Color.R,p.Color.G,p.Color.B}})
  end
 end
 return serde.encode("json",parts)
end
'''
def adapt(n,s):
 if n=='RigTropa':s=s.replace('a.WorldPosition','(a.Parent.CFrame*a.CFrame).Position')
 if n=='OrientacaoPersonagem':s=s.replace('marker.WorldCFrame','(marker.Parent.CFrame*marker.CFrame)')
 return s
def run(code):
 try:return run_luau(init+code,'lune',env,adapt,capture=True)
 except subprocess.CalledProcessError as e:print(e.stderr[:1100]);raise
if __name__=='__main__':
 print(run('''
local B=require("./RigTropa")
local rig=assert(bot.skeleton)
assert(#rig.order>=17)
F.pose(bot,home,0,0,0,0)
local foot=rig.nodes.RightFoot.items[1].part.CFrame
local first=F.emitter(bot,"RightHand")
local n=0
for i=1,300 do
 F.pose(bot,home,i/30,0,0,0)
 assert(foot==rig.nodes.RightFoot.items[1].part.CFrame)
 if (first-F.emitter(bot,"RightHand")).Magnitude>.001 then n+=1 end
end
assert(n>270)
F.pose(bot,home,0,0,0,0);assert((F.emitter(bot,"RightHand")-first).Magnitude<.00001)
local aim=V(-.54,1.6,2)
B.aim(rig,"Right",aim,1)
local shoulder=rig.nodes.RightUpperArm
local start=shoulder.world:PointToWorldSpace(shoulder.pivot)
assert((aim-start).Unit:Dot((F.emitter(bot,"RightHand")-start).Unit)>.999)
print("Juntas",#rig.order,"repouso sem deriva, pés fixos, orientação da palma e retorno.")
'''))
