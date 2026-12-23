--!strict
-- Catálogo de cabelos v143 em partes abaixo do limite do Roblox Studio.
type Record={centro:{number},size:{number},n:number,cores:string,dados:string}
local data:{[string]:Record}={}
for _,part in ipairs({require(script.Parent.Cabelos143DadosA),require(script.Parent.Cabelos143DadosB),require(script.Parent.Cabelos143DadosC)}) do
 for key,value in pairs(part) do assert(not data[key],key);data[key]=value end
end
return data
