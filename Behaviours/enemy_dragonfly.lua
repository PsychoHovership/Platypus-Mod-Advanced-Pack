local mx = 0.8
local smokeTrailEntity
local smokeTrailPosX
local smokeTrailPosY
local acceleration
local starType

function OnInitialise()
    smokeTrailEntity = self.customBehaviourData.GetFieldString("smokeTrailEntity", "")
    smokeTrailPosX = self.customBehaviourData.GetFieldFloat("smokeTrailPosX", 0)
    smokeTrailPosY = self.customBehaviourData.GetFieldFloat("smokeTrailPosY", 0)
	acceleration = self.commandArgs.GetFieldFloat("acceleration", 0.01)
	starType = self.commandArgs.GetFieldString("starType", "")
end

function OnTick()
	if self.position.x > AdjustXToWideScreen(680) then self.Deactivate() end
	if self.position.x > AdjustXToWideScreen(160) then
		mx = mx + acceleration
		if self.lifetime % 4 == 0 and smokeTrailEntity ~= "" then
            local smokeArgs = NewJSONObject()
            smokeArgs.AddFieldFloat("mx", 0)
            smokeArgs.AddFieldInt("layer", 1)
            smokeArgs.AddFieldInt("sortOrder", self.sortingGroup.GetSortingOrder() - 1)
            SpawnEntityWorld(smokeTrailEntity, { x = self.worldPosition.x + smokeTrailPosX, y = self.worldPosition.y + smokeTrailPosY }, smokeArgs)
        end
	else mx = 0.8 end
	self.movement = { x = mx, y = 0, z = 0 }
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
	local starArgs = NewJSONObject()
	starArgs.AddFieldString("starType", starType)
	starArgs.AddFieldInt("state", 0)
	starArgs.AddFieldInt("invulTime", 20)
	SpawnEntityWorld("bonusStar", self.worldPosition, starArgs)
end

function HasCollision()
	return true
end

function ShouldKillPlayerOnTouch()
	return self.position.x > 0
end
