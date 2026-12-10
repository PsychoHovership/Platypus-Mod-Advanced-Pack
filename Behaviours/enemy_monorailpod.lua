local podType
local starType
local fruitSets = {}
local fruitOffX
local fruitOffY

function OnInitialise()
    if self.commandArgs.HasField("fruitSets") then
        local f = self.commandArgs.GetFieldIntArray("fruitSets")
        for i = 1, #f do fruitSets[i] = f[i] or 0 end
    else fruitSets = nil end
	fruitOffX = self.customBehaviourData.GetFieldFloat("fruitOffX", 0)
	fruitOffY = self.customBehaviourData.GetFieldFloat("fruitOffY", 0)

	local xoff = self.commandArgs.GetFieldFloat("xoff", 0)
	local yoff = self.commandArgs.GetFieldFloat("yoff", 0)
    self.lastPosition = { x = xoff, y = yoff }
    self.nextPosition = { x = xoff, y = yoff }
	podType = self.commandArgs.GetFieldInt("podtype", 0)
	starType = self.commandArgs.GetFieldString("starType", "")
	self.sortingGroup.SetSortingOrder(2)
	if podType ~= 0 then CreateTurret("turretPod"..podType.."", 0, 0, self, Globals.firewait) end
end

function OnTick()
    local lastFrame = self.animator.currentFrame
    self.animator.GoTo(self.GetDamageFrame(self.data.maxHitPoints, self.hitPoints, self.animator.totalFrames))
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
	if podType == 0 then
		if starType == "" then
            if fruitSets ~= nil then
                for i = 1, #fruitSets do MakeBonuses(self.worldPosition.x + fruitOffX, self.worldPosition.y + fruitOffY, fruitSets[i]) end
            end
        else
		    local starArgs = NewJSONObject()
		    starArgs.AddFieldString("starType", starType)
		    starArgs.AddFieldInt("state", 0)
		    starArgs.AddFieldInt("invulTime", 20)
		    SpawnEntityWorld("bonusStar", self.worldPosition, starArgs)
        end
	end
end

function HasCollision()
	return true
end

function ShouldKillPlayerOnTouch()
	return true
end

function CanFire()
	if self.worldPosition.x < AdjustXToWideScreen(600) then return self.worldPosition.x > 40 end
	return false
end
