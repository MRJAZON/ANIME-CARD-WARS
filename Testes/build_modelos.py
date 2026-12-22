"""Exporta os próprios templates Luau para XML, sem conversão pelo Blender."""
from bancada import run
print(run('''
local fs=require("@lune/fs")
local O=require("./Originais")
local entries=require("./Elenco")
local function folder(parent,name)
 local obj=Instance.new("Folder");obj.Name=name;obj.Parent=parent;return obj
end
local root=folder(nil,"AnimeCarssModelosV135")
local n=0
for _,entry in ipairs(entries) do
 local dst=folder(folder(root,entry.key),"Model")
 if entry.key=="NarutoSage" then
  for _,name in {"SageDados","SageLocal"} do
   local mod=Instance.new("ModuleScript");mod.Name=name
   mod.Source=fs.readFile("Fonte/"..name..".luau");mod.Parent=dst
  end
 else
  local model=assert(O.get(entry.key)):Clone()
  model.Name=entry.model;model:SetAttribute("AnimePack",135)
  model:SetAttribute("AnimeKey",entry.key)
  model:SetAttribute("AnimeParts",#model:GetChildren())
  local first=model:GetChildren()[1]
  local origin=Instance.new("Attachment")
  origin.Name="AnimeBaseV135";origin.CFrame=first.CFrame:Inverse();origin.Parent=first
  model:SetAttribute("AnimeNodes",#model:GetDescendants())
  model.Parent=dst;n+=1
 end
end
assert(n==14)
fs.writeFile("AnimeCarss-Modelos3D-v135.rbxmx",rb.serializeModel({root},true))
print(n,"modelos e gerador do Sábio")
'''))
