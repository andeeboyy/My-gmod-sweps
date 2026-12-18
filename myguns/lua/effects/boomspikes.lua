AddCSLuaFile()

function EFFECT:Init(data)
    local pos = data:GetOrigin()
    local scale = data:GetScale()

    local emitter = ParticleEmitter(pos)

    self.time = CurTime() + 3

    for i = 1, math.random(15, 25) do
	local particle = emitter:Add("particle/particle_noisesphere", pos)
	if particle then
	    particle:SetDieTime(math.Rand(8, 15))
	    particle:SetStartAlpha(150)
	    particle:SetEndAlpha(0)

	    local spikescale = math.Rand(100, 200)

	    particle:SetStartSize(scale * spikescale)

	    particle:SetStartLength(scale * spikescale * 10)

	    particle:SetEndLength(scale * spikescale * 5)

	    particle:SetEndSize(scale * spikescale)

	    particle:SetColor(155, 155, 155)

	    particle:SetVelocityScale(false)

	    local angle = Angle(math.Rand(-180, 180), math.Rand(-180, 180), math.Rand(-180, 180))
	    local vector = angle:Forward() * math.Rand(-1, 1)

	    particle:SetVelocity(vector * (scale * spikescale / 2))

	end
    end
end

function EFFECT:Think()
    return CurTime() < self.time
end

function EFFECT:Render()
end