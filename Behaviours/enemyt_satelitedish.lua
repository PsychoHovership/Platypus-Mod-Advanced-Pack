
local mx
local frame




function OnInitialise()

    --self.layer = 1 --SetLogicLayerEnemy() --Layers.Enemy
    --mx = - Globals.ScrollingSpeed(1)
    mx = -2.85 -- (placeholder)
    frame = 0

    --base.gameObject.layer = Layers.Enemy;
    --mx = 0f - Globals.ScrollingSpeed(1);
    --frame = 0;

end



function OnTick()

    self.movement = { x = mx, y = 0, z = 0 }
    local lastFrame = frame
    

    if IsOriginalVersion() then

        frame = self.GetDamageFrame(self.hitPoints)

    else

        frame = self.GetDamageFrame(self.data.maxHitPoints, self.hitPoints, self.animator.totalFrames - 1)
        --frame = BaseEntity.GetDamageFrame(data.MaxHitPoints, hitPoints, base.Animator.TotalFrames - 1);

    end


    self.HandleDamageEffects(self.animator.currentFrame, lastFrame)
    self.animator.GoTo(frame)


    if self.position.x < AdjustXToWideScreen(-100) then
        self.Deactivate()
    end

end



function HasCollision()
    return true
end



function OnKill()

    for i = 0, 10 do

        self.SpawnShipShards(self.worldPosition.x, self.worldPosition.y, math.random(-6, 0), math.random(-15, 5), i )
        --ShardBehaviour.ShipShard(base.WorldPosition.x, base.WorldPosition.y, GameUtils.Random(-6, 0), GameUtils.Random(-15, 5), i);

    end


    for j = 1, 3 do
        
        num =  math.random( -8, 2)
        num2 = math.random(-20, 2)

        --self.SpawnShipShards(80, -14, 8, -22, 5, 0, 40, 2, 6, 2, 6)
        --self.SpawnShipDebris(4,  -14, 8, -22, 5, 0, 40, 2, 6, 2, 6)

        self.SpawnShipDebris(self.data.mainDebrisEntity,      { x = self.worldPosition.x + ( num * math.random(1, 3) ), y = self.worldPosition.y - ( num2 * math.random(1, 3) ) }, { num, num2 }, { math.random(0, 7), math.random(1, 2) } )
            --ShardBehaviour.Debris(base.Data.MainDebrisEntity, base.WorldPosition.x + (float)(num * GameUtils.Random(1, 3)), base.WorldPosition.y - (float)(num2 * GameUtils.Random(1, 3)), num, num2, GameUtils.Random(0, 7), GameUtils.Random(1, 2));

        self.SpawnShipDebris(self.data.secondaryDebrisEntity, { x = self.worldPosition.x + ( num * math.random(1, 3) ), y = self.worldPosition.y - ( num2 * math.random(1, 3) ) }, { num, num2 }, { math.random(0, 7), math.random(1, 2) } )
            --ShardBehaviour.Debris(base.Data.SecondaryDebrisEntity, base.WorldPosition.x + (float)(num * GameUtils.Random(1, 3)), base.WorldPosition.y - (float)(num2 * GameUtils.Random(1, 3)), num, num2, GameUtils.Random(0, 7), GameUtils.Random(1, 2));

    end

    if not ( IsOriginalVersion() ) then

        local empty = new JSONObject();
        SpawnEntityWorld("destroyedSateliteDish", { x = self.worldPosition.x, y = self.worldPosition.y }, empty )--JSONObject.empty)

    end

    --if (!ModManager.modRoot.meta.IsOriginalVersion())
        --EntityManager.Instance.SpawnEntityAtWorldPosition("destroyedSateliteDish", base.WorldPosition, JSONObject.empty);

end


function MakeSateliteDish(x, y)

    local sateliteArgs = new JSONObject();
    sateliteArgs.AddFieldInt("sprite", 1);
    sateliteArgs.AddFieldInt("frame", 0);
    SpawnEntityLocal("sateliteDish", { x = x, y = y }, sateliteArgs)

    --EntityManager.Instance.SpawnEntityAtLocalPosition("sateliteDish", new Vector2(x, y), jSONObject);

end





