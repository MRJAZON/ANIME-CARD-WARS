--!strict
-- Contratos do núcleo; os índices de jogador são 1 e 2.
export type Unit = {id:string, owner:number, lane:number, pv:number, born:number, acted:number, farmed:number}
export type Side = {worlds:{number},offered:{number},unseen:{number},picks:{number},hpAtual:number,hpMaximo:number,mana:number,granted:number,entries:number,spent:number,power:string,powerRound:number,hand:{string},deck:{string},field:{[number]:Unit}}
export type Card = {world:number?,name:string,role:string,atk:number,pv:number,cost:number,minRound:number,art:string?,visual:string?,from:string?,producer:number?,category:string?}
export type Config = {drawOffset:number,profile:string,hp:number,hpMax:number,luck:string,seed:number,dodge:number,critical:number,multiplier:number,variation:number,cap:number,carry:boolean,grants:{number},draw:number,keepHand:boolean,postLimit:number?,farmEvent:string,farmUsesAction:boolean,evolutionPV:string,deck:{string}}
export type Action = {kind:string,lane:number?,target:number?,card:number?,second:number?,power:string?}
export type Event = {name:string,round:number,actor:number,lane:number,card:string,old:string,target:string,base:number,factor:number,bonus:number,crit:boolean,dodged:boolean,final:number,before:number,after:number,revision:number}
export type Handler = (Event)->number?
export type Match = {choosing:number,players:{Side},turn:number,round:number,lanes:number,winner:number,rev:number,cfg:Config,log:{Event},rng:()->number,hooks:{[string]:{Handler}}}
return {}
