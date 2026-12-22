--!strict
-- A lista é comum ao baralho, ao manifesto e ao carregador de materiais do proprietário.
export type Form={id:string, family:string, form:string, key:string, model:string, atk:number, def:number, heal:number?, exclusive:boolean?}
local list:{Form}={}
local function add(id:string,family:string,form:string,key:string,model:string,atk:number,def:number,heal:number?,exclusive:boolean?)
 table.insert(list,{id=id,family=family,form=form,key=key,model=model,atk=atk,def=def,heal=heal,exclusive=exclusive})
end
add("Akari@2:1","Naruto","Base","NarutoBase","Naruto_Base",3,3)
add("Akari@2:2","Naruto","Sábio","NarutoSage","Naruto_Sage_R6",5,4)
add("Akari@2:3","Naruto","Kurama Modo 1","NarutoKurama1","Naruto_Kurama_1",6,5)
add("Akari@2:4","Naruto","Baryon","NarutoBaryon","Naruto_Baryon",9,10)
add("Akari@1:1","Gaara","Shippuden","GaaraShippuden","Gaara_Shippuden",4,3)
add("Akari@1:2","Gaara","Ferido","GaaraFerido","Gaara_Ferido",4,5)
add("Akari@1:3","Gaara","Guerra Ninja","GaaraGuerra","Gaara_Guerra",5,5)
add("Akari@1:4","Gaara","Beast Mode","GaaraBeast","Gaara_Beast",7,4)
add("Goro@6:1","Haku","Clássico","HakuClassico","Haku_Classico",1,5)
add("Goro@6:2","Haku","Ferida","HakuFerida","Haku_Ferida",2,6)
add("Goro@6:3","Haku","Edo Tensei","HakuEdo","Haku_Edo_Tensei",2,8)
add("Yuna@5:1","Tsunade","Senju","TsunadeSenju","Tsunade_Senju",0,3,3)
add("Yuna@5:2","Tsunade","Hokage","TsunadeHokage","Tsunade_Hokage",2,4,4)
add("Yuna@5:3","Tsunade","Guerra Ninja","TsunadeGuerra","Tsunade_Guerra",3,4,6)
add("FormaShukaku","Gaara","Shukaku","Shukaku","Shukaku",6,14,nil,true)
return table.freeze(list)
