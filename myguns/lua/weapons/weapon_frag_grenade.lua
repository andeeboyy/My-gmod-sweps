AddCSLuaFile()
local CanFire = 1
local shot = 0
local holdingattack = 0
local specialpullpin = 0
local primed = 0
local selfent = Entity(1)
local owner = Entity(1)
local canswitch = 1
local primed2 = 0
local timerrunning = 0
-- spawnmenu
local nextReload = 0
SWEP.Spawnable = true
SWEP.PrintName = "M26 Frag Grenade"
SWEP.Purpose = "M26 Hand, Fragmentation, Delay, Grenade\n\nPrimary Attack will pull the pin and release the spoon.\n\nSecondary attack will pull the pin, and release the spoon as you throw the grenade.\n\nPressing primary attack while using secondary attack will release the spoon.\n\nHold reload and release attack to do a short toss.\n\nIf reload is released while holding secondary attack, it puts the pin back in."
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

SWEP.ViewModel = "models/weapons/cstrike/c_eq_fraggrenade.mdl"
SWEP.WorldModel = "models/weapons/w_eq_fraggrenade.mdl"
SWEP.UseHands = true
SWEP.ViewModelFov = 50

-- slots

SWEP.SlotPos = 3
SWEP.Slot = 4

-- stats
SWEP.AccurateCrossHair = true
SWEP.Primary.Ammo = "Grenade"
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
    self:SetHoldType("knife")
end





-- throw grenade
local function throw(time, ent, toss, deathgrenade, plr)
    nextReload = CurTime() + 1.15
    if deathgrenade == false then
	if ent:IsValid() then
    	    if ent:Ammo1() == 0 then
	    	timer.Simple(0.65, function()
		    if ent:IsValid() and SERVER then
	                ent:GetOwner():StripWeapon("weapon_frag_grenade")
		    end
	    	end)
	    end
        end
    end
    canswitch = 0
    if CLIENT then return end
    local prop = ents.Create("prop_physics")
    if !IsValid(prop) then return end
    if deathgrenade == false and IsValid(ent) then
    	ent:SetNextPrimaryFire(CurTime() + 1)
    end
    local delay = 0.5

    local function grenade()
	if CanFire == 0 then return end
	if deathgrenade == false then
	    ent:EmitSound("weapons/slam/throw.wav", 100, 133, 1, CHAN_WEAPON)
	    ent:TakePrimaryAmmo(1)
	end
    	prop:SetModel("models/weapons/w_eq_fraggrenade.mdl")
	if toss == true and deathgrenade == false then
	    local offsetshootpos = Vector(0, 0, -20)
	    prop:SetPos(owner:GetShootPos() + offsetshootpos)
	else
	    prop:SetPos(owner:GetShootPos())
	end
    	prop:SetAngles(ent:GetOwner():GetAimVector():Angle())
	prop:SetCollisionGroup(COLLISION_GROUP_PASSABLE_DOOR)
	timer.Simple(0.05, function()
	    if IsValid(prop) then
		prop:SetCollisionGroup(COLLISION_GROUP_NONE)
	    end
	end)
   
    	timer.Simple(time, function()
	    if IsValid(prop) then
	    	prop:Remove()
	    end
    	end)
	local function scare()
	    if IsValid(prop) then
		sound.EmitHint(SOUND_DANGER, prop:GetPos(), 750, 0.1, prop)
	    end
	end
	hook.Add("Think", prop, scare)
	
    	prop:Spawn()
    	local woosh = prop:GetPhysicsObject()
	if deathgrenade == true then
    	    if IsValid(woosh) then
	    	woosh:Wake()
	    	woosh:SetMaterial("Grenade")
	    	woosh:SetVelocity(ent:GetOwner():GetVelocity())
	    end
	end
    end
    if deathgrenade == false then
	timer.Simple(delay, function()
	    grenade()
	end)
    else
	if primed2 == 1 and specialpullpin == 0 then
    	    local extrasound = ents.Create("base_gmodentity")
    
    	    extrasound:Spawn()
   	    extrasound:SetPos(ent:GetPos())
    	    extrasound:EmitSound("weapons/smg1/switch_single.wav", 100, 90, 1, CHAN_WEAPON)
      	    extrasound:Remove()
	end
	grenade()
    end
    timer.Simple(1, function()
	canswitch = 1
    end)
    prop:CallOnRemove("Explode", function(ent)
	local function propdmg(attacker, tr, dmginfo)
    	    local victim = tr.Entity
    	    if prop ~= nil and IsValid(prop) then
    		local dist = tr.HitPos:Distance(prop:WorldSpaceCenter())
		local damage = 275 / math.Clamp(dist * 0.0025, 1, math.huge)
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
	    bullet.Damage = 275
	    if IsValid(plr) then
	    	bullet.Attacker = plr
	    else
		bullet.Attacker = prop
	    end
	    bullet.Inflictor = prop
	    bullet.Num = 1
	    bullet.Force = 1
	    bullet.HullSize = 25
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

	ParticlePlayNet("boom", prop:GetPos(), 0.5)

	local tracepara = {}
	tracepara.mask = MASK_SOLID
	tracepara.start = prop:WorldSpaceCenter()
        tracepara.endpos = prop:WorldSpaceCenter() + Vector(0, 0, -250)
	tracepara.filter = prop
	local trace = util.TraceLine(tracepara)

	if trace.Hit then
	    ParticlePlayNet("boomdust2", trace.HitPos, 0.5)
	end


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
	    	ParticlePlayNet("boomdust", surfpos, 1)
	    end
    	end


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
	    	propboom:SetKeyValue("ExplodeDamage", 350)
	    	propboom:SetKeyValue("ExplodeRadius", 300)
	    end
	end)
	timer.Simple(0.03, function()
	    if IsValid(propboom) then
		propboom:TakeDamage(1)
	    end
	end)
	local boom = ents.Create("env_explosion")
	if IsValid(plr) then
	    boom:SetOwner(plr)
	end
	boom:SetPos(prop:GetPos())
	boom:SetKeyValue("iMagnitude", 75)
	boom:SetKeyValue("iRadiusOverride", 1000)
	boom:SetKeyValue("DamageForce", 0)
	boom:Fire("Explode")
	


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





    timer.Simple(delay, function()
	if deathgrenade == true then return end
    	local woosh = prop:GetPhysicsObject()
    	if IsValid(woosh) then
	    woosh:Wake()
	    woosh:SetMaterial("Grenade")

	    local throwVelocity = Vector(0, 0, 0)
            local playerVelocity = Vector(0, 0, 0)
	    local spin = Vector(0, 0, 0)
	    if toss == true and deathgrenade == false then
		local forward = ent:GetOwner():GetAimVector() * 500
		local up = ent:GetOwner():EyeAngles():Up() * 200
	        throwVelocity = Vector((forward.x + up.x), (forward.y + up.y), (forward.z + up.z))
                playerVelocity = ent:GetOwner():GetVelocity()
	        spin = Vector(math.Rand(500, 1000), math.Rand(-150, 150), 0)
	    else
		if deathgrenade == true then
		    throwVelocity = Vector(0, 0, 0)
		else
	    	    throwVelocity = ent:GetOwner():GetAimVector() * 1000
		end
            	playerVelocity = ent:GetOwner():GetVelocity()
	    	spin = Vector(math.Rand(-500, 500), math.Rand(-300, 300), 0)
	    end
	    woosh:SetVelocity(throwVelocity + playerVelocity)
            woosh:AddAngleVelocity(spin)
    	end
    end)
    if deathgrenade == false then
        ent:SendWeaponAnim(ACT_VM_THROW)
    	ent:GetOwner():SetAnimation(PLAYER_ATTACK1)
    	ent:SetHoldType("knife")
    end
    primed = 0
end
local threw = 0
local fusetime = 0
local starttime = CurTime()
local threw2 = 0
function SWEP:PrimaryAttack()
    if (self:Clip1() < 1) or shot == 1 then return end
    primed = 1
    self:SendWeaponAnim(ACT_VM_PULLPIN)
    self:SetHoldType("grenade")
    if shot == 0 then
	timer.Simple(1.25, function()	
	    if IsValid(self) then
	        self:EmitSound("weapons/smg1/switch_single.wav", 100, 90, 1, CHAN_WEAPON)
	    end
	end)
	threw = 0
	fusetime = 0
    	starttime = CurTime()
	timerrunning = timerrunning + 1
	timer.Simple(5.25, function()
	    timerrunning = timerrunning - 1
	    if threw == 0 and timerrunning < 1 then
		primed = 0
		throw(1, self, false, false)
	    end
	end)
    end
    shot = 1
end

function SWEP:SecondaryAttack()
    if (self:Clip1() < 1) or shot == 1 then return end
    primed2 = 1
    self:SendWeaponAnim(ACT_VM_PULLPIN)
    self:SetHoldType("grenade")
    starttime = CurTime()
    if shot == 0 then
	threw2 = 0
    end
    shot = 1
end

function SWEP:Think()
    if primed == 1 then
    	if !self:GetOwner():KeyDown(IN_ATTACK) then
	    if CurTime() - starttime > 1.65 then
	    	threw = 1
            	local timeheld = CurTime() - starttime
	    	fusetime = (5 - timeheld) + 1.25
		if self:GetOwner():KeyDown(IN_RELOAD) then
		    throw(fusetime, self, true, false)
		else
    	    	    throw(fusetime, self, false, false)
		end
	    	primed = 0
	    end
    	end
    end
    if primed2 == 1 then
    	if !self:GetOwner():KeyDown(IN_ATTACK2) then
	    if CurTime() - starttime > 1 or specialpullpin == 1 then
	    	threw2 = 1
		if specialpullpin == 0 then
		    if self:GetOwner():KeyDown(IN_RELOAD) then
    	    	        throw(5, self, true, false, self:GetOwner())
		    else
			throw(5, self, false, false, self:GetOwner())
		    end
		    timer.Simple(0.65, function()
		    	if IsValid(self) and specialpullpin == 0 and CanFire == 1 and threw2 == 1 then
			    self:EmitSound("weapons/smg1/switch_single.wav", 100, 90, 1, CHAN_WEAPON)
		    	end
		    end)
		else
		    local timeheld = CurTime() - starttime
		    fusetime = 5 - timeheld
		    if self:GetOwner():KeyDown(IN_RELOAD) then
		        throw(fusetime, self, true, false, self:GetOwner())
		    else
			throw(fusetime, self, false, false, self:GetOwner())
		    end
		end
	    	primed2 = 0
	    end
    	end
	if self:GetOwner():KeyReleased(IN_RELOAD) then
	    if CurTime() - starttime > 1 and specialpullpin == 0 then
		self:SendWeaponAnim(ACT_VM_DRAW)
		self:SetHoldType("knife")
		specialpullpin = 0
        	shot = 0
    		holdingattack = 0
    		primed2 = 0
		self:EmitSound("weapons/pistol/pistol_empty.wav", 100, 100, 1, CHAN_WEAPON)
	    end
	end
    end
    if self:GetOwner():KeyDown(IN_ATTACK2) and (self:Clip1() > 0) then
	if self:GetOwner():KeyPressed(IN_ATTACK) and specialpullpin == 0 and CurTime() - starttime > 1.5 then
	    starttime = CurTime()
	    self:EmitSound("weapons/smg1/switch_single.wav", 100, 90, 1, CHAN_WEAPON)
	    specialpullpin = 1
	    timerrunning = timerrunning + 1
	    timer.Simple(4, function()
	    	timerrunning = timerrunning - 1
	    	if threw2 == 0 and timerrunning < 1 and specialpullpin == 1 then
		    primed2 = 0
		    throw(1, self, false, false)
	    	end
	    end)
	end
    end
end
-- reload
function SWEP:Reload()
    if primed == 1 and threw == 0 or primed2 == 1 and threw2 == 0 then return end
    specialpullpin = 0
    holdingattack = 0
    shot = 0
    self:GetOwner():DrawViewModel(true, 0)
    if (nextReload > CurTime()) then return end
    self:DefaultReload(ACT_VM_DRAW)
    primed = 0
    primed2 = 0
end

function SWEP:Deploy()
    selfent = self
    owner = self:GetOwner()
    hook.Add("DoPlayerDeath", self, function(weapon, plr, attacker, dmg)
	if plr == self:GetOwner() then
	    if primed2 == 1 then
	    	if specialpullpin == 1 then
		    local timeheld = CurTime() - starttime
	    	    fusetime = (5 - timeheld)
		    throw(fusetime, self, false, true)
	    	else
		    throw(5, self, false, true)
	    	end
	    end
	    if primed == 1 then
	    	local timeheld = CurTime() - starttime
	    	fusetime = (5 - timeheld) + 1.25
	    	throw(fusetime, self, false, true)
	    end
	    specialpullpin = 0
            shot = 0
    	    holdingattack = 0
    	    primed2 = 0
	    CanFire = 0
	    hook.Remove("DoPlayerDeath", self)
    	end
    end)
    canswitch = 1
    if self:Clip1() < 1 then
	self:DefaultReload(ACT_VM_DRAW)
	self:SetNextPrimaryFire(nextReload + 1)
    end
    CanFire = 1
    self:SetHoldType("knife")
    return true
end

function SWEP:Holster()
    local id = "ownerdies" .. selfent:EntIndex()
    if primed == 1 or specialpullpin == 1 or canswitch == 0 then
	return false
    else
	hook.Remove("DoPlayerDeath", self)
	specialpullpin = 0
        shot = 0
    	holdingattack = 0
    	primed2 = 0
	CanFire = 0
        return true
    end
end