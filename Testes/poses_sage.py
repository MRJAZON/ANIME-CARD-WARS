"""Exporta amostras de NarutoRig do Luau sobre as caixas das 12 malhas para o Blender."""
import json,gzip
from offline import ROOT,run_luau
from fixture_r6 import prefix,script
script+='''
local a=N.make(test,model,"Sábio",1)
local b=N.make(test,model,"Sábio",1)
assert(a.rigid and not a.articulated and a.available)
assert(a.frontSource=="Torso/pergaminho (inferido)" and a.model:GetAttribute("Joint_Head")==3)
local fixed=b.model.Torso.CFrame
local foot=a.model.LeftLeg.CFrame
local low,high=math.huge,-math.huge
for i=0,300 do
 N.pose(a,CFrame.identity,i/30,nil,0)
 local y=a.model.Head.CFrame.Position.Y;low=math.min(low,y);high=math.max(high,y)
 assert(a.model.LeftLeg.CFrame==foot and b.model.Torso.CFrame==fixed)
end
assert(high-low>.05)
local frames={}
for frame=0,180 do
 local age=if frame<90 then nil else (frame-90)/20
 N.pose(a,CFrame.identity,frame/20,age,0)
 local hand=N.hand(a)
 local delta=a.model.RightArm.CFrame:PointToObjectSpace(hand)
 assert(math.abs(delta.Y+a.model.RightArm.Size.Y*.5)<.003 and math.abs(delta.X)<.003 and math.abs(delta.Z)<.003)
 local sample={Hand={hand.X,hand.Y,hand.Z}}
 for _,r in ipairs(parts) do sample[r.nome]={a.model[r.nome].CFrame:GetComponents()} end
 table.insert(frames,sample)
end
print(serde.encode("json",{frames=frames,scale=a.model:GetScale(),amplitude=high-low}))
'''
import subprocess
try: out=run_luau(script,"lune",prefix,lambda n,s:s.replace("chest.Position-scroll.Position","chest.CFrame.Position-scroll.CFrame.Position"),capture=True)
except subprocess.CalledProcessError as error:
 print(error.stdout[:300],error.stderr[:400]); raise
data=json.loads(out)
target=ROOT/'ModelosTropa'/'Poses.json.gz'
target.write_bytes(gzip.compress(out.encode(),mtime=0))
print('Sábio, 8.456 triângulos decodificados, duas cópias isoladas, 301 amostras de repouso, pés fixos, amplitude',round(data['amplitude'],4),'e 181 amostras da mão no R6.')
