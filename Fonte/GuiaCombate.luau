--!strict
-- Guia de intenção local. Não compartilha peças com os efeitos de combate.
local G={}
local V=Vector3.new
local color=Color3.fromRGB
export type Guide={folder:Folder,attachments:{Attachment}}
export type Target={pad:BasePart,point:Vector3,text:string,selected:boolean,direct:boolean}
function G.new(parent:Instance):Guide
 local f=Instance.new("Folder");f.Name="Guia de combate";f.Parent=parent
 return {folder=f,attachments={}}
end
function G.clear(g:Guide)
 for _,a in ipairs(g.attachments) do a:Destroy() end
 table.clear(g.attachments);g.folder:ClearAllChildren()
end
function G.close(g:Guide) G.clear(g);g.folder:Destroy() end
local function anchor(g:Guide,pad:BasePart,point:Vector3):Attachment
 local a=Instance.new("Attachment");a.Name="Guia (visual)";a.Position=pad.CFrame:PointToObjectSpace(point);a.Parent=pad
 table.insert(g.attachments,a);return a
end
local function beam(g:Guide,a:Attachment,b:Attachment,tint:Color3,width:number,selected:boolean)
 local e=Instance.new("Beam");e.Name="Trajetória de intenção";e.Attachment0=a;e.Attachment1=b
 e.FaceCamera=true;e.Width0=width;e.Width1=width;e.Color=ColorSequence.new(tint)
 e.Transparency=NumberSequence.new(if selected then .12 else .38);e.LightEmission=.55;e.Segments=1;e.Parent=g.folder
end
local function label(g:Guide,a:Attachment,text:string,tint:Color3,touch:boolean)
 local sign=Instance.new("BillboardGui");sign.Name="Prévia de ação";sign.Adornee=a
 sign.AlwaysOnTop=true;sign.Active=false;sign.LightInfluence=0;sign.MaxDistance=240
 sign.Size=UDim2.fromOffset(if touch then 128 else 166,if touch then 31 else 38);sign.Parent=g.folder
 local txt=Instance.new("TextLabel");txt.Size=UDim2.fromScale(1,1);txt.BackgroundColor3=color(19,26,39);txt.BackgroundTransparency=.14
 txt.Text=text;txt.TextScaled=true;txt.TextWrapped=true;txt.Font=Enum.Font.GothamBold;txt.TextColor3=tint;txt.Active=false;txt.Parent=sign
 local round=Instance.new("UICorner");round.CornerRadius=UDim.new(0,6);round.Parent=txt
 local stroke=Instance.new("UIStroke");stroke.Color=tint;stroke.Thickness=1.3;stroke.Transparency=.18;stroke.Parent=txt
 local padding=Instance.new("UIPadding");padding.PaddingLeft=UDim.new(0,4);padding.PaddingRight=UDim.new(0,4);padding.Parent=txt
end
function G.draw(g:Guide,source:BasePart,model:Model?,kind:string,targets:{Target},sourceText:string?,reduced:boolean,touch:boolean)
 G.clear(g)
 local tint=if kind=="support" then color(117,246,180) elseif kind=="banish" or kind=="paralyze" then color(207,154,255) else color(255,205,97)
 if model then
  local hi=Instance.new("Highlight");hi.Name="Tropa selecionada";hi.Adornee=model
  hi.FillColor=tint;hi.FillTransparency=.87;hi.OutlineColor=tint;hi.OutlineTransparency=.06;hi.DepthMode=Enum.HighlightDepthMode.Occluded;hi.Parent=g.folder
 end
 local start=source.CFrame.Position+V(0,.62,0)
 if sourceText then label(g,anchor(g,source,source.CFrame.Position+V(0,4.95,0)),sourceText,tint,touch) end
 for _,target in ipairs(targets) do
  local finish=target.point
  local delta=V(finish.X-start.X,0,finish.Z-start.Z)
  if delta.Magnitude>.35 then
   local dir=delta.Unit;local side=V(dir.Z,0,-dir.X)
   local a=anchor(g,source,start+dir*.85)
   local b=anchor(g,target.pad,finish-dir*.55)
   local width=if reduced then .13 elseif target.selected then .26 else .19
   beam(g,a,b,tint,width,target.selected)
   -- Cabeça da seta no destino, independente da duração das animações.
   for _,sign in ipairs({-1,1}) do
    local wing=anchor(g,target.pad,finish-dir*1.37+side*(sign*.48))
    beam(g,wing,b,tint,width,target.selected)
   end
  end
  local y=if target.direct then 1.40 else 3.7
  label(g,anchor(g,target.pad,finish+V(0,y,0)),target.text,tint,touch)
 end
end
return G
