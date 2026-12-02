local CryBaby,super = Class(Object,"CryBaby")

function CryBaby:init(x,y)
    self.sprite = Sprite("misc/cry/face")  
    super.init(self,x,y,self.sprite.width,self.sprite.height)
    self:setOrigin(.5,.5)
    --self:setScale(2, 2)
    
    

    self.mouth = Sprite("misc/cry/mouth")
    self.mouth:setParent(self.sprite)

    self:addChild(self.sprite)

    self.sprite:play(1/4)
    self.mouth:play(1/4)
end

return CryBaby