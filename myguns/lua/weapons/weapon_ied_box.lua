AddCSLuaFile()
SWEP.CanFire = 1
-- spawnmenu
SWEP.nextReload = 0
SWEP.Spawnable = true
SWEP.PrintName = "IED"
SWEP.Purpose = "IED in a box. \nSecondary Fire to detonate it. \nHold sprint key to throw farther."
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

SWEP.ViewModel = "models/props_junk/cardboard_box004a.mdl"
SWEP.WorldModel = "models/props_junk/cardboard_box004a.mdl"
SWEP.UseHands = true
SWEP.ViewModelFov = 50

-- slots

SWEP.SlotPos = 3
SWEP.Slot = 4

-- stats
SWEP.AccurateCrossHair = true
SWEP.Primary.Ammo = "slam"
SWEP.Primary.ClipSize = 1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.Automatic = false

-- secondary

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = true
SWEP.Secondary.Ammo        = "none"

-- function stuff

-- anim
function SWEP:Initialize()
    self:SetHoldType("slam")
end



local function propdmg(attacker, tr, dmginfo)
    local victim = tr.Entity
    if !victim:IsNPC() and !victim:IsNextBot() and !victim:IsPlayer() then
	dmginfo:SetDamage(5)
    end
end


-- throw grenade
function SWEP:PrimaryAttack()
    if CLIENT then return end
    local plr = self:GetOwner()

    local bombname = "boxbomb" .. self:EntIndex()
    self.nextReload = CurTime() + 2
    if (self:Clip1() < 1) then return end
    self:SetNextSecondaryFire(CurTime() + 1)
    local prop = ents.Create("prop_physics_override")
    if !IsValid(prop) then return end
    prop:SetKeyValue("ExplodeDamage", "3500")
    prop:SetKeyValue("ExplodeRadius", "500")
    prop:SetKeyValue("health", "25")
    prop:SetKeyValue("physdamagescale", "0.5")
    prop:SetKeyValue("massScale", "7")
    prop:SetName(bombname)
    prop:SetPhysicsAttacker(plr, 10000)
    self:SetNextPrimaryFire(CurTime() + 1)
    self:GetOwner():DrawViewModel(false, 0)
    self:SetHoldType("normal")
    if SERVER then
    	self:GetOwner():DrawWorldModel(false)
    end
    if self.CanFire == 0 then return end

    if SERVER then
    	local extrasound = ents.Create("base_gmodentity")
    	extrasound:Spawn()
	extrasound:SetNoDraw(true)
	extrasound:SetPos(self:WorldSpaceCenter())
	extrasound:SetParent(self)
	if IsFirstTimePredicted() then
	    extrasound:EmitSound("buttons/button14.wav", 70, 50, 1, CHAN_WEAPON)
	end
	timer.Simple(SoundDuration("buttons/button14.wav") + 0.1, function()
	    if IsValid(extrasound) then
    	    	extrasound:Remove()
	    end
	end)
    end

    self:TakePrimaryAmmo(1)
    prop:SetModel("models/props_junk/cardboard_box004a.mdl")
    prop:SetPos(self:GetOwner():GetShootPos())
    prop:SetAngles(self:GetOwner():GetAimVector():Angle())
    prop:SetCollisionGroup(COLLISION_GROUP_PASSABLE_DOOR)
    timer.Simple(0.25, function()
	if IsValid(prop) then
	    prop:SetCollisionGroup(COLLISION_GROUP_NONE)
	end
    end)

    local function scare()
	if IsValid(prop) then
	    sound.EmitHint(SOUND_DANGER, prop:GetPos(), 2500, 0.1, prop)
	end
    end

    hook.Add("Think", prop, scare)

    prop:Spawn()
    prop:SetPhysicsAttacker(plr)
    prop:CallOnRemove("Explode", function(ent)
	if CLIENT then return end
	local function propdmg(attacker, tr, dmginfo)
    	    local victim = tr.Entity
    	    if prop ~= nil and IsValid(prop) then
    		local dist = tr.HitPos:Distance(prop:WorldSpaceCenter())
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
	    	bullet.Attacker = prop
	    else
		bullet.Attacker = plr
	    end
	    bullet.Inflictor = prop
	    bullet.Num = 1
	    bullet.Force = 1
	    bullet.HullSize = 75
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

	local trace = ClosestSurface(prop:WorldSpaceCenter(), 1000, MASK_SOLID, tracefilter)

	if trace.Hit then
	    ParticlePlayNet("boomdust2", trace.HitPos, 1, trace.HitNormal:Angle())
	    debris(trace.HitPos)
	end

	local tracepara = {}

	ParticlePlayNet("boom", prop:GetPos(), 1)
	ParticlePlayNet("boomspikes", prop:GetPos(), 1)
	ParticlePlayNet("boomsparks", prop:GetPos(), 1)

	local postracepara = {}
	postracepara.start = prop:WorldSpaceCenter()
        postracepara.endpos = prop:GetPos() + Vector(0, 0, 510)
	postracepara.mask = MASK_NPCSOLID_BRUSHONLY
	postracepara.filter = prop
	local postrace = util.TraceLine(postracepara)
    	for i = 1, 100 do

	    local angle = Angle(0, math.Rand(0, 360), 0)

	    local vector = angle:Forward() * math.Rand(500, 2500) + prop:GetPos()

	    tracepara.start = Vector(vector.x, vector.y, postrace.HitPos.z - 10)
            tracepara.endpos = vector + Vector(0, 0, -500)
	    
	    trace = util.TraceLine(tracepara)

	    local surfpos = trace.HitPos
	    if trace.Hit then
	    	ParticlePlayNet("boomdust", surfpos, 1)
	    end
    	end

	local rand = math.random(1, 4)
	if rand == 1 then
	    prop:EmitSound("ambient/explosions/explode_2.wav", 120, math.Rand(66, 133), 1, CHAN_AUTO)
	end
	if rand == 2 then
	    prop:EmitSound("ambient/explosions/explode_3.wav", 120, math.Rand(66, 133), 1, CHAN_AUTO)
	end
	if rand == 3 then
	    prop:EmitSound("ambient/explosions/explode_1.wav", 120, math.Rand(66, 133), 1, CHAN_AUTO)
	end
	if rand == 4 then
	    prop:EmitSound("ambient/explosions/explode_5.wav", 120, math.Rand(66, 133), 1, CHAN_AUTO)
	end

    	local extrasound = ents.Create("base_gmodentity")
    	extrasound:Spawn()
    	extrasound:SetPos(prop:GetPos())
    	extrasound:EmitSound("phx/explode00.wav", 140, math.Rand(50, 75), 1, CHAN_AUTO)
    	extrasound:Remove()

	
	local boom = ents.Create("env_explosion")
	if IsValid(plr) then
	    boom:SetOwner(plr)
	end
	boom:SetPos(prop:GetPos())
	boom:SetKeyValue("iMagnitude", 250)
	boom:SetKeyValue("iRadiusOverride", 1250)
	boom:SetKeyValue("DamageForce", 0)
	boom:Fire("Explode")

	boom:EmitSound("ambient/explosions/exp2.wav", 150, 100, 1, CHAN_AUTO)

    	local extrasound2 = ents.Create("base_gmodentity")
    	extrasound2:Spawn()
    	extrasound2:SetPos(prop:GetPos())
    	extrasound2:EmitSound("ambient/explosions/explode_4.wav", 150, 75, 1, CHAN_AUTO)
    	extrasound2:Remove()

	for _, obj in ipairs(ents.FindInSphere(prop:GetPos(), 5000)) do
	    if IsValid(obj) and SERVER then
	    	local dist = obj:GetPos():Distance(prop:GetPos())
	    	local physobj = obj:GetPhysicsObject()
		if obj:VisibleVec(prop:GetPos()) then
		
		    if IsValid(physobj) and obj:GetMoveType() == MOVETYPE_VPHYSICS then
		    	physobj:ApplyForceCenter((prop:GetPos() - obj:GetPos()):Angle():Forward() * (250000 / (dist * 0.1) * -1))
		    end
		    if obj:IsPlayer() then
			obj:SetVelocity((prop:GetPos() - obj:GetPos()):Angle():Forward() * (25000 / (dist * 0.1) * -1))
		    end
		end
	    end
	end

	for _, obj in ipairs(ents.FindInSphere(prop:GetPos(), 5000)) do
	    if IsValid(obj) then
	    	local dist = obj:GetPos():Distance(prop:GetPos())
		if IsValid(obj) and obj:VisibleVec(prop:WorldSpaceCenter()) then
	    	    local dmg = DamageInfo()
		    local dmgv = 0
		    if obj:IsNPC() or obj:IsPlayer() or obj:IsNextBot() or obj:IsRagdoll() then
	    	    	dmgv = math.Clamp(1000 / ((dist * 0.02) + 1), 0, math.huge)
			if dmgv < 10 then
			    dmgv = 0
			end
		    else
			dmgv = math.Clamp(150 / ((dist * 0.025) + 1), 0, math.huge)
			if dmgv < 10 then
			    dmgv = 0
			end
		    end
		    dmg:SetDamage(dmgv)
	    	    dmg:SetInflictor(prop)
		    if IsValid(plr) then
			dmg:SetAttacker(plr)
		    else
			dmg:SetAttacker(prop)
		    end
	    	    dmg:SetDamageType(DMG_BULLET)
		    dmg:SetDamagePosition(obj:WorldSpaceCenter())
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
	    	    	dmgv = math.Clamp(1750 / ((dist * 0.1) + 1), 0, math.huge)
			if dist < 1000 then
			    dmgv = dmgv * (1000 - dist) / 100
			end
		    else
			dmgv = math.Clamp(350 / ((dist * 0.1) + 1), 0, math.huge)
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
	local throwVelocity = self:GetOwner():GetAimVector() * 250
	if self:GetOwner():IsSprinting() then
	    throwVelocity = self:GetOwner():GetAimVector() * 750
	end
        local playerVelocity = self:GetOwner():GetVelocity()
        woosh:SetVelocity(throwVelocity + playerVelocity)
	local spin = Vector(math.Rand(-150, 150), math.Rand(-200, 200), 0)
        woosh:AddAngleVelocity(spin)
    end
    self:SendWeaponAnim(ACT_VM_THROW)
    self:GetOwner():SetAnimation(PLAYER_ATTACK1)
end


function SWEP:SecondaryAttack()
    local bombname = "boxbomb" .. self:EntIndex()
    self:SetNextSecondaryFire(CurTime() + 1)
    self:EmitSound("buttons/blip1.wav", 40, 100, 1, CHAN_AUTO)
    for _, bombdet in ipairs(ents.FindByName(bombname)) do
	bombdet:EmitSound("buttons/blip1.wav", 40, 100, 1, CHAN_AUTO)
	timer.Simple(0.25, function()
	    if IsValid(bombdet) then
	    	bombdet:TakeDamage(100)
	    end
	end)
    end
    timer.Simple(1, function()
    	if IsValid(self) and self:Ammo1() + self:Clip1() < 1 and SERVER then
	    self:GetOwner():StripWeapon("weapon_ied_box")
    	end
    end)

end
-- reload
function SWEP:Reload()
    if (self.nextReload > CurTime()) or !self:HasAmmo() then return end
    self:SetHoldType("slam")
    self:GetOwner():DrawViewModel(true, 0)
    self:SetHoldType("slam")
    if SERVER then
     	self:GetOwner():DrawWorldModel(true)
    end
    self:DefaultReload(ACT_VM_DRAW)
    self:SetNextPrimaryFire(CurTime() + 1)
    self:SetNextSecondaryFire(CurTime() + 1.3)
end

function SWEP:Deploy()
    
    self:SetNextSecondaryFire(CurTime() + 1.3)
    if self:Clip1() < 1 then
	if self:Ammo1() < 1 then
	    self:GetOwner():DrawViewModel(false, 0)
	    return
        end
	if SERVER then
	    self:GetOwner():DrawViewModel(true, 0)
	end
	self:SetHoldType("slam")

	if SERVER then
	    self:GetOwner():DrawWorldModel(true)
	end
	self:DefaultReload(ACT_VM_DRAW)
	if self.nextReload > CurTime() then
   	    self:SetNextPrimaryFire(self.nextReload + 1)
	else
	    self:SetNextPrimaryFire(CurTime() + 1)
	end
	self:SetNextSecondaryFire(CurTime() + 1.3)
    else
	self:SetNextPrimaryFire(CurTime() + 0.5 / GetConVar("sv_defaultdeployspeed"):GetFloat())
    end
    self.CanFire = 1
    return true
end

function SWEP:Holster()
    self.CanFire = 0
    return true
end

function SWEP:GetViewModelPosition(vpos, vang)
    vpos = vpos + vang:Right() * 6 + vang:Up() * -8 + vang:Forward() * 14
    return vpos, vang
end

if CLIENT then
    function SWEP:DrawWorldModel()
        if !IsValid(self.Owner) then self:DrawModel() return end
        
        if !IsValid(self.WMProp) then
            self.WMProp = ClientsideModel(self.WorldModel)
            self.WMProp:SetNoDraw(true)
            self.WMProp:SetParent(self)
        end

        local bone = self.Owner:LookupBone("ValveBiped.Bip01_R_Hand")
        if bone then
            local pos, ang = self.Owner:GetBonePosition(bone)
            pos = pos + ang:Forward() * 1 + ang:Right() * 0 + ang:Up() * -4
            ang:RotateAroundAxis(ang:Forward(), 0)
            ang:RotateAroundAxis(ang:Right(), 0)
            ang:RotateAroundAxis(ang:Up(), 0)
            
            self.WMProp:SetRenderOrigin(pos)
            self.WMProp:SetRenderAngles(ang)
        end
        
        self.WMProp:DrawModel()
    end
end
