local my
local mx

local numberAnim = {}
local numberAnimSecond = {}
local numberAnimMinute = {}

local varX = 0
local damageCheck = 0
local damageCheckSecond = 0
local damageCheckMinute = 0
local lastDamageCheck = damageCheck
local lastDamageCheck2 = damageCheck

local counterSet1 = 0
local counterSet2 = 0
local counterSet3 = 0
local counterSet4 = 0
local counterSet5 = 0
local counterSet6 = 0

local counterSet = {}

local timer = 60
local timerMinute = 3600

local hitStart = false

function OnInitialise()
    self.animator.Initialise(self.commandArgs.GetFieldString("sprite", self.data.spriteName))
    for i = -2, 6 do
        numberAnim[i] = self.SpawnAttachedSpriteAnimator("Font/morph", 5)
        numberAnim[i].position = { x =  0 + varX, y = 30 }

        numberAnimSecond[i] = self.SpawnAttachedSpriteAnimator("Font/morph", 5)
        numberAnimSecond[i].position = { x =  0 + varX, y = 60 }

        numberAnimMinute[i] = self.SpawnAttachedSpriteAnimator("Font/morph", 5)
        numberAnimMinute[i].position = { x =  0 + varX, y = 90 }

        varX = varX - 20
    end
    numberAnim[0].Initialise("Font/font1", 5)
    numberAnim[0].goTo(42)
    numberAnimSecond[0].Initialise("Font/font1", 5)
    numberAnimSecond[0].goTo(42)
    numberAnimMinute[0].Initialise("Font/font1", 5)
    numberAnimMinute[0].goTo(42)

    mx = self.commandArgs.GetFieldFloat("mx", 0)
    my = self.commandArgs.GetFieldFloat("my", 0)
end

function OnTick()
    self.movement = { x = mx, y = my, z = 0 }
    if self.position.x < -200 or self.position.x > 800 or self.position.y < -800 or self.position.y > 200 then self.Deactivate() end

    damageCheckSecond = damageCheckSecond + (damageCheck - lastDamageCheck)
    lastDamageCheck = damageCheck

    damageCheckMinute = damageCheckMinute + (damageCheck - lastDamageCheck2)
    lastDamageCheck2 = damageCheck

    for i = 1, 6 do
        numberAnim[i].goTo(math.floor((Round(damageCheck)) / (10 ^ (i - 1))) % 10)
    end
    numberAnim[-1].goTo(Round((damageCheck - Round(damageCheck)) * 10) % 10)
    numberAnim[-2].goTo(Round((damageCheck - Round(damageCheck)) * 100) % 10)

    if timer > 0 then timer = timer - 1 end
    if timer <= 0 and hitStart == true then
        for i = 1, 6 do
            numberAnimSecond[i].goTo(math.floor((Round(damageCheckSecond)) / (10 ^ (i - 1))) % 10)
        end
        numberAnimSecond[-1].goTo(Round((damageCheckSecond - Round(damageCheckSecond)) * 10) % 10)
        numberAnimSecond[-2].goTo(Round((damageCheckSecond - Round(damageCheckSecond)) * 100) % 10)
        damageCheckSecond = 0
        timer = 60
    end

    if timerMinute > 0 then timerMinute = timerMinute - 1 end
    if timerMinute <= 0 and hitStart == true then
        for i = 1, 6 do
            numberAnimMinute[i].goTo(math.floor((Round(damageCheckMinute)) / (10 ^ (i - 1))) % 10)
        end
        numberAnimMinute[-1].goTo(Round((damageCheckMinute - Round(damageCheckMinute)) * 10) % 10)
        numberAnimMinute[-2].goTo(Round((damageCheckMinute - Round(damageCheckMinute)) * 100) % 10)
        damageCheckMinute = 0
        timerMinute = 3600
    end

end

function OnHitByBullet(bulletEntity)
    damageCheck = damageCheck + bulletEntity.BulletConsume(self)

    hitStart = true
end

function OnHitByPlayer()
    self.Kill()
end

function HasCollision()
    return true
end

function ShouldKillPlayerOnTouch()
    return true
end
