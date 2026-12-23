"""Comparação pareada de bots; roda os módulos canônicos, não o Roblox Studio."""
import argparse
from offline import run_luau

parser=argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
parser.add_argument("--seed-offset", type=int, default=0)
args=parser.parse_args()
run_luau(f'local seedOffset={args.seed_offset}\n'+r'''
local R=require("./Regras")
local C=require("./Config")
local B=require("./BotAI")
local powers={"Aurora","Meteoro","Ruptura"}
local function opponent(g,source)
 local a=g.players[g.choosing].offered
 local idx=(source*37+g.round*11)%#a+1
 return a[idx],a[idx%#a+1]
end
local function simulate(left,right,seed,swap)
 local c=C.make("Arena","Semente");c.seed=seed*691
 local g=R.new(c)
 local actions=0
 local count={0,0}
 local labels={}
 while g.winner==0 and actions<1200 do
  if g.choosing~=0 then
   local actor=g.choosing
   local set=if swap then 3-actor else actor
   local a,b=opponent(g,seed*7+set*13)
   local ok,msg=R.selectWorlds(g,actor,g.rev,a,if g.round==1 then b else nil,powers[(seed+set)%#powers+1]);assert(ok,msg)
  end
  if g.choosing==0 then
   local mode=if g.turn==1 then left else right
   local a=B.choose(g,mode)
   if a.kind~="endTurn" then count[g.turn]+=1 end
   labels[mode..":"..a.kind]=(labels[mode..":"..a.kind] or 0)+1
   local ok,msg=R.apply(g,g.turn,g.rev,a);assert(ok,msg)
   actions+=1
  end
 end
 return g.winner,g.players[1].hpAtual,g.players[2].hpAtual,g.round,actions,count,labels
end
for _,pair in ipairs({{"facil","normal"},{"normal","dificil"},{"facil","dificil"}}) do
 local labels={}
 local whole=0
 for orientation=1,2 do
  local wins,draws,delta,rounds,actions,movesA,movesB=0,0,0,0,0,0,0
  for seed=seedOffset+1,seedOffset+24 do
   local left,right=pair[orientation],pair[3-orientation]
   local winner,hp1,hp2,round,n,count,m=simulate(left,right,seed,orientation==2)
   wins+=if winner==orientation then 1 else 0
   draws+=if winner==0 then 1 else 0
   delta+=if orientation==1 then hp1-hp2 else hp2-hp1
   rounds+=round;actions+=n;movesA+=count[orientation];movesB+=count[3-orientation]
   for key,v in pairs(m) do labels[key]=(labels[key] or 0)+v end
  end
  whole+=wins
  print(string.format("%s vs %s (primeiro no assento %d): %d/%d vitórias, %d não concluídos, saldo HP %+.2f, rodada %.2f, ações %.2f, decisões produtivas %.2f/%.2f",pair[1],pair[2],orientation,wins,24,draws,delta/24,rounds/24,actions/24,movesA/24,movesB/24))
 end
 print(string.format("%s / %s (48 partidas): %d vitórias do primeiro nível",pair[1],pair[2],whole))
 for _,level in ipairs(pair) do
  local list={}
  for _,kind in ipairs({"summon","swap","attack","fusion","power","support","transform","banish"}) do table.insert(list,kind.."="..(labels[level..":"..kind] or 0)) end
  print("  "..level.." "..table.concat(list," "))
 end
end
''',cli=args.luau)
