local isFront = false
local isBoss = false
local wheelFrame = 0
local wheelLeftY = 0
local wheelRightY = 0
local nextCarriage
local nextCarriageID = 0
local spawnedNextCarriage = false
local nextCarriageDestroyed = false
local linkFrame = 0
local barrelY = 0
local mx = 0
local bonus = 0
local firstShotDelay
local firingRangeMin
local firingRangeMax
local terrainMultiplier

local cartopSprite
local cartopSortOrder
local topOffsetX = 0
local topOffsetY = 0
local traySprite
local trayOffsetX = 0
local trayOffsetY = 0
local wheelSprite
local wheelEntity
local suspensionSprite
local linkSprite
local enableMissileLauncher = false
local missileLauncherSprite
local missileLauncherOffsetX = 0
local missileLauncherOffsetY = 0
local missileLaunchTimer
local fireSFX

local suspensionLeftAnimator
local suspensionRightAnimator
local wheelLeftAnimator
local wheelRightAnimator
local cartopAnimator
local trayAnimator
local missileAnimator
local linkAnimator

local wheelLeftCollider = nil
local wheelRightCollider = nil
local cartopCollider = nil
local trayCollider = nil
local missileCollider = nil

function OnInitialise()
    -- Reset all variables for now to avoid state corruption
    wheelFrame = 0
    wheelLeftY = 0
    wheelRightY = 0
    nextCarriage = nil
    nextCarriageID = -1
    spawnedNextCarriage = false
    nextCarriageDestroyed = false
    linkFrame = 0
    barrelY = 0

    isFront = self.customBehaviourData.GetFieldBool("isFront", false)
    if isFront then isBoss = self.customBehaviourData.GetFieldBool("isBoss", false) end
    cartopSprite = self.customBehaviourData.GetFieldString("cartopSprite", "Sprites/Boss 1/empty top")
    cartopSortOrder = self.customBehaviourData.GetFieldInt("cartopSortOrder", 1)
    topOffsetX = self.customBehaviourData.GetFieldFloat("topOffsetX", 0)
    topOffsetY = self.customBehaviourData.GetFieldFloat("topOffsetY", 0)
    traySprite = self.customBehaviourData.GetFieldString("traySprite", "Sprites/Boss 1/tray")
    trayOffsetX = self.customBehaviourData.GetFieldFloat("trayOffsetX", 0)
    trayOffsetY = self.customBehaviourData.GetFieldFloat("trayOffsetY", 0)
    wheelSprite = self.customBehaviourData.GetFieldString("wheelSprite", "Sprites/Boss 1/wheel")
    wheelEntity = self.customBehaviourData.GetFieldString("wheelEntity", "bouncyWheel")
    suspensionSprite = self.customBehaviourData.GetFieldString("suspensionSprite", "Sprites/Boss 1/suspension")
    linkSprite = self.customBehaviourData.GetFieldString("linkSprite", "Sprites/Boss 1/link")

    enableMissileLauncher = self.customBehaviourData.GetFieldBool("enableMissileLauncher", false)
    if enableMissileLauncher then
        missileLauncherSprite = self.customBehaviourData.GetFieldString("missileLauncherSprite", "Sprites/Boss 1/missile hatch")
        missileLauncherOffsetX = self.customBehaviourData.GetFieldFloat("missileLauncherOffsetX", 0)
        missileLauncherOffsetY = self.customBehaviourData.GetFieldFloat("missileLauncherOffsetY", 0)
        missileLaunchTimer = self.customBehaviourData.GetFieldInt("missileLaunchTimer", 500)
        fireSFX = self.customBehaviourData.GetFieldString("fireSFX", "")
    end

    -- The game uses a hard typed fields for most globals
    -- But we can read and write our own custom global data like so if we want to communicate between scripts
    -- Globals.custom.SetFieldInt("my_global_counter", Globals.custom.GetFieldInt("my_global_counter", 0) + 1)

    bonus = Globals.trainbonus[Globals.trainCounter + 1]
    self.sortingGroup.SetSortingOrder(self.data.sortOrder + Globals.trainCounter)

    -- Predamage the boss
    if not isFront then self.hitPoints = (self.hitPoints/2) + 150 end
    if Globals.difficulty >= GameDifficulty.Hard then self.hitPoints = self.hitPoints + 100 end

    Globals.trainCounter = Globals.trainCounter + 1
    if Globals.trainCounter == #Globals.trainEntities then
        Globals.trainCounter = 0
    end

    firstShotDelay = self.customBehaviourData.GetFieldInt("firstShotDelay", 300)
    if self.customBehaviourData.HasField("firingRange") then
        local f = self.customBehaviourData.GetFieldFloatArray("firingRange")
        firingRangeMin = f[1]
        firingRangeMax = f[2]
    else
        firingRangeMin = 40
        firingRangeMax = 750
    end
    mx = 0.6
    terrainMultiplier = self.customBehaviourData.GetFieldFloat("terrainMultiplier", 0)

    SetupVisuals()
    SetupColliders()

    -- Main body does not have sprites or collisions, so we disable the default ones
    self.animator.enabled = false
    self.collider2D.enabled = false
end

function SetupVisuals()
    linkAnimator = self.SpawnAttachedSpriteAnimator(linkSprite, -7)

    trayAnimator = self.SpawnAttachedSpriteAnimator(traySprite, -6)
    trayAnimator.position = {x=trayOffsetX, y=trayOffsetY}

    suspensionLeftAnimator = self.SpawnAttachedSpriteAnimator(suspensionSprite, -5)
    suspensionLeftAnimator.position = {x=-50, y=-55}

    suspensionRightAnimator = self.SpawnAttachedSpriteAnimator(suspensionSprite, -5)
    suspensionRightAnimator.position = {x=50, y=-55}

    cartopAnimator = self.SpawnAttachedSpriteAnimator(cartopSprite, cartopSortOrder)
    cartopAnimator.position = {x=topOffsetX, y=topOffsetY - 5 + GetSpriteDimensions(cartopSprite, 0).y / 2}

    if isFront and enableMissileLauncher then
        missileAnimator = self.SpawnAttachedSpriteAnimator(missileLauncherSprite, -2)
        missileAnimator.position = {x=missileLauncherOffsetX, y=missileLauncherOffsetY}
    end

    wheelLeftAnimator = self.SpawnAttachedSpriteAnimator(wheelSprite, -1)
    wheelRightAnimator = self.SpawnAttachedSpriteAnimator(wheelSprite, -1)
end

function SetupColliders()
    if wheelLeftAnimator ~= nil then
        wheelLeftCollider = wheelLeftAnimator.AddCollider()
        wheelLeftCollider.SetLogicLayerEnemy()
    end
    if wheelRightAnimator ~= nil then
        wheelRightCollider = wheelRightAnimator.AddCollider()
        wheelRightCollider.SetLogicLayerEnemy()
    end
    if cartopAnimator ~= nil then
        cartopCollider = cartopAnimator.AddCollider()
        cartopCollider.SetLogicLayerEnemy()
    end
    if trayAnimator ~= nil then
        trayCollider = trayAnimator.AddCollider()
        trayCollider.SetLogicLayerEnemy()
    end
    if missileAnimator ~= nil then
        missileCollider = missileAnimator.AddCollider()
        missileCollider.SetLogicLayerEnemy()
    end
end

function OnTick()
    -- Check all collisions
    if wheelLeftCollider ~= nil then self.CheckCollision(wheelLeftCollider) end
    if wheelRightCollider ~= nil then self.CheckCollision(wheelRightCollider) end
    if cartopCollider ~= nil then self.CheckCollision(cartopCollider) end
    if trayCollider ~= nil then self.CheckCollision(trayCollider) end
    if missileCollider ~= nil then self.CheckCollision(missileCollider) end

    -- Front Cart
    if isFront and enableMissileLauncher then
        if missileLaunchTimer > 0 then missileLaunchTimer = missileLaunchTimer - 1 end
        local hatchFrame = 3
        if missileLaunchTimer < 20 or missileLaunchTimer > 90 then hatchFrame = 4 end
        if missileLaunchTimer > 24 and missileLaunchTimer < 86 or missileLaunchTimer > 124 then hatchFrame = 2 end
        if missileLaunchTimer > 27 and missileLaunchTimer < 83 or missileLaunchTimer > 127 then hatchFrame = 1 end
        if missileLaunchTimer > 30 and missileLaunchTimer < 80 or missileLaunchTimer > 130 then hatchFrame = 0 end

        -- Extra missile for harder difficulties
        if Globals.difficulty >= GameDifficulty.Hard and missileLaunchTimer == 20 then
            CreateHomingMissile(self.worldPosition.x + 60, self.worldPosition.y + 76, 40 + math.floor(mx * 5))
        end

        if missileLaunchTimer == 0 then
            missileLaunchTimer = 120
            CreateHomingMissile(self.worldPosition.x + 60, self.worldPosition.y + 76, 40 + math.floor(mx * 5))
        end

        missileAnimator.GoTo(hatchFrame)
    end

    if nextCarriage == nil and spawnedNextCarriage then
        nextCarriage = GetEntity(nextCarriageID);
    end

    if self.position.x <= 540+100 and (not spawnedNextCarriage) and not isFront then
        SpawnNextCart(800)
    end

    wheelFrame = wheelFrame + math.max(0, (2.5 - mx) / 2)
    wheelFrame = wheelFrame % 160
    wheelLeftAnimator.GoTo(math.floor(wheelFrame / 5))
    wheelRightAnimator.GoTo(math.floor(wheelFrame / 5))

    wheelLeftY = Clamp(-GetHillOffset(self.worldPosition.x - 50), -20, 19) * terrainMultiplier
    wheelRightY = Clamp(-GetHillOffset(self.worldPosition.x + 50), -20, 19) * terrainMultiplier

    local suspensionLeftFrame = 0
    if -472 + wheelLeftY > self.position.y then suspensionLeftFrame = 1 end
    if -484 + wheelLeftY > self.position.y then suspensionLeftFrame = 2 end
    if -496 + wheelLeftY > self.position.y then suspensionLeftFrame = 3 end
    suspensionLeftAnimator.GoTo(suspensionLeftFrame);

    local suspensionRightFrame = 0;
    if -472 + wheelRightY > self.position.y then suspensionRightFrame = 1 end
    if -484 + wheelRightY > self.position.y then suspensionRightFrame = 2 end
    if -496 + wheelRightY > self.position.y then suspensionRightFrame = 3 end
    suspensionRightAnimator.GoTo(suspensionRightFrame);

    linkFrame = 1000
    if isFront and isBoss and self.position.x < 300 then mx = mx - 0.01 end
    if isFront and isBoss and self.position.x > 300 and mx < 2.7 then mx = mx + 0.01 end

    if nextCarriage ~= nil and not nextCarriageDestroyed then
        mx = -nextCarriage.movement.x;
        linkFrame = 0;
        barrelY = (self.position.y + nextCarriage.position.y) / 2;
        if self.position.y > nextCarriage.position.y + 2 then linkFrame = 6 end
        if self.position.y > nextCarriage.position.y + 5 then linkFrame = 5 end
        if self.position.y > nextCarriage.position.y + 8 then linkFrame = 4 end
        if self.position.y < nextCarriage.position.y - 2 then linkFrame = 1 end
        if self.position.y < nextCarriage.position.y - 5 then linkFrame = 2 end
        if self.position.y < nextCarriage.position.y - 8 then linkFrame = 3 end

        -- Reclayed's link only has one frame
        linkFrame = 0;

        nextCarriageDestroyed = nextCarriage.hitPoints <= 0 or nextCarriage.position.x < -150;
    else
        if self.position.x < 540 and mx < 2.7 and not isFront then mx = mx + 0.02 end
    end

    if cartopAnimator ~= nil then
        local lastFrame = cartopAnimator.currentFrame
        cartopAnimator.GoTo(self.GetDamageFrame(self.data.maxHitPoints, self.hitPoints, cartopAnimator.totalFrames))
        self.HandleDamageEffects(cartopAnimator.currentFrame, lastFrame)
    end

    local targetY = -480 - (wheelLeftY + wheelRightY) / 4;
    -- self.movement.x = -mx
    -- self.movement.y = targetY - self.position.y
    self.movement = {x=-mx, y=targetY - self.position.y, z=0}
    if (self.position.x < -150-100 and not isBoss) or self.hitPoints <= 0 then
        if self.position.x >= 540+100 and (not spawnedNextCarriage) and not isFront then
            SpawnNextCart(self.worldPosition.x + 260);
        end

        -- Kill or deactivate, depending on how we got here
        if (self.hitPoints <= 0) then
            self.Kill();
        else
            self.Deactivate();
        end
    end
end

function OnKill()
    SpawnEntityWorld("explosionBig", { x = self.worldPosition.x - 50, y = self.worldPosition.y + 20 })
    SpawnEntityWorld("explosionBig", { x = self.worldPosition.x + 50, y = self.worldPosition.y + 20 })

    if self.customBehaviourData.HasField("shipShardsData") then
        local s = self.customBehaviourData.GetFieldFloatArray("shipShardsData")
        self.SpawnShipShards(s[1], s[2], s[3], s[4], s[5], s[6], s[7], s[8], s[9], s[10], s[11])
    end
    if self.customBehaviourData.HasField("shipDebrisData") then
        local d = self.customBehaviourData.GetFieldFloatArray("shipDebrisData")
        self.SpawnShipDebris(d[1], d[2], d[3], d[4], d[5], d[6], d[7], d[8], d[9], d[10], d[11])
    end

    CreateBouncyWheelBehaviour(self.worldPosition.x - 50, self.worldPosition.y - wheelLeftY, RandRangeF(-6.0, -2.0), RandRangeF(-15.0, -8.0));
    CreateBouncyWheelBehaviour(self.worldPosition.x + 50, self.worldPosition.y - wheelRightY, RandRangeF(2.0, 6.0), RandRangeF(-15.0, -8.0));

    if bonus ~= 0 then
        MakeBonuses(self.worldPosition.x, self.worldPosition.y, bonus);
    end
end

function SpawnNextCart(xPosition)
    local entity = Globals.trainEntities[Globals.trainCounter + 1];
    if entity == Globals.trainEntities[#Globals.trainEntities] then
        xPosition = xPosition + 20
    end

    nextCarriageID = SpawnEntityLocal(entity, {x=xPosition+100, y=-480}, nil);
    spawnedNextCarriage = true;
end

function OnRender()
    linkAnimator.GoTo(linkFrame)
    linkAnimator.enabled = linkFrame ~= 1000
    linkAnimator.position = {x=130, y=-480 - barrelY - 35}

    wheelLeftAnimator.position = {x=-50, y=-self.position.y - 560 + wheelLeftY}
    wheelRightAnimator.position = {x=50, y=-self.position.y - 560 + wheelRightY}
end

function OnHitByBullet(bulletEntity)
    local damage = bulletEntity.BulletConsume(self);

    if not isFront then
        damage = damage * Lerp(0.2, 1.0, self.lifetime / 1000)
    end

    self.hitPoints = self.hitPoints - damage;
    PlaySound("s_dink");
end

function CanFire()
    return self.position.x > firingRangeMin and self.position.x < firingRangeMax and self.lifetime > firstShotDelay
end

function HasCollision()
    return true
end

function ShouldKillPlayerOnTouch()
    return true
end

-- This function is called by the game and makes it bypass a lot of automatic kill logic, see OnKill here for how we handle certain effects like items spawning anyway
function IsKilledManually()
    return true
end

-- This function is originally part of BouncyWheelBehaviour as a global, but we can't access it here, so we just redefine it for simplicity
function GetHillOffset(xx)
    local tmp =
        math.cos(math.rad(math.floor((Globals.levelLifetime * 2.7 + xx) / 1.5 % 360))) * 15 +
        math.cos(math.rad(math.floor((Globals.levelLifetime * 2.7 + xx) * 1.6 % 360))) * 8 +
        math.cos(math.rad(math.floor((Globals.levelLifetime * 2.7 + xx) * 1.2 % 360))) * 5 +
        math.cos(math.rad(math.floor((Globals.levelLifetime * 2.7 + xx) * 5.0 % 360))) * 2
    return Round(tmp);
end

---Helper function for creating a child turret entity
function CreateBouncyWheelBehaviour(_x, _y, _mx, _my)
    local args = NewJSONObject()
    args.AddFieldFloat("mx", _mx)
    args.AddFieldFloat("my", _my)

    return SpawnEntityWorld(wheelEntity, {x=_x, y=_y}, args)
end

function CreateHomingMissile(x, y, angle)
    local args = NewJSONObject()
    args.AddFieldInt("var5", RandRange(0, 360))
    args.AddFieldInt("currentAngle", -angle)
    args.AddFieldInt("homingDelay", 30)

    if fireSFX ~= "" then PlaySound(fireSFX) end
    SpawnEntityWorld("homingMissile", {x=x, y=y}, args)
end
