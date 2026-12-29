local planeID
local planeCounter
local firstShotDelay

local segmentEntity = {}
local wingEntities = {}
local wingIndex = {}
local wingOffX = {}
local wingOffY = {}
local wingSpacing = {}
local spawnIndex

local segmentOffX
local segmentOffY

local frayedSprite
local frayedAnimator
local frayedOffX
local frayedOffY

local topThrusterID
local topThrusterEntity

local topArmSprite
local topArmAnimator
local topArmOffX
local topArmOffY
local bottomArmSprite
local bottomArmAnimator
local bottomArmOffX
local bottomArmOffY

local engineEntities
local engineSpriteTop
local engineSpriteBottom
local engineOffX
local engineOffY
local engineSpacing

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

    planeID = self.commandArgs.GetFieldInt("planeID")
    planeCounter = self.commandArgs.GetFieldInt("planeCounter")

    if self.commandArgs.HasField("segmentEntity") then
        local s = self.commandArgs.GetFieldStringArray("segmentEntity")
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
        local backID = SpawnEntityChild(segmentEntity[#segmentEntity - planeCounter], self, { x = segmentOffX / 2, y = segmentOffY / 2 }, planeArgs)
        local backSegment = GetEntity(backID)

        if backSegment ~= nil then
            frayedSprite = backSegment.customBehaviourData.GetFieldString("frayedSprite", "")
            local backOffX = backSegment.customBehaviourData.GetFieldFloat("segmentOffX", 0)
            local backOffY = backSegment.customBehaviourData.GetFieldFloat("segmentOffY", 0)
            backSegment.lastPosition = { x = (segmentOffX / 2) + (backOffX / 2), y = (segmentOffY / 2) + (backOffY / 2)}
            backSegment.nextPosition = { x = (segmentOffX / 2) + (backOffX / 2), y = (segmentOffY / 2) + (backOffY / 2)}
        end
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

    spawnIndex = #segmentEntity - planeCounter + 1
    if wingEntities[spawnIndex] ~= "" then
        if wingIndex[spawnIndex] == 1 then
            SpawnEntityChild(""..wingEntities[spawnIndex].."top", self, { x = wingOffX[spawnIndex], y = wingOffY[spawnIndex] + wingSpacing[spawnIndex] / 2 })
            SpawnEntityChild(""..wingEntities[spawnIndex].."bottom", self, { x = wingOffX[spawnIndex], y = wingOffY[spawnIndex] - wingSpacing[spawnIndex] / 2 })
        elseif wingIndex[spawnIndex] == 2 then
            local topThrusterArgs = NewJSONObject()
            topThrusterArgs.AddFieldInt("planeID", planeID)
            topThrusterArgs.AddFieldInt("planeCounter", planeCounter)
            topThrusterArgs.AddFieldBool("isTop", true)
            topThrusterID = SpawnEntityChild(wingEntities[spawnIndex], self, { x = wingOffX[spawnIndex], y = wingOffY[spawnIndex] + wingSpacing[spawnIndex] / 2 }, topThrusterArgs)
            topThrusterEntity = GetEntity(topThrusterID)
            if topThrusterEntity ~= nil then
                topArmSprite = topThrusterEntity.customBehaviourData.GetFieldString("topArmSprite", "")
                topArmOffX = topThrusterEntity.customBehaviourData.GetFieldFloat("topArmOffX", 0)
                topArmOffY = topThrusterEntity.customBehaviourData.GetFieldFloat("topArmOffY", 0)
            end
            if topArmSprite ~= "" then
                topArmAnimator = self.SpawnAttachedSpriteAnimator(topArmSprite, -1)
                topArmAnimator.position = { x = wingOffX[spawnIndex] + topArmOffX, y = (wingOffY[spawnIndex] + (wingSpacing[spawnIndex] / 2)) + topArmOffY }
            end

            local bottomThrusterArgs = NewJSONObject()
            bottomThrusterArgs.AddFieldInt("planeID", planeID)
            bottomThrusterArgs.AddFieldInt("planeCounter", planeCounter)
            bottomThrusterArgs.AddFieldBool("isTop", false)
            local bottomThrusterID = SpawnEntityChild(wingEntities[spawnIndex], self, { x = wingOffX[spawnIndex], y = wingOffY[spawnIndex] - wingSpacing[spawnIndex] / 2 }, bottomThrusterArgs)
            local bottomThrusterEntity = GetEntity(bottomThrusterID)
            if bottomThrusterEntity ~= nil then
                bottomArmSprite = bottomThrusterEntity.customBehaviourData.GetFieldString("bottomArmSprite", "")
                bottomArmOffX = bottomThrusterEntity.customBehaviourData.GetFieldFloat("bottomArmOffX", 0)
                bottomArmOffY = bottomThrusterEntity.customBehaviourData.GetFieldFloat("bottomArmOffY", 0)
            end
            if bottomArmSprite ~= "" then
                bottomArmAnimator = self.SpawnAttachedSpriteAnimator(bottomArmSprite, -1)
                bottomArmAnimator.position = { x = wingOffX[spawnIndex] + bottomArmOffX, y = (wingOffY[spawnIndex] - (wingSpacing[spawnIndex] / 2)) + bottomArmOffY }
            end
        end
    end
end

function CreateEngine(sprite, space)
    local engineArgs = NewJSONObject()
    engineArgs.AddFieldInt("planeID", planeID)
    engineArgs.AddFieldString("engineSprite", sprite)
    SpawnEntityChild(engineEntities, self, { x = engineOffX, y = engineOffY + space }, engineArgs)
end

function OnTick()
    if Globals.custom.GetFieldInt("planeSegments"..planeID.."") <= planeCounter then
        if firstShotDelay > 0 then firstShotDelay = firstShotDelay - 1 end
    end

    if topThrusterEntity ~= nil and not IsOriginalVersion() then
        if not topThrusterEntity.isEntityAlive then topArmAnimator.Initialise(""..topArmSprite.." broken") end
    end

    local lastFrame = self.animator.currentFrame
    self.animator.GoTo(self.GetDamageFrame(self.data.maxHitPoints, self.hitPoints, self.animator.totalFrames))
    self.HandleDamageEffects(self.animator.currentFrame, lastFrame)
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

    Globals.custom.SetFieldInt("planeSegments"..planeID.."", Globals.custom.GetFieldInt("planeSegments"..planeID.."") - 1)
    Globals.custom.SetFieldInt("planeXThreshold"..planeID.."", Globals.custom.GetFieldInt("planeXThreshold"..planeID.."") - segmentOffX)
end

function CanFire()
    return firstShotDelay == 0
end

function HasCollision()
    return true
end

function ShouldKillPlayerOnTouch()
    return true
end
