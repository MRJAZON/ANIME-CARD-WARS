--!strict
-- Teste do registro visual (CatalogoVisual) e da fachada TropasAnime. Não depende do asset do Naruto
-- e não cria nada na cena: roda no modo Edição (barra de comandos) ou no cliente de um Play.
local Cards=require(script.Parent.CardCatalog).cards
local C=require(script.Parent.CatalogoVisual)
local A=require(script.Parent.TropasAnime)
local Cine=require(script.Parent.Cinematica)
local M={}
local function has(list:{string},piece:string):boolean
 for _,s in ipairs(list) do if string.find(s,piece,1,true) then return true end end
 return false
end
local function copy(t:{[string]:any}):{[string]:any}
 local r:{[string]:any}={}
 for k,v in pairs(t) do r[k]=v end
 return r
end
function M.run():{string}
 local result:{string}={}
 -- 1. Todo item do registro é válido, inclusive o efeito de ataque.
 local count=0
 for key,entry in pairs(C.entries) do
  local list=A.problems(key,entry)
  assert(#list==0,table.concat(list,"; "))
  count+=1
 end
 assert(count>0,"registro vazio")
 table.insert(result,string.format("Registro: %d item(ns), todos válidos e com o efeito de ataque em AtaquesAnime",count))
 -- 2. Toda carta com visual tem item, e a fachada devolve esse item com a linha de tempo compartilhada.
 local used:{[string]:number}={};local total=0
 for id,card in pairs(Cards) do
  local visual=card.visual
  if visual then
   local d=A.definition(id)
   assert(d,id.." aponta para o visual '"..visual.."', que não está no registro")
   assert(d.key==visual and d.data==C.entries[visual],id..": a fachada devolveu outro item")
   assert(d.asset==d.data.asset and d.attack==d.data.attack,id..": asset ou ataque diferentes do registro")
   assert(d.duration==Cine.duration and d.impact==Cine.impact,id..": linha de tempo diferente da Cinematica")
   used[visual]=(used[visual] or 0)+1;total+=1
  else
   assert(A.definition(id)==nil,id.." não tem visual, mas a fachada devolveu um item")
  end
 end
 assert(total>0,"nenhuma carta usa o registro")
 local usage:{string}={}
 for key in pairs(C.entries) do table.insert(usage,string.format("%s em %d carta(s)",key,used[key] or 0)) end
 table.sort(usage)
 table.insert(result,string.format("Cartas com visual: %d, todas com item (%s)",total,table.concat(usage,", ")))
 -- 3. Nenhum campo do catálogo lógico no registro. Os nomes vêm das cartas reais, não de uma lista fixa.
 local logic:{[string]:boolean}={};local names:{string}={}
 for _,card in pairs(Cards) do
  for field in pairs(card :: any) do
   if not logic[field] then logic[field]=true;table.insert(names,field) end
  end
 end
 table.sort(names)
 for key,entry in pairs(C.entries) do
  for _,field in ipairs(names) do assert((entry :: any)[field]==nil,key.." tem o campo lógico '"..field.."'") end
 end
 table.insert(result,string.format("Nenhum dos %d campos do catálogo lógico aparece no registro (%s)",#names,table.concat(names,", ")))
 -- 4. Naruto migrado com os valores de hoje, que o NarutoRig, o Retrato3D e a CameraAtaque ainda usam fixos.
 local n=assert(C.entries.NarutoSage,"NarutoSage fora do registro")
 assert(n.key=="NarutoSage" and n.asset=="Naruto_Sage_R6" and n.attack=="Rasengan","Naruto: chave, asset ou ataque mudaram")
 assert(n.idle=="BracosCruzados" and n.portrait=="Busto" and n.outline==true and n.cinematic=="Padrao","Naruto: pose, retrato, contorno ou cinemática mudaram")
 local b=assert(n.breathing,"Naruto sem respiração")
 assert(n.height==2.6 and b.amplitude==1 and b.period==3.6,"Naruto: altura ou respiração diferentes de hoje")
 assert(n.summon==nil and n.hurt==nil and n.death==nil and n.sounds==nil,"Naruto: animação ou som específico sem implementação")
 assert(n.height==C.defaults.height and b.period==C.defaults.breathing.period and n.cinematic==C.defaults.cinematic)
 table.insert(result,"Naruto com os valores de hoje: 2,6 studs, braços cruzados, respiração de 3,6 s, retrato em busto, contorno, cinemática padrão")
 -- 5. O validador recusa itens ruins; cada caso muda uma cópia do Naruto em um ponto.
 local base=copy(n :: any)
 assert(#A.problems("NarutoSage",base)==0,"a cópia do Naruto deveria ser válida")
 local rejected=0
 local function rejects(label:string,change:({[string]:any})->(),piece:string)
  local t=copy(base);change(t)
  local list=A.problems("NarutoSage",t)
  assert(has(list,piece),"o validador aceitou "..label.." (esperava '"..piece.."'; recebeu: "..table.concat(list,"; ")..")")
  rejected+=1
 end
 for _,field in ipairs(names) do rejects("o campo lógico "..field,function(t) t[field]=1 end,"'"..field.."'") end
 rejects("ataque numérico",function(t) t.attack=5 end,"'attack' precisa ser a chave de um efeito")
 rejects("ataque inexistente",function(t) t.attack="Chidori" end,"não existe em AtaquesAnime")
 rejects("campo com erro de digitação",function(t) t.atack="Rasengan" end,"campo desconhecido 'atack'")
 rejects("pose desconhecida",function(t) t.idle="BracoCruzado" end,"'idle' = 'BracoCruzado'")
 rejects("retrato desconhecido",function(t) t.portrait="Rosto" end,"'portrait' = 'Rosto'")
 rejects("rig desconhecido",function(t) t.rig="R15" end,"'rig' = 'R15'")
 rejects("frente desconhecida",function(t) t.front="Palpite" end,"'front' = 'Palpite'")
 rejects("cinemática desconhecida",function(t) t.cinematic="Lenta" end,"'cinematic' = 'Lenta'")
 rejects("animação sem implementação",function(t) t.summon="Explosao" end,"'summon' = 'Explosao'")
 rejects("item sem asset",function(t) t.asset=nil end,"'asset' precisa ser um texto")
 rejects("chave trocada",function(t) t.key="Outro" end,"'key' (Outro)")
 rejects("contorno em texto",function(t) t.outline="sim" end,"'outline'")
 rejects("altura fora do limite",function(t) t.height=12 end,"'height'")
 rejects("respiração sem período",function(t) t.breathing={amplitude=1,period=0} end,"'breathing.period'")
 rejects("respiração com campo extra",function(t) t.breathing={amplitude=1,period=3.6,speed=2} end,"campo desconhecido 'speed'")
 rejects("AssetId no som",function(t) t.sounds={ataque="rbxassetid://123"} end,"parece um AssetId")
 rejects("número no som",function(t) t.sounds={ataque="12345"} end,"parece um AssetId")
 rejects("momento de som desconhecido",function(t) t.sounds={grito="Rasengan.carga"} end,"momento desconhecido 'grito'")
 assert(has(A.problems("NarutoSage","NarutoSage"),"não é uma tabela"),"o validador aceitou um item que não é tabela");rejected+=1
 local withSound=copy(base);withSound.sounds={ataque="Rasengan.carga"}
 assert(#A.problems("NarutoSage",withSound)==0,"o validador recusou uma chave lógica de som")
 table.insert(result,string.format("Validador: recusa %d itens ruins (os %d campos lógicos, ataque numérico ou inexistente, chaves desconhecidas, AssetId no som, limites) e aceita uma chave lógica de som",rejected,#names))
 -- 6. Na montagem da fachada, o item ruim fica de fora com aviso e o bom continua.
 local bad=copy(base);bad.key="Ruim";bad.cost=2
 local built,warnings=A.build({NarutoSage=n,Ruim=bad})
 assert(built.NarutoSage and built.NarutoSage.data==n and built.Ruim==nil,"a montagem não separou o item ruim")
 assert(has(warnings,"Ruim: item ignorado") and has(warnings,"'cost'"),"a montagem não avisou o motivo")
 table.insert(result,"Montagem: item ruim fica de fora com aviso, o válido continua")
 return result
end
return M
