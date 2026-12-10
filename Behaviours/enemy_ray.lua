local my = 0
local yAcceleration = 0
local direction
local spriteIndex = 0
local splashed = false
local mathSign = 0
local fruitSets = {}
local fruitOffX
local fruitOffY

function OnInitialise()
    if self.customBehaviourData.HasField("fruitSets") then
        local f = self.customBehaviourData.GetFieldIntArray("fruitSets")
        for i = 1, #f do fruitSets[i] = f[i] or 0 end
    else fruitSets = nil end
	fruitOffX = self.customBehaviourData.GetFieldFloat("fruitOffX", 0)
	fruitOffY = self.customBehaviourData.GetFieldFloat("fruitOffY", 0)

    direction = self.commandArgs.GetFieldInt("direction", 0)
    if direction == 0 then yAcceleration = math.random(1, 2) == 1 and -0.0001 or 0.0001
    elseif direction == 1 then yAcceleration = -0.0001
    elseif direction == 2 then yAcceleration = 0.0001
    end
end

function OnTick()
    if Globals.createSplashes and not splashed and self.position.y < -580 then
        self.CreateFancySplashes()
        splashed = true
    end
    self.movement = { x = -4, y = -my, z = 0 }
    my = my + yAcceleration
    if my > 0 then mathSign = 1 elseif my < 0 then mathSign = -1 else mathSign = 0 end
    if yAcceleration < 0.1 and yAcceleration > -0.1 then yAcceleration = yAcceleration * 1.05 end

    if math.abs(my * 0.02) > math.abs(3) then
        local spriteCounter = Round(4 * (18 / self.animator.totalFrames))
        if self.lifetime % spriteCounter == 0 then spriteIndex = spriteIndex + my <= 0 and 1 or -1 end
    else spriteIndex = Round(math.pi * -8 * math.pow(math.abs(my * 0.02), 1.5) % 1 * self.animator.totalFrames * mathSign) end

    spriteIndex = (spriteIndex + self.animator.totalFrames) % self.animator.totalFrames
    self.animator.GoTo(spriteIndex)

    if self.position.x < -50 then self.Deactivate() end
end

function OnKill()
    if fruitSets ~= nil then
        for i = 1, #fruitSets do MakeBonuses(self.worldPosition.x + fruitOffX, self.worldPosition.y + fruitOffY, fruitSets[i]) end
    end
    if self.customBehaviourData.HasField("shipShardsData") then
        local s = self.customBehaviourData.GetFieldFloatArray("shipShardsData")
        self.SpawnShipShards(s[1], s[2], s[3], s[4], s[5], s[6], s[7], s[8], s[9], s[10], s[11])
    end
    if self.customBehaviourData.HasField("shipDebrisData") then
        local d = self.customBehaviourData.GetFieldFloatArray("shipDebrisData")
        self.SpawnShipDebris(d[1], d[2], d[3], d[4], d[5], d[6], d[7], d[8], d[9], d[10], d[11])
    end
    self.SpawnShipShards(10, -6, 0, -15, 5, 0, 0, 0, 0, 0, 0)
    self.SpawnShipDebris(4, -9, 3, -15, 5, 0, 0, 2, 4, 2, 4)
end

function HasCollision()
    return true
end

function ShouldKillPlayerOnTouch()
    return self.position.x <= 640
end
