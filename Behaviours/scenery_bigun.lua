local mx
local xPos
local yPos
local smokeTrailCounter
local smokeTrailEntity
local smokeTrailSpeed
local smokeTrailLayer
local smokeTrailPosX
local smokeTrailPosY

function OnInitialise()
    if self.commandArgs.HasField("x") then xPos = self.commandArgs.GetFieldFloat("x") else xPos = self.customBehaviourData.GetFieldFloat("positionX", -40) end
    yPos = self.commandArgs.GetFieldFloat("y", -1)
    self.lastPosition = { x = AdjustXToWideScreen(xPos), y = -yPos }
    self.nextPosition = { x = AdjustXToWideScreen(xPos), y = -yPos }
    if self.customBehaviourData.HasField("speedRange") then
        local s = self.customBehaviourData.GetFieldFloatArray("speedRange")
        mx = RandRangeF(s[1], s[2])
    else mx = RandRangeF(0.25, 0.35) end
    self.movement = { x = mx, y = 0, z = 0 }

    smokeTrailCounter = self.customBehaviourData.GetFieldInt("smokeTrailCounter", 16)
    smokeTrailEntity = self.customBehaviourData.GetFieldString("smokeTrailEntity", "")
    smokeTrailSpeed = self.customBehaviourData.GetFieldFloat("smokeTrailSpeed", 0.4)
    smokeTrailLayer = self.customBehaviourData.GetFieldInt("smokeTrailLayer", 7)
    smokeTrailPosX = self.customBehaviourData.GetFieldFloat("smokeTrailPosX", 0)
    smokeTrailPosY = self.customBehaviourData.GetFieldFloat("smokeTrailPosY", 0)
end

function OnTick()
    if smokeTrailEntity ~= "" and self.lifetime % smokeTrailCounter == 0 and mx < 0 then
        local smokeArgs = NewJSONObject()
        smokeArgs.AddFieldFloat("mx", smokeTrailSpeed)
        smokeArgs.AddFieldInt("layer", smokeTrailLayer)
        smokeArgs.AddFieldInt("sortOrder", self.sortingGroup.GetSortingOrder() - 1)
        SpawnEntityWorld(smokeTrailEntity, { x = self.worldPosition.x + smokeTrailPosX, y = self.worldPosition.y + smokeTrailPosY }, smokeArgs)
    end

    if mx > 0 and self.position.x > 1000 then self.Deactivate() end
    if mx < 0 and self.position.x < -400 then self.Deactivate() end
end
