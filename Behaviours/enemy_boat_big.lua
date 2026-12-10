local mx
local wakeSprite
local wakePosX
local wakePosY
local wakeAnimator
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

    mx = self.commandArgs.GetFieldFloat("speed", 0.3)
    wakeSprite = self.customBehaviourData.GetFieldString("wakeSprite", "")
    wakePosX = self.customBehaviourData.GetFieldFloat("wakePosX", 0)
    wakePosY = self.customBehaviourData.GetFieldFloat("wakePosY", 0)

    if wakeSprite ~= "" then
        if mx > -2.5 and Globals.createSplashes then
            wakeAnimator = self.SpawnAttachedSpriteAnimator(wakeSprite, 1)
            wakeAnimator.position = { x = wakePosX, y = wakePosY }
            wakeAnimator.LoopAnimation()
        end
    end
end

function OnTick()
    self.movement = { x = mx, y = 0, z = 0 }

    local lastFrame = self.animator.currentFrame
    self.animator.GoTo(self.GetDamageFrame(self.data.maxHitPoints, self.hitPoints, self.animator.totalFrames))
    self.HandleDamageEffects(self.animator.currentFrame, lastFrame)

    if self.position.x < AdjustXToWideScreen(-200) or self.position.x > AdjustXToWideScreen(850) then self.Deactivate() end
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
    return self.position.x >= 154.5 and mx > 0 or self.position.x <= 770.5 and mx < 0
end

function HasCollision()
    return true
end

function ShouldKillPlayerOnTouch()
    return self.position.x > -50 or mx <= 0
end
