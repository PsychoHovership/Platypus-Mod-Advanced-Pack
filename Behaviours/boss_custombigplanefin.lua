
function OnTick()
    if self.hitPoints > 0 then
        local lastFrame = self.animator.currentFrame
        self.animator.GoTo(self.GetDamageFrame(self.data.maxHitPoints, self.hitPoints, self.animator.totalFrames - 1))
        self.HandleDamageEffects(self.animator.currentFrame, lastFrame)
    else self.animator.GoTo(self.animator.totalFrames - 1) end
end

function IsKilledManually()
    return true
end

function HasCollision()
    return self.hitPoints > 0 and self.parent.hitPoints > 0
end

function ShouldKillPlayerOnTouch()
    return true
end
