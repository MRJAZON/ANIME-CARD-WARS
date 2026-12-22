"""Valida identidade da carta, compatibilidade com o catálogo anterior e o contrato visual (sem Roblox)."""
from pathlib import Path
import subprocess,tempfile,re
root=Path(__file__).resolve().parent.parent;p=root/'Fonte'
from offline import run_luau
code='''local C=require("./CardCatalog")
local id="Akari@2:2";local c=C.cards[id]
assert(c.name=="Naruto — Modo Sábio" and c.visual=="NarutoSage")
assert(c.cost==2 and c.world==2 and c.atk==5 and c.pv==4 and c.minRound==3 and c.category=="Ofensiva" and c.role=="Duelista")
assert(C.cards["Rei@2:2"].name=="Rei Solar")
local count=0;for k,v in pairs(C.cards) do if v.visual then count+=1;assert((v.visual=="NarutoSage")==(k==id)) end end;assert(count==15)
assert(C.fusion("Akari@2:1","Rei@1:1")==id)
assert(C.fusion(id,"Rei@1:2")=="Akari@2:3")
assert(not C.fusion(id,"Goro@2:2"));assert(not C.fusion(id,"Akari@2:1"))
print("Naruto: 8 atributos preservados; chave do Sábio única entre 15 visuais; evolução em ambas as direções; combinações inválidas recusadas.")
'''
run_luau(code)
# Contrato estrutural: dano pertence às regras; não há mutação de atributos no módulo visual.
for name in ['NarutoRig','Rasengan','TropasAnime']:
 s=(p/(name+'.luau')).read_text();assert not re.search(r'\b(OnServerInvoke|FireServer|InvokeServer|hpAtual|Skills\.damage|\.pv\s*=)\b',s),name
s=(p/'Mesa3D.luau').read_text();assert 'special=Anime.definition(e.card)' in s and 'task.delay(contact/rate,impact)' in s and 'token~=animToken' in s
s=(p/'Servidor.server.luau').read_text();assert s.index('PrepararTropas).prepare()')<s.index('Instance.new("RemoteFunction")')
print('Contrato estrutural: animação usa evento autoritativo, temporizadores protegidos e template preparado antes do RPC.')
