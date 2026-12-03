local character, super = HookSystem.hookScript("noelle")
---@cast character PartyMember
---@cast super PartyMember

function character:init()
    super.init(self)

	 
    self.highlight_color = ColorUtils.hexToRGB("#ECFFBBFF")
		 
    self.highlight_color_alt = ColorUtils.hexToRGB("#5259C2FF")
end

return character
