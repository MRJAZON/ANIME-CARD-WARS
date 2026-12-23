"""Simula as 28 escolhas iniciais de mundos de ambos os assentos (Luau real, sorte desativada).
Expansões usam o primeiro mundo ainda disponível. Não prediz partidas humanas.
"""
import argparse, pathlib, tempfile, re, subprocess
ap=argparse.ArgumentParser();ap.add_argument("--luau", default="luau");a=ap.parse_args()
src=pathlib.Path(__file__).resolve().parents[1]/"Fonte"
with tempfile.TemporaryDirectory() as tmp:
 root=pathlib.Path(tmp)
 def stage(name):
  p=root/(name+".luau")
  if p.exists(): return
  t=(src/p.name).read_text()
  p.write_text(re.sub(r'require\(script\.Parent\.([\w]+)\)',r'require("./\1")',t))
  for dep in re.findall(r'require\(script\.Parent\.([\w]+)\)',t):stage(dep)
 for name in ('Regras','Config','BotAI'):stage(name)
 (root/'sim.luau').write_text('''
local R=require("./Regras")
local Config=require("./Config")
local Bot=require("./BotAI")
local choices={}
for i=1,7 do for j=i+1,8 do table.insert(choices,{i,j}) end end
local powers={"Meteoro","Aurora","Ruptura"}
local function duel(a,b,p1,p2)
 local g=R.new(Config.make("Arena","Desativada"))
 local n,fused,used=0,0,0
 while g.winner==0 and g.round<=25 and n<2500 do
  if g.choosing~=0 then
   local k=g.choosing;local w=if k==1 then a else b
   if g.round==1 then assert(R.selectWorlds(g,k,g.rev,w[1],w[2],if k==1 then p1 else p2))
   else assert(R.selectWorlds(g,k,g.rev,g.players[k].offered[1])) end
  else
   local act=Bot.choose(g,"dificil")
   if act.kind=="fusion" then fused+=1 end
   if act.kind=="power" then used+=1 end
   local ok,msg=R.apply(g,g.turn,g.rev,act);assert(ok,msg)
   n+=1
  end
 end
 return g.winner,g.round,n,fused,used
end
for i,a in ipairs(choices) do
 for j,b in ipairs(choices) do print("D",i,j,duel(a,b,"Meteoro","Meteoro")) end
end
for i,a in ipairs(choices) do
 for p1=1,3 do for p2=1,3 do print("P",i,p1,p2,duel(a,a,powers[p1],powers[p2])) end end
end
''')
 subprocess.run([a.luau,str(root/'sim.luau')],check=True)
