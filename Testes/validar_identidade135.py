"""Regressões da identidade, tempo real, cópias de mão, efeitos e regras preservadas."""
from pathlib import Path
import sys,zipfile,hashlib,math
from bancada import run,ROOT
sys.path.insert(0,str(ROOT/'Originais3D'))
from esculpir import designs,sculpt
from corpo_roblox import FACE
count=0
for d in designs:
    model=sculpt(*d)
    if d[0]=='Shukaku':
        assert any(p[1]=='Olho' for p in model['p'])
        assert any(p[1]=='Garra' for p in model['p'])
        continue
    p=model['p']
    head=next(a for a in p if a[0]=='Head' and a[1]=='Head')
    torso=next(a for a in p if a[0]=='UpperTorso' and a[1]=='Colete')
    assert head[3]==0 and torso[3]==0
    assert .74 < head[7]/torso[7] < .83
    assert .60 < head[8]/torso[8] < .72
    for part in p:
        if part[0]=='Head':
            assert part[1] not in FACE
            assert part[1]!='Traço' or part[6]>=56 # só inscrição física da bandana
        if part[1] in ('Manga','Antebraço','Mão') and part[0].startswith(('Right','Left')):
            assert .46 < part[7]/torso[7] < .57
            assert .85 < part[7]/part[9] < 1.12
        if part[1]=='Calça':
            assert .48 < part[7]/torso[7] < .57
    for side in ('Left','Right'):
        assert abs(model['a'][side+'UpperArmPivot'][0])>torso[7]/2
    count+=1
assert count==13
print('13 humanoides: proporções do Sábio, cabeça lisa, braços blocados e posições de encaixe; Shukaku preservado.')
print(run(r'''
local M=require("./Movimentos")
local S=require("./Encenacao")
local C=require("./CardCatalog").cards
local n=0
local FX=require("./Efeitos3D")
local G=require("./Gestos")
for _,form in ipairs(require("./Elenco")) do
 if form.key=="NarutoSage" then
  local p=M.plan(form.key,"attack",1,false,true);assert(p.duration==4.5 and p.contact==3.2)
  continue
 end
 local rig=F.make(target,form.id,1,false)
 local hand=F.make(target,form.id,1,true)
 assert(rig.model~=hand.model)
 local a=rig.model:GetChildren();local b=hand.model:GetChildren()
 assert(#a==#b)
 for i,p in ipairs(a) do
  if p:IsA("BasePart") then assert(p.Size==b[i].Size and p.Name==b[i].Name and p.Color==b[i].Color) end
 end
 F.pose(rig,home,0,0,0,0)
 local head=assert(rig.skeleton).nodes.Head.items[1].part
 local initial=head.CFrame
 F.pose(rig,home,G.period(form.key)/4,0,0,0);assert(head.CFrame~=initial)
 F.pose(rig,home,G.period(form.key),0,0,0);assert((head.CFrame.Position-initial.Position).Magnitude<.0001)
 assert(G.period(form.key)>=3.5 and G.period(form.key)<=5)
 local kinds={}
 if form.atk>0 then table.insert(kinds,"attack") end
 if form.heal then table.insert(kinds,"support") end
 if form.key=="NarutoBaryon" then table.insert(kinds,"banish") end
 if form.key=="GaaraBeast" then table.insert(kinds,"transform") end
 for _,kind in kinds do
  local src=V(0,0,0);local dst=V(0,0,5)
  local stage=S.new(form.key,kind,src,dst,Vector3.zAxis,1,false)
  local p=stage.plan
  assert(p.duration>=1.75 and p.duration<=3.45 and p.duration-p.contact>=.80)
  assert(p.prepare>0 and p.prepare<p.contact and p.release>p.contact and p.release<p.duration)
  assert(M.plan(form.key,kind,1,true,false).duration<1.0)
  local last=0
  for _,at in p.pulses do assert(at>last and at<=1);last=at end
  assert(last==1)
  local at=S.stage(stage,p.contact)
  assert(at.phase=="IMPACT" and at.q==1)
  local function sample(rate)
   local t=p.duration*.63
   local whole=math.floor(t*rate)
   for i=0,whole do
    local s=S.stage(stage,i/rate);F.pose(rig,s.base,i/rate,0,0,0,nil,s.act)
   end
   local s=S.stage(stage,t); F.pose(rig,s.base,t,0,0,0,nil,s.act)
   return head.CFrame
  end
  local f30,f60=sample(30),sample(60)
  assert((f30.Position-f60.Position).Magnitude<.0001 and (f30.LookVector-f60.LookVector).Magnitude<.0001)
  local s=S.stage(stage,p.duration); F.pose(rig,s.base,0,0,0,0,nil,s.act)
  assert((s.base.Position-src).Magnitude<.0001 and s.phase=="IDLE")
  n+=1
 end
 target:ClearAllChildren()
end
-- Tropas genéricas que ainda aparecem em outros mundos.
local legacyId=nil
for id,c in C do if not c.visual then legacyId=id;break end end
assert(legacyId)
local r=F.make(target,legacyId,1,false)
for _,p in ipairs(r.model:GetDescendants()) do
 assert(not table.find({"Olho","Íris","Sobrancelha","Boca","Nariz"},p.Name))
end
assert(r.model:FindFirstChildOfClass("Highlight"))
print("Mão/campo: cópias idênticas e independentes; respiração contínua; "..n.." ações com amostras 30/60 FPS; legado sem feições.")
'''))
if len(sys.argv)>1:
    with zipfile.ZipFile(sys.argv[1]) as original:
        # Nenhuma mecânica ou geometria do Sábio foi substituída.
        for n in ['Regras','CardCatalog','Config','MatchState','Mana','Progressao','Mundos','Fusao','Combate','Habilidades','PoderBase','Suporte','BotAI','MatchRPC','Servidor.server','Types','Elenco','Cinematica','CameraAtaque','Rasengan','AtaquesAnime','ProtocoloDuelo','SageLocal','SageDados']:
            p='Fonte/'+n+'.luau'
            assert (ROOT/p).read_bytes()==original.read(p),p
        for p in original.namelist():
            if p.startswith('ModelosTropa/') and not p.endswith('/'):
                assert (ROOT/p).read_bytes()==original.read(p),p
        print('24 fontes autoritativas/contratuais ou da cinemática Sábio e todos os arquivos ModelosTropa preservados byte a byte.')
