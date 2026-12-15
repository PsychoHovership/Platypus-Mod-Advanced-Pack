local mx
local my
local frame = 8
local smokeTrailEntity
local smokeTrailPosX
local smokeTrailPosY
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

    mx = self.commandArgs.GetFieldFloat("mx", -8)
    my = -self.commandArgs.GetFieldFloat("my", 0) * 1.2
	self.animator.GoTo(frame)
    smokeTrailEntity = self.customBehaviourData.GetFieldString("smokeTrailEntity", "")
    smokeTrailPosX = self.customBehaviourData.GetFieldInt("smokeTrailPosX", 0)
    smokeTrailPosY = self.customBehaviourData.GetFieldInt("smokeTrailPosY", 0)
end

function OnTick()
    self.movement = { x = mx * 1.3, y = -my, z = 0 }
	if self.position.y > -300 and my > -8 then my = my + 0.07 end
	if self.position.y < -300 and my < 8 then my = my - 0.07 end

    if smokeTrailEntity ~= "" and self.lifetime % 3 == 0 then
        local smokeArgs = NewJSONObject()
        smokeArgs.AddFieldFloat("mx", 0)
        smokeArgs.AddFieldInt("layer", 1)
        smokeArgs.AddFieldInt("sortOrder", self.sortingGroup.GetSortingOrder() + ((frame > 8) and 1 or -1))
        SpawnEntityWorld(smokeTrailEntity, { x = self.worldPosition.x + smokeTrailPosX, y = self.worldPosition.y + smokeTrailPosY }, smokeArgs)
    end

    if self.lifetime > 70 and self.lifetime < 150 and mx < 8 then
        mx = mx + 0.2
        frame = 4 - math.floor(mx / 2)
    end
    if self.lifetime > 160 and mx > -8 then
        mx = mx - 0.2
        frame = 12 + math.floor(mx / 2)
    end
    if frame >= 15 then frame = 15 end
    if self.position.x < -200 then self.Deactivate() end
    self.animator.GoTo(frame)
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

function HasCollision()
    return true
end

function ShouldKillPlayerOnTouch()
    return true
end
