local planeID

local engineSprite

local smokeTrailEntity
local smokeTrailPosX
local smokeTrailPosY

function OnInitialise()
    planeID = self.commandArgs.GetFieldInt("planeID")

    engineSprite = self.commandArgs.GetFieldString("engineSprite")
    if engineSprite ~= "" then self.animator.Initialise(engineSprite) end

    smokeTrailEntity = self.customBehaviourData.GetFieldString("smokeTrailEntity", "")
    smokeTrailPosX = self.customBehaviourData.GetFieldFloat("smokeTrailPosX", 0)
    smokeTrailPosY = self.customBehaviourData.GetFieldFloat("smokeTrailPosY", 0)
end

function OnTick()
    if Globals.custom.GetFieldFloat("planeMovement"..planeID.."") > -0.5 then
        if smokeTrailEntity ~= "" and self.lifetime % 40 == 0 then
            local smokeArgs = NewJSONObject()
            smokeArgs.AddFieldFloat("mx", 2)
            smokeArgs.AddFieldInt("layer", 1)
            smokeArgs.AddFieldInt("sortOrder", self.sortingGroup.GetSortingOrder() - 1)
            SpawnEntityWorld(smokeTrailEntity, { x = self.worldPosition.x + smokeTrailPosX, y = self.worldPosition.y + smokeTrailPosY }, smokeArgs)
        end
    end

    local lastFrame = self.animator.currentFrame
    self.animator.GoTo(self.GetDamageFrame(self.data.maxHitPoints, self.hitPoints, self.animator.totalFrames - 1))
    self.HandleDamageEffects(self.animator.currentFrame, lastFrame)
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

function HasCollision()
    return true
end

function ShouldKillPlayerOnTouch()
    return true
end
