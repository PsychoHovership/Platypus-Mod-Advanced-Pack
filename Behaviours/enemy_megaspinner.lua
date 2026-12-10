
local mx = 0
local my = 0
local targetX
local targetY
local baseAcceleration
local focusAcceleration
local movementThreshold
local leaveDirection
local hangTime

-- smoke trail
local smokeTrailEntity
local smokeTrailPosX
local smokeTrailPosY
local smokeTrailSpacing
local disableSmokeAtFrame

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
local fruitOffX
local fruitOffY

function OnInitialise()
    -- fruit sets
    if self.customBehaviourData.HasField("fruitSets") then
        local f = self.customBehaviourData.GetFieldIntArray("fruitSets")
        for i = 1, #f do fruitSets[i] = f[i] or 0 end
    else fruitSets = nil end
	fruitOffX = self.customBehaviourData.GetFieldFloat("fruitOffX", 0)
	fruitOffY = self.customBehaviourData.GetFieldFloat("fruitOffY", 0)

    -- focus position
    targetX =  self.commandArgs.GetFieldFloat("focus_x", 500)
    targetY = -self.commandArgs.GetFieldFloat("focus_y", 350)
    leaveDirection = self.commandArgs.GetFieldString("leaveDirection", "right")

    -- movement
    baseAcceleration =  self.customBehaviourData.GetFieldFloat("baseAcceleration", 0.2)
    focusAcceleration = self.customBehaviourData.GetFieldFloat("focusAcceleration", 0.15)
    movementThreshold = self.customBehaviourData.GetFieldFloat("movementThreshold", 6)
    hangTime = self.customBehaviourData.GetFieldInt("hangTime", 2000)

    -- smoke trail
    smokeTrailEntity =  self.customBehaviourData.GetFieldString("smokeTrailEntity", "")
    smokeTrailPosX =    self.customBehaviourData.GetFieldFloat("smokeTrailPosX", 0)
    smokeTrailPosY =    self.customBehaviourData.GetFieldFloat("smokeTrailPosY", 0)
    smokeTrailSpacing = self.customBehaviourData.GetFieldFloat("smokeTrailSpacing", 0)
    disableSmokeAtFrame = self.customBehaviourData.GetFieldInt("disableSmokeAtFrame", self.animator.totalFrames)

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

    if self.position.x > targetX and mx > -movementThreshold then mx = mx - focusAcceleration end
    if self.position.x < targetX and mx < movementThreshold then mx = mx + focusAcceleration end
    if self.position.y > targetY and my > -movementThreshold then my = my - focusAcceleration end
    if self.position.y < targetY and my < movementThreshold then my = my + focusAcceleration end

    if smokeTrailEntity ~= "" then
        local smokeArgs = NewJSONObject()
        smokeArgs.AddFieldFloat("mx", 2)
        smokeArgs.AddFieldInt("layer", 1)
        smokeArgs.AddFieldInt("sortOrder", self.sortingGroup.GetSortingOrder() - 1)

        if self.lifetime % 26 == 0 and mx > 0 and self.animator.currentFrame < disableSmokeAtFrame then
            SpawnEntityWorld(smokeTrailEntity, { x = self.worldPosition.x + smokeTrailPosX, y = self.worldPosition.y + smokeTrailPosY }, smokeArgs)
        end
        if self.lifetime % 31 == 0 and mx > 0 and self.animator.currentFrame < disableSmokeAtFrame then
            SpawnEntityWorld(smokeTrailEntity, { x = self.worldPosition.x + smokeTrailPosX, y = self.worldPosition.y + smokeTrailPosY + smokeTrailSpacing }, smokeArgs)
        end
        if self.lifetime % 37 == 0 and mx > 0 and self.animator.currentFrame < disableSmokeAtFrame then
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

    if self.lifetime > hangTime then
        if leaveDirection == "left" then
            targetX = -1000
            if self.position.x < -400 then self.Deactivate() end
        else
            targetX = 1200
            if self.position.x > 1000 then self.Deactivate() end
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
    return self.lifetime % 700 > 200
end

function HasCollision()
    return true
end

function ShouldKillPlayerOnTouch()
    return self.lifetime > 70
end
