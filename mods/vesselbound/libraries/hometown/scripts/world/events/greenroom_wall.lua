

local GreenRoomWall, super = Class(Event)

function GreenRoomWall:init(data)
    super.init(self, data)
	self.height = self.height - 10
	
	
	

	
    local properties = data.properties or {}
    self.pixel = Assets.getTexture('bubbles/fill')
    self.draw_x = 0
    self.draw_y = 0
	self.from_amt = properties["fromamt"] or 0.4
	self.spawn_vines = properties["vines"] ~= false
	self.spawn_shines = properties["shines"] ~= false
	self.tile_speed = 1

	local can_kill = Game:getFlag("can_kill", false)
    if Game.world.map.id:find("floortv/") and can_kill == true then
		self.tile_speed = 0.4
		self.spawn_shines = false
	end

    self.shine_timer = 0
    self.shine_frame = 0

	self.scale = 2
	self.texture = Assets.getTexture('world/castle_town/tv/star_tile')
	self.tex_width = self.texture:getWidth() * self.scale
	self.tex_height = self.texture:getHeight() * self.scale + 5
    self.vine_texture = Assets.getTexture('world/castle_town/tv/green_room_vines')
    self.shine_frames = Assets.getFrames('world/castle_town/tv/shine_white')

	if not Game.world.map.star_canvas then
		Game.world.map.star_canvas = love.graphics.newCanvas(Game.world:getSize())
        Draw.pushCanvas(Game.world.map.star_canvas)
        for w = 0, Game.world.width / self.tex_width + 2 do
            for h = 0, Game.world.height / self.tex_height + 1 do
                Draw.setColor((w + h) % 2 == 0 and {140/255, 180/255, 151/255} or {160/255, 217/255, 136/255})
                Draw.draw(self.texture, w * self.tex_width, h * self.tex_height, 0, self.scale, self.scale)
            end
        end
        Draw.popCanvas()
    end
end

function GreenRoomWall:update()
    super.update(self)
    self.draw_x = (self.draw_x - DTMULT * self.tile_speed) % (2 * self.tex_width)
    self.draw_y = (self.draw_y + DTMULT * self.tile_speed) % (2 * self.tex_height)

    self.shine_timer = self.shine_timer + DT
    if self.shine_timer >= 1/2.4 then
        self.shine_timer = self.shine_timer - 1/2.4
        self.shine_frame = self.shine_frame % #self.shine_frames + 1
    end
end

function GreenRoomWall:draw()
    super.draw(self)

    
    Draw.setColor({168/255, 228/255, 131/255})
    love.graphics.rectangle("fill", 0, 0, self.width, self.height)

    
    love.graphics.stencil(function ()
        love.graphics.rectangle("fill", 0, 0, self.width, self.height)
    end, "replace", 1)
    love.graphics.setStencilTest("equal", 1)
    Draw.setColor(COLORS.white)
    Draw.draw(Game.world.map.star_canvas, -2 * self.tex_width + self.draw_x, -self.tex_height + self.draw_y)

    
    Draw.setColor(COLORS.white)
    
    Draw.pushShader(Assets.getShader("gradient_a"), {
        
		from = Utils.mergeColor({102/255, 131/255, 157/255}, {140/255, 180/255, 151/255}, self.from_amt),
        to = {168/255, 228/255, 131/255},
        scale = 1
    })
    Draw.draw(self.pixel, 0, 0, 0, self.width, self.height)
    Draw.popShader()

    
	if self.spawn_vines then
		for x = 0, self.width, self.vine_texture:getWidth() * 2 do
			Draw.draw(self.vine_texture, x, 0, 0, 2, 2)
		end
	end
    love.graphics.setStencilTest()

    
	if self.spawn_shines then
		local max_amount = self.width / 55

		Draw.setColor(232/255, 1, 200/255)
		for i = 0, max_amount do
			local y_offset = 10
			if i % 2 == 1 then
				y_offset = 4
			end
			local starting_index = 0
			if i % 3 == 1 then
				starting_index = 1
			end
			Draw.draw(self.shine_frames[(self.shine_frame + starting_index - 1) % 4 + 1], (i * 55), y_offset, 0, 2, 2)
		end

		max_amount = self.width / 80

		for i = 0, max_amount do
			local x_offset = 3
			local y_offset = 20
			if i % 2 == 1 then
				y_offset = 14
			end
			local starting_index = 0
			if i % 3 == 1 then
				starting_index = 1
			end
			Draw.draw(self.shine_frames[(self.shine_frame + starting_index - 1) % 4 + 1], 5 + (i * 75) + x_offset, 5 + y_offset, 0, 2, 2)
		end
	end
	
	Draw.setColor(159/255,216/255,135/255,0.3)
	Draw.rectangle("fill", 0, self.height, self.width, 30)
	Draw.setColor(1,1,1,1)
end

return GreenRoomWall





	

	

	











	



















 


	











	


	





















		

















































































