--!strict
-- Opcional. O atributo precisa ser habilitado explicitamente na experiência independente.
if script:GetAttribute("DesativarAvatar") == true then
 game:GetService("Players").CharacterAutoLoads=false
end
