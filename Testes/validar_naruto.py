"""Valida identidade da carta, compatibilidade com o catálogo anterior e o contrato visual (sem Roblox)."""
from pathlib import Path
import subprocess,tempfile,re
root=Path(__file__).resolve().parent.parent;p=root/'Fonte'
s=(p/'CardCatalog.luau').read_text();s=s.replace('local T=require(script.Parent.Types)','').replace('local Progress=require(script.Parent.Progressao)','local Progress={maxTier=function() return 4 end}')
s=s.replace('local cards:{[string]:T.Card}=','local cards=');s=s.replace('world:number,tier:number,family:number):string','world,tier,family)');a=s.index('local function deal(');b=s.index('for _,c in pairs(cards)',a);s=s[:a]+'local function deal() end\n'+s[b:];s=s.replace('c.category=if c.role=="Guardião" then "Defensiva" elseif c.role=="Sentinela" then "Suporte" else "Ofensiva"','if c.role=="Guardião" then c.category="Defensiva" elseif c.role=="Sentinela" then c.category="Suporte" else c.category="Ofensiva" end');s=s.replace('fusion(a:string,b:string):(string?,string?)','fusion(a,b)')
code='local C=(function()\n'+s+'\nend)()\n'+'''local id="Akari@2:2";local c=C.cards[id]
assert(c.name=="Naruto — Modo Sábio" and c.visual=="NarutoSage")
assert(c.cost==2 and c.world==2 and c.atk==5 and c.pv==4 and c.minRound==3 and c.category=="Ofensiva" and c.role=="Duelista")
assert(C.cards["Rei@2:2"].name=="Rei Solar")
local count=0;for k,v in pairs(C.cards) do if v.visual then assert(k==id);count=count+1 end end;assert(count==1)
assert(C.fusion("Akari@2:1","Rei@1:1")==id)
assert(C.fusion(id,"Rei@1:2")=="Akari@2:3")
assert(not C.fusion(id,"Goro@2:2"));assert(not C.fusion(id,"Akari@2:1"))
print("Naruto: 8 atributos preservados; uma única carta com visual especial; evolução em ambas as direções; combinações inválidas recusadas.")
'''
with tempfile.TemporaryDirectory() as td:
 f=Path(td)/'naruto.lua';f.write_text(code);print(subprocess.check_output(['texlua',str(f)],text=True).strip())
# Contrato estrutural: dano pertence às regras; não há mutação de atributos no módulo visual.
for name in ['NarutoRig','Rasengan','TropasAnime']:
 s=(p/(name+'.luau')).read_text();assert not re.search(r'\b(OnServerInvoke|FireServer|InvokeServer|hpAtual|Skills\.damage|\.pv\s*=)\b',s),name
s=(p/'Mesa3D.luau').read_text();assert 'special=Anime.definition(e.card)' in s and 'task.delay(if visual then visual.impact/Cine.rate() else .22,impact)' in s and 'token~=animToken' in s
s=(p/'Servidor.server.luau').read_text();assert s.index('PrepararTropas).prepare()')<s.index('Instance.new("RemoteFunction")')
print('Contrato estrutural: animação usa evento autoritativo, temporizadores protegidos e template preparado antes do RPC.')
