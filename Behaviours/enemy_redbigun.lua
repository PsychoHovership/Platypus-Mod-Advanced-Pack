local mx
local smokeTrailCounter = 0
local smokeTrailEntity
local smokeTrailPosX
local smokeTrailPosY
local disableSmokeAtFrame
local expertTurretEntity
local expertTurretPosX
local expertTurretPosY

function OnInitialise()
    mx = self.data.speed
    smokeTrailEntity = self.customBehaviourData.GetFieldString("smokeTrailEntity", "")
    smokeTrailPosX = self.customBehaviourData.GetFieldFloat("smokeTrailPosX", 0)
    smokeTrailPosY = self.customBehaviourData.GetFieldFloat("smokeTrailPosY", 0)
    disableSmokeAtFrame = self.customBehaviourData.GetFieldInt("disableSmokeAtFrame", self.animator.totalFrames)
    expertTurretEntity = self.customBehaviourData.GetFieldString("expertTurretEntity", "")
    expertTurretPosX = self.customBehaviourData.GetFieldFloat("expertTurretPosX", 0)
    expertTurretPosY = self.customBehaviourData.GetFieldFloat("expertTurretPosY", 0)
    if Globals.difficulty > 1 then
        if expertTurretEntity ~= "" then CreateTurret(expertTurretEntity, expertTurretPosX, expertTurretPosY, self, Globals.firewait) end
    end
end

function OnTick()
    self.movement = { x = mx * 1.3 - 0.5, y = 0, z = 0 }
    if self.lifetime > 140 and self.lifetime < 430 then mx = mx - 0.015 elseif self.lifetime > 430 and self.lifetime < 700 then mx = mx + 0.015 end

    smokeTrailCounter = smokeTrailCounter + 1
    if smokeTrailCounter > 45 - mx * 10 and mx > -1 then
        smokeTrailCounter = 0
        if smokeTrailEntity ~= "" and self.animator.currentFrame < disableSmokeAtFrame then
            local smokeArgs = NewJSONObject()
            smokeArgs.AddFieldFloat("mx", 2)
            smokeArgs.AddFieldInt("layer", 1)
            smokeArgs.AddFieldInt("sortOrder", self.sortingGroup.GetSortingOrder() - 1)
            SpawnEntityWorld(smokeTrailEntity, { x = self.worldPosition.x + smokeTrailPosX, y = self.worldPosition.y + smokeTrailPosY }, smokeArgs)
        end
    end

    local lastFrame = self.animator.currentFrame
    self.animator.GoTo(self.GetDamageFrame(self.data.maxHitPoints, self.hitPoints, self.animator.totalFrames))
    self.HandleDamageEffects(self.animator.currentFrame, lastFrame)

    if self.position.x > AdjustXToWideScreen(750) then self.Deactivate() end
end

function OnKill()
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
    return self.lifetime > 200
end

function HasCollision()
    return true
end

function ShouldKillPlayerOnTouch()
    return self.position.x > -20
end
