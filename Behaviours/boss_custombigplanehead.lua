local mx = 0
local my = 0
local tx = 0
local width
local cosineX
local cosineY

local planeID
local planeCounter = 0
local firstShotDelay

local targetX
local currentX

local segmentEntity = {}
local wingEntities = {}
local wingIndex = {}
local wingOffX = {}
local wingOffY = {}
local wingSpacing = {}

local segmentOffX
local segmentOffY

local frayedSprite
local frayedAnimator
local frayedOffX
local frayedOffY

local engineEntities
local engineSpriteTop
local engineSpriteBottom
local engineOffX
local engineOffY
local engineSpacing

local finEntities
local finOffX
local finOffY
local finSpacing

local deathFallbackTick = 0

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

    firstShotDelay = self.customBehaviourData.GetFieldInt("firstShotDelay", 0)

    planeID = self.entityID

    if self.commandArgs.HasField("segments") then
        local s = self.commandArgs.GetFieldStringArray("segments")
        for i = 1, #s do segmentEntity[i] = s[i] end
    else segmentEntity = {} end
    if self.commandArgs.HasField("wingEntities") then
        local we = self.commandArgs.GetFieldStringArray("wingEntities")
        for j = 1, #we do wingEntities[j] = we[j] end
    else wingEntities = {} end
    if self.commandArgs.HasField("wingIndex") then
        local wi = self.commandArgs.GetFieldIntArray("wingIndex")
        for k = 1, #wi do wingIndex[k] = wi[k] end
    else wingIndex = {} end
    if self.commandArgs.HasField("wingOffX") then
        local wx = self.commandArgs.GetFieldFloatArray("wingOffX")
        for l = 1, #wx do wingOffX[l] = wx[l] end
    else wingOffX = {} end
    if self.commandArgs.HasField("wingOffY") then
        local wy = self.commandArgs.GetFieldFloatArray("wingOffY")
        for m = 1, #wy do wingOffY[m] = wy[m] end
    else wingOffY = {} end
    if self.commandArgs.HasField("wingSpacing") then
        local ws = self.commandArgs.GetFieldFloatArray("wingSpacing")
        for n = 1, #ws do wingSpacing[n] = ws[n] end
    else wingSpacing = {} end

    Globals.custom.SetFieldInt("planeSegments"..planeID.."", #segmentEntity)

    cosineX = self.customBehaviourData.GetFieldFloat("cosineX", 0.01)
    cosineY = self.customBehaviourData.GetFieldFloat("cosineY", -0.005)

    segmentOffX = self.customBehaviourData.GetFieldFloat("segmentOffX", 0)
    segmentOffY = self.customBehaviourData.GetFieldFloat("segmentOffY", 0)

    if planeCounter < #segmentEntity then
        local planeArgs = NewJSONObject()
        planeArgs.AddFieldInt("planeID", planeID)
        planeArgs.AddFieldInt("planeCounter", planeCounter + 1)
        planeArgs.AddFieldStringArray("segmentEntity", segmentEntity)
        planeArgs.AddFieldStringArray("wingEntities", wingEntities)
        planeArgs.AddFieldIntArray("wingIndex", wingIndex)
        planeArgs.AddFieldFloatArray("wingOffX", wingOffX)
        planeArgs.AddFieldFloatArray("wingOffY", wingOffY)
        planeArgs.AddFieldFloatArray("wingSpacing", wingSpacing)
        local backID = SpawnEntityChild(segmentEntity[#segmentEntity - planeCounter], self, { x = segmentOffX, y = segmentOffY }, planeArgs)
        local backSegment = GetEntity(backID)
        if backSegment ~= nil then width = backSegment.customBehaviourData.GetFieldFloat("segmentOffX", 0) end

        frayedSprite = self.customBehaviourData.GetFieldString("frayedSprite", "")
        frayedOffX = self.customBehaviourData.GetFieldFloat("frayedOffX", 0)
        frayedOffY = self.customBehaviourData.GetFieldFloat("frayedOffY", 0)
        if frayedSprite ~= "" then
            frayedAnimator = self.SpawnAttachedSpriteAnimator(frayedSprite, -1)
            frayedAnimator.position = { x = frayedOffX, y = frayedOffY }
        end
    else
        engineEntities = self.customBehaviourData.GetFieldString("engineEntities", "")
        engineSpriteTop = self.customBehaviourData.GetFieldString("engineSpriteTop", "")
        engineSpriteBottom = self.customBehaviourData.GetFieldString("engineSpriteBottom", "")
        engineOffX = self.customBehaviourData.GetFieldFloat("engineOffX", 0)
        engineOffY = self.customBehaviourData.GetFieldFloat("engineOffY", 0)
        engineSpacing = self.customBehaviourData.GetFieldFloat("engineSpacing", 0)
        if engineEntities ~= "" then
            local destroyedTopEngine = self.SpawnAttachedSpriteAnimator(engineSpriteTop, -1)
            destroyedTopEngine.position = { x = engineOffX, y = engineOffY + engineSpacing / 2 }
            destroyedTopEngine.GoTo(destroyedTopEngine.totalFrames - 1)
            local destroyedBottomEngine = self.SpawnAttachedSpriteAnimator(engineSpriteBottom, -1)
            destroyedBottomEngine.position = { x = engineOffX, y = engineOffY - engineSpacing / 2 }
            destroyedBottomEngine.GoTo(destroyedBottomEngine.totalFrames - 1)

            CreateEngine(engineSpriteTop, engineSpacing / 2)
            CreateEngine(engineSpriteBottom, -engineSpacing / 2)
        end
    end

    finEntities = self.customBehaviourData.GetFieldString("finEntities", "")
    finOffX = self.customBehaviourData.GetFieldFloat("finOffX", 0)
    finOffY = self.customBehaviourData.GetFieldFloat("finOffY", 0)
    finSpacing = self.customBehaviourData.GetFieldFloat("finSpacing", 0)
    if finEntities ~= "" then
        SpawnEntityChild(""..finEntities.."top", self, { x = finOffX, y = finOffY + finSpacing / 2 })
        SpawnEntityChild(""..finEntities.."bottom", self, { x = finOffX, y = finOffY - finSpacing / 2 })
    end

    currentX = self.position.x
    Globals.custom.SetFieldInt("planeXThreshold"..planeID.."", segmentOffX + (width * (#segmentEntity - 1)))
end

function CreateEngine(sprite, space)
    local engineArgs = NewJSONObject()
    engineArgs.AddFieldInt("planeID", planeID)
    engineArgs.AddFieldString("engineSprite", sprite)
    SpawnEntityChild(engineEntities, self, { x = engineOffX, y = engineOffY + space }, engineArgs)
end

function OnTick()
    if Globals.custom.GetFieldInt("planeSegments"..planeID.."") <= 0 then
        if firstShotDelay > 0 then firstShotDelay = firstShotDelay - 1 end
    end

    mx = math.cos(self.lifetime * (cosineX * math.abs(self.data.speed))) * self.data.speed
    my = math.cos(self.lifetime * (cosineY * math.abs(self.data.speed))) * self.data.speed
    targetX = self.commandArgs.GetFieldInt("targetX", 540) + -Globals.custom.GetFieldInt("planeXThreshold"..planeID.."")
    if targetX < currentX then
        currentX = currentX - 1
        tx = 1
    else tx = 0 end
    self.movement = { x = mx - tx, y = my, z = 0 }
    Globals.custom.SetFieldFloat("planeMovement"..planeID.."", self.movement.x)

    if self.hitPoints > 0 then
        local lastFrame = self.animator.currentFrame
        self.animator.GoTo(self.GetDamageFrame(self.data.maxHitPoints, self.hitPoints, self.animator.totalFrames))
        self.HandleDamageEffects(self.animator.currentFrame, lastFrame)
    end
	if self.hitPoints > -200 and self.hitPoints <= 0 then
		if self.data.endKillTimerOnDeath then self.EndKillTimer() end
		self.hitPoints = self.hitPoints - 1
		if self.lifetime % 10 == 0 and math.random(-200, 0) > self.hitPoints then
		    SpawnEntityWorld("explosionMedium", { x = self.worldPosition.x + math.random(-200, 200), y = self.worldPosition.y + math.random(-40, 40) })
		    SpawnEntityWorld("explosionMedium", { x = self.worldPosition.x + math.random(-200, 200), y = self.worldPosition.y + math.random(-40, 40) })
        end
		if self.hitPoints == -200 and self.worldPosition.x > 500 and deathFallbackTick < 300 then
            deathFallbackTick = deathFallbackTick + 1
			self.hitPoints = -199
        end
	end
	if self.hitPoints <= -200 then self.Kill() end
end

function OnKill()
    if fruitSets ~= nil then
        for i = 1, #fruitSets do MakeBonuses(self.worldPosition.x + fruitOffX, self.worldPosition.y + fruitOffY, fruitSets[i]) end
    end
    SpawnEntityWorld("explosionBig", { x = self.worldPosition.x + 50, y = self.worldPosition.y + 50 })
    SpawnEntityWorld("explosionBig", { x = self.worldPosition.x + 50, y = self.worldPosition.y - 50 })
    SpawnEntityWorld("explosionBig", { x = self.worldPosition.x - 50, y = self.worldPosition.y - 50 })
    SpawnEntityWorld("explosionBig", { x = self.worldPosition.x - 50, y = self.worldPosition.y + 50 })
    if self.customBehaviourData.HasField("shipShardsData") then
        local s = self.customBehaviourData.GetFieldFloatArray("shipShardsData")
        self.SpawnShipShards(s[1], s[2], s[3], s[4], s[5], s[6], s[7], s[8], s[9], s[10], s[11])
    end
    if self.customBehaviourData.HasField("shipDebrisData") then
        local d = self.customBehaviourData.GetFieldFloatArray("shipDebrisData")
        self.SpawnShipDebris(d[1], d[2], d[3], d[4], d[5], d[6], d[7], d[8], d[9], d[10], d[11])
    end
end

function IsKilledManually()
    return true
end

function CanFire()
    return firstShotDelay == 0 and self.hitPoints > 0
end

function HasCollision()
    return self.hitPoints > 0
end

function ShouldKillPlayerOnTouch()
    return true
end
