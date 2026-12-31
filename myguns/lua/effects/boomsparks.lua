AddCSLuaFile()

function EFFECT:Init(data)
    local pos = data:GetOrigin()
    local scale = data:GetScale()

    local emitter = ParticleEmitter(pos)

    self.time = CurTime() + 4

    for i = 1, 10 do
	local lifetime = math.Rand(0.25, 0.75)

	local angle = Angle(math.Rand(-180, 180), math.Rand(-180, 180), math.Rand(-180, 180))
	
	local spikescale = math.Rand(10, 20)
	for i = 1, 20 do
	    local particle = emitter:Add("effects/fire_embers" .. math.random(1, 3), pos)
	    if particle then
	    	particle:SetDieTime(lifetime)
	    	particle:SetStartAlpha(255)
	    	particle:SetEndAlpha(0)

	    	local spikescale = math.Rand(100, 200)

	    	particle:SetStartSize(scale * spikescale)

	    	particle:SetEndSize(scale * spikescale)

		particle:SetGravity(Vector(0, 0, scale * -1000))

		angle:RotateAroundAxis(angle:Right(), math.Rand(-10, 10))
		angle:RotateAroundAxis(angle:Up(), math.Rand(-10, 10))

	    	local vector = angle:Forward()

	    	particle:SetVelocity((vector * (15000 * scale)) * (math.Rand(0.5, 1) * scale))
	   	particle:SetAirResistance(scale * 500)

	    end
	end
    end

    emitter:Finish()
end

function EFFECT:Think()
    return CurTime() < self.time
end

function EFFECT:Render()
end