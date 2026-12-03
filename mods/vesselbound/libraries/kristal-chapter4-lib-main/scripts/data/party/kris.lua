local character, super = HookSystem.hookScript("kris")
---@cast character PartyMember
---@cast super PartyMember

function character:init()
    super.init(self)

	 
    self.highlight_color = ColorUtils.hexToRGB("#00A2E8FF")
		 
    self.highlight_color_alt = ColorUtils.hexToRGB("#526ACDFF")
end

return character
