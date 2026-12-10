
local m_acceleration =      0
local m_focusAcceleration = 0
local m_movementThreshold = 0

local m_focusPosition = { x = 0, y = 0 }

local frame = 0
local m_movement -- added


-- smoke trail
local smokeTrailEntity
local smokeTrailPosX
local smokeTrailPosY

-- homing missiles
local topMissileOffX
local topMissileOffY
local bottomMissileOffX
local bottomMissileOffY





function OnInitialise()

    if self.customBehaviourData.HasField("focus_y") then
        local field = self.customBehaviourData.GetFieldIntArray("focus_y", 500)
    end

    if self.customBehaviourData.HasField("focus_y") then
        local field2 = self.customBehaviourData.GetFieldIntArray("focus_x", 350)
    end

    -- smoke trail
    smokeTrailEntity =  self.customBehaviourData.GetFieldString("smokeTrailEntity", "")
    smokeTrailPosX =    self.customBehaviourData.GetFieldFloat( "smokeTrailPosX", -130)
    smokeTrailPosY =    self.customBehaviourData.GetFieldFloat( "smokeTrailPosY", 0)

    -- homing missiles
    topMissileOffX =    self.customBehaviourData.GetFieldFloat("topMissileOffX",    130)
    topMissileOffY =    self.customBehaviourData.GetFieldFloat("topMissileOffY",    -76)
    bottomMissileOffX = self.customBehaviourData.GetFieldFloat("bottomMissileOffX", 130)
    bottomMissileOffY = self.customBehaviourData.GetFieldFloat("bottomMissileOffY", 216)



    m_focusPosition = { x = field2, y = -field };

    m_acceleration =        self.customBehaviourData.GetFieldFloat("acceleration", 0.2)
    m_focusAcceleration =   self.customBehaviourData.GetFieldFloat("focus_acceleration", 0.15)
    m_movementThreshold =   self.customBehaviourData.GetFieldFloat("movement_threshold", 6)

    m_movement = { x = 0, y = 0, z = 0 }
    frame = 0
    
end











function OnTick()

    m_movement.x = m_movement.x + (-m_acceleration + math.random() * (m_acceleration * 2))
    m_movement.y = m_movement.y + (-m_acceleration + math.random() * (m_acceleration * 2))


    -- added smokeTrail from Gunship lua code

    if (smokeTrailEntity ~= "") then

        local smokeArgs = NewJSONObject()

        smokeArgs.AddFieldFloat("mx", 2)
        smokeArgs.AddFieldInt("layer", 1)
        smokeArgs.AddFieldInt("sortOrder", self.sortingGroup.GetSortingOrder() - 1)

            if ( self.lifetime % 26 == 0 ) and ( self.m_movement.x > 0 ) and ( self.frame < 6 ) then
                SpawnEntityWorld(smokeTrailEntity, { x = self.worldPosition.x + smokeTrailPosX, y = self.worldPosition.y + smokeTrailPosY }, smokeArgs)
                --SmokeRingBehaviour.MakeSmokeRing(base.WorldPosition.x - 130f, base.WorldPosition.y, 2f, 1, 1, base.SortingGroup.sortingOrder - 1);
            end

            if ( self.lifetime % 31 == 0 ) and ( self.m_movement.x > 0 ) and ( self.frame < 6 ) then
                SpawnEntityWorld(smokeTrailEntity, { x = self.worldPosition.x + smokeTrailPosX, y = self.worldPosition.y + smokeTrailPosY }, smokeArgs)
                --SmokeRingBehaviour.MakeSmokeRing(base.WorldPosition.x - 130f, base.WorldPosition.y + 60f, 2f, 1, 1, base.SortingGroup.sortingOrder - 1);
            end

            if ( self.lifetime % 37 == 0 ) and ( self.m_movement.x > 0 ) and ( self.frame < 6 ) then
                SpawnEntityWorld(smokeTrailEntity, { x = self.worldPosition.x + smokeTrailPosX, y = self.worldPosition.y + smokeTrailPosY }, smokeArgs)
                --SmokeRingBehaviour.MakeSmokeRing(base.WorldPosition.x - 130f, base.WorldPosition.y + 60f, 2f, 1, 1, base.SortingGroup.sortingOrder - 1);
            end

    end


    local num = 160

    if Globals.difficulty > 1 then      --if (Globals.Difficulty > GameDifficulty.Easy)
        num = 180
    end

    if ( self.lifetime % 20 == 0 ) and ( self.lifetime % 200 >= num ) and ( self.lifetime > 500 ) then

        if CanFire() then

            firePattern.Tick()

            if firePattern.CanFire() then
                
                local missileArgs1 = NewJSONObject()
                local missileArgs2 = NewJSONObject()
                missileArgs1.AddFieldInt("homingDelay",   30)           -- REVISE
                missileArgs1.AddFieldInt("currentAngle", -40)           -- REVISE
                missileArgs1.AddFieldInt("var5", math.random(0, 360))   -- REVISE
                missileArgs2.AddFieldInt("homingDelay",   30)           -- REVISE
                missileArgs2.AddFieldInt("currentAngle",  40)           -- REVISE
                missileArgs2.AddFieldInt("var5", math.random(0, 360))   -- REVISE

                SpawnEntityWorld("homingMissile", { x = self.worldPosition.x + topMissileOffX +    m_movement.x, y = self.worldPosition.y + topMissileOffY},    280)--missileArgs1)
                SpawnEntityWorld("homingMissile", { x = self.worldPosition.x + bottomMissileOffX + m_movement.x, y = self.worldPosition.y + bottomMissileOffY}, 80)--missileArgs2)

                if fireSFX ~= "" then PlaySound(fireSFX) end

                    --HomingMissileBehaviour.Create(base.Position.x + 100f + 30f, base.Position.y - 146f + 70f, 280);
                    --HomingMissileBehaviour.Create(base.Position.x + 100f + 30f, base.Position.y + 146f + 70f, 80);

            end

        end

    end


    if ( self.lifetime > 4000 ) then

        m_focusPosition.x = 1200

        if self.position.x > 1000 then
            self.Deactivate()
            return
        end
        
    end


    if ( self.position.x > m_focusPosition.x ) and ( self.m_movement.x > -m_movementThreshold ) then
        m_movement.x = m_movement.x - m_focusAcceleration
    end

    if ( self.position.x < m_focusPosition.x ) and ( self.m_movement.x <  m_movementThreshold ) then
        m_movement.x = m_movement.x + m_focusAcceleration
    end


    if ( self.position.y > m_focusPosition.y ) and ( self.m_movement.y > -m_movementThreshold ) then
        m_movement.y = m_movement.y - m_focusAcceleration
    end

    if ( self.position.y < m_focusPosition.y ) and ( self.m_movement.y <  m_movementThreshold ) then
        m_movement.y = m_movement.y + m_focusAcceleration
    end

    local lastFrame = frame
    self.frame = GetDamageFrame(self.hitPoints)
    self.HandleDamageEffects(self.animator.currentFrame, lastFrame)
    self.animator.GoTo(frame)

end






function OnKill()

    for i = 0, 80 do

        num =  math.random(-14, 8)
        num2 = math.random(-22, 5)
        self.SpawnShipShards( self.worldPosition.x + (num * (math.random(2, 6)) ), self.worldPosition.y + (num2 * (math.random(2, 6)) ) + 40, num, num2, i)
        --ShardBehaviour.ShipShard(base.WorldPosition.x + (float)(num * GameUtils.Random(2, 6)), base.WorldPosition.y + (float)(num2 * GameUtils.Random(2, 6)) + 40f, num, num2, i);

    end


    for j = 1, 4 do

        num3 = math.random(-14, 8)
        num4 = math.random(-22, 5)
        self.SpawnShipDebris( self.data.mainDebrisEntity, self.worldPosition.x + ( num3 * math.random(2, 6) ), self.worldPosition.y - ( num4 * math.random(2, 6) ) + 40, num3, num4, math.random(0, 7), math.random(1, 2) )
        --ShardBehaviour.Debris(base.Data.MainDebrisEntity, base.WorldPosition.x + (float)(num3 * GameUtils.Random(2, 6)), base.WorldPosition.y - (float)(num4 * GameUtils.Random(2, 6) + 40), num3, num4, GameUtils.Random(0, 7), GameUtils.Random(1, 2));

        num3 = math.random(-14, 8)
        num4 = math.random(-22, 5)
        self.SpawnShipDebris( self.data.secondaryDebrisEntity, self.worldPosition.x + ( num3 * math.random(2, 6) ), self.worldPosition.y - ( num4 * math.random(2, 6) ) + 40, num3, num4, math.random(0, 7), math.random(1, 2) )
        --ShardBehaviour.Debris(base.Data.SecondaryDebrisEntity, base.WorldPosition.x + (float)(num3 * GameUtils.Random(2, 6)), base.WorldPosition.y - (float)(num4 * GameUtils.Random(2, 6) + 40), num3, num4, GameUtils.Random(0, 7), GameUtils.Random(1, 2));
        
    end

    MakeBonuses(self.worldPosition.x, self.worldPosition.y, 3)
    MakeBonuses(self.worldPosition.x, self.worldPosition.y, 4)
    MakeBonuses(self.worldPosition.x, self.worldPosition.y, 5)

    --BonusBehaviour.MakeBonuses(base.WorldPosition.x, base.WorldPosition.y, 3);
    --BonusBehaviour.MakeBonuses(base.WorldPosition.x, base.WorldPosition.y, 4);
    --BonusBehaviour.MakeBonuses(base.WorldPosition.x, base.WorldPosition.y, 5);

end



function CanFire()
    return self.lifetime % 700 > 200
end



function HasCollision()
    return true
end



function ShouldKillPlayerOnTouch()
    return self.lifetime > 70
end





























local mx = 0
local my = 0
local yAcceleration = 1
local topWingSprite
local topWingOffX
local topWingOffY
local topWingHitPoints
local topWingMaxHitPoints
local topWingAnimator
local topWingCollider
local bottomWingSprite
local bottomWingOffX
local bottomWingOffY
local bottomWingHitPoints
local bottomWingMaxHitPoints
local bottomWingAnimator
local bottomWingCollider
local engineSprite
local engineOffX
local engineOffY
local engineHitPoints
local engineMaxHitPoints
local engineAnimator
local engineCollider
local smokeTrailEntity
local smokeTrailPosX
local smokeTrailPosY
local fruitSets = {}

function OnInitialise()
    if self.customBehaviourData.HasField("fruitSets") then
        local f = self.customBehaviourData.GetFieldIntArray("fruitSets")
        for i = 1, #f do fruitSets[i] = f[i] or 0 end
    else fruitSets = nil end

    mx = self.commandArgs.GetFieldFloat("mx", 5)
    my = self.commandArgs.GetFieldFloat("my", 0)

    topWingSprite = self.customBehaviourData.GetFieldString("topWingSprite", "")
    topWingOffX = self.customBehaviourData.GetFieldFloat("topWingOffX", 0)
    topWingOffY = self.customBehaviourData.GetFieldFloat("topWingOffY", 0)
    topWingHitPoints = self.customBehaviourData.GetFieldFloat("topWingHitPoints", 400)
    topWingMaxHitPoints = topWingHitPoints
    if topWingSprite ~= "" then
        topWingAnimator = self.SpawnAttachedSpriteAnimator(topWingSprite, -1)
        topWingAnimator.position = { x = topWingOffX, y = topWingOffY }
        topWingCollider = topWingAnimator.AddCollider()
    end

    bottomWingSprite = self.customBehaviourData.GetFieldString("bottomWingSprite", "")
    bottomWingOffX = self.customBehaviourData.GetFieldFloat("bottomWingOffX", 0)
    bottomWingOffY = self.customBehaviourData.GetFieldFloat("bottomWingOffY", 0)
    bottomWingHitPoints = self.customBehaviourData.GetFieldFloat("bottomWingHitPoints", 400)
    bottomWingMaxHitPoints = bottomWingHitPoints
    if bottomWingSprite ~= "" then
        bottomWingAnimator = self.SpawnAttachedSpriteAnimator(bottomWingSprite, -1)
        bottomWingAnimator.position = { x = bottomWingOffX, y = bottomWingOffY }
        bottomWingCollider = bottomWingAnimator.AddCollider()
    end

    engineSprite = self.customBehaviourData.GetFieldString("engineSprite", "")
    engineOffX = self.customBehaviourData.GetFieldFloat("engineOffX", 0)
    engineOffY = self.customBehaviourData.GetFieldFloat("engineOffY", 0)
    engineHitPoints = self.customBehaviourData.GetFieldFloat("engineHitPoints", 600)
    engineMaxHitPoints = engineHitPoints
    if engineSprite ~= "" then
        engineAnimator = self.SpawnAttachedSpriteAnimator(engineSprite, -1)
        engineAnimator.position = { x = engineOffX, y = engineOffY }
        engineCollider = engineAnimator.AddCollider()
    end

    smokeTrailEntity = self.customBehaviourData.GetFieldString("smokeTrailEntity", "")
    smokeTrailPosX = self.customBehaviourData.GetFieldInt("smokeTrailPosX", 0)
    smokeTrailPosY = self.customBehaviourData.GetFieldInt("smokeTrailPosY", 0)
end

function OnTick()
    if self.position.x > 950 or self.position.x < -300 or self.position.y > 650 then self.Deactivate() end
    self.movement = { x = mx, y = my / 16, z = 0 }

    if topWingAnimator ~= "" and topWingCollider ~= nil and topWingHitPoints > 0 then
        self.CheckCollision(topWingCollider, nil, function(x)
            topWingHitPoints = topWingHitPoints - x.BulletConsume(self)
        end)
        topWingAnimator.GoTo(self.GetDamageFrame(topWingMaxHitPoints, topWingHitPoints, topWingAnimator.totalFrames))
        if topWingHitPoints <= 0 then
            SpawnEntityWorld("explosionBig", { x = self.worldPosition.x + topWingOffX - 20, y = self.worldPosition.y + topWingOffY + 30 })
            self.SpawnShipShards(40, -14, 7, -22, 4, topWingOffX - 20, topWingOffY + 30, 2, 5, 2, 5)
        end
    end

    if bottomWingAnimator ~= "" and bottomWingCollider ~= nil and bottomWingHitPoints > 0 then
        self.CheckCollision(bottomWingCollider, nil, function(x)
            bottomWingHitPoints = bottomWingHitPoints - x.BulletConsume(self)
        end)
        bottomWingAnimator.GoTo(self.GetDamageFrame(bottomWingMaxHitPoints, bottomWingHitPoints, bottomWingAnimator.totalFrames))
        if bottomWingHitPoints <= 0 then
            SpawnEntityWorld("explosionBig", { x = self.worldPosition.x + bottomWingOffX - 20, y = self.worldPosition.y + bottomWingOffY - 30 })
            self.SpawnShipShards(40, -14, 7, -22, 4, bottomWingOffX - 20, bottomWingOffY - 30, 2, 5, 2, 5)
        end
    end

    if engineAnimator ~= "" and engineCollider ~= nil and engineHitPoints > 0 then
        self.CheckCollision(engineCollider, nil, function(x)
            engineHitPoints = engineHitPoints - x.BulletConsume(self)
        end)
        engineAnimator.GoTo(self.GetDamageFrame(engineMaxHitPoints, engineHitPoints, engineAnimator.totalFrames - 1))
        if engineHitPoints <= 0 then
            SpawnEntityWorld("explosionBig", { x = self.worldPosition.x + engineOffX - 30, y = self.worldPosition.y + engineOffY })
            engineAnimator.GoTo(engineAnimator.totalFrames - 1)
            self.SpawnShipShards(40, -14, 7, -22, 4, engineOffX - 30, engineOffY, 2, 5, 2, 5)
        end
    end

    local lastFrame = self.animator.currentFrame
    self.animator.GoTo(self.GetDamageFrame(self.data.maxHitPoints, self.hitPoints, self.animator.totalFrames))
    self.HandleDamageEffects(self.animator.currentFrame, lastFrame)

    if self.lifetime < 400 and mx > 0 then mx = mx - 0.015 end

    if smokeTrailEntity ~= "" and Globals.levelLifetime % 40 == 0 and engineHitPoints > 0 then
        local smokeArgs = NewJSONObject()
        smokeArgs.AddFieldFloat("mx", 2)
        smokeArgs.AddFieldInt("layer", 1)
        smokeArgs.AddFieldInt("sortOrder", self.sortingGroup.GetSortingOrder() - 1)
        SpawnEntityWorld(smokeTrailEntity, { x = self.worldPosition.x + smokeTrailPosX, y = self.worldPosition.y + smokeTrailPosY }, smokeArgs)
    end

    if engineHitPoints <= 0 and self.lifetime > 2000 and mx > -2 then mx = mx - 0.01 end
    if self.lifetime > 2500 and engineHitPoints > 0 then mx = mx + 0.01 end
    my = my + yAcceleration

    if topWingHitPoints <= 0 and bottomWingHitPoints <= 0 then
        yAcceleration = yAcceleration - 0.01
        yAcceleration = math.max(-0.5, math.min(0.5, yAcceleration))
    end

    if my > 40 then
        if topWingHitPoints > 0 then yAcceleration = -2 else yAcceleration = -0.2 end
    end
    if my < -40 then
        if bottomWingHitPoints > 0 then yAcceleration = 2 else yAcceleration = 0.2 end
    end
end

function HasCollision()
    return true
end

function ShouldKillPlayerOnTouch()
    return self.lifetime > 140
end

function OnKill()
    if fruitSets ~= nil then
        for i = 1, #fruitSets do MakeBonuses(self.worldPosition.x - 50, self.worldPosition.y - 100, fruitSets[i]) end
    end
	SpawnEntityWorld("explosionBig", { x = self.worldPosition.x - 50, y = self.worldPosition.y - 50 })
	SpawnEntityWorld("explosionBig", { x = self.worldPosition.x + 50, y = self.worldPosition.y - 50 })
	SpawnEntityWorld("explosionBig", { x = self.worldPosition.x - 50, y = self.worldPosition.y + 50 })
	SpawnEntityWorld("explosionBig", { x = self.worldPosition.x + 50, y = self.worldPosition.y + 50 })
	self.SpawnShipShards(160, -14, 7, -22, 4, 0, 40, 2, 5, 2, 5)
    self.SpawnShipDebris(40, -24, 15, -44, 9, 0, 40, 2, 5, 2, 5)
end

function CanFire()
    if self.position.x > 50 then return self.position.y < 650 end
    return false
end
