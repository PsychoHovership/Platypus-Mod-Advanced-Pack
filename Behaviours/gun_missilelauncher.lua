local firstShotDelay
local homingDelay
local firePattern
local fireSFX
local angles = {}
local posXs = {}
local posYs = {}

function OnInitialise()
    firstShotDelay = self.customBehaviourData.GetFieldInt("firstShotDelay", 0)
    homingDelay = self.customBehaviourData.GetFieldInt("homingDelay", 0)
    fireSFX = self.customBehaviourData.GetFieldString("fireSFX", "")
    firePattern = NewFirePatternFromEntityData(self.data)

    if self.customBehaviourData.HasField("directions") then
        local a = self.customBehaviourData.GetFieldFloatArray("directions")
        for i = 1, #a do angles[i] = a[i] or 0 end
    else angles = {} end
    if self.customBehaviourData.HasField("originsX") then
        local a = self.customBehaviourData.GetFieldFloatArray("originsX")
        for i = 1, #a do posXs[i] = a[i] or 0 end
    else posXs = {} end
    if self.customBehaviourData.HasField("originsY") then
        local a = self.customBehaviourData.GetFieldFloatArray("originsY")
        for i = 1, #a do posYs[i] = a[i] or 0 end
    else posYs = {} end
end

function OnTick()
    firePattern.Tick()
    if CanFire() then
        if firstShotDelay > 0 then firstShotDelay = firstShotDelay - 1 end
        if firePattern.CanFire() and firstShotDelay == 0 then
            firePattern.MarkFired()
            for i = 1, #angles do
                local args = NewJSONObject()
                args.AddFieldInt("homingDelay", homingDelay)
                args.AddFieldInt("currentAngle", -angles[i])
                args.AddFieldInt("var5", math.random(0, 360))
                SpawnEntityWorld("homingMissile", { x = self.worldPosition.x + posXs[i], y = self.worldPosition.y + posYs[i] }, args)
            end
            if fireSFX ~= "" then PlaySound(fireSFX) end
        end
    end
end

function CanFire()
    return self.parent.CanFire()
end

function HasCollision()
    return false
end
