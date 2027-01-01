AddCSLuaFile()
local randsound = math.random(1, 4)
SWEP.canfire = 1

-- spawnmenu
SWEP.Spawnable = true
SWEP.PrintName = "Bomb Vest"
SWEP.Purpose = "Secondary attack will arm or disarm the bomb.\n\nYou can only holster the bomb when it is disarmed."
SWEP.Base = "weapon_base"
SWEP.Category = "my guns - Explosives"

if SERVER then
    util.AddNetworkString("DoParticleNet")
end
local function ParticlePlayNet(particle, pos, scale, angle)
    if SERVER then
    	
    
    
	net.Start("DoParticleNet")
	if isstring(particle) then
	    net.WriteString(particle)
	end
	if isvector(pos) then
	    net.WriteVector(pos)
	end
	if isnumber(scale) then
	    net.WriteFloat(scale)
	end
	if isangle(angle) then
	    net.WriteAngle(angle)
	end
	net.Broadcast()
    end
end

if CLIENT then
    net.Receive("DoParticleNet", function()
	local particle = net.ReadString()
	local pos = net.ReadVector()
	local scale = net.ReadFloat()
	local angle = net.ReadAngle()
	local data = EffectData()

	data:SetOrigin(pos)
	data:SetScale(scale)
	data:SetAngles(angle)

	util.Effect(particle, data)
    end)
end

local function ClosestSurface(pos, rad, mask, filter)
    local directions = {

	[1] = Vector(1, 0, 0):GetNormalized(),
	[2] = Vector(0, 1, 0):GetNormalized(),
	[3] = Vector(0, 0, 1):GetNormalized(),

	[4] = Vector(-1, 0, 0):GetNormalized(),
	[5] = Vector(0, -1, 0):GetNormalized(),
	[6] = Vector(0, 0, -1):GetNormalized(),

	[7] = Vector(1, 1, 1):GetNormalized(),
	[8] = Vector(0, 1, 1):GetNormalized(),
	[9] = Vector(1, 0, 1):GetNormalized(),
	[10] = Vector(1, 1, 0):GetNormalized(),

	[11] = Vector(-1, -1, -1):GetNormalized(),
	[12] = Vector(0, -1, -1):GetNormalized(),
	[13] = Vector(-1, 0, -1):GetNormalized(),
	[14] = Vector(-1, -1, 0):GetNormalized(),

	[15] = Vector(1, -1, 0):GetNormalized(),
	[16] = Vector(-1, 1, 0):GetNormalized(),

	[17] = Vector(0, 1, -1):GetNormalized(),
	[18] = Vector(0, -1, 1):GetNormalized(),

	[19] = Vector(1, 1, -1):GetNormalized(),
	[20] = Vector(1, -1, 1):GetNormalized(),
	[21] = Vector(-1, 1, 1):GetNormalized(),

	[22] = Vector(1, 0, -1):GetNormalized(),
	[23] = Vector(-1, 0, 1):GetNormalized()

    }
    local traces = {}
    local tracefractions = {}
    for i = 1, 14 do
	local tracepara = {}
	if isnumber(mask) then
	    tracepara.mask = mask
	end
	tracepara.start = pos
        tracepara.endpos = pos + (directions[i] * rad)
	tracepara.filter = filter
	local trace = util.TraceLine(tracepara)
	table.insert(traces, trace)
	table.insert(tracefractions, 1 - trace.Fraction)
    end
    local winner = table.GetWinningKey(tracefractions)
    return traces[winner]
end

local function GetBoxVolume(minsize, maxsize)
    local boundsX = maxsize.x - minsize.x
    local boundsY = maxsize.y - minsize.y
    local boundsZ = maxsize.z - minsize.z
    return boundsX * boundsY * boundsZ
end

-- viewmodel
SWEP.ViewModel = "models/weapons/c_slam.mdl"
SWEP.WorldModel = "models/weapons/w_slam.mdl"
SWEP.UseHands = true
SWEP.ViewModelFov = 50
-- slots

SWEP.SlotPos = 1
SWEP.Slot = 4

-- stats
SWEP.AccurateCrossHair = true
SWEP.Primary.Ammo = "none"
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false

-- secondary

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

-- function stuff

-- anim
function SWEP:Initialize()
    self:SetHoldType("grenade")
    self.armed = 0
end
-- shoot
function SWEP:Explode()
    if CLIENT then return end
    local plr = self:GetOwner()
    self:SetNextPrimaryFire(CurTime() + 1)
    if self.canfire == 0 then return end
    if !IsValid(plr) or !plr:Alive() then return end
    local function selfdmg(attacker, tr, dmginfo)
        local victim = tr.Entity
        if self ~= nil and IsValid(self) then
    	    local dist = tr.HitPos:Distance(self:WorldSpaceCenter())
	    local damage = 1000 / math.Clamp(dist * 0.0025, 1, math.huge)
	    dmginfo:SetDamage(damage)
        end
    	if !victim:IsNPC() and !victim:IsNextBot() and !victim:IsPlayer() and !victim:IsRagdoll() then
	    dmginfo:SetDamage(5)
    	end
    end
    for i = 1, 2500 do
    	local bullet = {}
	local tracepara = {}
	local bulletdir = Angle(math.Rand(0, 360), math.Rand(0, 360), math.Rand(0, 360)):Forward()
	bullet.Damage = 1000
	if IsValid(plr) then
	    bullet.Attacker = plr
	else
	    bullet.Attacker = nil
	end
	bullet.Inflictor = self
	bullet.Num = 1
	bullet.Force = 1
	bullet.HullSize = 90
	bullet.Tracer = 0
	bullet.Dir = bulletdir
	bullet.Src = plr:WorldSpaceCenter()
	bullet.Callback = selfdmg
	self:FireBullets(bullet)
    end
    local function debris(pos)
	for i = 1, math.random(40, 60) do
	    local debrisoffset = Vector(math.Rand(-50, 50), math.Rand(-50, 50), math.Rand(-50, 50))
	    local debris = ents.Create("prop_physics")
	    debris:SetPos(pos + debrisoffset)
	    local rand = math.random(1, 3)
	    if rand == 1 then
		debris:SetModel("models/props_debris/concrete_chunk03a.mdl")
	    end
	    if rand == 2 then
		debris:SetModel("models/props_debris/concrete_chunk04a.mdl")
	    end
	    if rand == 3 then
		debris:SetModel("models/props_debris/concrete_chunk05g.mdl")
	    end
	    debris:Spawn()


	    local debriswoosh = debris:GetPhysicsObject()
	    if IsValid(debriswoosh) then
		debriswoosh:Wake()
		debriswoosh:SetMaterial("Rock")

		local debrisspin = Vector(math.random(-1000, 1000), math.random(-1000, 1000), math.random(-1000, 1000))
		debriswoosh:AddAngleVelocity(debrisspin)
		debriswoosh:ApplyForceCenter((pos - debris:GetPos()):Angle():Forward() * (5000 * -1))

	    end

	    timer.Simple(math.Rand(5, 15), function()
		if IsValid(debris) then
		    debris:Remove()
		end
	    end)

	    if !self:GetOwner():VisibleVec(debris:GetPos()) then
		debris:Remove()
	    end
	end
    end

    local function tracefilter(ent)
	if IsValid(ent) then 
	    if ent ~= plr and GetBoxVolume(ent:GetCollisionBounds()) > 1000000 then
		return true
	    else
		return false
	    end
	else
	    return true
	end
    end

    local trace = ClosestSurface(plr:WorldSpaceCenter(), 1000, MASK_SOLID, tracefilter)

    if trace.Hit then
	ParticlePlayNet("boomdust2", trace.HitPos, 1, trace.HitNormal:Angle())
	debris(trace.HitPos)
    end
    local tracepara = {}

    ParticlePlayNet("boomspikes", self:GetOwner():GetPos(), 1)

    ParticlePlayNet("boom", self:GetOwner():GetPos(), 1)

    ParticlePlayNet("boomsparks", self:GetOwner():GetPos(), 1)

    local postracepara = {}
    postracepara.start = plr:WorldSpaceCenter()
    postracepara.endpos = plr:GetPos() + Vector(0, 0, 510)
    postracepara.mask = MASK_SOLID
    postracepara.filter = plr
    local postrace = util.TraceLine(postracepara)
    for i = 1, 100 do

        local angle = Angle(0, math.Rand(0, 360), 0)

        local vector = angle:Forward() * math.Rand(100, 3000) + plr:GetPos()

        local tracepara = {}
        tracepara.start = Vector(vector.x, vector.y, postrace.HitPos.z - 10)
        tracepara.endpos = vector + Vector(0, 0, -500)
        tracepara.mask = MASK_SOLID
        local trace = util.TraceLine(tracepara)

        local surfpos = trace.HitPos
        if trace.Hit then
            ParticlePlayNet("boomdust", surfpos, 1)
        end
    end

    local randompicker = math.random(1, 4)
    if randompicker == 1 and IsFirstTimePredicted() then
	self:EmitSound("ambient/explosions/explode_2.wav", 120, math.Rand(66, 133), 1, CHAN_AUTO)
    end
    if randompicker == 2 and IsFirstTimePredicted() then
	self:EmitSound("ambient/explosions/explode_3.wav", 120, math.Rand(66, 133), 1, CHAN_AUTO)
    end
    if randompicker == 3 and IsFirstTimePredicted() then
	self:EmitSound("ambient/explosions/explode_1.wav", 120, math.Rand(66, 133), 1, CHAN_AUTO)
    end
    if randompicker == 4 and IsFirstTimePredicted() then
	self:EmitSound("ambient/explosions/explode_5.wav", 120, math.Rand(66, 133), 1, CHAN_AUTO)
    end
    if IsFirstTimePredicted() then
    	self:EmitSound("phx/explode00.wav", 140, math.Rand(50, 75), 1, CHAN_AUTO)
    end
    local boom = ents.Create("env_explosion")
    if IsValid(plr) then
	boom:SetOwner(plr)
    end
    boom:SetPos(plr:GetShootPos())
    boom:SetKeyValue("iMagnitude", 250)
    boom:SetKeyValue("iRadiusOverride", 1500)
    boom:Fire("Explode")

    local propboom = ents.Create("prop_physics")
    propboom:SetModel("models/props_phx/ww2bomb.mdl")
    propboom:SetPos(plr:GetShootPos())
    propboom:SetNoDraw(true)
    propboom:Spawn()
    if IsValid(plr) then
	propboom:SetPhysicsAttacker(plr)
    end
    timer.Simple(0.015, function()
	if IsValid(propboom) then
	    propboom:SetKeyValue("ExplodeDamage", 4500)
	    propboom:SetKeyValue("ExplodeRadius", 650)
	end
    end)
    timer.Simple(0.03, function()
	if IsValid(propboom) then
	    propboom:TakeDamage(1)
	end
    end)

    for _, obj in ipairs(ents.FindInSphere(plr:WorldSpaceCenter(), 5000)) do
	if IsValid(obj) and SERVER then
	    local dist = obj:GetPos():Distance(plr:WorldSpaceCenter())
	    local physobj = obj:GetPhysicsObject()
	    if obj:VisibleVec(plr:WorldSpaceCenter()) then
		
		if IsValid(physobj) and obj:GetMoveType() == MOVETYPE_VPHYSICS then
		    physobj:ApplyForceCenter((plr:WorldSpaceCenter() - obj:GetPos()):Angle():Forward() * (250000 / (dist * 0.2) * -1))
	        end
	        if obj:IsPlayer() then
		    obj:SetVelocity((plr:WorldSpaceCenter() - obj:GetPos()):Angle():Forward() * (25000 / (dist * 0.2) * -1))
	        end
	    end
        end
    end

    for _, obj in ipairs(ents.FindInSphere(plr:WorldSpaceCenter(), 6000)) do
        if IsValid(obj) then
            local dist = obj:GetPos():Distance(plr:WorldSpaceCenter())
            if IsValid(obj) and obj:VisibleVec(plr:WorldSpaceCenter()) then
                local dmg = DamageInfo()
		local dmgv = 0
                if obj:IsNPC() or obj:IsPlayer() or obj:IsNextBot() or obj:IsRagdoll() then
                    dmgv = math.Clamp(1500 / ((dist * 0.02) + 1), 0, math.huge)
		    if dmgv < 10 then
			dmgv = 0
		    end
                else
                    dmgv = math.Clamp(150 / ((dist * 0.02) + 1), 0, math.huge)
		    if dmgv < 10 then
			dmgv = 0
		    end
                end
		dmg:SetDamage(dmgv)
		if IsValid(plr) then
		    dmg:SetAttacker(plr)
		else
		    dmg:SetAttacker(nil)
		end
                dmg:SetInflictor(self)
                dmg:SetDamageType(DMG_BULLET)
                dmg:SetDamagePosition(obj:WorldSpaceCenter())
                obj:TakeDamageInfo(dmg)
            end
        end
    end
    for _, obj in ipairs(ents.FindInSphere(plr:WorldSpaceCenter(), 2500)) do
        if IsValid(obj) then
            local dist = obj:GetPos():Distance(plr:WorldSpaceCenter())
            if IsValid(obj) then
                local dmg = DamageInfo()
		local dmgv = 0
                if obj:IsNPC() or obj:IsPlayer() or obj:IsNextBot() or obj:IsRagdoll() then
                    dmgv = math.Clamp(1750 / ((dist * 0.1) + 1), 0, math.huge)
		    if dist < 1000 then
			dmgv = dmgv * (1000 - dist) / 100
		    end
                else
                    dmgv = math.Clamp(350 / ((dist * 0.1) + 1), 0, math.huge)
                end
		dmg:SetDamage(dmgv)
		if IsValid(plr) then
		    dmg:SetAttacker(plr)
		else
		    dmg:SetAttacker(nil)
		end
                dmg:SetInflictor(self)
                dmg:SetDamageType(DMG_BLAST)
                dmg:SetDamagePosition(obj:WorldSpaceCenter())
		if dmg:GetDamage() > 10 then 
	    	    obj:TakeDamageInfo(dmg)
		end
            end
        end
    end
    if IsValid(self) and IsValid(plr) and SERVER then
	plr:StripWeapon("weapon_vest_bomb")
	if plr:Alive() and !plr:HasGodMode() then
	    plr:Kill()
	end
	local ragdoll = plr:GetRagdollEntity()
	if IsValid(ragdoll) then
	    ragdoll:Remove()
	end
    end
end

function SWEP:PrimaryAttack()
    if self.armed == 1 then
	self:Explode()
    end
end

function SWEP:SecondaryAttack()
    self:EmitSound("buttons/button16.wav", 75, 100, 1, CHAN_WEAPON)
    self:SetNextSecondaryFire(CurTime() + 1.25)
    self:SendWeaponAnim(ACT_SLAM_DETONATOR_DETONATE)
    if self.armed == 0 then
	self:GetOwner():PrintMessage(HUD_PRINTCENTER, "Arming..")
	self.armed = 1
	self:SetNextPrimaryFire(CurTime() + 1)
	timer.Simple(1, function()
	    if IsValid(self) and IsValid(self:GetOwner()) then
		self:GetOwner():PrintMessage(HUD_PRINTCENTER, "Armed!")
	    end
	end)
    else
	self:GetOwner():PrintMessage(HUD_PRINTCENTER, "Disarming..")
	timer.Simple(1, function()
	    if IsValid(self) and IsValid(self:GetOwner()) then
		self:GetOwner():PrintMessage(HUD_PRINTCENTER, "Disarmed!")
		self.armed = 0
	    end
	end)
    end
end

function SWEP:Deploy()
    self.canfire = 1
    self:SendWeaponAnim(ACT_SLAM_DETONATOR_DRAW)
    local function scare()
	if IsValid(self) and IsValid(self:GetOwner()) then
	    sound.EmitHint(SOUND_DANGER, self:GetOwner():GetPos(), 2500, 0.1, self:GetOwner())
	end
    end
    hook.Add("Think", self:GetOwner(), scare)
    return true
end
function SWEP:Holster()
    self.canfire = 0
    hook.Remove("Think", self:GetOwner())
    if self.armed == 0 then
    	return true
    end
end