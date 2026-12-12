--!strict
-- Registro visual dos personagens (v0.12, ETAPA 02): como cada tropa especial aparece, nunca como ela
-- luta. Custo, ataque, vida e habilidades ficam no catálogo lógico (CardCatalog), que liga a carta a
-- este registro pelo campo `visual`. O módulo não depende de nenhum outro, para poder ser
-- compartilhado com o servidor se a fase 5 precisar da lista de modelos aprovados.
--
-- Fase 1 (atual): o registro é a fonte de `asset` e `attack` da fachada TropasAnime. Os outros campos
-- já descrevem o personagem com os valores de hoje, mas só passam a ser lidos na fase 3; até lá, o
-- NarutoRig, o Retrato3D e a CameraAtaque usam os mesmos valores fixos. Veja docs/PLANO_V012.md.
local C={}

export type Respiracao={amplitude:number,period:number}
export type Personagem={
 key:string,            -- ID visual; CardCatalog.cards[id].visual aponta para ele
 asset:string,          -- nome do Model em ReplicatedStorage/Assets/Troops/<key>/Model
 rig:string,            -- chave de C.rigs: como os braços do modelo se movem
 front:string,          -- chave de C.fronts: como a frente vem marcada no modelo
 idle:string,           -- chave de C.poses
 attack:string,         -- chave do efeito em AtaquesAnime (texto), nunca um valor de dano
 portrait:string,       -- chave de C.portraits
 outline:boolean,       -- contorno preto (Highlight "AnimeCardsOutline")
 height:number?,        -- altura-alvo em studs; nil usa C.defaults.height
 breathing:Respiracao?, -- amplitude multiplica a respiração de hoje; nil usa C.defaults.breathing
 summon:string?,        -- chaves de C.animations; nil usa a animação genérica da Mesa3D
 hurt:string?,
 death:string?,
 sounds:{[string]:string}?, -- momento (C.soundMoments) para a chave lógica do som; nunca um AssetId
 cinematic:string?,     -- chave de C.cinematics; nil usa C.defaults.cinematic
}

-- Chaves conhecidas. Cada uma descreve um comportamento que já existe no cliente; uma chave nova só
-- entra aqui junto com o código que a implementa.
local rigs:{[string]:string}={
 rigidoR6="Braços rígidos R6, sem cotovelo: cruzam pelo ombro (NarutoRig)",
 articulado="Braço e antebraço separados nos dois lados: IK de dois segmentos (NarutoRig)",
 estatico="Sem braços separados: o corpo respira e inclina no ataque, os braços não se movem (NarutoRig)",
}
local fronts:{[string]:string}={
 AnimeFront="Attachment AnimeFront com o LookVector saindo do peito (OrientacaoPersonagem, 1ª opção)",
 AnimeYawDegrees="Atributo numérico AnimeYawDegrees no modelo (OrientacaoPersonagem, 2ª opção)",
}
local poses:{[string]:string}={
 BracosCruzados="Braços cruzados à frente do peito (NarutoRig)",
}
local portraits:{[string]:string}={
 Busto="Cabeça, torso e braços, giro de 12°, FOV 31 (Retrato3D)",
}
local cinematics:{[string]:string}={
 Padrao="Linha de tempo da Cinematica (4,5 s, impacto em 3,2 s) e CameraAtaque com dois sujeitos",
}
-- Nenhuma animação de invocação, dano ou eliminação por personagem existe ainda.
local animations:{[string]:string}={}
local soundMoments:{[string]:string}={
 invocacao="Invocação",ataque="Ataque",impacto="Impacto",dano="Dano recebido",eliminacao="Eliminação",
}
C.rigs=rigs;C.fronts=fronts;C.poses=poses;C.portraits=portraits;C.cinematics=cinematics
C.animations=animations;C.soundMoments=soundMoments

-- Valores de hoje, fixos no NarutoRig e na Cinematica até a fase 3.
local defaultBreathing:Respiracao={amplitude=1,period=3.6}
C.defaults={height=2.6,breathing=defaultBreathing,cinematic="Padrao"}
-- Limites de sanidade, não artísticos: a calibração com o modelo real é da fase 4.
C.limits={height={1.5,4},amplitude={0,2},period={1,10}}

local entries:{[string]:Personagem}={
 NarutoSage={
  key="NarutoSage",asset="Naruto_Sage_R6",
  -- rig e front dizem o que o modelo deve ter. O NarutoRig ainda detecta o rig pela geometria e o
  -- OrientacaoPersonagem ainda aceita outros métodos; a confirmação com o asset é da fase 4.
  rig="rigidoR6",front="AnimeFront",
  idle="BracosCruzados",attack="Rasengan",portrait="Busto",outline=true,
  height=2.6,breathing={amplitude=1,period=3.6},cinematic="Padrao",
 },
}
C.entries=entries

local fields:{[string]:boolean}={}
for _,f in ipairs({"key","asset","rig","front","idle","attack","portrait","outline","height","breathing","summon","hurt","death","sounds","cinematic"}) do fields[f]=true end
-- Nomes do catálogo lógico e do combate. Qualquer campo fora da lista acima já é recusado; esta lista
-- só deixa a mensagem mais clara.
local logic:{[string]:boolean}={}
for _,f in ipairs({"atk","pv","cost","mana","power","health","hp","damage","dano","vida","custo","skill","habilidade","minRound","producer","category","role","world","from"}) do logic[f]=true end

local function range(r:{number}):string return string.format("entre %g e %g",r[1],r[2]) end
local function within(v:any,r:{number}):boolean
 return typeof(v)=="number" and v==v and v>=r[1] and v<=r[2]
end

-- Problemas de um item, um texto por problema; lista vazia quando o item é válido. Não confere se o
-- efeito de ataque existe: isso é do cliente (TropasAnime.problems, com AtaquesAnime).
function C.problems(key:string,entry:any):{string}
 local list:{string}={}
 local function add(s:string) table.insert(list,key..": "..s) end
 if typeof(entry)~="table" then add("o item não é uma tabela");return list end
 for field in pairs(entry) do
  if typeof(field)~="string" then add("campo com nome que não é texto")
  elseif logic[field] then add("o campo '"..field.."' é do catálogo lógico ou do combate e não pertence ao registro visual (fica no CardCatalog)")
  elseif not fields[field] then add("campo desconhecido '"..field.."'") end
 end
 local function text(field:string):string?
  local v=entry[field]
  if typeof(v)~="string" or v=="" then add("'"..field.."' precisa ser um texto não vazio");return nil end
  return v
 end
 local own=text("key")
 if own and own~=key then add("'key' ("..own..") difere da chave do item no registro") end
 text("asset")
 local function known(field:string,set:{[string]:string},optional:boolean)
  local v=entry[field]
  if v==nil and optional then return end
  if typeof(v)~="string" then add("'"..field.."' precisa ser uma chave (texto)")
  elseif not set[v] then add("'"..field.."' = '"..v.."' não é uma chave conhecida") end
 end
 known("rig",rigs,false);known("front",fronts,false);known("idle",poses,false);known("portrait",portraits,false)
 known("cinematic",cinematics,true)
 known("summon",animations,true);known("hurt",animations,true);known("death",animations,true)
 local attack=entry.attack
 if typeof(attack)~="string" or attack=="" then add("'attack' precisa ser a chave de um efeito (texto), nunca um valor de dano") end
 if typeof(entry.outline)~="boolean" then add("'outline' precisa ser verdadeiro ou falso") end
 local height=entry.height
 if height~=nil and not within(height,C.limits.height) then add("'height' precisa ser um número "..range(C.limits.height).." (studs)") end
 local breathing=entry.breathing
 if breathing~=nil then
  if typeof(breathing)~="table" then add("'breathing' precisa ser uma tabela {amplitude, period}")
  else
   for f in pairs(breathing) do
    if f~="amplitude" and f~="period" then add("'breathing' tem o campo desconhecido '"..tostring(f).."'") end
   end
   if not within(breathing.amplitude,C.limits.amplitude) then add("'breathing.amplitude' precisa ser um número "..range(C.limits.amplitude)) end
   if not within(breathing.period,C.limits.period) then add("'breathing.period' precisa ser um número "..range(C.limits.period).." (segundos)") end
  end
 end
 local sounds=entry.sounds
 if sounds~=nil then
  if typeof(sounds)~="table" then add("'sounds' precisa ser uma tabela de momento para chave lógica")
  else
   for moment,value in pairs(sounds) do
    if typeof(moment)~="string" or not soundMoments[moment] then add("'sounds' tem o momento desconhecido '"..tostring(moment).."'")
    elseif typeof(value)~="string" or value=="" then add("'sounds."..moment.."' precisa ser uma chave lógica (texto)")
    elseif string.find(value,"://",1,true) or string.match(value,"^%d+$") then
     add("'sounds."..moment.."' parece um AssetId; use uma chave lógica (IDs reais só com aprovação do responsável)")
    end
   end
  end
 end
 return list
end
return C
