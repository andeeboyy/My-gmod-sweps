AddCSLuaFile()



function EFFECT:Init(data)
    local tracerstart = data:GetStart()
    local tracerend = data:GetOrigin()
    local speed = data:GetScale()
    local color = data:GetNormal()

    local emitter = ParticleEmitter(tracerstart, false)

    self.time = CurTime() + tracerstart:Distance(tracerend) / speed
    local particle = emitter:Add("effects/spark", tracerstart)
    if particle then

	particle:SetDieTime(tracerstart:Distance(tracerend) / speed)

	particle:SetStartAlpha(255)
	particle:SetEndAlpha(255)

	particle:SetColor(color.x * 255, color.y * 255, color.z * 255)

	particle:SetStartSize(15)
	particle:SetEndSize(15)
	particle:SetStartLength(200)
	particle:SetEndLength(200)

	local angle = (tracerend - tracerstart):Angle()

	particle:SetAngles(angle)

	local vector = angle:Forward() * speed

	particle:SetVelocity(vector)
    end
end

function EFFECT:Think()
    return CurTime() < self.time
end

function EFFECT:Render()
end