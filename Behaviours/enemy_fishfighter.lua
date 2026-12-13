---- FishFighterBehaviour.lua
---- Lua conversion of the C# FishFighterBehaviour (Platypus / Unity).
--
--local BaseEntity = require("Platypus.Core.BaseEntity")
--local Globals = require("Globals")
--local EnemyBulletBehaviour = require("EnemyBulletBehaviour")
--local ShardBehaviour = require("ShardBehaviour")
--local GameUtils = require("GameUtils")
--local Audio = require("Audio")
--
---- ---------------------------------------------------------------------------
---- C#-compatible numeric helpers
---- Unity uses 32-bit floats and C# uses truncating integer casts and
---- integer division. These helpers reproduce that behaviour so the results
---- match the original code.
---- ---------------------------------------------------------------------------
--
---- Round a Lua number to the nearest 32-bit float (C# `float` arithmetic).
--local function f32(x)
--    return (string.unpack("<f", string.pack("<f", x)))
--end
--
---- C# (int) cast: truncates toward zero.
--local function toInt(x)
--    if x >= 0 then
--        return math.floor(x)
--    end
--    return math.ceil(x)
--end
--
---- C# integer division (truncates toward zero).
--local function intDiv(a, b)
--    return toInt(a / b)
--end
--
---- C# % operator (result takes the sign of the dividend).
--local function intMod(a, b)
--    return math.fmod(a, b)
--end
--
---- MathF.PI (float) and MathF.PI / 180f
--local PI_F = f32(math.pi)
--local DEG_TO_RAD_F = f32(PI_F / 180)
--
--local function fcos(x)
--    return f32(math.cos(x))
--end
--
--local function fsin(x)
--    return f32(math.sin(x))
--end
--
---- (int)((float)totalFrames / 16f)
--local function sixteenthOf(totalFrames)
--    return toInt(f32(totalFrames / 16))
--end
--
---- ---------------------------------------------------------------------------
---- Class setup (inherits from BaseEntity)
---- ---------------------------------------------------------------------------
--
--local FishFighterBehaviour = setmetatable({}, { __index = BaseEntity })
--FishFighterBehaviour.__index = FishFighterBehaviour

local frame = 0
local scriptTimer = 0
local scriptIndex
local scriptPointer = 0
local scriptTargetFrame = 0
local shipScript = {}

local bullets
local speed
local entity
local originOffset
local spawnDistance
local spreadAngle
local aimAngle = 0
local fireSFX
local ignoreEnemyShotSpeed
local globalEnemyShotSpeed

function OnInitialise()
    scriptIndex = self.commandArgs.GetFieldInt("scriptIndex", 0)
    shipScript = Globals.custom.SetFieldIntArray("fishFighterScripts", Globals.custom.GetFieldIntArray("fishFighterScripts", { 1, 0, -1 }))

    frame = ShipScriptFrame(0) - math.floor(self.animator.totalFrames / 16)
    scriptTimer = 0
    scriptPointer = 0
    scriptTargetFrame = 0

    if self.customBehaviourData.HasField("bulletCount") then
        local c = self.customBehaviourData.GetFieldFloatArray("bulletCount")
        bullets = NewDiffDictFloat(c[1], c[2], c[3], c[4], c[5]).Get()
    else bullets = NewDiffDictFloat(0, 0, 0, 0, 0).Get() end
    if self.customBehaviourData.HasField("bulletSpeed") then
        local s = self.customBehaviourData.GetFieldFloatArray("bulletSpeed")
        speed = NewDiffDictFloat(s[1], s[2], s[3], s[4], s[5]).Get()
    else speed = NewDiffDictFloat(0, 0, 0, 0, 0).Get() end
    entity = self.customBehaviourData.GetFieldString("bulletEntity", "")
    originOffset = self.customBehaviourData.GetFieldFloat("bulletOriginOffset", 0)
    spawnDistance = self.customBehaviourData.GetFieldFloat("bulletSpawnDistance", 0)
    spreadAngle = self.customBehaviourData.GetFieldFloat("bulletSpreadAngle", 0)
    ignoreEnemyShotSpeed = self.customBehaviourData.GetFieldBool("ignoreEnemyShotSpeed", false)
    if not ignoreEnemyShotSpeed then globalEnemyShotSpeed = Globals.enemyShotSpeedMultiplier else globalEnemyShotSpeed = 1 end
    fireSFX = self.customBehaviourData.GetFieldString("fireSFX", "s_laser")
end

function ShipScript(index)
    if #shipScript <= index then return -1 end
    return shipScript[index + 1]
end

function ShipScriptFrame(index)
    return math.floor(ShipScript(index) / 16 * self.animator.totalFrames)
end

function Fire()
    for i = 0, bullets - 1 do
        local t = (bullets > 1) and (i / (bullets - 1)) or 0.5
        local shotAngle = aimAngle - spreadAngle / 2 + t * spreadAngle
        local fireArgs = NewJSONObject()
        fireArgs.AddFieldFloat("mx", math.cos(math.rad(shotAngle)) * speed * globalEnemyShotSpeed)
        fireArgs.AddFieldFloat("my", math.sin(math.rad(shotAngle)) * speed * globalEnemyShotSpeed)
        SpawnEntityWorld(entity, { x = self.worldPosition.x + (math.cos(math.rad(aimAngle)) * originOffset) + (math.cos(math.rad(shotAngle)) * spawnDistance), y = self.worldPosition.y + (math.sin(math.rad(aimAngle)) * originOffset) + (math.sin(math.rad(shotAngle)) * spawnDistance) }, fireArgs)
    end
    PlaySound(fireSFX)
end

function OnTick()
    local num = math.floor((frame + self.animator.totalFrames / 2) % self.animator.totalFrames) * (22.5 * (16 / self.animator.totalFrames))

    local mx = math.cos(num * (math.pi / 180)) * 5
    local my = -math.sin(num * (math.pi / 180)) * 5
    self.movement = { x = mx, y = my, z = 0 }

    if scriptTimer > 0 then
        scriptTimer = scriptTimer - 1
    else
        if ShipScript(scriptPointer) == 100 and Globals.fishFire then
            scriptTimer = ShipScript(scriptPointer + 1)
            scriptPointer = scriptPointer + 2

            aimAngle = math.deg(math.atan2(my, mx))
            Fire()
        end

        if scriptTargetFrame == frame then
            if ShipScript(scriptPointer) == -1 then self.Deactivate() end

            if ShipScriptFrame(scriptPointer) < self.animator.totalFrames + 1 and ShipScriptFrame(scriptPointer) > 0 then
                scriptTargetFrame = ShipScriptFrame(scriptPointer) - math.floor(self.animator.totalFrames / 16)
                scriptTimer = ShipScript(scriptPointer + 1)
            end
            scriptPointer = scriptPointer + 2

        elseif (scriptTargetFrame < frame and scriptTargetFrame > frame - self.animator.totalFrames / 2 + 1)
            or (scriptTargetFrame > frame and scriptTargetFrame > frame + self.animator.totalFrames / 2) then
            frame = frame - 1
            scriptTimer = math.floor(3 * (16 / self.animator.totalFrames))
            if frame < 0 then frame = self.animator.totalFrames - 1 end

        elseif (scriptTargetFrame > frame and scriptTargetFrame < frame + self.animator.totalFrames / 2 + 1)
            or (scriptTargetFrame < frame and scriptTargetFrame < frame - self.animator.totalFrames / 2) then
            frame = frame + 1
            scriptTimer = math.floor(3 * (16 / self.animator.totalFrames))
            if frame > self.animator.totalFrames - 1 then frame = 0 end
        end
    end

    self.animator.GoTo(frame)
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
