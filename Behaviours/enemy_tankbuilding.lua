local buildingType
local isDestroyed
local destroyedEntity
local destroyedOffX
local destroyedOffY

function OnInitialise()
	buildingType = self.customBehaviourData.GetFieldInt("buildingType", 0)

    isDestroyed = self.commandArgs.GetFieldBool("isDestroyed", self.customBehaviourData.GetFieldBool("isBuildingBlock", false))
    if isDestroyed then self.animator.GoTo(self.animator.totalFrames - 1) end
    destroyedEntity = self.customBehaviourData.GetFieldString("destroyedEntity", "")
    destroyedOffX = self.customBehaviourData.GetFieldFloat("destroyedOffX", 0)
    destroyedOffY = self.customBehaviourData.GetFieldFloat("destroyedOffY", 0)
end

function OnTick()
	self.movement = { x = -3 * Globals.backgroundSpeedMultiplier, y = 0, z = 0}

	if not isDestroyed then
		local lastFrame = self.animator.currentFrame
		self.animator.GoTo(self.GetDamageFrame(self.data.maxHitPoints, self.hitPoints, self.animator.totalFrames - ((buildingType ~= 1 and not IsOriginalVersion()) and 1 or 0)))
		self.HandleDamageEffects(self.animator.currentFrame, lastFrame)
	end

	if self.position.x < AdjustXToWideScreen(-170) then self.Deactivate() end
end

function OnKill()
	if not isDestroyed then
		if buildingType == 1 then
			SpawnEntityWorld(IsOriginalVersion() and "explosionBig" or "explosionHuge", { x = self.worldPosition.x - 50, y = self.worldPosition.y + (IsOriginalVersion() and 20 or 170) })
			SpawnEntityWorld(IsOriginalVersion() and "explosionBig" or "explosionHuge", { x = self.worldPosition.x + 50, y = self.worldPosition.y + (IsOriginalVersion() and 20 or 170) })
		else SpawnEntityWorld(IsOriginalVersion() and "explosionBig" or "explosionHuge", { x = self.worldPosition.x - 5, y = self.worldPosition.y + (IsOriginalVersion() and 20 or 170) }) end
    	if self.customBehaviourData.HasField("shipShardsData") then
    	    local s = self.customBehaviourData.GetFieldFloatArray("shipShardsData")
    	    self.SpawnShipShards(s[1], s[2], s[3], s[4], s[5], s[6], s[7], s[8], s[9], s[10], s[11])
    	end
    	if self.customBehaviourData.HasField("shipDebrisData") then
    	    local d = self.customBehaviourData.GetFieldFloatArray("shipDebrisData")
    	    self.SpawnShipDebris(d[1], d[2], d[3], d[4], d[5], d[6], d[7], d[8], d[9], d[10], d[11])
    	end
		if destroyedEntity ~= "" and buildingType ~= 1 and not IsOriginalVersion() then
            local args = NewJSONObject()
            args.AddFieldBool("isDestroyed", true)
			SpawnEntityWorld(destroyedEntity, { x = self.worldPosition.x + destroyedOffX, y = self.worldPosition.y + destroyedOffY }, args)
		end
	end
end
function HasCollision()
	return true
end

function ShouldKillPlayerOnTouch()
	return not isDestroyed
end