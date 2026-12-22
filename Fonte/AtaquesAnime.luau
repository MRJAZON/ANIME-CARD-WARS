--!strict
-- Catálogo de apresentação de ataques especiais. O servidor nunca chama estes efeitos.
local Rasengan=require(script.Parent.Rasengan)
local A={}
export type Effect={key:string,data:Rasengan.Effect}
export type Renderer={create:(Instance,Vector3,number?)->Rasengan.Effect,update:(Rasengan.Effect,Vector3,number)->(),impact:(Instance,Vector3)->(),destroy:(Rasengan.Effect?)->()}
local renderers:{[string]:Renderer}={Rasengan=Rasengan}
function A.supports(key:string):boolean return key=="Contato" or renderers[key]~=nil end
function A.create(key:string,parent:Instance,point:Vector3,height:number):Effect?
 local r=renderers[key];if not r then return nil end
 return {key=key,data=r.create(parent,point,height)}
end
function A.update(effect:Effect,point:Vector3,age:number) renderers[effect.key].update(effect.data,point,age) end
function A.impact(key:string,parent:Instance,point:Vector3) local r=renderers[key];if r then r.impact(parent,point) end end
function A.destroy(effect:Effect?) if effect then renderers[effect.key].destroy(effect.data) end end
return A
