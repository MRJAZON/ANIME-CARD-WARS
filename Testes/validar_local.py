from pathlib import Path
import re,subprocess,math,itertools,tempfile
p=Path(__file__).resolve().parent.parent/'Fonte'
s=(p/'CardCatalog.luau').read_text();s=s.replace('local T=require(script.Parent.Types)','').replace('local Progress=require(script.Parent.Progressao)','local Progress={maxTier=function() return 4 end}')
s=s.replace('local cards:{[string]:T.Card}=','local cards=');s=s.replace('world:number,tier:number,family:number):string','world,tier,family)');a=s.index('local function deal(');b=s.index('for _,c in pairs(cards)',a);s=s[:a]+'local function deal() end\n'+s[b:];s=s.replace('c.category=if c.role=="Guardião" then "Defensiva" elseif c.role=="Sentinela" then "Suporte" else "Ofensiva"','if c.role=="Guardião" then c.category="Defensiva" elseif c.role=="Sentinela" then c.category="Suporte" else c.category="Ofensiva" end');s=s.replace('fusion(a:string,b:string):(string?,string?)','fusion(a,b)')
f=(p/'Fusao.luau').read_text().replace('local T=require(script.Parent.Types)','').replace('local C=require(script.Parent.CardCatalog)','').replace('p:T.Side,i:number,j:number):(string?,string?)','p,i,j)').replace('p:T.Side,i:number,j:number):string?','p,i,j)')
script='local C=(function()\n'+s+'\nend)()\nlocal F=(function()\n'+f+'\nend)()\n'+'''local ids={} for id,c in pairs(C.cards) do if c.world then table.insert(ids,id) end end
assert(#ids==128)
local yes,no=0,0
for _,a in ipairs(ids) do for _,b in ipairs(ids) do
 local x,y=C.cards[a],C.cards[b]
 local id,msg=C.fusion(a,b)
 local expected=x.cost==y.cost and x.cost<4 and x.category==y.category
 assert((id~=nil)==expected,a.." / "..b)
 if expected then local z=C.cards[id];assert(z.cost==x.cost+1 and z.category==x.category and z.world==x.world);yes=yes+1 else assert(msg);no=no+1 end
 local p={hand={a,b},mana=3}
 local got=F.apply(p,1,2)
 assert(got==id and p.mana==3)
 if expected then assert(#p.hand==1 and p.hand[1]==id) else assert(#p.hand==2 and p.hand[1]==a and p.hand[2]==b) end
end end
local p={hand={"Akari@1:1","Rei@2:1"},mana=3}
assert(not F.apply(p,1,1));assert(not F.apply(p,1,3));assert(not F.apply(p,1.5,2));assert(#p.hand==2)
assert(F.apply(p,1,2)=="Akari@1:2" and #p.hand==1);assert(not F.apply(p,1,2))
print("Fusão: "..yes.." pares válidos, "..no.." inválidos; 16384 mutações/recusas e 5 casos de índices/repetição.")
'''
with tempfile.TemporaryDirectory() as tmp:
 path=Path(tmp)/'testfusion08.lua';path.write_text(script);print(subprocess.check_output(['texlua',str(path)],text=True).strip())
# Reproduce fit arithmetic and assert all box corners project inside safe region.
area=(.16,.685,.22,.75);left,right,top,bottom=area;nx=left+right-1;ny=1-top-bottom
count=0
for width,height,depth in itertools.product([.5,1.4,2.5,4,7],[.7,2.6,4,8],[.4,1,3,5]):
 for vw,vh in [(640,480),(1920,1080),(1080,1920),(2560,1080),(800,600),(320,568)]:
  for fov in [35,42,55]:
   x,y,z=width/2,height/2,depth/2;sy=math.tan(math.radians(fov/2));sx=sy*max(.15,vw/vh)
   dx=(right-left)*sx*.78;dy=(bottom-top)*sy*.78
   dist=max(2.8,z+max((x+abs(nx*sx)*z+.13)/dx,(y+abs(ny*sy)*z+.16)/dy))
   for px,py,pz in itertools.product([-x,x],[-y,y],[-z,z]):
    xx=(1+(px+nx*sx*dist)/((dist-pz)*sx))/2;yy=(1-(py+ny*sy*dist)/((dist-pz)*sy))/2
    assert left<=xx<=right and top<=yy<=bottom,(xx,yy)
   count+=1
print(f'Câmera: {count} combinações matemáticas de caixas/resoluções/FOV; todos os 8 cantos na área segura.')
