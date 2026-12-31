AddCSLuaFile()

function EFFECT:Init(data)
    local pos = data:GetOrigin()
    local scale = data:GetScale()

    local emitter = ParticleEmitter(pos)

    self.time = CurTime() + 12
    for i = 1, 20 do
	local particle = emitter:Add("particle/particle_noisesphere", pos)
	if particle then
	    particle:SetDieTime(math.Rand(5, 10))
	    particle:SetStartAlpha(200)
	    particle:SetEndAlpha(0)
	    particle:SetStartSize(scale * 200)
	    particle:SetEndSize(scale * 350)
	    particle:SetRollDelta(math.Rand(-3, 3))
	    particle:SetColor(130, 130, 130)

	    local angle = Angle(math.Rand(-180, 180), math.Rand(-180, 180), math.Rand(-180, 180))
	    local vector = angle:Forward() * math.Rand(-1, 1)

	    particle:SetVelocity(vector * (scale * 500))
	    particle:SetAirResistance(scale * 25)

	end
    end

    for i = 1, 20 do
	local particle = emitter:Add("particle/particle_noisesphere", pos)
	if particle then
	    particle:SetDieTime(math.Rand(4, 8))
	    particle:SetStartAlpha(255)
	    particle:SetEndAlpha(0)
	    particle:SetStartSize(scale * 500)
	    particle:SetEndSize(scale * math.Rand(750, 1000))
	    particle:SetRollDelta(math.Rand(-3, 3))
	    particle:SetColor(75, 75, 75)

	    local angle = Angle(math.Rand(-180, 180), math.Rand(-180, 180), math.Rand(-180, 180))
	    local vector = angle:Forward() * math.Rand(-1, 1)

	    particle:SetVelocity(vector * (scale * 2500))
	    particle:SetAirResistance(scale * 250)
	end
    end
    emitter:Finish()
end

function EFFECT:Think()
    return CurTime() < self.time
end

function EFFECT:Render()
end