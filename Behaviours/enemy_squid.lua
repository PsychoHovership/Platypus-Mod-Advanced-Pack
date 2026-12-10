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
local entityType
local bottomSprite
local bottomOffX
local bottomOffY
local bottomSortOrder
local bottomAnimator
local bottomCollider
local eyeSprite
local eyeOffX
local eyeOffY
local eyeSortOrder
local eyeAnimator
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
    focusY = -self.commandArgs.GetFieldFloat("focus_y", 350)
    leaveDirection = self.commandArgs.GetFieldString("leaveDirection", "left")
    baseAcceleration = self.customBehaviourData.GetFieldFloat("baseAcceleration", 0)
    focusAcceleration = self.customBehaviourData.GetFieldFloat("focusAcceleration", 0)
    movementThreshold = self.customBehaviourData.GetFieldFloat("movementThreshold", 0)
    hangTime = self.customBehaviourData.GetFieldInt("hangTime", 900)
    invulnTime = self.customBehaviourData.GetFieldInt("invulnTime", 0)
    firstShotDelay = self.customBehaviourData.GetFieldInt("firstShotDelay", 0)
    entityType = self.customBehaviourData.GetFieldInt("entityType", 0)

    bottomSprite = self.customBehaviourData.GetFieldString("bottomSprite", "")
    bottomOffX = self.customBehaviourData.GetFieldFloat("bottomOffX", 0)
    bottomOffY = self.customBehaviourData.GetFieldFloat("bottomOffY", 0)
    bottomSortOrder = self.customBehaviourData.GetFieldInt("bottomSortOrder", -1)
    if bottomSprite ~= "" then
        bottomAnimator = self.SpawnAttachedSpriteAnimator(bottomSprite, bottomSortOrder)
        bottomAnimator.position = { x = bottomOffX, y = bottomOffY - (GetSpriteDimensions(self.animator.currentSheet, 0).y / 2) - (GetSpriteDimensions(bottomAnimator.currentSheet, 0).y / 2) }
        bottomAnimator.LoopAnimation()
        bottomCollider = bottomAnimator.AddCollider()
    end
    eyeSprite = self.customBehaviourData.GetFieldString("eyeSprite", "")
    eyeOffX = self.customBehaviourData.GetFieldFloat("eyeOffX", 0)
    eyeOffY = self.customBehaviourData.GetFieldFloat("eyeOffY", 0)
    eyeSortOrder = self.customBehaviourData.GetFieldInt("eyeSortOrder", -2)
    if eyeSprite ~= "" then
        eyeAnimator = self.SpawnAttachedSpriteAnimator(eyeSprite, eyeSortOrder)
        eyeAnimator.position = { x = eyeOffX, y = eyeOffY }
        eyeAnimator.LoopAnimation()
    end
end

function OnTick()
    self.movement = { x = mx, y = my, z = 0 }
    mx = mx + (math.random() * (2 * baseAcceleration) - baseAcceleration)
    my = my + (math.random() * (2 * baseAcceleration) - baseAcceleration)

    if self.position.x > focusX and mx > -movementThreshold then mx = mx - focusAcceleration end
    if self.position.x < focusX and mx < movementThreshold then mx = mx + focusAcceleration end
    if self.position.y > focusY and my > -movementThreshold then my = my - focusAcceleration end
    if self.position.y < focusY and my < movementThreshold then my = my + focusAcceleration end

    self.CheckCollision(bottomCollider)
    local lastFrame = self.animator.currentFrame
    self.animator.GoTo(self.GetDamageFrame(self.data.maxHitPoints, self.hitPoints, self.animator.totalFrames))
    self.HandleDamageEffects(self.animator.currentFrame, lastFrame)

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
    if entityType == 1 then
        if self.lifetime > firstShotDelay and self.lifetime < hangTime + 200 then return self.lifetime % 500 < 450 end
    else
        if self.lifetime > firstShotDelay then return self.position.x > 60 end
    end
end

function HasCollision()
    return true
end

function ShouldKillPlayerOnTouch()
    return self.lifetime > invulnTime
end
