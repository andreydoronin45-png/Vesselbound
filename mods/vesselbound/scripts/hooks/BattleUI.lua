local BattleUI, super = Class("BattleUI", true)

function BattleUI:drawState()
    super.drawState(self)

    local is_enemy_select = (Game.battle.state == "ENEMYSELECT")
    local enemies = Game.battle:getActiveEnemies()

    if self.goner_name_pool then
        for _, obj in ipairs(self.goner_name_pool) do
            obj.visible = false
        end
    end

    if is_enemy_select then
        self.goner_name_pool = self.goner_name_pool or {}
        local pool_index = 1

        for index, enemy in ipairs(enemies) do
            if enemy.current_chars and enemy.name then
                local x = 80
                local y = 50 + (index - 1) * 30

                local default_font = Assets.getFont("main")

                local max_clear_x = enemy:canSpare() and 385 or 410
                local raw_width = default_font:getWidth(enemy.name) + 10
                local clear_width = math.min(raw_width, max_clear_x - x)

                Draw.setColor(0, 0, 0, 1)
                love.graphics.rectangle("fill", x, y, clear_width, 30)
                Draw.setColor(1, 1, 1, 1)

                local color_tag = "[color:white]"
                if enemy:canSpare() then
                    color_tag = "[color:yellow]"
                elseif enemy.tired then
                    color_tag = "[color:#00b2ff]"
                end

                local current_x = x
                -- Делаем саму ячейку буквы чуть уже, но даем полноценный пробел между ними
                local base_slot_width = default_font:getWidth("W") * 0.65

                for i = 1, #enemy.name do
                    local char = enemy.name:sub(i, i)
                    local slot_width = base_slot_width

                    -- Полноценный видимый пробел (10 пикселей вместо 3)
                    if char == " " then
                        slot_width = 10
                    end

                    local char_width = default_font:getWidth(char)
                    local x_offset = (slot_width - char_width) / 2

                    if char ~= " " then
                        local text_obj = self.goner_name_pool[pool_index]
                        if not text_obj then
                            text_obj = Text("", 0, 0, 60, 40)
                            self:addChild(text_obj)
                            self.goner_name_pool[pool_index] = text_obj
                        end
                        pool_index = pool_index + 1

                        local formatted = "[style:GONER]" .. color_tag .. "[font:main]" .. char

                        if text_obj.last_formatted ~= formatted then
                            text_obj:setText(formatted)
                            text_obj.last_formatted = formatted
                        end

                        text_obj.x = current_x + x_offset
                        text_obj.y = y
                        text_obj:setScale(1.0, 1.0)
                        text_obj.visible = true
                    end

                    current_x = current_x + slot_width
                end
            end
        end
    end
end

return BattleUI
