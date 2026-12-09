--!strict
-- Política única de marcos da Arena; os perfis antigos continuam independentes.
local P={}
function P.grant(round:number):number
 if round==5 then return 5 elseif round==7 then return 7 elseif round==9 then return 9 end
 return 3
end
function P.maxTier(round:number):number
 if round>=9 then return 4 elseif round>=5 then return 3 elseif round>=3 then return 2 end
 return 1
end
function P.guaranteed(round:number):number
 if round==3 then return 2 elseif round==5 or round==9 then return 1 end
 return 0
end
function P.worldPicks(round:number):number
 if round==1 then return 2 elseif round==5 or round==9 then return 1 end
 return 0
end
return P
