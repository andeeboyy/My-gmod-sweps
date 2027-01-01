AddCSLuaFile()

function EFFECT:Init(data)
    local pos = data:GetOrigin()
    local scale = data:GetScale()
    local ang = data:GetAngles()

    local emitter = ParticleEmitter(pos)
    
    self.time = CurTime() + 5
    for i = 1, 10 do
	local lifetime = math.Rand(3, 6)

	local angle = Angle(270, 0, 0)

	if ang then
	    angle = ang + Angle(0, 0, 0)
	end

	angle:RotateAroundAxis(angle:Right(), math.Rand(-15, 15))
	angle:RotateAroundAxis(angle:Up(), math.Rand(-15, 15))
	angle:RotateAroundAxis(angle:Forward(), math.Rand(-15, 15))

	local spikescale = math.Rand(10, 20)
	for i = 1, 5 do
	    local angle2 = angle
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

		angle2:RotateAroundAxis(angle2:Up(), math.Rand(-5, 5))
		angle2:RotateAroundAxis(angle2:Right(), math.Rand(-5, 5))
		angle2:RotateAroundAxis(angle2:Forward(), math.Rand(-5, 5))

	    	local vector = angle2:Forward()

	    	particle:SetVelocity((vector * (scale * 3000)) * (math.Rand(0.5, 1) * scale))
	   	particle:SetAirResistance(scale * 100 * scale)

	    end
	end
    end

    for i = 1, 10 do
	local lifetime = math.Rand(4, 8)
	
	local angle = Angle(270, 0, 0)
	


	if ang then
	    angle = ang + Angle(0, 0, 0)
	end



	angle:RotateAroundAxis(angle:Right(), math.Rand(-30, 30))
	angle:RotateAroundAxis(angle:Up(), math.Rand(-30, 30))
	angle:RotateAroundAxis(angle:Forward(), math.Rand(-30, 30))

	local spikescale = math.Rand(2, 4)
	for i = 1, 5 do
	    local angle2 = angle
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

		angle2:RotateAroundAxis(angle2:Up(), math.Rand(-5, 5))
		angle2:RotateAroundAxis(angle2:Right(), math.Rand(-5, 5))
		angle2:RotateAroundAxis(angle2:Forward(), math.Rand(-5, 5))

	    	local vector = angle2:Forward()

	    	particle:SetVelocity((vector * (scale * 5000)) * (math.Rand(0.5, 1)) * scale)
	   	particle:SetAirResistance(scale * 250 * scale)

	    end
	end
    end
    for i = 1, 40 do
	local particle = emitter:Add("particle/particle_noisesphere", pos)
	if particle then
	    particle:SetDieTime(math.Rand(5, 10))
	    particle:SetStartAlpha(255)
	    particle:SetEndAlpha(0)
	    particle:SetStartSize(scale * 500)
	    particle:SetEndSize(scale * 500)
	    particle:SetCollide(true)
	    particle:SetCollideCallback(function()
		particle:SetDieTime(particle:GetLifeTime() + 1)
	    end)

	    particle:SetGravity(Vector(0, 0, scale * -600))
	    local color = math.Rand(20, 100)

	    particle:SetColor(color, color, color)

	    local angle = Angle(math.Rand(-180, 180), math.Rand(-180, 180), math.Rand(-180, 180))
	    local vector = angle:Forward() * math.Rand(-1, 1)

	    particle:SetVelocity(vector * (scale * 1000))
	    particle:SetAirResistance(scale * 50)

	end
    end
    emitter:Finish()
end

function EFFECT:Think()
    return CurTime() < self.time
end

function EFFECT:Render()
end