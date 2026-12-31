AddCSLuaFile()

function EFFECT:Init(data)
    local pos = data:GetOrigin()
    local scale = data:GetScale()

    local emitter = ParticleEmitter(pos)

    self.time = CurTime() + 5

    for i = 1, 10 do
	local lifetime = math.Rand(3, 6)

	local angle = Angle(math.Rand(-75, -90), math.Rand(-180, 180), math.Rand(-180, 180))
	
	local spikescale = math.Rand(10, 20)
	for i = 1, 5 do
	    local particle = emitter:Add("particle/particle_noisesphere", pos)
	    if particle then
	    	particle:SetDieTime(lifetime)
	    	particle:SetStartAlpha(255)
	    	particle:SetEndAlpha(0)

	    	local spikescale = math.Rand(200, 400)

	    	particle:SetStartSize(scale * spikescale)

	    	particle:SetEndSize(scale * spikescale * 2)

		local color = math.Rand(20, 100)

	    	particle:SetColor(color, color, color)

		particle:SetGravity(Vector(0, 0, scale * -600))

		particle:SetCollide(true)

		particle:SetCollideCallback(function()
		    particle:SetDieTime(particle:GetLifeTime() + 1)
		end)

		angle:RotateAroundAxis(angle:Right(), math.Rand(-15, 15))
		angle:RotateAroundAxis(angle:Up(), math.Rand(-15, 15))

	    	local vector = angle:Forward()

	    	particle:SetVelocity((vector * (scale * 2500)) * (math.Rand(0.5, 1) * scale))
	   	particle:SetAirResistance(scale * 100 * scale)

	    end
	end
    end

    for i = 1, 10 do
	local lifetime = math.Rand(4, 8)

	local angle = Angle(math.Rand(-40, -80), math.Rand(-180, 180), math.Rand(-180, 180))
	
	local spikescale = math.Rand(2, 4)
	for i = 1, 10 do
	    local particle = emitter:Add("particle/particle_noisesphere", pos)
	    if particle then
	    	particle:SetDieTime(lifetime)
	    	particle:SetStartAlpha(255)
	    	particle:SetEndAlpha(0)

	    	local spikescale = math.Rand(100, 200)

	    	particle:SetStartSize(scale * spikescale)

	    	particle:SetEndSize(scale * spikescale)

		local color = math.Rand(20, 100)

	    	particle:SetColor(color, color, color)

		particle:SetGravity(Vector(0, 0, scale * -600))

		particle:SetCollide(true)

		particle:SetCollideCallback(function()
		    particle:SetDieTime(particle:GetLifeTime() + 1)
		end)

		angle:RotateAroundAxis(angle:Right(), math.Rand(-5, 5))
		angle:RotateAroundAxis(angle:Up(), math.Rand(-5, 5))

	    	local vector = angle:Forward()

	    	particle:SetVelocity((vector * (scale * 5000)) * (math.Rand(0.5, 1)) * scale)
	   	particle:SetAirResistance(scale * 250 * scale)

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