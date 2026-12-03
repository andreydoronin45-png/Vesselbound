---@class Encounter : Encounter
local Encounter, super = HookSystem.hookScript(Encounter)

local old_prop_name = "reduced_tp"

function Encounter:hasReducedTension()
     
    if self[old_prop_name] ~= nil then
        Ch4Lib.logger:warnNotify("Encounter \""..(self.id or "nil").."\" uses old reduced_tp field! Please change \n[color:yellow]          it to reduced_tension.")
        self.reduced_tension = self[old_prop_name] or false
         
        self[old_prop_name] = nil
    end
    return super.hasReducedTension(self)
end

return Encounter
