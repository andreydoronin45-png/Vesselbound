local Textbox, super = HookSystem.hookScript(Textbox)

function Textbox:updateTextBounds()
    super.updateTextBounds(self)
    if self.actor and self.actor.id == "knightmare_scene" and self.face.texture then
        self.text.x = self.text.x + 24
        self.text.width = self.text.width - 24
    end
end

return Textbox
