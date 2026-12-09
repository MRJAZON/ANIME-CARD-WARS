--!strict
-- Buffer privado por participante. Guarda snapshots serializáveis já filtrados pelo servidor.
-- Não altera o resultado das ações, não aceita dano do cliente e não retém o deck rival.
local H={limit=24}
export type Entry={rev:number,data:any}
export type Queue={Entry}
local function clone(value:any):any
 if type(value)~="table" then return value end
 local result:any={}
 for k,v in pairs(value) do result[k]=clone(v) end
 return result
end
function H.push(queue:Queue,data:any)
 local rev=data.rev
 if #queue>0 and queue[#queue].rev>=rev then return end
 table.insert(queue,{rev=rev,data=clone(data)})
 if #queue>H.limit then table.remove(queue,1) end
end
function H.next(queue:Queue,since:number,latest:any):any
 -- Só reproduz um próximo estado contíguo; se houve uma lacuna, ressincroniza.
 for _,entry in ipairs(queue) do
  if entry.rev==since+1 then return clone(entry.data) end
 end
 return latest
end
return H
