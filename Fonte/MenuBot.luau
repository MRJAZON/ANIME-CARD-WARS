--!strict
-- Tela de configuração do treino. Só escolhe um nível; quem decide é o servidor.
local UI=require(script.Parent.AnimeUI)
local M={}
export type Difficulty="facil"|"normal"|"dificil"
export type Option={id:Difficulty,title:string,description:string}
local options:{Option}={
 {id="facil",title="Fácil",description="Aprenda as regras. Ataques e invocações limitados, sem exigir estratégias avançadas."},
 {id="normal",title="Normal",description="Duelo equilibrado. Usa mana, fusões, defesa, cura e ataques de forma razoável."},
 {id="dificil",title="Difícil",description="Desafio tático. Analisa ameaças, recursos, alvos, sinergias e habilidades."},
}
function M.valid(value:any):boolean
 return value=="facil" or value=="normal" or value=="dificil"
end
function M.request(solo:boolean,online:boolean,profile:string,luck:string,difficulty:Difficulty):{[string]:any}
 local mode=if online then "online" elseif solo then "bot" else "local"
 local args:{[string]:any}={mode=mode,profile=profile,luck=luck}
 if mode=="bot" then args.difficulty=difficulty end
 return args
end
function M.label(id:Difficulty):string
 for _,option in ipairs(options) do if option.id==id then return option.title end end
 return "Normal"
end
function M.draw(root:Frame,current:Difficulty,choose:(Difficulty)->(),start:()->(),back:()->(),notice:string?)
 UI.tile(root,"Treino contra bot",.09,.052,.82,.086,UI.panel,nil)
 UI.tile(root,"Escolha o nível de desafio",.08,.15,.84,.053,UI.panel,nil)
 local narrow=root.AbsoluteSize.X<root.AbsoluteSize.Y
 for i,option in ipairs(options) do
  local x,y,w,h:number,number,number,number
  if narrow then
   x,y,w,h=.075,.23+(i-1)*.145,.85,.135
  else
   x,y,w,h=.07+(i-1)*.29,.235,.28,.365
  end
  local selected=current==option.id
  local button=UI.tile(root,option.title..(if selected then "\nSelecionado" else ""),x,y,w,if narrow then h*.44 else h*.34,if selected then UI.gold else UI.ally,function() choose(option.id) end)
  button.Name="Dificuldade_"..option.id;button:SetAttribute("Selecionado",selected)
  -- Texto separado e passivo: não captura o toque, não altera a partida.
  local description=UI.label(root,option.description,x+.015,y+(if narrow then h*.44 else h*.35),w-.03,if narrow then h*.53 else h*.58,if narrow then 17 else 20,nil,true)
  description.Name="Descricao_"..option.id
 end
 UI.tile(root,"Iniciar treino · "..M.label(current),.18,.69,.64,.105,UI.gold,start).Name="IniciarTreino"
 UI.tile(root,"Voltar",.31,.82,.38,.085,UI.panel,back).Name="VoltarTreino"
 if notice and notice~="" then UI.tile(root,notice,.08,.916,.84,.07,UI.panel,nil) end
end
return M
