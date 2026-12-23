--!strict
-- Relógio de apresentação. Um único contato lógico, mesmo com vários pulsos.
local Cine=require(script.Parent.Cinematica)
local forms=require(script.Parent.Elenco)
local M={}
export type Timeline={duration:number,contact:number,prepare:number,release:number,pulses:{number},state:string}
local states:{[string]:{[string]:boolean}}={}
local beats:{[string]:{number}}={
 NarutoBaryon={.56,.78,1},HakuEdo={.56,.78,1},Shukaku={.56,.78,1},GaaraBeast={.56,.78,1},TsunadeGuerra={.68,1},KillerBeeShippuden={.60,.80,1}
}
for _,v in ipairs(forms) do
 local attacks=v.atk>0
 local entry:{[string]:boolean}={IDLE=true,BANISH=true,RESTORE=true,SUMMON=not v.exclusive,SELECT=true,
  ATTACK_PREPARE=attacks,ATTACK=attacks,IMPACT=true,RETURN=true,HURT=true,DEATH=true,
  HEAL=v.heal~=nil or v.special~=nil,SPECIAL=v.key=="NarutoBaryon",TRANSFORM=v.key=="GaaraBeast" or v.key=="Shukaku"}
 table.freeze(entry);states[v.key]=entry
end
M.states=table.freeze(states)
function M.beats(key:string,kind:string):{number}
 return if kind=="attack" and beats[key] then table.clone(beats[key]) else {1}
end
-- Tempo em segundos reais, por técnica. O último pulso é o contato
-- autoritativo; os demais são somente apresentação.
-- Aceleração por técnica: começo curto, execução rápida e desfecho legível.
-- A janela final comporta dissipação, reação e morte sem alterar o servidor.
local timings:{[string]:{number}}={
 NarutoBase={2.65,1.76},NarutoKurama1={2.55,1.65},NarutoBaryon={2.90,1.94},
 GaaraShippuden={1.95,1.06},GaaraFerido={2.55,1.62},GaaraGuerra={2.65,1.70},
 GaaraBeast={3.20,2.20},Shukaku={3.45,2.43},
 HakuClassico={1.80,.93},HakuFerida={2.38,1.46},HakuEdo={2.90,1.96},
 TsunadeHokage={2.35,1.42},TsunadeGuerra={2.72,1.76},
 TeuchiIchiraku={2.20,1.38},SasoriMarionnette={3.15,2.22},KillerBeeShippuden={2.95,1.98},
 JirayaClassico={3.00,1.98},SasukeShippuden={2.32,1.45},Tobi={2.85,1.91},
 KonanShippuden={2.40,1.38},Hashirama={2.65,1.83},MadaraUchiha={2.60,1.56},Orochimaru={2.32,1.43}
}
local supportTimings:{[string]:{number}}={TeuchiIchiraku={2.25,1.45},KaguyaOtsutsuki={2.35,1.27},ShikamaruShippuden={2.65,1.48}}
function M.plan(key:string,kind:string,count:number,reduced:boolean,sage:boolean):Timeline
 local pulses=M.beats(key,kind)
 local long=#pulses>1 or kind=="transform" or kind=="banish" or count==2
 local action=if kind=="support" then "HEAL" elseif kind=="transform" then "TRANSFORM" elseif kind=="banish" then "SPECIAL" else "ATTACK"
 if not reduced and sage and key=="NarutoSage" and kind=="attack" then
  return {duration=Cine.duration,contact=Cine.impact,prepare=Cine.prepare,release=Cine.impactEnd,pulses=pulses,state=action}
 end
 if not reduced then
  local tune=if kind=="support" then (supportTimings[key] or (if key=="TsunadeGuerra" then {2.25,1.30} else {2.00,1.10})) elseif kind=="banish" then {3.30,2.22} elseif kind=="transform" then {3.10,2.08} else timings[key]
  if tune then
   local impact=tune[2]
   return {duration=tune[1],contact=impact,prepare=math.min(.32,.19*impact),release=impact+.085,pulses=pulses,state=action}
  end
 end
 local contact=if reduced then .23 elseif long then 1.72 else 1.05
 return {duration=if reduced then .65 elseif long then 2.75 else 1.95,contact=contact,prepare=contact*.28,release=contact+.07,pulses=pulses,state=action}
end
function M.sample(m:Timeline,t:number):(string,number)
 if t<0 or t>=m.duration then return "IDLE",0 end
 if t<m.prepare then return if m.state=="ATTACK" then "ATTACK_PREPARE" else m.state,-.13*Cine.ramp(t,0,m.prepare) end
 if t<m.contact then return m.state,-.13+1.13*Cine.ramp(t,m.prepare,m.contact) end
 if t<m.release then return "IMPACT",1 end
 return "RETURN",1-Cine.ramp(t,m.release,m.duration)
end
return M
