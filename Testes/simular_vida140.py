"""Compara duração 12/30 HP com o mesmo bot, sementes, poderes e mundos.
Não é previsão de partidas de humanos; o limite de 1500 ações é só do ensaio.
"""
import statistics
from offline import run_luau
raw=run_luau(r'''
local Config=require("./Config")
local R=require("./Regras")
local Bot=require("./BotAI")
local packs={{1,6,2,5},{2,5,1,6},{3,8,4,7},{4,7,3,8}}
local powers={"Aurora","Ruptura","Meteoro"}
for _,hp in {12,30} do
 for seed=1,24 do
  local cfg=Config.make("Arena","Desativada")
  cfg.hp=hp;cfg.hpMax=hp;cfg.seed=990+seed;cfg.drawOffset=seed%4
  local g=R.new(cfg)
  local a=(seed-1)%4+1;local b=(a+math.floor((seed-1)/4))%4+1
  local setup={packs[a],packs[b]}
  local actions=0
  while g.winner==0 and actions<1500 do
   if g.choosing~=0 then
    for i=1,2 do
     local p=g.players[i]
     local order=setup[i]
     local first=order[#p.worlds+1]
     local second=if #p.worlds==0 then order[2] else nil
     local pick=powers[(seed+i-2)%3+1]
     assert(R.selectWorlds(g,i,g.rev,first,second,pick))
    end
   end
   local action=Bot.choose(g)
   local ok,msg=R.apply(g,g.turn,g.rev,action);assert(ok,msg)
   actions+=1
  end
  print(hp,seed,g.winner,g.round,actions)
 end
end
''','luau',capture=True)
rows=[list(map(int,line.split())) for line in raw.splitlines() if line.strip()]
assert len(rows)==48
for hp in (12,30):
    sample=[r for r in rows if r[0]==hp]
    round9=sum(r[3]>=9 for r in sample)
    print(f'{hp} HP | {len(sample)} duelos, {sum(r[2]!=0 for r in sample)} concluídos | rodada mediana {statistics.median(r[3] for r in sample):g} | ações medianas {statistics.median(r[4] for r in sample):g} | {round9} chegaram à rodada 9 | assento 1 venceu {sum(r[2]==1 for r in sample)}')
