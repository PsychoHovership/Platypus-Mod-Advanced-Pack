local planeID
local planeCounter
local isTop

local firstShotDelay
local segmentThreshold

local engineEntity
local engineSpriteTop
local engineSpriteBottom
local engineOffX
local engineOffY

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

    planeID = self.commandArgs.GetFieldInt("planeID")
    planeCounter = self.commandArgs.GetFieldInt("planeCounter")
    isTop = self.commandArgs.GetFieldBool("isTop")

    firstShotDelay = self.customBehaviourData.GetFieldInt("firstShotDelay", 0)
    segmentThreshold = self.customBehaviourData.GetFieldInt("segmentThreshold", 0)

    engineEntity = self.customBehaviourData.GetFieldString("engineEntity", "")
    engineSpriteTop = self.customBehaviourData.GetFieldString("engineSpriteTop", "")
    engineSpriteBottom = self.customBehaviourData.GetFieldString("engineSpriteBottom", "")
    engineOffX = self.customBehaviourData.GetFieldFloat("engineOffX", 0)
    engineOffY = self.customBehaviourData.GetFieldFloat("engineOffY", 0)

    local engineArgs = NewJSONObject()
    engineArgs.AddFieldInt("planeID", planeID)
    engineArgs.AddFieldString("engineSprite", isTop and engineSpriteTop or engineSpriteBottom)
    SpawnEntityChild(engineEntity, self, { x = engineOffX, y = engineOffY }, engineArgs)

    local destroyedTopEngine = self.SpawnAttachedSpriteAnimator(isTop and engineSpriteTop or engineSpriteBottom, -1)
    destroyedTopEngine.position = { x = engineOffX, y = engineOffY }
    destroyedTopEngine.GoTo(destroyedTopEngine.totalFrames - 1)
end

function OnTick()
    if Globals.custom.GetFieldInt("planeSegments"..planeID.."") < planeCounter + segmentThreshold then
        if firstShotDelay > 0 then firstShotDelay = firstShotDelay - 1 end
    end

    local lastFrame = self.animator.currentFrame
    self.animator.GoTo(self.GetDamageFrame(self.data.maxHitPoints, self.hitPoints, self.animator.totalFrames))
    self.HandleDamageEffects(self.animator.currentFrame, lastFrame)
end

function OnKill()
    if fruitSets ~= nil then
        for i = 1, #fruitSets do MakeBonuses(self.worldPosition.x + fruitOffX, self.worldPosition.y + fruitOffY, fruitSets[i]) end
    end
	SpawnEntityWorld("explosionBig", { x = self.worldPosition.x - 20, y = self.worldPosition.y })
	SpawnEntityWorld("explosionBig", { x = self.worldPosition.x + 80, y = self.worldPosition.y })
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
    return firstShotDelay == 0 and self.worldPosition.x < AdjustXToWideScreen(700)
end

function HasCollision()
    return true
end

function ShouldKillPlayerOnTouch()
    return true
end
