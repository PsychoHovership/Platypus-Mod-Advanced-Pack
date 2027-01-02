local mx
local my
local bframe
local boxtype
local invultime
local splashed = false
local crateHitPoints
local crateAnimator = nil
local stringAnimator = nil
local crateCollider = nil

function OnInitialise()
    mx = self.commandArgs.GetFieldFloat("mx", 0.5)
    my = self.commandArgs.GetFieldFloat("my", 0)
	bframe = self.commandArgs.GetFieldInt("bframe", 0)
    boxtype = self.commandArgs.GetFieldInt("boxtype", 0)
    invultime = self.commandArgs.GetFieldInt("invultime", 60)

    self.animator.GoTo(bframe)

    stringAnimator = self.SpawnAttachedSpriteAnimator("Misc/string", 1)
    stringAnimator.position = { x = -6, y = -27 }

	crateHitPoints = self.data.maxHitPoints
    if boxtype ~= 0 then
        crateAnimator = self.SpawnAttachedSpriteAnimator("Misc/crate", 1)
        crateAnimator.position = { x = -8, y = -53 }
        crateCollider = crateAnimator.AddCollider()
    end
end

function OnTick()
    self.movement = { x = mx, y = -my, z = 0 }
    my = my - 0.01

    if invultime > 0 then invultime = invultime - 1 end

    if not self.animator.enabled then my = my + 0.5 elseif boxtype == 0 then my = my - 0.06 end

    if Globals.createSplashes and self.position.y < -440 and my > 0 and not splashed then
        splashed = true
        CreateLittleSplash(self.worldPosition.x)
    end

    if boxtype ~= 0 and invultime <= 0 then
        if crateCollider ~= nil then
            self.CheckCollision(crateCollider, nil, function(x)
                crateHitPoints = crateHitPoints - x.BulletConsume(self)
            end)
        end

        if crateHitPoints <= 0 then
            if boxtype == 1 then
                for i = 1, 5 do CreateBonus(self.worldPosition.x - 8, self.worldPosition.y - 53, (i - 3) / 1.5, math.random(-4, -2), 9, 0) end
            elseif boxtype == 2 then
                CreateBonus(self.worldPosition.x - 8, self.worldPosition.y - 53, -0.5, math.random(-4, -2), 10, 0)
            elseif boxtype == 3 then
                CreateBonus(self.worldPosition.x - 8, self.worldPosition.y - 53, -0.5, math.random(-4, -2), 11, 0)
            end

			for i = 0, 3 do
				local args = NewJSONObject()
				args.AddFieldFloat("mx", (i - 2) * 2)
				args.AddFieldFloat("my", math.random(-8, -4))
				args.AddFieldInt("frame", i)
            	SpawnEntityWorld("crateShard", { x = self.worldPosition.x - 15, y = self.worldPosition.y - 35 }, args)
			end
            boxtype = 0
            PlaySound("s_chest")
        end
    end

    if crateAnimator ~= nil then crateAnimator.enabled = (boxtype ~= 0) end
    if crateCollider ~= nil then crateCollider.enabled = (boxtype ~= 0) end

    if self.position.y > 1000 or (self.position.y < -800 and self.movement.y < 0) then self.Deactivate() end
end

function OnHitByBullet(bulletEntity)
    if invultime <= 0 and self.animator.enabled then
        PlaySound("s_pop")
		local args = NewJSONObject()
		args.AddFieldFloat("mx", -2)
		args.AddFieldInt("frame", 12 * bframe)
        SpawnEntityWorld("flashBig", { x = self.worldPosition.x, y = self.worldPosition.y }, args)
        self.killCredit = bulletEntity.BulletGetKillCreditIndex()
        self.AwardKillScore()
        self.animator.enabled = false
    end
end

function IsKilledManually()
	return true
end

function HasCollision()
    return true
end

function CreateBonus(x, y, _x, _y, type, fl)
	local args = NewJSONObject()
	args.AddFieldFloat("mx", _x)
	args.AddFieldFloat("my", _y)
	args.AddFieldInt("bonusType", type)
	args.AddFieldInt("invultime", 30)
	args.AddFieldInt("waittime", math.random(2, 10))
	args.AddFieldInt("fall", fl);
	SpawnEntityWorld("bonus", { x = x, y = y }, args)
end

function CreateLittleSplash(x)
    for _ = 0, 4 do
        CreateDrip(x, -586)
    end
    PlaySound("s_little_splash")

    SpawnEntityLocal("littleSplash", {x=x, y=-580}, nil)
end

function CreateDrip(x, y)
    local args = NewJSONObject()
    args.AddFieldFloat("mx", RandRangeF(-4.0, 2.0))
    args.AddFieldFloat("my", RandRangeF(-12.0, -5.0))
    args.AddFieldInt("frame", 0)

    SpawnEntityLocal("drip", {x=x, y=y}, args)
end
