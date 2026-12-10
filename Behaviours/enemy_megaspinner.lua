
local mx = 0
local my = 0
local focusX
local focusY
local baseAcceleration
local focusAcceleration
local movementThreshold
local hangtime

-- smoke trail
local smokeTrailEntity
local smokeTrailPosX
local smokeTrailPosY
local smokeTrailSpacing

-- homing missiles
local firstShotDelay
local firePattern
local fireSFX
local topMissileOffX
local topMissileOffY
local bottomMissileOffX
local bottomMissileOffY

-- fruit sets
local fruitSets = {}

function OnInitialise()
    -- fruit sets
    if self.customBehaviourData.HasField("fruitSets") then
        local f = self.customBehaviourData.GetFieldIntArray("fruitSets")
        for i = 1, #f do fruitSets[i] = f[i] or 0 end
    else fruitSets = nil end

    -- focus position
    focusX =  self.commandArgs.GetFieldFloat("focus_x", 350)
    focusY = -self.commandArgs.GetFieldFloat("focus_y", 500)

    -- movement
    baseAcceleration =  self.customBehaviourData.GetFieldFloat("baseAcceleration", 0.2)
    focusAcceleration = self.customBehaviourData.GetFieldFloat("focusAcceleration", 0.15)
    movementThreshold = self.customBehaviourData.GetFieldFloat("movementThreshold", 6)
    hangtime = self.customBehaviourData.GetFieldInt("hangtime", 2000)

    -- smoke trail
    smokeTrailEntity =  self.customBehaviourData.GetFieldString("smokeTrailEntity", "")
    smokeTrailPosX =    self.customBehaviourData.GetFieldFloat("smokeTrailPosX", 0)
    smokeTrailPosY =    self.customBehaviourData.GetFieldFloat("smokeTrailPosY", 0)
    smokeTrailSpacing = self.customBehaviourData.GetFieldFloat("smokeTrailSpacing", 0)

    -- homing missiles
    if self.customBehaviourData.HasField("firstShotDelay") then
        local s = self.customBehaviourData.GetFieldIntArray("firstShotDelay")
        firstShotDelay = NewDiffDictInt(s[1], s[2], s[3], s[4], s[5]).Get()
    else firstShotDelay = NewDiffDictInt(0, 0, 0, 0, 0).Get() end
    firePattern = NewFirePatternFromEntityData(self.data)
    fireSFX = self.customBehaviourData.GetFieldString("fireSFX", "")

    topMissileOffX =    self.customBehaviourData.GetFieldFloat("topMissileOffX", 0)
    topMissileOffY =    self.customBehaviourData.GetFieldFloat("topMissileOffY", 0)
    bottomMissileOffX = self.customBehaviourData.GetFieldFloat("bottomMissileOffX", 0)
    bottomMissileOffY = self.customBehaviourData.GetFieldFloat("bottomMissileOffY", 0)
end

function OnTick()
    self.movement = { x = mx, y = my, z = 0 }
    mx = mx + RandRangeF(-baseAcceleration, baseAcceleration)
    my = my + RandRangeF(-baseAcceleration, baseAcceleration)

    if self.position.x > focusX and mx > -movementThreshold then mx = mx - focusAcceleration end
    if self.position.x < focusX and mx < movementThreshold then mx = mx + focusAcceleration end
    if self.position.y > focusY and my > -movementThreshold then my = my - focusAcceleration end
    if self.position.y < focusY and my < movementThreshold then my = my + focusAcceleration end

    if smokeTrailEntity ~= "" then
        local smokeArgs = NewJSONObject()
        smokeArgs.AddFieldFloat("mx", 2)
        smokeArgs.AddFieldInt("layer", 1)
        smokeArgs.AddFieldInt("sortOrder", self.sortingGroup.GetSortingOrder() - 1)

        if self.lifetime % 26 == 0 and mx > 0 and self.animator.currentFrame < 6 then
            SpawnEntityWorld(smokeTrailEntity, { x = self.worldPosition.x + smokeTrailPosX, y = self.worldPosition.y + smokeTrailPosY }, smokeArgs)
        end
        if self.lifetime % 31 == 0 and mx > 0 and self.animator.currentFrame < 6 then
            SpawnEntityWorld(smokeTrailEntity, { x = self.worldPosition.x + smokeTrailPosX, y = self.worldPosition.y + smokeTrailPosY + smokeTrailSpacing }, smokeArgs)
        end
        if self.lifetime % 37 == 0 and mx > 0 and self.animator.currentFrame < 6 then
            SpawnEntityWorld(smokeTrailEntity, { x = self.worldPosition.x + smokeTrailPosX, y = self.worldPosition.y + smokeTrailPosY - smokeTrailSpacing }, smokeArgs)
        end
    end

    firePattern.Tick()
    if self.lifetime > 500 and firstShotDelay > 0 then firstShotDelay = firstShotDelay - 1 end
    if firstShotDelay == 0 and firePattern.CanFire() then
        firePattern.MarkFired()
        local missileArgs1 = NewJSONObject()
        local missileArgs2 = NewJSONObject()
        missileArgs1.AddFieldInt("homingDelay",   30)
        missileArgs1.AddFieldInt("currentAngle", -80)
        missileArgs1.AddFieldInt("var5", math.random(0, 360))
        missileArgs2.AddFieldInt("homingDelay",   30)
        missileArgs2.AddFieldInt("currentAngle",  80)
        missileArgs2.AddFieldInt("var5", math.random(0, 360))
        SpawnEntityWorld("homingMissile", { x = self.worldPosition.x + topMissileOffX, y = self.worldPosition.y + topMissileOffY }, missileArgs1)
        SpawnEntityWorld("homingMissile", { x = self.worldPosition.x + bottomMissileOffX, y = self.worldPosition.y + bottomMissileOffY }, missileArgs2)
        if fireSFX ~= "" then PlaySound(fireSFX) end
    end

    local lastFrame = self.animator.currentFrame
    self.animator.GoTo(self.GetDamageFrame(self.data.maxHitPoints, self.hitPoints, self.animator.totalFrames))
    self.HandleDamageEffects(self.animator.currentFrame, lastFrame)

    if self.lifetime > hangtime then
        focusX = 1200
        if self.position.x > 1000 then self.Deactivate() end
    end
end

function OnKill()
    if fruitSets ~= nil then
        for i = 1, #fruitSets do MakeBonuses(self.worldPosition.x, self.worldPosition.y, fruitSets[i]) end
    end
    self.SpawnShipShards(80, -14, 8, -22, 5, 0, 40, 2, 6, 2, 6)
    self.SpawnShipDebris(4, -14, 8, -22, 5, 0, 40, 2, 6, 2, 6)
end

function CanFire()
    return self.lifetime % 700 > 200
end

function HasCollision()
    return true
end

function ShouldKillPlayerOnTouch()
    return self.lifetime > 70
end
