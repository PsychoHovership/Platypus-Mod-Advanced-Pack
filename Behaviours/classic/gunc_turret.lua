local extend = 20
local angle
local fireTimer

local turretData
local firePattern
local fireSFX

local target = nil

local barrelSprite
local barrelAnimator

function OnInitialise()
	angle = self.commandArgs.GetFieldInt("angle", 0)
	fireTimer = self.commandArgs.GetFieldInt("firetimer", 0)

    turretData = NewTurretDataFromEntityData(self.data)
    firePattern = NewFirePatternFromEntityData(self.data)
    fireSFX = self.customBehaviourData.GetFieldString("fireSFX", "")

	barrelSprite = self.customBehaviourData.GetFieldString("barrelSprite", "")
	if barrelSprite ~= "" then
		barrelAnimator = self.SpawnAttachedSpriteAnimator(barrelSprite, -1)
		barrelAnimator.position = { x = 2, y = (GetSpriteDimensions(self.animator.currentSheet, 0).y / 2) - (GetSpriteDimensions(barrelAnimator.currentSheet, 0).y / 2) - 32 }
    end

	self.sortingGroup.SetSortingOrder(2)
end

function Fire()
    for _, bulletParams in ipairs(turretData.CalculateBulletParams(self.worldPosition, angle)) do
        SpawnEntityWorld(bulletParams.bulletEntity, bulletParams.spawnPosition, bulletParams.args)
    end
    if fireSFX ~= "" then PlaySound(fireSFX) end
end

function OnTick()
    if extend < 20 then extend = extend + 1 end
	if fireTimer > 0 then fireTimer = fireTimer - 1 end
    firePattern.Tick()

	if target == nil then target = GetRandomActivePlayer() else
		if not target.isActive then target = nil end
    end

    if target ~= nil then
        local sourcePos = self.worldPosition
        local targetPos = target.worldPosition
        local targetAngle = math.deg(math.atan2(targetPos.y - sourcePos.y, targetPos.x - sourcePos.x))

        angle = MoveTowardsAngle(angle, targetAngle, 2)

        local distance = math.abs(DeltaAngle(angle, targetAngle))
        if distance < 2 then
            if firePattern.CanFire() and CanFire() then
                firePattern.MarkFired()
                target = nil
                extend = 10
                Fire()
            end
        end
    end

	if angle >= 360 then angle = angle - 360 elseif angle < 0 then angle = angle + 360 end

	local animatorFrame = math.floor((angle + 180) / (360 / self.animator.totalFrames));
	self.animator.GoTo(animatorFrame % self.animator.totalFrames)
	if barrelAnimator ~= "" then
		local index = math.floor((angle % 180) / (360 / self.animator.totalFrames))
		barrelAnimator.GoTo(index)
    end
end

function OnRender()
	if barrelAnimator ~= "" then
		barrelAnimator.position = { x = math.cos(angle * (math.pi / 180)) * extend, y = math.sin(angle * (math.pi / 180)) * extend }
    end
end

function CanFire()
    return self.parent.CanFire() and fireTimer == 0
end

function HasCollision()
	return false
end
