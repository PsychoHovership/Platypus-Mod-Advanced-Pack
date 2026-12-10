local mx = 0
local my = 0
local focusX
local focusY
local baseAcceleration
local focusAcceleration
local movementThreshold
local leaveDirection
local hangTime
local invulnTime
local firstShotDelay
local backSprite
local backOffX
local backOffY
local backSortOrder
local backAnimator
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

    focusX = self.commandArgs.GetFieldFloat("focus_x", 500)
    focusY = -self.commandArgs.GetFieldFloat("focus_y", 240)
    leaveDirection = self.commandArgs.GetFieldString("leaveDirection", "left")
    baseAcceleration = self.customBehaviourData.GetFieldFloat("baseAcceleration", 0)
    focusAcceleration = self.customBehaviourData.GetFieldFloat("focusAcceleration", 0)
    movementThreshold = self.customBehaviourData.GetFieldFloat("movementThreshold", 0)
    hangTime = self.customBehaviourData.GetFieldInt("hangTime", 900)
    invulnTime = self.customBehaviourData.GetFieldInt("invulnTime", 0)
    firstShotDelay = self.customBehaviourData.GetFieldInt("firstShotDelay", 0)

    backSprite = self.customBehaviourData.GetFieldString("backSprite", "")
    backOffX = self.customBehaviourData.GetFieldFloat("backOffX", 0)
    backOffY = self.customBehaviourData.GetFieldFloat("backOffY", 0)
    backSortOrder = self.customBehaviourData.GetFieldInt("backSortOrder", -1)
    if backSprite ~= "" then
        backAnimator = self.SpawnAttachedSpriteAnimator(backSprite, backSortOrder)
        backAnimator.position = { x = backOffX, y = backOffY }
    end
end

function OnTick()
    self.movement = { x = mx, y = my, z = 0 }
    mx = mx + RandRangeF(-baseAcceleration, baseAcceleration)
    my = my + RandRangeF(-baseAcceleration, baseAcceleration)

    if self.position.x > focusX and mx > -movementThreshold then mx = mx - focusAcceleration end
    if self.position.x < focusX and mx < movementThreshold then mx = mx + focusAcceleration end
    if self.position.y > focusY and my > -movementThreshold then my = my - focusAcceleration end
    if self.position.y < focusY and my < movementThreshold then my = my + focusAcceleration end

    local lastFrame = self.animator.currentFrame
    self.animator.GoTo(self.GetDamageFrame(self.data.maxHitPoints, self.hitPoints, self.animator.totalFrames))
    self.HandleDamageEffects(self.animator.currentFrame, lastFrame)
    if backSprite ~= "" then
        local backFrame = math.floor(backAnimator.totalFrames * backAnimator.timePerFrame)
        local backIndex = self.lifetime % backFrame / backFrame * backAnimator.totalFrames
        backAnimator.enabled = backIndex ~= backAnimator.totalFrames
        if backAnimator.enabled then backAnimator.GoTo(math.floor(backIndex)) end
    end

    if self.lifetime > hangTime then
        if leaveDirection == "up" then
            focusY = 400
            if self.position.y > 200 then self.Deactivate() end
        elseif leaveDirection == "down" then
            focusY = -1000
            if self.position.y < -800 then self.Deactivate() end
        elseif leaveDirection == "right" then
            focusX = 1400
            if self.position.x > 1000 then self.Deactivate() end
        else
            focusX = -1000
            if self.position.x < -200 then self.Deactivate() end
        end
    end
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
end

function CanFire()
    return self.lifetime > firstShotDelay
end

function HasCollision()
    return true
end

function ShouldKillPlayerOnTouch()
    return self.lifetime > invulnTime
end
