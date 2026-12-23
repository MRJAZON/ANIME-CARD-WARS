"""Test draw callbacks and real request builder, with UI component stubs."""
from offline import run_luau
mock=r'''
local M={panel="blue",gold="gold",ally="blue",items={}}
local function item(parent,msg,x,y,w,h,act)
 local row={Parent=parent,Text=msg,x=x,y=y,w=w,h=h,action=act,attrs={}}
 function row:SetAttribute(k,v) self.attrs[k]=v end
 table.insert(M.items,row);return row
end
function M.tile(parent,msg,x,y,w,h,color,act)
 local row=item(parent,msg,x,y,w,h,act);row.color=color;return row
end
function M.label(parent,msg,x,y,w,h,_) return item(parent,msg,x,y,w,h,nil) end
return M
'''
code=r'''
local U=require("./MockUI")
local M=require("./MenuBot")
local count=0
for _,screen in {{X=1366,Y=768},{X=390,Y=844},{X=844,Y=390}} do
 for _,level in {"facil","normal","dificil"} do
  table.clear(U.items)
  local root={AbsoluteSize=screen};local selected=nil;local started=false;local returned=false
  M.draw(root,level,function(v) selected=v end,function() started=true end,function() returned=true end,"Teste")
  local actions={};local marked=0
  for _,c in U.items do
   assert(c.x>=0 and c.y>=0 and c.x+c.w<=1.001 and c.y+c.h<=1.001,c.Name)
   if c.action then table.insert(actions,c) end
   if c.attrs.Selecionado then marked+=1;assert(c.Name=="Dificuldade_"..level and c.color==U.gold) end
  end
  assert(marked==1 and #actions==5)
  for a=1,#actions do
   for b=a+1,#actions do
    local p,q=actions[a],actions[b]
    assert(p.x+p.w<=q.x+.0001 or q.x+q.w<=p.x+.0001 or p.y+p.h<=q.y+.0001 or q.y+q.h<=p.y+.0001,"botoes sobrepostos")
   end
  end
  for _,c in actions do
   c.action()
   if c.Name:sub(1,12)=="Dificuldade_" then assert("Dificuldade_"..selected==c.Name) end
  end
  assert(started and returned)
  local start=M.request(true,false,"Arena","Desativada",level)
  assert(start.mode=="bot" and start.difficulty==level and start.profile=="Arena")
  assert(M.request(false,false,"Arena","Desativada",level).difficulty==nil)
  assert(M.request(false,true,"Arena","Desativada",level).difficulty==nil)
  count+=1
 end
end
assert(M.valid("facil") and M.valid("normal") and M.valid("dificil") and not M.valid(nil) and not M.valid("hack"))
print(count,"configurações de tela/nivel: seleção, destaque, iniciar, voltar e pedidos ao servidor.")
'''
def prepare(name,s):
    if name=="MenuBot": return s.replace('require("./AnimeUI")','require("./MockUI")')
    return s
print(run_luau(code,"luau",prepare=prepare,capture=True,fixtures={"MockUI":mock}))
