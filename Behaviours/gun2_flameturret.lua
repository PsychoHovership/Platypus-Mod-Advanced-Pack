local angle = 0

local fireFlashTimer = 0
local firewait = 0

local turretData
local bullets
local speed
local entity
local spreadAngle
local spawnDistance
local originOffX
local originOffY
local firePattern
local flameDuration
local loopCounter
local dispersionAngle
local randomDispersion

local target = nil

local normalSprite
local fireSprite
local fireSFX

local ignoreEnemyShotSpeed
local globalEnemyShotSpeed

local shadowSprite
local shadowOffsetX
local shadowOffsetY
local shadowAnimator

function OnInitialise()
    -- Record sprites for later
    normalSprite = self.data.spriteName
    fireSprite = self.customBehaviourData.GetFieldString("fireSprite", self.data.spriteName)
    fireSFX = self.customBehaviourData.GetFieldString("fireSFX", "s_laser2")

    shadowSprite = self.customBehaviourData.GetFieldString("shadowSprite", "")
    shadowOffsetX = self.customBehaviourData.GetFieldFloat("shadowOffsetX", 0.0)
    shadowOffsetY = self.customBehaviourData.GetFieldFloat("shadowOffsetY", 0.0)

    turretData = NewTurretDataFromEntityData(self.data)
    bullets = turretData.bulletCount.Get()
    speed = turretData.bulletSpeed.Get()
    entity = turretData.bulletEntity
    spreadAngle = turretData.bulletSpreadAngle
    spawnDistance = turretData.bulletSpawnDistance
    originOffX = turretData.bulletOriginOffX
    originOffY = turretData.bulletOriginOffY
    firePattern = NewFirePatternFromEntityData(self.data)
    ignoreEnemyShotSpeed = self.customBehaviourData.GetFieldBool("ignoreEnemyShotSpeed", false)
    if ignoreEnemyShotSpeed == false then globalEnemyShotSpeed = Globals.enemyShotSpeedMultiplier else globalEnemyShotSpeed = 1 end

    local d = self.customBehaviourData.GetFieldFloatArray("dispersionAngle", {15, 15, 15, 15, 15})
    dispersionAngle = NewDiffDictFloat(d[1], d[2], d[3], d[4], d[5]).Get()
	local c = self.customBehaviourData.GetFieldIntArray("flameDuration", {100, 100, 100, 100, 100})
	flameDuration = NewDiffDictInt(c[1], c[2], c[3], c[4], c[5]).Get()
	local l = self.customBehaviourData.GetFieldIntArray("loopCounter", {200, 200, 200, 200, 200})
	loopCounter = NewDiffDictInt(l[1], l[2], l[3], l[4], l[5]).Get()

    self.sortingGroup.SetSortingOrder(2)

    if shadowSprite ~= "" then
        shadowAnimator = self.SpawnAttachedSpriteAnimator(shadowSprite, -1)
        if shadowAnimator ~= nil then
            shadowAnimator.position = {x=shadowOffsetX, y=shadowOffsetY}
        end
    else
        shadowAnimator = nil
    end
end

function Fire()
    randomDispersion = RandRangeF(-dispersionAngle, dispersionAngle)
    for i = 0, bullets - 1 do
        local t = (bullets > 1) and (i / (bullets - 1)) or 0.5
        local shotAngle = (angle - spreadAngle / 2 + t * spreadAngle) + randomDispersion
        local dx = math.cos(math.rad(shotAngle - randomDispersion)) * spawnDistance
        local dy = math.sin(math.rad(shotAngle - randomDispersion)) * spawnDistance

        local fireArgs = NewJSONObject()
        fireArgs.AddFieldFloat("mx", math.cos(math.rad(shotAngle)) * speed * globalEnemyShotSpeed)
        fireArgs.AddFieldFloat("my", math.sin(math.rad(shotAngle)) * speed * globalEnemyShotSpeed)
        SpawnEntityWorld(entity, { x = self.worldPosition.x + dx + originOffX, y = self.worldPosition.y + dy + originOffY }, fireArgs)
    end
    PlaySound(fireSFX)
end

function OnTick()
    firePattern.Tick()
    if CanFire() then firewait = firewait + 1 else firewait = 0 end

    -- "Unfire" our sprite
    if fireFlashTimer > 0 then
        fireFlashTimer = fireFlashTimer - 1
        if fireFlashTimer == 0 then
            self.animator.Initialise(normalSprite)
            self.animator.ApplyLayerMaterial(self.layer)
        end
    end

    -- Target a random player
    if target == nil then target = GetRandomActivePlayer() end

    -- Don't fire at dead targets
    if target ~= nil and not target.isActive then target = nil end

    -- Update target angle and fire if close enough
    if target ~= nil then
        local sourcePos = self.worldPosition;
        local targetPos = target.worldPosition;
        local targetAngle = math.deg(math.atan2(targetPos.y - sourcePos.y, targetPos.x - sourcePos.x));

        -- Move towards the target angle
        angle = MoveTowardsAngle(angle, targetAngle, 2);
    end

    if firewait % loopCounter == flameDuration then target = nil end
    if firewait % loopCounter < flameDuration then
        if firePattern.CanFire() and CanFire() then
            firePattern.MarkFired()
            if firePattern.GetTicksTillFire() > 30 then target = nil end

            fireFlashTimer = 4
            self.animator.Initialise(fireSprite)
            self.animator.ApplyLayerMaterial(self.layer)

            Fire()
        end
    end

    local positiveAngle = (angle % 360 + 360) % 360
    local animatorFrame = math.floor((positiveAngle / (360.0 / self.animator.totalFrames) + self.animator.totalFrames/2) % self.animator.totalFrames)
    self.animator.GoTo(animatorFrame)

    if shadowAnimator ~= nil then
        shadowAnimator.rotation = angle - 180
    end
end

function CanFire()
    return self.parent.CanFire()
end
