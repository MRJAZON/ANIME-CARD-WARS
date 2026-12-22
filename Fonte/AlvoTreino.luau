--!strict
-- Robô de treino original. Só é construído na bancada de desenvolvimento.
local M={}
local V=Vector3.new
local cf=CFrame.new
local rot=CFrame.Angles
local rgb=Color3.fromRGB
local ink=rgb(25,40,61)
local shell=rgb(226,238,249)
local light=rgb(95,240,255)
function M.make(parent:Instance,variant:number):Model
 local m=Instance.new("Model");m.Name="Alvo de treino "..variant;m.WorldPivot=CFrame.identity
 m:SetAttribute("Altura",2.62)
 local accent=if variant==1 then rgb(244,131,66) elseif variant==2 then rgb(119,104,209) else rgb(22,178,184)
 local function piece(j:string,n:string,size:Vector3,pose:CFrame,color:Color3,shape:Enum.PartType?)
  local p=Instance.new("Part")
  p.Name=n;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false;p.Anchored=true
  p.Size=size;p.CFrame=pose;p.Color=color;p.Material=if color==light then Enum.Material.Neon else Enum.Material.SmoothPlastic
  if shape then p.Shape=shape end
  p:SetAttribute("AnimeJoint",j);p.Parent=m
 end
 local function joint(name:string,x:number,y:number,z:number)
  local a=Instance.new("Attachment");a.Name="Anime"..name
  local p=m:FindFirstChild("Base") :: BasePart
  a.CFrame=p.CFrame:ToObjectSpace(cf(x,y,z));a.Parent=p
 end
 piece("LowerTorso","Base",V(.54,.25,.35),cf(0,1,0),ink)
 piece("UpperTorso","Peitoral",V(.79,.57,.47),cf(0,1.43,0),shell)
 piece("UpperTorso","Corpo",V(.87,.23,.49),cf(0,1.61,0),accent)
 piece("Neck","Eixo",V(.26,.26,.26),cf(0,1.82,0),ink)
 piece("Head","Head",V(.78,.54,.59),cf(0,2.142,0),shell)
 piece("Head","Visor",V(.77,.27,.115),cf(0,2.127,.265),ink)
 piece("Head","Antena",V(.055,.17,.055),cf(.25,2.48,-.04),ink)
 piece("Head","Sinal",V(.106,.106,.106),cf(.25,2.56,-.04),light,Enum.PartType.Ball)
 for i,col in ipairs({ink,shell,accent}) do
  local size=.38-.123*(i-1)
  piece("UpperTorso","Mira",V(.04,size,size),cf(0,1.426,.245+i*.024)*rot(0,math.pi/2,0),col,Enum.PartType.Cylinder)
 end
 for _,s in ipairs({-1,1}) do
  local side=if s==1 then "Left" else "Right"
  local x=.535*s;local leg=.202*s
  piece("Head","Lente",V(.096,.126,.035),cf(s*.183,2.124,.332),light)
  piece("Head","Fone",V(.12,.31,.31),cf(s*.405,2.137,0),accent,Enum.PartType.Cylinder)
  piece(side.."UpperArm","Ombro",V(.308,.31,.34),cf(x,1.596,0),accent,Enum.PartType.Ball)
  piece(side.."UpperArm","Braço",V(.209,.34,.24),cf(x,1.418,0),ink)
  piece(side.."LowerArm","Cotovelo",V(.225,.225,.225),cf(x,1.25,0),ink,Enum.PartType.Ball)
  piece(side.."LowerArm","Antebraço",V(.282,.337,.331),cf(x,1.097,.04),shell)
  piece(side.."Hand","Luva",V(.234,.198,.246),cf(x,.842,.062),ink)
  piece(side.."UpperLeg","Coxa",V(.263,.39,.311),cf(leg,.76,0),shell)
  piece(side.."LowerLeg","Joelho",V(.28,.24,.29),cf(leg,.556,.03),ink,Enum.PartType.Ball)
  piece(side.."LowerLeg","Canela",V(.29,.332,.321),cf(leg,.353,.01),accent)
  piece(side.."Foot","Pé",V(.341,.188,.46),cf(leg,.094,.058),ink)
  joint(side.."UpperArmPivot",x,1.60,0);joint(side.."LowerArmPivot",x,1.25,0)
  joint(side.."HandPivot",x,.94,.062);joint(side.."Hand",x,.78,.062)
  joint(side.."UpperLegPivot",leg,.94,0);joint(side.."LowerLegPivot",leg,.556,.03)
 end
 joint("HeadPivot",0,1.88,0);joint("UpperTorsoPivot",0,1.10,0)
 m.Parent=parent
 return m
end
return M
