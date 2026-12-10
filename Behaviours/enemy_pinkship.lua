local mx = -2
local my = 0
local topGunY
local topGunX
local bottomGunY
local bottomGunX
local fireSFX
local bulletEntity
local bulletSpeed
local ignoreEnemyShotSpeed
local globalEnemyShotSpeed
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

	topGunY = self.customBehaviourData.GetFieldFloat("topGunY", 0)
	topGunX = self.customBehaviourData.GetFieldFloat("topGunX", 0)
	bottomGunY = self.customBehaviourData.GetFieldFloat("bottomGunY", 0)
	bottomGunX = self.customBehaviourData.GetFieldFloat("bottomGunX", 0)
	fireSFX = self.customBehaviourData.GetFieldString("fireSFX", "")
	bulletEntity = self.customBehaviourData.GetFieldString("bulletEntity", "")
    if self.customBehaviourData.HasField("bulletSpeed") then
        local s = self.customBehaviourData.GetFieldFloatArray("bulletSpeed")
        bulletSpeed = NewDiffDictFloat(s[1], s[2], s[3], s[4], s[5]).Get()
    else bulletSpeed = NewDiffDictFloat(0, 0, 0, 0, 0).Get() end
    ignoreEnemyShotSpeed = self.customBehaviourData.GetFieldBool("ignoreEnemyShotSpeed", false)
    if not ignoreEnemyShotSpeed then globalEnemyShotSpeed = Globals.enemyShotSpeedMultiplier else globalEnemyShotSpeed = 1 end

    smokeTrailEntity = self.customBehaviourData.GetFieldString("smokeTrailEntity", "")
    smokeTrailPosX = self.customBehaviourData.GetFieldFloat("smokeTrailPosX", 0)
    smokeTrailPosY = self.customBehaviourData.GetFieldFloat("smokeTrailPosY", 0)
	disableSmokeAtFrame = self.customBehaviourData.GetFieldInt("disableSmokeAtFrame", self.animator.totalFrames)
end

function OnTick()
	self.movement = { x = mx, y = my, z = 0 }
	local targetX = (self.lifetime < 750) and AdjustXToWideScreen(500) or AdjustXToWideScreen(900)
	if self.position.x > targetX then
		if mx > -2 then mx = mx - 0.03 else mx = -2 end
	else
		if mx < 2 then mx = mx + 0.03 else mx = 2 end
	end
	my = math.sin(self.lifetime * 0.01) * 0.5

	-- Smoke ring every 26 frames when moving right
	if smokeTrailEntity ~= "" and self.lifetime % 26 == 0 and mx > -0.5 and self.animator.currentFrame < disableSmokeAtFrame then
        local smokeArgs = NewJSONObject()
        smokeArgs.AddFieldFloat("mx", 2)
        smokeArgs.AddFieldInt("layer", 1)
		smokeArgs.AddFieldInt("sortOrder", self.sortingGroup.GetSortingOrder() - 1)
        SpawnEntityWorld(smokeTrailEntity, { x = self.worldPosition.x + smokeTrailPosX, y = self.worldPosition.y + smokeTrailPosY }, smokeArgs)
	end

	-- Bullet bursts at specific lifetime windows
	local inWindow1 = (self.lifetime > 200) and (self.lifetime < 250)
	local inWindow2 = (self.lifetime > 450) and (self.lifetime < 500)
	local inWindow3 = (self.lifetime > 700) and (self.lifetime < 750)
	if bulletEntity ~= "" and (inWindow1 or inWindow2 or inWindow3) and self.lifetime % 10 == 0 then
		local fireArgs = NewJSONObject()
		fireArgs.AddFieldFloat("mx", -bulletSpeed * globalEnemyShotSpeed)
		fireArgs.AddFieldFloat("my", 0)
		SpawnEntityWorld(bulletEntity, { x = self.worldPosition.x + topGunX, y = self.worldPosition.y + topGunY }, fireArgs)
		SpawnEntityWorld(bulletEntity, { x = self.worldPosition.x + bottomGunX, y = self.worldPosition.y + bottomGunY }, fireArgs)
		if fireSFX ~= "" then PlaySound(fireSFX) end
	end

    local lastFrame = self.animator.currentFrame
    self.animator.GoTo(self.GetDamageFrame(self.data.maxHitPoints, self.hitPoints, self.animator.totalFrames))
    self.HandleDamageEffects(self.animator.currentFrame, lastFrame)

	-- Deactivate when off-screen right
	if self.position.x > AdjustXToWideScreen(680) and mx > 0 then self.Deactivate() end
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
	return self.lifetime >= 70
end

function HasCollision()
	return true
end

function ShouldKillPlayerOnTouch()
	return self.lifetime > 70
end
