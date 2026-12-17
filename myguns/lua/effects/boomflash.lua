AddCSLuaFile()

function EFFECT:Init(data)
    local pos = data:GetOrigin()
    local scale = data:GetScale()

    local emitter = ParticleEmitter(pos)

    self.time = CurTime() + 5

    for i = 1, 10 do
	local particle = emitter:Add("effects/fire_cloud1", pos)
	if particle then
	    particle:SetDieTime(math.Rand(1, 2))
	    particle:SetStartAlpha(255)
	    particle:SetEndAlpha(0)

	    local firescale = math.Rand(75, 150)

	    particle:SetStartSize(scale * firescale)
	    particle:SetEndSize(scale * firescale)
	    particle:SetRollDelta(math.Rand(-3, 3))


	    local angle = Angle(math.Rand(-180, 180), math.Rand(-180, 180), math.Rand(-180, 180))
	    local vector = angle:Forward() * math.Rand(-1, 1)

	    particle:SetVelocity(vector * (scale * 1000))
	    particle:SetAirResistance(scale * 200)
	end
    end
end

function EFFECT:Think()
    return CurTime() < self.time
end

function EFFECT:Render()
end