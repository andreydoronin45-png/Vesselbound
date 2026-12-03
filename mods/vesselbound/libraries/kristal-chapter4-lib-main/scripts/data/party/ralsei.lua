local character, super = HookSystem.hookScript("ralsei")
---@cast character PartyMember
---@cast super PartyMember

function character:init()
    super.init(self)

	 
    self.highlight_color = ColorUtils.hexToRGB("#B5E61DFF")
		 
    self.highlight_color_alt = ColorUtils.hexToRGB("#4A6ACAFF")
end

return character

