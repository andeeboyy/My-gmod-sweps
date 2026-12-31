AddCSLuaFile()

function EFFECT:Init(data)
    local pos = data:GetOrigin()
    local scale = data:GetScale()

    local emitter = ParticleEmitter(pos)

    self.time = CurTime() + 10
    local particle = emitter:Add("particle/particle_noisesphere", pos)
    if particle then
	particle:SetDieTime(math.Rand(4, 8))
	particle:SetStartAlpha(100)
	particle:SetEndAlpha(0)
	particle:SetStartSize(scale * 100)
	particle:SetEndSize(100)
	particle:SetRollDelta(math.Rand(-5, 5))
	local singlergb = math.Rand(50, 200)
	particle:SetColor(singlergb, singlergb, singlergb)

	particle:SetVelocity(Vector(0, 0, 5))
	particle:SetAirResistance(3)
    end
    emitter:Finish()
end

function EFFECT:Think()
    return CurTime() < self.time
end

function EFFECT:Render()
end