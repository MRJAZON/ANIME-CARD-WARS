"""Indicadores suspensos v144: testa o módulo real com instâncias Roblox do Lune."""
from offline import run_luau
from fixture_r6 import prefix

def slot_only(name,code):
    if name in ('SlotFeedback','Marcadores'):
        code=code.replace('local F=require("./Figuras")','''local F={}
function F.part(parent,name,size,pose,color)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=pose;p.Color=color
 p.CanQuery=false;p.CanCollide=false;p.CanTouch=false;p.Parent=parent;return p
end''')
    return code

for touch in (False,True):
    mode='true' if touch else 'false'
    print(run_luau(r'''
local S=require("./SlotFeedback")
local pad=Instance.new("Part");pad.CFrame=CFrame.identity
local m=S.make(pad)
local height=if game:GetService("UserInputService").TouchEnabled then 23 else 26
assert(m.status:IsA("BillboardGui") and m.status.Adornee==pad and m.status.StudsOffset.X>1.5 and m.status.StudsOffsetWorldSpace.Y>1.5)
assert(not m.status.Enabled and not m.gui.Enabled)
local model=Instance.new("Model")
local torso=Instance.new("Part");torso.Name="Torso";torso.Size=Vector3.new(2,2,1);torso.Transparency=0;torso.Parent=model
local head=Instance.new("Part");head.Name="Head";head.Size=Vector3.new(1,1,1);head.Transparency=0;head.Parent=model
S.bind(m,model);assert(m.status.Adornee==torso and m.status.StudsOffsetWorldSpace.Y<.3)
S.bind(m,nil);assert(m.status.Adornee==pad and m.status.StudsOffsetWorldSpace.Y>=2)
assert(not m.outer.CanQuery and not m.status.Active)
S.effects(m,4,2,true)
assert(m.status.Enabled and m.effectCount==3 and m.status.Size.Y.Offset==3*height)
assert(m.badges.shield.Text=="ESC 4" and m.badges.shield.Position.Y.Offset==2)
assert(m.badges.buff.Text=="+2 ATK" and m.badges.buff.Position.Y.Offset==height+2)
assert(m.badges.block.Text=="BLOQ" and m.badges.block.Position.Y.Offset==2*height+2)
for _,badge in pairs(m.badges) do assert(not badge.Active and not badge.Selectable and badge.Visible) end
S.set(m,true,true,false,false)
assert(m.gui.Enabled and m.status.Enabled)
S.statusVisible(m,false);assert(m.gui.Enabled and not m.status.Enabled)
S.statusVisible(m,true);assert(m.status.Enabled)
S.layout(m,.78);assert(m.status.Size.X.Offset<(if game:GetService("UserInputService").TouchEnabled then 70 else 76))
assert(m.status.Size.Y.Offset<3*height)
S.layout(m,1);assert(m.status.Size.Y.Offset==3*height)
S.effects(m,0,2,true)
assert(m.effectCount==2 and not m.badges.shield.Visible and m.badges.buff.Position.Y.Offset==2 and m.badges.block.Position.Y.Offset==height+2)
S.effects(m,0,0,true)
assert(m.effectCount==1 and m.status.Size.Y.Offset==height and m.badges.block.Position.Y.Offset==2)
S.effects(m,0,0,false)
S.statusVisible(m,true);assert(m.effectCount==0 and not m.status.Enabled and m.gui.Enabled)
for _,badge in pairs(m.badges) do assert(not badge.Visible and badge.Text=="") end
print("Indicadores v144: "..(if game:GetService("UserInputService").TouchEnabled then "toque" else "desktop").." · posição suspensa, 3 efeitos, compactação, expiração, ocultação/retorno, seleção independente.")
''',cli='lune',prefix=prefix+'\nlocal UDim2,UDim=rb.UDim2,rb.UDim\ngame.GetService=function() return {TouchEnabled='+mode+'} end\n',prepare=slot_only,capture=True))
