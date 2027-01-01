AddCSLuaFile()
SWEP.nextReload = 0

-- spawnmenu
local shoot = 0
SWEP.Spawnable = true
SWEP.PrintName = "Grenade Launcher"
SWEP.Purpose = "\na Grenade Launcher."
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

SWEP.ViewModel = "models/weapons/v_grenade_launcher.mdl"
SWEP.WorldModel = "models/weapons/w_grenade_launcher.mdl"
SWEP.UseHands = false
SWEP.ViewModelFov = 50

-- slots

SWEP.SlotPos = 3
SWEP.Slot = 4

-- stats

SWEP.AccurateCrossHair = true
SWEP.Primary.Ammo = "SMG1_Grenade"
SWEP.Primary.ClipSize = 1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.Automatic = false

-- secondary

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

-- function stuff

-- anim

function SWEP:Initialize()
    self:SetHoldType("ar2")
end


-- shoot
function SWEP:PrimaryAttack()
    if CLIENT then return end
    if ( !self:CanPrimaryAttack() ) then return end
    local plr = self:GetOwner()
    self.nextReload = CurTime() + 1
    local prop = ents.Create("prop_physics_override")
    if !IsValid(prop) then return end
    self:SetNextPrimaryFire(CurTime() + 1)

    if SERVER then
    	local extrasound = ents.Create("base_gmodentity")
    	extrasound:Spawn()
	extrasound:SetNoDraw(true)
	extrasound:SetPos(self:WorldSpaceCenter())
	extrasound:SetParent(self)
	if IsFirstTimePredicted() then
	    extrasound:EmitSound("weapons/mortar/mortar_fire1.wav", 140, 100, 1, CHAN_WEAPON)
	end
	timer.Simple(SoundDuration("weapons/mortar/mortar_fire1.wav") + 0.1, function()
	    if IsValid(extrasound) then
    	    	extrasound:Remove()
	    end
	end)
    end

    self:TakePrimaryAmmo(1)
    prop:SetModel("models/props_junk/garbage_glassbottle003a.mdl")
    prop:SetPos(self:GetOwner():GetShootPos())
    local shootangles = self:GetOwner():EyeAngles()
    
    prop:SetAngles(shootangles + Angle(70, 0, 0))
    prop:SetKeyValue("massScale", "3")
    prop:SetKeyValue("health", "150")
    prop:SetKeyValue("physdamagescale", "10")
    prop:SetKeyValue("ExplodeDamage", "650")
    prop:SetKeyValue("ExplodeRadius", "350")
    prop:SetNoDraw(true)
    prop:SetCollisionGroup(COLLISION_GROUP_PASSABLE_DOOR)
    timer.Simple(0.05, function()
	if IsValid(prop) then
	    prop:SetCollisionGroup(COLLISION_GROUP_NONE)
	end
    end)
   
    local visprop = ents.Create("prop_dynamic")
    visprop:SetModel("models/weapons/ar2_grenade.mdl")
    visprop:SetPos(self:GetOwner():GetShootPos())
    shootangles:RotateAroundAxis(self:GetOwner():EyeAngles():Right(), 20)
    visprop:SetAngles(shootangles)
    visprop:SetKeyValue("modelscale", "3")
    local function scare()
	if IsValid(prop) then
	    for i = 1, 5 do
		local line = prop:GetVelocity():Angle():Forward()
		local scarepos = (line * (i * 250)) + prop:WorldSpaceCenter()
		sound.EmitHint(SOUND_DANGER, scarepos, i * 100, 0.1, prop)
	    end
	end
    end
    hook.Add("Think", prop, scare)
    prop:Spawn()
    visprop:Spawn()
    visprop:SetParent(prop)
    if IsValid(plr) then
	prop:SetPhysicsAttacker(plr)
    end
    prop:CallOnRemove("Explode", function(ent)
	local function propdmg(attacker, tr, dmginfo)
    	    local victim = tr.Entity
    	    if prop ~= nil and IsValid(prop) then
    		local dist = tr.HitPos:Distance(prop:WorldSpaceCenter())
		local damage = 235 / math.Clamp(dist * 0.0025, 1, math.huge)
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
	    bullet.Damage = 235
	    if IsValid(plr) then
		bullet.Attacker = plr
	    else
		bullet.Attacker = prop
	    end
	    bullet.Inflictor = prop
	    bullet.Num = 1
	    bullet.Force = 1
	    bullet.HullSize = 35
	    bullet.Tracer = 0
	    bullet.Dir = bulletdir
	    bullet.Src = prop:WorldSpaceCenter()
	    bullet.Callback = propdmg
	    prop:FireBullets(bullet)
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

	    	if !prop:VisibleVec(debris:GetPos()) then
	    	    debris:Remove()
	    	end
	    end
	end


	local function tracefilter(ent)
	    if IsValid(ent) then 
		if ent ~= prop and GetBoxVolume(ent:GetCollisionBounds()) > 1000000 then
		    return true
		else
		    return false
		end
	    else
		return true
	    end
	end

	local trace = ClosestSurface(prop:WorldSpaceCenter(), 500, MASK_SOLID, tracefilter)
	
	if trace.Hit then
	    ParticlePlayNet("boomdust2", trace.HitPos, 0.5, trace.HitNormal:Angle())
	    debris(trace.HitPos)
	end

	ParticlePlayNet("boomspikes", prop:GetPos(), 0.5)

	ParticlePlayNet("boomsparks", prop:GetPos(), 0.5)

	ParticlePlayNet("boom", prop:GetPos(), 0.5)

	if IsFirstTimePredicted() then
	    prop:EmitSound("ambient/explosions/explode_4.wav", 160, 100, 1, CHAN_AUTO)
	end
	local postracepara = {}
	postracepara.start = prop:WorldSpaceCenter()
        postracepara.endpos = prop:GetPos() + Vector(0, 0, 210)
	postracepara.mask = MASK_SOLID
	postracepara.filter = prop
	local postrace = util.TraceLine(postracepara)
    	for i = 1, 100 do

	    local angle = Angle(0, math.Rand(0, 360), 0)

	    local vector = angle:Forward() * math.Rand(100, 750) + prop:GetPos()

	    local tracepara = {}
	    tracepara.start = Vector(vector.x, vector.y, postrace.HitPos.z - 10)
            tracepara.endpos = vector + Vector(0, 0, -500)
	    tracepara.mask = MASK_SOLID
	    local trace = util.TraceLine(tracepara)

	    local surfpos = trace.HitPos
	    if trace.Hit then
		local dustfx = EffectData()
		dustfx:SetOrigin(surfpos)
	    	ParticlePlayNet("boomdust", surfpos, 1)
	    end
    	end


	local boom = ents.Create("env_explosion")
	if IsValid(plr) then
	    boom:SetOwner(plr)
	end
	boom:SetPos(prop:GetPos())
	boom:SetKeyValue("iMagnitude", 100)
	boom:SetKeyValue("iRadiusOverride", 1000)
	boom:SetKeyValue("DamageForce", 0)
	boom:Fire("Explode")

	local propboom = ents.Create("prop_physics")
	propboom:SetModel("models/props_phx/ww2bomb.mdl")
	propboom:SetPos(prop:GetPos())
	propboom:SetNoDraw(true)
	propboom:Spawn()
	propboom:EmitSound("ambient/explosions/explode_4.wav", 160, 100, 1, CHAN_AUTO)
	if IsValid(plr) then
	    propboom:SetPhysicsAttacker(plr)
	end

	timer.Simple(0.015, function()
	    if IsValid(propboom) then
	    	propboom:SetKeyValue("ExplodeDamage", 1000)
	    	propboom:SetKeyValue("ExplodeRadius", 100)
	    end
	end)
	timer.Simple(0.03, function()
	    if IsValid(propboom) then
		propboom:TakeDamage(1)
	    end
	end)
	for _, obj in ipairs(ents.FindInSphere(prop:GetPos(), 4000)) do
	    if IsValid(obj) then
	    	local dist = obj:GetPos():Distance(prop:GetPos())
		if IsValid(obj) and obj:VisibleVec(prop:WorldSpaceCenter()) then
	    	    local dmg = DamageInfo()
		    local dmgv = 0
		    if obj:IsNPC() or obj:IsPlayer() or obj:IsNextBot() or obj:IsRagdoll() then
	    	    	dmgv = math.Clamp(400 / ((dist * 0.025) + 1), 0, math.huge)
			if dmgv < 10 then
			    dmgv = 0
			end
		    else
			dmgv = math.Clamp(50 / ((dist * 0.025) + 1), 0, math.huge)
			if dmgv < 10 then
			    dmgv = 0
			end
		    end
		    dmg:SetDamage(dmgv)
		    if IsValid(plr) then
		    	dmg:SetAttacker(plr)
		    else
		    	dmg:SetAttacker(prop)
		    end
	    	    dmg:SetInflictor(prop)
		    dmg:SetDamagePosition(obj:WorldSpaceCenter())
	    	    dmg:SetDamageType(DMG_BULLET)
	    	    obj:TakeDamageInfo(dmg)
		end
	    end
	end
	for _, obj in ipairs(ents.FindInSphere(prop:GetPos(), 2500)) do
	    if IsValid(obj) then
	    	local dist = obj:GetPos():Distance(prop:GetPos())
		if IsValid(obj) then
	    	    local dmg = DamageInfo()
		    local dmgv = 0
		    if obj:IsNPC() or obj:IsPlayer() or obj:IsNextBot() or obj:IsRagdoll() then
	    	    	dmgv = math.Clamp(150 / ((dist * 0.1) + 1), 0, math.huge)
			if dist < 350 then
			    dmgv = dmgv * (350 - dist) / 100
			end
			if dmgv < 10 then
			    dmgv = 0
			end
		    else
			dmgv = math.Clamp(75 / ((dist * 0.1) + 1), 0, math.huge)
		    end
		    dmg:SetDamage(dmgv)
	    	    dmg:SetInflictor(prop)
		    if IsValid(plr) then
			dmg:SetAttacker(plr)
		    else
			dmg:SetAttacker(prop)
		    end
	    	    dmg:SetDamageType(DMG_BLAST)
		    dmg:SetDamagePosition(obj:WorldSpaceCenter())
		    if dmg:GetDamage() > 10 then 
	    	    	obj:TakeDamageInfo(dmg)
		    end
		end
	    end
	end
    end)






    local woosh = prop:GetPhysicsObject()
    if IsValid(woosh) then
	woosh:Wake()
	woosh:SetMaterial("Grenade")
	local forward = self:GetOwner():GetAimVector() * 3000
	local up = self:GetOwner():EyeAngles():Up() * 600
	throwVelocity = Vector((forward.x + up.x), (forward.y + up.y), (forward.z + up.z))
        local playerVelocity = self:GetOwner():GetVelocity()
        woosh:SetVelocity(throwVelocity + playerVelocity)
    end
    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    self:GetOwner():SetAnimation(PLAYER_ATTACK1)
end

function SWEP:SecondaryAttack()
    return
end

function SWEP:Reload()
    if (self.nextReload > CurTime()) then return end
    self:DefaultReload(ACT_VM_RELOAD)
    self:GetOwner():SetAnimation(ACT_RELOAD)
    if self:Ammo1() > 0 and self:Clip1() < 1 then
    	self:EmitSound("weapons/smg1/switch_single.wav", 100, 100, 1, CHAN_WEAPON)
    	timer.Simple(0.65, function()
	    if IsValid(self) and IsValid(self:GetOwner()) then
            	if self:GetOwner():GetActiveWeapon() == self and self:GetActivity() == 183 and IsValid(self) and self:Clip1() == 0 then
            	    self:EmitSound("weapons/shotgun/shotgun_reload3.wav", 100, 90, 1, CHAN_WEAPON)
	    	end
	    end
    	end)
    	timer.Simple(1.4, function()
	    if IsValid(self) and IsValid(self:GetOwner()) then
            	if self:GetOwner():GetActiveWeapon() == self and self:GetActivity() == 183 and IsValid(self) and self:Clip1() == 0 then
            	    self:EmitSound("weapons/shotgun/shotgun_reload2.wav", 100, 90, 1, CHAN_WEAPON)
	    	end
	    end
     	end)
    	timer.Simple(2, function()
	    if IsValid(self) and IsValid(self:GetOwner()) then
            	if self:GetOwner():GetActiveWeapon() == self and self:GetActivity() == 183 and IsValid(self) and self:Clip1() == 0 then
            	    self:EmitSound("weapons/smg1/switch_burst.wav", 100, 100, 1, CHAN_WEAPON)
	    	end
	    end
    	end)
    end
end

function SWEP:Deploy()
    self:SetHoldType("ar2")
    return true
end
