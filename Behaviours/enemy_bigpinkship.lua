local mx = -2
local my = 0
local topGunY
local topGunX
local bottomGunY
local bottomGunX
local laserCounter = 0
local lightningAudio = nil
local smokeTrailEntity
local smokeTrailPosX
local smokeTrailPosY
local disableSmokeAtFrame
local turretData
local bulletCount
local bulletSpeed
local bulletEntity
local spreadAngle
local spawnDistance
local originOffX
local originOffY
local firePattern
local fireSFX
local ignoreEnemyShotSpeed
local globalEnemyShotSpeed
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
    turretData = NewTurretDataFromEntityData(self.data)
    bulletCount = turretData.bulletCount.Get()
    bulletSpeed = turretData.bulletSpeed.Get()
    bulletEntity = turretData.bulletEntity
    spreadAngle = turretData.bulletSpreadAngle
    spawnDistance = turretData.bulletSpawnDistance
    originOffX = turretData.bulletOriginOffX
    originOffY = turretData.bulletOriginOffY
    firePattern = NewFirePatternFromEntityData(self.data)
	fireSFX = self.customBehaviourData.GetFieldString("fireSFX", "")
	ignoreEnemyShotSpeed = self.customBehaviourData.GetFieldBool("ignoreEnemyShotSpeed", false)
    if not ignoreEnemyShotSpeed then globalEnemyShotSpeed = Globals.enemyShotSpeedMultiplier else globalEnemyShotSpeed = 1 end

    smokeTrailEntity = self.customBehaviourData.GetFieldString("smokeTrailEntity", "")
    smokeTrailPosX = self.customBehaviourData.GetFieldFloat("smokeTrailPosX", 0)
    smokeTrailPosY = self.customBehaviourData.GetFieldFloat("smokeTrailPosY", 0)
    disableSmokeAtFrame = self.customBehaviourData.GetFieldInt("disableSmokeAtFrame", self.animator.totalFrames)
end

function OnTick()
	self.movement = { x = mx, y = my, z = 0 }
	local targetX = (self.lifetime < 2500) and AdjustXToWideScreen(500) or AdjustXToWideScreen(-200)
	if self.position.x > targetX then
		if mx > -2 then mx = mx - 0.03 else mx = -2 end
	else
		if mx < 2 then mx = mx + 0.03 else mx = 2 end
	end
	my = math.sin(self.lifetime * 0.01) * 0.5

	if smokeTrailEntity ~= "" and self.lifetime % 26 == 0 and mx > -0.5 and self.animator.currentFrame < disableSmokeAtFrame then
        local smokeArgs = NewJSONObject()
        smokeArgs.AddFieldFloat("mx", 2)
        smokeArgs.AddFieldInt("layer", 1)
		smokeArgs.AddFieldInt("sortOrder", self.sortingGroup.GetSortingOrder() - 1)
        SpawnEntityWorld(smokeTrailEntity, { x = self.worldPosition.x + smokeTrailPosX, y = self.worldPosition.y + smokeTrailPosY }, smokeArgs)
	end

	-- Laser attack logic
	if self.lifetime > 200 and CanFire() and Globals.difficulty > GameDifficulty.Easy then
		laserCounter = laserCounter + 1
		local firewait = laserCounter % 400
		if firewait == 154 and lightningAudio == nil then
			lightningAudio = PlaySoundRaw("s_enemy_kazap")
			lightningAudio.loop = true
		end
		if firewait > 145 then
			local frame = math.random(2, 9)
			if firewait > 100 then
				if firewait < 165 then frame = 1 end
				if firewait < 155 then frame = 0 end
			end
			local zapArgs = NewJSONObject()
			zapArgs.AddFieldInt("frame", frame)
			zapArgs.AddFieldInt("angle", 180)
			SpawnEntityWorld("enemyZap", { x = self.worldPosition.x + topGunX, y = self.worldPosition.y + topGunY }, zapArgs)
			SpawnEntityWorld("enemyZap", { x = self.worldPosition.x + bottomGunX, y = self.worldPosition.y + bottomGunY }, zapArgs)
		else
			if lightningAudio ~= nil then
				lightningAudio.Stop()
				lightningAudio = nil
			end
		end
	end

	-- Bullet spread attack every 200 frames
	if self.lifetime >= 400 then
		firePattern.Tick()
		if firePattern.CanFire() then
			firePattern.markFired()
			for i = 0, bulletCount - 1 do
        	    local t = (bulletCount > 1) and (i / (bulletCount - 1)) or 0.5
        	    local shotAngle = 180 - spreadAngle / 2 + t * spreadAngle
        		local fireArgs = NewJSONObject()
        		fireArgs.AddFieldFloat("mx", math.cos(math.rad(shotAngle)) * bulletSpeed * globalEnemyShotSpeed - 1)
        		fireArgs.AddFieldFloat("my", math.sin(math.rad(shotAngle)) * bulletSpeed * globalEnemyShotSpeed)
        		SpawnEntityWorld(bulletEntity, { x = self.worldPosition.x + (math.cos(math.rad(shotAngle)) * spawnDistance) + originOffX, y = self.worldPosition.y + (math.sin(math.rad(shotAngle)) * spawnDistance) + originOffY }, fireArgs)
			end
		end
		if fireSFX ~= "" then PlaySound(fireSFX) end
	end

    local lastFrame = self.animator.currentFrame
    self.animator.GoTo(self.GetDamageFrame(self.data.maxHitPoints, self.hitPoints, self.animator.totalFrames))
    self.HandleDamageEffects(self.animator.currentFrame, lastFrame)

	-- Deactivate when off-screen left
	if self.position.x < AdjustXToWideScreen(-150) and mx < 0 then self.Deactivate() end
end

function OnDeinitialise()
	if lightningAudio ~= nil then lightningAudio.Stop() end
end

function OnDestroy()
	if lightningAudio ~= nil then lightningAudio.Stop() end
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
