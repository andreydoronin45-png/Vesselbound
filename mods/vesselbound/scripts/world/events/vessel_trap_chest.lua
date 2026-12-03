local VesselTrapChest, super = Class(TreasureChest, "vessel_trap_chest")

function VesselTrapChest:init(data)
    super.init(self, data.x, data.y, data.properties)
end

function VesselTrapChest:onInteract(player, dir)
    if self:getFlag("opened") then
        self.world:showText("* (The chest is empty.)")
        return true
    end

    self:setFlag("opened", true)
    self.sprite:setFrame(2)
    Assets.playSound("locker")

    self.world:startCutscene(function(cutscene)
        local target = player or self.world.player
        local vessel = Character("device_vessel", self.x, self.y + 8)
        self.world:spawnObject(vessel, self.layer + 0.01)
        vessel:faceTowards(target)

        local side = target.x < self.x and 1 or -1
        if math.abs(target.x - self.x) < 8 then
            side = 1
        end
        local landing_x = target.x + side * 40
        local landing_y = target.y + 12

        Assets.playSound("wing")
        cutscene:wait(cutscene:jumpTo(vessel, landing_x, landing_y, 12, 20 / 30))
        vessel:faceTowards(target)
        cutscene:wait(12 / 30)

        cutscene:startEncounter("device_vessel_duo", true, {{"device_vessel:1", vessel}})
        if vessel.parent then
            vessel:remove()
        end
    end)

    return true
end

return VesselTrapChest
