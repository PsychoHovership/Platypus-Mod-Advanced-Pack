local isDestroyed
local destroyedEntity
local destroyedOffX
local destroyedOffY
local shadowSprite
local shadowAnimator
local shadowOffX
local shadowOffY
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

	--if IsOriginalVersion() then
	--	  TurretBehaviour.MakeTurret(0, 0, self, 80)
    --end

    isDestroyed = self.commandArgs.GetFieldBool("isDestroyed", false)
    if isDestroyed then self.animator.GoTo(self.animator.totalFrames - 1) end
    destroyedEntity = self.customBehaviourData.GetFieldString("destroyedEntity", "")
    destroyedOffX = self.customBehaviourData.GetFieldFloat("destroyedOffX", 0)
    destroyedOffY = self.customBehaviourData.GetFieldFloat("destroyedOffY", 0)

    shadowSprite = self.customBehaviourData.GetFieldString("shadowSprite", "Sprites/Enemies/gunmount shadow")
    shadowOffX = self.customBehaviourData.GetFieldFloat("shadowOffX", 0)
    shadowOffY = self.customBehaviourData.GetFieldFloat("shadowOffY", 0)
    if shadowSprite ~= "" then
	    shadowAnimator = self.SpawnAttachedSpriteAnimator("Sprites/Enemies/gunmount shadow", self.data.sortOrder - 1, true)
        shadowAnimator.position = { x = shadowOffX, y = shadowOffY }
    end
end

function OnTick()
	self.movement = { x = -Globals.ScrollingSpeed(1) * Globals.backgroundSpeedMultiplier, y = 0, z = 0 }
	if self.position.x < AdjustXToWideScreen(-50) then self.Deactivate() end
end

function OnKill()
    if not isDestroyed then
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
        if destroyedEntity ~= "" then
            local args = NewJSONObject()
            args.AddFieldBool("isDestroyed", true)
            SpawnEntityWorld(destroyedEntity, { x = self.worldPosition.x + destroyedOffX - (Globals.ScrollingSpeed(1) * Globals.backgroundSpeedMultiplier), y = self.worldPosition.y + destroyedOffY }, args)
        end
    end
end

function CanFire()
	if self.position.x < 700 then return self.position.x > 70 end
	return false
end

function HasCollision()
	return not isDestroyed
end
