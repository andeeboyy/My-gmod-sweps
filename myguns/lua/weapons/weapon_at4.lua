AddCSLuaFile()

SWEP.armed = 0
-- spawnmenu
SWEP.shoot = 0
SWEP.dropped = 0

SWEP.Spawnable = true
SWEP.PrintName = "AT4"
SWEP.Purpose = "M136 AT4 \n Secondary Fire to shoulder the weapon."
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

SWEP.ViewModel = "models/weapons/c_rpg.mdl"
SWEP.WorldModel = "models/weapons/w_rocket_launcher.mdl"
SWEP.UseHands = true
SWEP.ViewModelFov = 50

-- slots

SWEP.SlotPos = 3
SWEP.Slot = 4

-- stats

SWEP.AccurateCrossHair = true
SWEP.Primary.Ammo = "RPG_Round"
SWEP.Primary.ClipSize = 1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.Automatic = false

-- secondary

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

-- function stuff

-- self.shoot
function SWEP:PrimaryAttack()
    if CLIENT then return end
    if self:Clip1() < 1 then
	if self.dropped == 0 then
	    local drop = ents.Create("prop_physics")
	    drop:SetModel("models/weapons/w_rocket_launcher.mdl")
	    drop:SetPos(self:GetOwner():GetShootPos())
	    drop:SetAngles(self:GetOwner():GetAimVector():Angle())
	    drop:SetCollisionGroup(COLLISION_GROUP_PASSABLE_DOOR)
	    timer.Simple(0.05, function()
	    	if IsValid(drop) then
		    drop:SetCollisionGroup(COLLISION_GROUP_NONE)
	    	end
	    end)
	    drop:Spawn()
	    local throw = drop:GetPhysicsObject()
	    if IsValid(throw) then
	    	throw:Wake()
	    	local throwVelocity = self:GetOwner():GetAimVector() * 50
            	local playerVelocity2 = self:GetOwner():GetVelocity()
            	throw:SetVelocity(throwVelocity + playerVelocity2)
	    end
	    if SERVER then
	    	self:GetOwner():DrawWorldModel(false)
		self:GetOwner():SprintEnable()
	    end
	    self:SetHoldType("normal")
	end
	self:GetOwner():DrawViewModel(false, 0)
	self.dropped = 1
	if !self:HasAmmo() then
	    self:GetOwner():StripWeapon("weapon_at4")
	end
    else
	if self.armed == 0 then return end
	local plr = self:GetOwner()
	self:TakePrimaryAmmo(1)
	self:GetOwner():SetAnimation(PLAYER_ATTACK1)
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
        local rocket = ents.Create("prop_dynamic")
        if !IsValid(rocket) then return end
    	rocket:SetModel("models/weapons/w_missile.mdl")
    	rocket:SetPos(self:GetOwner():GetShootPos())
    	rocket:SetAngles(self:GetOwner():GetAimVector():Angle())
	local prop = ents.Create("prop_physics")
    	if SERVER then
    	    local extrasound = ents.Create("base_gmodentity")
    	    extrasound:Spawn()
	    extrasound:SetNoDraw(true)
	    extrasound:SetPos(self:WorldSpaceCenter())
	    extrasound:SetParent(self)
	    if IsFirstTimePredicted() then
	    	extrasound:EmitSound("npc/waste_scanner/grenade_fire.wav", 120, math.Rand(90, 133), 1, CHAN_WEAPON)
	    end
	    timer.Simple(SoundDuration("npc/waste_scanner/grenade_fire.wav") + 0.1, function()
		if IsValid(extrasound) then
    	    	    extrasound:Remove()
		end
	    end)
    	end

	prop:SetModel("models/props_phx/construct/wood/wood_boardx1.mdl")
	prop:SetKeyValue("modelscale", 0.35)
	prop:SetKeyValue("physdamagescale", 10)
	prop:SetPos(self:GetOwner():GetShootPos())
	prop:SetAngles(self:GetOwner():GetAimVector():Angle())
	prop:SetKeyValue("ExplodeDamage", "1000")
	prop:SetKeyValue("ExplodeRadius", "500")
	prop:SetKeyValue("massScale", 1.65)
	prop:SetNoDraw(true)

	local function scare()
	    if IsValid(prop) then
		for i = 1, 10 do
		    local line = prop:GetVelocity():Angle():Forward()
		    local scarepos = (line * (i * 250)) + prop:WorldSpaceCenter()
		    sound.EmitHint(SOUND_DANGER, scarepos, i * 100, 0.1, prop)
		end
	    end
	end
	hook.Add("Think", prop, scare)

    	rocket:Spawn()
	prop:Spawn()
	rocket:SetParent(prop)

	if IsValid(plr) then
	    prop:SetPhysicsAttacker(plr)
	end

	prop:CallOnRemove("Explode", function()
	local function propdmg(attacker, tr, dmginfo)
    	    local victim = tr.Entity
    	    if prop ~= nil and IsValid(prop) then
    		local dist = tr.HitPos:Distance(prop:WorldSpaceCenter())
		local damage = 225 / math.Clamp(dist * 0.005, 1, math.huge)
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
	    bullet.Damage = 225
	    if IsValid(plr) then
	    	bullet.Attacker = plr
	    else
		bullet.Attacker = prop
	    end
	    bullet.Inflictor = prop
	    bullet.Num = 1
	    bullet.Force = 1
	    bullet.HullSize = 15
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

	local trace = ClosestSurface(prop:WorldSpaceCenter(), 650, MASK_SOLID, tracefilter)

	if trace.Hit then
	    ParticlePlayNet("boomdust2", trace.HitPos, 0.65, trace.HitNormal:Angle())
	    debris(trace.HitPos)
	end

	    local tracepara = {}

	    ParticlePlayNet("boomspikes", prop:GetPos(), 0.65)

	    ParticlePlayNet("boomsparks", prop:GetPos(), 0.65)

	    ParticlePlayNet("boom", prop:GetPos(), 0.65)


	    local postracepara = {}
	    postracepara.start = prop:WorldSpaceCenter()
            postracepara.endpos = prop:GetPos() + Vector(0, 0, 310)
	    postracepara.mask = MASK_SOLID
	    postracepara.filter = prop
	    local postrace = util.TraceLine(postracepara)

    	    for i = 1, 100 do

	        local angle = Angle(0, math.Rand(0, 360), 0)

	        local vector = angle:Forward() * math.Rand(100, 1000) + prop:GetPos()

	        local tracepara = {}
	        tracepara.start = Vector(vector.x, vector.y, postrace.HitPos.z - 10)
                tracepara.endpos = vector + Vector(0, 0, -500)
	        tracepara.mask = MASK_SOLID
	        local trace = util.TraceLine(tracepara)

	        local surfpos = trace.HitPos
	        if trace.Hit then
	    	    ParticlePlayNet("boomdust", surfpos, 1.25)
	        end
    	    end


	    local randompicker = math.random(1, 4)
	    if randompicker == 1 and IsFirstTimePredicted() then
	        prop:EmitSound("ambient/explosions/explode_2.wav", 120, math.Rand(66, 133), 1, CHAN_AUTO)
	    end
	    if randompicker == 2 and IsFirstTimePredicted() then
	        prop:EmitSound("ambient/explosions/explode_3.wav", 120, math.Rand(66, 133), 1, CHAN_AUTO)
	    end
	    if randompicker == 3 and IsFirstTimePredicted() then
	        prop:EmitSound("ambient/explosions/explode_1.wav", 120, math.Rand(66, 133), 1, CHAN_AUTO)
	    end
	    if randompicker == 4 and IsFirstTimePredicted() then
	        prop:EmitSound("ambient/explosions/explode_5.wav", 120, math.Rand(66, 133), 1, CHAN_AUTO)
	    end
	    local propboom = ents.Create("prop_physics")
	    propboom:SetModel("models/props_phx/ww2bomb.mdl")
	    propboom:SetPos(prop:GetPos())
	    propboom:SetNoDraw(true)
	    propboom:Spawn()
	    if IsValid(plr) then
	    	propboom:SetPhysicsAttacker(plr)
	    end
	    timer.Simple(0.015, function()
	    	if IsValid(propboom) then
	    	    propboom:SetKeyValue("ExplodeDamage", 5000)
	    	    propboom:SetKeyValue("ExplodeRadius", 75)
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
	    boom:SetKeyValue("iMagnitude", 10000)
	    boom:SetKeyValue("iRadiusOverride", 100)
	    boom:SetKeyValue("DamageForce", 2147483647)
	    boom:Fire("Explode")

	    local boom2 = ents.Create("env_explosion")
	    if IsValid(plr) then
	    	boom2:SetOwner(plr)
	    end
	    boom2:SetPos(prop:GetPos() + prop:GetAngles():Forward() * 100)
	    boom2:SetKeyValue("DamageForce", 2147483647)
	    boom2:SetKeyValue("iMagnitude", 5000)
	    boom2:SetKeyValue("iRadiusOverride", 250)
	    boom2:Fire("Explode")
	    for _, obj in ipairs(ents.FindInSphere(prop:GetPos(), 2000)) do
	    	if IsValid(obj) then
	    	    local dist = obj:GetPos():Distance(prop:GetPos())
		    if IsValid(obj) and obj:VisibleVec(prop:WorldSpaceCenter()) then
	    	    	local dmg = DamageInfo()
		    	local dmgv = 0
		    	if obj:IsNPC() or obj:IsPlayer() or obj:IsNextBot() or obj:IsRagdoll() then
	    	    	    dmgv = math.Clamp(650 / ((dist * 0.05) + 1), 0, math.huge)
			    if dmgv < 10 then
			    	dmgv = 0
			    end
			    if dmgv < 10 then
			    	dmgv = 0
			    end
		    	else
			dmgv = math.Clamp(125 / ((dist * 0.05) + 1), 0, math.huge)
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
			dmg:SetDamagePosition(obj:WorldSpaceCenter())
	    	    	dmg:SetInflictor(prop)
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
	    	    	    dmgv = math.Clamp(125 / ((dist * 0.1) + 1), 0, math.huge)
			    if dist < 350 then
			    	dmgv = dmgv * (350 - dist) / 100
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

	local velocity = self:GetOwner():GetVelocity()

	local speed = velocity:Length()

	local spread = Vector(math.Rand(speed * -5, speed * 5), math.Rand(speed * -5, speed * 5), math.Rand(speed * -5, speed * 5))

    	local woosh = prop:GetPhysicsObject()

    	if IsValid(woosh) then
	    woosh:Wake()
	    local shootVelocity = self:GetOwner():GetAimVector() * 5000
            local playerVelocity = self:GetOwner():GetVelocity()
            woosh:SetVelocity(shootVelocity + playerVelocity)
	end
    end
end
function SWEP:SecondaryAttack()
    if self.armed == 1 then
	if SERVER then
	    timer.Simple(1.3, function()
		if IsValid(self) and IsValid(self:GetOwner()) then
	    	    self:GetOwner():SprintEnable()
		end
	    end)
	end
	self:SendWeaponAnim(ACT_VM_IDLE_LOWERED)
	self:SetNextSecondaryFire(CurTime() + 1.3)
	self:SetHoldType("shotgun")
	self.armed = 0
    else
	if SERVER then
	    self:GetOwner():SprintDisable()
	end
	self:SendWeaponAnim(ACT_VM_DRAW)
	self:SetHoldType("rpg")
	self:SetNextSecondaryFire(CurTime() + 1.3)
	timer.Simple(1.3, function()
	    if !IsValid(self) then return end
	    self.armed = 1
	end)
    end
end

function SWEP:Deploy()
    if SERVER then
    	self:GetOwner():SprintEnable()
    end
    if self.dropped > 0 then
	timer.Simple(0, function()
	    if IsValid(self) and IsValid(self:GetOwner()) then
	    	if SERVER then
	    	    self:GetOwner():DrawWorldModel(false)
	    	end
	    	self:GetOwner():DrawViewModel(false, 0)
	    end
	end)
	
    else
	self.dropped = 0
	self.armed = 0
    	self:SendWeaponAnim(ACT_VM_IDLE_LOWERED)
    	self:SetHoldType("shotgun")
	if SERVER then
	    self:GetOwner():DrawWorldModel(true)
	end
	self:GetOwner():DrawViewModel(true, 0)

    end
    return true
end

function SWEP:Reload()
    if self:HasAmmo() and self:Ammo1() > 0 and self.dropped == 1 then
	if SERVER then
	    self:GetOwner():SprintEnable()
	    self:GetOwner():DrawWorldModel(true)
	end
	self:GetOwner():DrawViewModel(true, 0)

	self:DefaultReload(ACT_VM_RELOAD)
	self:SendWeaponAnim(ACT_VM_IDLE_LOWERED)
        self:SetHoldType("shotgun")
    	self.armed = 0
	self.dropped = 0
    end
end

function SWEP:OnRemove()
    self.dropped = 0
    self.armed = 0
end

function SWEP:Holster()
    if SERVER then
	self:GetOwner():SprintEnable()
    end
    return true
end
function SWEP:GetViewModelPosition(pos, ang)
    pos = pos + ang:Right() * -10 + ang:Up() * 2 + ang:Forward() * -15
    return pos, ang
end
