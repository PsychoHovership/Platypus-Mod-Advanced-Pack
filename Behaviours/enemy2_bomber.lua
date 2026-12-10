local mx = 2.2
local flipTimer = 0
local triggerFrame
local totalDamageFrames
local totalFlipFrames
local oldDamageFrame = 0
local newDamageFrame = 0
local planeSprite = 0
local smokeTrailCounter = 0
local smokeTrailEntity
local smokeTrailPosX
local smokeTrailPosY
local disableSmokeAtFrame
local bombSprite
local bombEntity
local bombAnimator
local bombOffX
local bombOffY
local bombPeekX
local bombPeekY
local firstShotDelay
local dropTimer = 0
local firePattern
local fireSFX
local allowedToDrop = false
local allowDamageFrames = false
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

    triggerFrame = self.customBehaviourData.GetFieldInt("triggerFrame", 4)
    totalDamageFrames = self.customBehaviourData.GetFieldInt("damageFrames", 5)
    totalFlipFrames = self.animator.totalFrames - totalDamageFrames
    smokeTrailEntity = self.customBehaviourData.GetFieldString("smokeTrailEntity", "")
    smokeTrailPosX = self.customBehaviourData.GetFieldInt("smokeTrailPosX", 0)
    smokeTrailPosY = self.customBehaviourData.GetFieldInt("smokeTrailPosY", 0)
    disableSmokeAtFrame = self.customBehaviourData.GetFieldInt("disableSmokeAtFrame", self.animator.totalFrames)
    bombSprite = self.customBehaviourData.GetFieldString("bombSprite", "")
    bombEntity = self.customBehaviourData.GetFieldString("bombEntity", "")
    bombOffX = self.customBehaviourData.GetFieldInt("bombOffX", 0)
    bombOffY = self.customBehaviourData.GetFieldInt("bombOffY", 0)
    bombPeekX = bombOffX
    bombPeekY = bombOffY
    if bombSprite ~= "" then
        bombAnimator = self.SpawnAttachedSpriteAnimator(bombSprite, -1)
        bombAnimator.position = { x = bombOffX, y = bombOffY }
        bombAnimator.Initialise("empty")
    end
    firstShotDelay = self.customBehaviourData.GetFieldInt("firstShotDelay", 0)
    fireSFX = self.customBehaviourData.GetFieldString("fireSFX", "")
    firePattern = NewFirePatternFromEntityData(self.data)
end

function OnTick()
    bombAnimator.position = { x = bombPeekX, y = bombPeekY }

    if ShouldKillPlayerOnTouch() then
        if flipTimer > 0 then flipTimer = flipTimer - 1 end
        if flipTimer == 0 and planeSprite < triggerFrame then
            flipTimer = 10
            planeSprite = planeSprite + 1
        end
    end
    if planeSprite >= triggerFrame and not allowDamageFrames then allowDamageFrames = true end

    if mx > 0.8 then mx = mx - 0.01 end
    self.movement = { x = mx, y = 0, z = 0 }

    if smokeTrailEntity ~= "" and self.animator.currentFrame < disableSmokeAtFrame then
        smokeTrailCounter = smokeTrailCounter - 1
        if smokeTrailCounter <= 0 then
            smokeTrailCounter = 16
            local smokeArgs = NewJSONObject()
            smokeArgs.AddFieldFloat("mx", 1)
            SpawnEntityWorld(smokeTrailEntity, { x = self.worldPosition.x + smokeTrailPosX, y = self.worldPosition.y + smokeTrailPosY }, smokeArgs)
        end
    end

    if bombSprite ~= "" and CanFire() then
        firePattern.Tick()
        if firstShotDelay > 0 then firstShotDelay = firstShotDelay - 1 end
        if firePattern.CanFire() and firstShotDelay <= 0 and dropTimer <= 0 then
            firePattern.MarkFired()
            dropTimer = 32
        end
    end

    if bombSprite ~= "" and allowDamageFrames then
        if not allowedToDrop and dropTimer == 30 then
            bombAnimator.Initialise(bombSprite, 0)
            allowedToDrop = true
        end
        if dropTimer > 0 then dropTimer = dropTimer - 1 end
        if dropTimer == 31 and fireSFX ~= "" then PlaySound(fireSFX) end
        if dropTimer <= 31 and dropTimer > 1 then
            bombPeekX = bombPeekX - 0.8
            bombPeekY = bombPeekY - 3
        elseif dropTimer == 1 then
            bombPeekX = bombOffX
            bombPeekY = bombOffY
            bombAnimator.position = { x = bombOffX, y = bombOffY }
            local bombArgs = NewJSONObject()
            bombArgs.AddFieldFloat("my", -3)
            if bombEntity ~= "" then SpawnEntityWorld(bombEntity, { x = self.worldPosition.x + ( -24 + bombOffX ), y = self.worldPosition.y + ( -90 + bombOffY ) }, bombArgs) end
        end
    end

    if not allowDamageFrames then self.animator.GoTo(planeSprite) else self.animator.GoTo(newDamageFrame + totalFlipFrames) end
    if self.lifetime > 40 then
        oldDamageFrame = newDamageFrame
        newDamageFrame = self.GetDamageFrame(self.data.maxHitPoints, self.hitPoints, totalDamageFrames)
        self.HandleDamageEffects(newDamageFrame, oldDamageFrame)
    end

    if self.position.x > 840 then self.Deactivate() end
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
    return allowDamageFrames and self.position.x <= 720
end

function HasCollision()
    return true
end

function ShouldKillPlayerOnTouch()
    return self.position.x >= -40
end
