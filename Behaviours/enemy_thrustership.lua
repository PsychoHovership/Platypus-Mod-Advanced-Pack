local mx
local my
local yAcceleration = 1
local smokeTrailEntity
local smokeTrailPosX
local smokeTrailPosY
local disableSmokeAtFrame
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

	mx = self.commandArgs.GetFieldFloat("mx", 5)
	my = self.commandArgs.GetFieldFloat("my", 0)
    smokeTrailEntity = self.customBehaviourData.GetFieldString("smokeTrailEntity", "")
    smokeTrailPosX = self.customBehaviourData.GetFieldFloat("smokeTrailPosX", 0)
    smokeTrailPosY = self.customBehaviourData.GetFieldFloat("smokeTrailPosY", 0)
    disableSmokeAtFrame = self.customBehaviourData.GetFieldInt("disableSmokeAtFrame", self.animator.totalFrames)
end

function OnTick()
	self.movement = { x = mx, y = my / 16.0, z = 0 }

	-- Decelerate early in lifetime
	if self.lifetime < 350 then
		mx = mx - 0.0145
		mx = math.max(mx, -0.2)
	end

	-- Accelerate away late in lifetime
	if self.lifetime > 1200 then mx = mx + 0.008 end

	-- Vertical oscillation
	my = my + yAcceleration
	if my > 40 then yAcceleration = -2 end
	if my < -40 then yAcceleration = 2 end

	-- Smoke ring every 26 frames when not retreating fast
	if smokeTrailEntity ~= "" and self.lifetime % 26 == 0 and mx > -0.5 and self.animator.currentFrame < disableSmokeAtFrame then
		local smokeArgs = NewJSONObject()
        smokeArgs.AddFieldFloat("mx", 2)
        smokeArgs.AddFieldInt("layer", 1)
        smokeArgs.AddFieldInt("sortOrder", self.sortingGroup.GetSortingOrder() - 1)
        SpawnEntityWorld(smokeTrailEntity, { x = self.worldPosition.x + smokeTrailPosX, y = self.worldPosition.y + smokeTrailPosY }, smokeArgs)
	end

    local lastFrame = self.animator.currentFrame
    self.animator.GoTo(self.GetDamageFrame(self.data.maxHitPoints, self.hitPoints, self.animator.totalFrames))
    self.HandleDamageEffects(self.animator.currentFrame, lastFrame)

	-- Deactivate when out of horizontal bounds
	if self.position.x > 950 or self.position.x < -300 then self.Deactivate() end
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
	return self.lifetime >= 160
end

function HasCollision()
	return true
end

function ShouldKillPlayerOnTouch()
	return self.lifetime > 140
end
