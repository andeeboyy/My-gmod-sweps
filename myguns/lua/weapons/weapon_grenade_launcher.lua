AddCSLuaFile()
local nextReload = 0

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
local function ParticlePlayNet(particle, pos, scale)
    if SERVER then
    	
    
    
	net.Start("DoParticleNet")
	net.WriteString(particle)
	net.WriteVector(pos)
	net.WriteFloat(scale)
	net.Broadcast()
    end
end

if CLIENT then
    net.Receive("DoParticleNet", function()
	local particle = net.ReadString()
	local pos = net.ReadVector()
	local scale = net.ReadFloat()
	local data = EffectData()

	data:SetOrigin(pos)
	data:SetScale(scale)

	util.Effect(particle, data)
    end)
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
    nextReload = CurTime() + 1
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
	for i = 1, math.random(30, 60) do
	    local entoffset = Vector(math.Rand(-50, 50), math.Rand(-50, 50), math.Rand(-50, 50))
	    local ent = ents.Create("prop_physics")

	    ent:SetPos(prop:GetPos() + entoffset)

	    local rand = math.random(1, 3)

	    if rand == 1 then
	       ent:SetModel("models/props_debris/concrete_chunk03a.mdl")
	    end
	    if rand == 2 then
	       ent:SetModel("models/props_debris/concrete_chunk04a.mdl")
	    end
	    if rand == 3 then
	       ent:SetModel("models/props_debris/concrete_chunk05g.mdl")
	    end

	    util.SpriteTrail(ent, 0, Color(25, 25, 25), true, 10, 30, 2, 0.004, "materials/sprites/smoke")

	    ent:Spawn()

	    local entwoosh = ent:GetPhysicsObject()
    	    if IsValid(entwoosh) then
	    	entwoosh:Wake()
		entwoosh:SetMaterial("Rock")

	    	local entspin = Vector(math.random(-100, 100), math.random(-100, 100), math.random(-100, 100))
            	entwoosh:AddAngleVelocity(entspin)


	    end

	    timer.Simple(math.Rand(10, 15), function()
		if IsValid(ent) then
		    ent:Remove()
		end
	    end)
	    if !prop:VisibleVec(ent:GetPos()) then
	    	ent:Remove()
	    end
	end
	for i = 1, math.random(25, 50) do
	    local debrisoffset = Vector(math.Rand(-50, 50), math.Rand(-50, 50), math.Rand(0, 50))
	    local debris = ents.Create("prop_physics")
	    debris:SetPos(prop:GetPos() + debrisoffset)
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


	ParticlePlayNet("boomspikes", prop:GetPos(), 0.5)

	local tracepara = {}
	tracepara.mask = MASK_SOLID
	tracepara.start = prop:WorldSpaceCenter()
        tracepara.endpos = prop:WorldSpaceCenter() + Vector(0, 0, -250)
	tracepara.filter = prop
	local trace = util.TraceLine(tracepara)

	if trace.Hit then
	    ParticlePlayNet("boomdust2", trace.HitPos, 0.5)
	end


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
			if dist < 250 then
			    dmgv = dmgv * (250 - dist) / 100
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
	    	    obj:TakeDamageInfo(dmg)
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
    if (nextReload > CurTime()) then return end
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
