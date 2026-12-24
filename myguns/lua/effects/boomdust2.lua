AddCSLuaFile()

function EFFECT:Init(data)
    local pos = data:GetOrigin()
    local scale = data:GetScale()

    local emitter = ParticleEmitter(pos)

    self.time = CurTime() + 5

    for i = 1, 35 do
	local lifetime = math.Rand(2, 4)

	local angle = Angle(math.Rand(-180, 180), math.Rand(-180, 180), math.Rand(-180, 180))
	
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

	    	particle:SetColor(50, 50, 50)

		particle:SetGravity(Vector(0, 0, scale * -500))

		particle:SetCollide(true)

		particle:SetCollideCallback(function()
		    particle:SetDieTime(particle:GetLifeTime() + 1)
		end)

		angle:RotateAroundAxis(angle:Right(), math.Rand(-30, 30))
		angle:RotateAroundAxis(angle:Up(), math.Rand(-30, 30))

	    	local vector = angle:Forward()

	    	particle:SetVelocity((vector * (scale * 2500)) * (math.Rand(0.5, 1) * scale))
	   	particle:SetAirResistance(scale * 100 * scale)

	    end
	end
    end
end

function EFFECT:Think()
    return CurTime() < self.time
end

function EFFECT:Render()
end