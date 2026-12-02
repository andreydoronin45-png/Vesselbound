local WobblyThing,super = Class(Object,"WobblyThing")

function WobblyThing:init(x,y)
    self.sprite = Sprite("misc/wobblything")  
    super.init(self,x,y,self.sprite.width,self.sprite.height)
    self:setOrigin(.5,1)
    self:setScale(2, 2)
    
    self:addChild(self.sprite)

    self.sprite:addFX(ShaderFX(Assets.getShader("grayscale")))
    self.sprite:play(1/4)
end

return WobblyThing