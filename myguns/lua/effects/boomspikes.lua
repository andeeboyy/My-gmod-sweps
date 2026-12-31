AddCSLuaFile()

function EFFECT:Init(data)
    local pos = data:GetOrigin()
    local scale = data:GetScale()

    local emitter = ParticleEmitter(pos)

    self.time = CurTime() + 5

    for i = 1, 10 do
	local lifetime = math.Rand(2, 4)

	local angle = Angle(math.Rand(-180, 180), math.Rand(-180, 180), math.Rand(-180, 180))
	
	local spikescale = math.Rand(5, 10)
	for i = 1, 2 do
	    local spikeparticle = emitter:Add("particle/particle_noisesphere", pos)
	    if spikeparticle then
	    	spikeparticle:SetDieTime(lifetime)
	    	spikeparticle:SetStartAlpha(255)
	    	spikeparticle:SetEndAlpha(0)

	    	local spikescale = math.Rand(100, 200)

	    	spikeparticle:SetStartSize(scale * spikescale * 0.25)

	    	spikeparticle:SetStartLength(scale * spikescale * 10)

	    	spikeparticle:SetEndLength(scale * spikescale * 10)

	    	spikeparticle:SetEndSize(scale * spikescale * 0.25)

	    	spikeparticle:SetColor(135, 135, 135)

	    	spikeparticle:SetVelocityScale(false)

	    	local vector = angle:Forward()

	    	spikeparticle:SetVelocity(vector)

	    end
	end
	for i2 = 1, 20 do
	    local particle = emitter:Add("particle/particle_noisesphere", pos)
	    if particle then
	    	particle:SetDieTime(lifetime)
	    	particle:SetStartAlpha(255)
	    	particle:SetEndAlpha(0)
	    	local randscale = math.Rand(40 / i2, 80 / i2)
	    
	
	    	particle:SetStartSize((scale * spikescale) * randscale)

	    	particle:SetEndSize((scale * spikescale) * randscale)

		particle:SetRollDelta(math.Rand(-5, 5))

	    	particle:SetColor(135, 135, 135)

	    	particle:SetVelocityScale(false)
		
		local vector = angle:Forward()
		
		local number = (spikescale * scale * i2) * scale * 100
	    	particle:SetVelocity(vector * number)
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