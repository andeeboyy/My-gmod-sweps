AddCSLuaFile()

CreateConVar("sv_myguns2_enabled", 1)

SWEP.reloading = 0

SWEP.moveside = 0

SWEP.movevertical = 0

SWEP.turn = 0

SWEP.AccuracyMeter = 0

SWEP.ads = 0

SWEP.canads = 1

SWEP.sprinton = 1

SWEP.candothing = 1

local material = nil

if CLIENT then
     material = CreateMaterial("shownothing", "VertexLitGeneric", {
	["$basetexture"] = "models/effects/vol_light001",
	["$model"] = 1,
	["$no_draw"] = 1
    })
end
if CLIENT then
    net.Receive("resetviewmodelsubmaterials", function()
	local viewmodel = net.ReadEntity()
	local plr = net.ReadPlayer()

	if plr == LocalPlayer() then

	    local vmodel = LocalPlayer():GetViewModel()
	    if viewmodel == vmodel then

    		vmodel:SetSubMaterial(1)
    		vmodel:SetSubMaterial(2)
    		vmodel:SetSubMaterial(3)
	    end
	end
    end)
end

local function ResetSubMaterials(vm, plr)
    if SERVER then
    	util.AddNetworkString("resetviewmodelsubmaterials")
    	net.Start("resetviewmodelsubmaterials")
    	net.WriteEntity(vm)
    	net.WritePlayer(plr)
    	net.Broadcast()
    end
end

if CLIENT then
    net.Receive("resetaimangles", function()
	local wep = net.ReadEntity()
	local plr = net.ReadPlayer()
	if plr == LocalPlayer() then

	    local wpn = LocalPlayer():GetActiveWeapon()
	
	    if wpn == wep and wpn.aimoffset ~= nil then
	    	wpn.aimoffset = Angle(0, 0, 0)
	    end
	end
    end)
end

local function ResetAimAngles(wp, plr)
    if SERVER then
    	util.AddNetworkString("resetaimangles")
    	net.Start("resetaimangles")
    	net.WriteEntity(wp)
    	net.WritePlayer(plr)
    	net.Broadcast()
    end
end

local function playsoundent(ent, soundname, sndlevel, pitch, vol, dsp, filter)
    if SERVER then
    	local extrasound = ents.Create("base_gmodentity")
    	extrasound:Spawn()
	extrasound:SetNoDraw(true)
	extrasound:SetPos(ent:WorldSpaceCenter())
	hook.Add("Think", extrasound, function()
	    if IsValid(ent) then
	    	extrasound:SetPos(ent:WorldSpaceCenter() + (ent:WorldSpaceCenter() - extrasound:GetPos()))
	    else
		hook.Remove("Think", extrasound)
		extrasound:Remove()
	    end
	end)
	local snd = CreateSound(extrasound, soundname, filter)
	snd:Play()
	if isnumber(pitch) then
	    snd:ChangePitch(pitch)
	else
	    snd:ChangePitch(100)
	end

	if isnumber(volume) then
	    snd:ChangeVolume(volume)
	else
	    snd:ChangeVolume(1)
	end

	if isnumber(sndlevel) then
	    snd:SetSoundLevel(sndlevel)
	else
	    snd:ChangeVolume(75)
	end

	if isnumber(dsp) then
	    snd:SetDSP(dsp)
	else
	    snd:SetDSP(1)
	end

	
	timer.Simple((SoundDuration(soundname) * 100) / pitch, function()
	    if IsValid(extrasound) then
		hook.Remove("Think", extrasound)
		snd:Stop()
    	    	extrasound:Remove()
	    end
	end)
    end
end

-- spawnmenu

SWEP.Spawnable = true
SWEP.PrintName = "'Revolver'"
SWEP.Purpose = "Not a toolgun.\nSecondary Attack to ADS."
SWEP.Base = "weapon_base"
SWEP.Category = "my guns 2 - Sidearms"

-- viewmodel

SWEP.ViewModel = "models/weapons/v_toolgun.mdl"
SWEP.WorldModel = "models/weapons/w_toolgun.mdl"
SWEP.UseHands = false
SWEP.ViewModelFov = 50

-- slots

SWEP.SlotPos = 3
SWEP.Slot = 1

-- stats

SWEP.AccurateCrossHair = true
SWEP.Primary.Ammo = "357"
SWEP.Primary.ClipSize = 6
SWEP.Primary.DefaultClip = 6
SWEP.Primary.Automatic = false

-- secondary

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

-- function stuff

-- anim
function SWEP:Initialize()
    self:SetHoldType("revolver")
    self:SetDeploySpeed(0.8)
    self.aimoffset = Angle(0, 0, 0)
    self.aimspeed = Angle(0, 0, 0)
    if CLIENT then
    	self:SetSubMaterial(1, "!" .. material:GetName())
    	self:SetSubMaterial(2, "!" .. material:GetName())
    	self:SetSubMaterial(3, "!" .. material:GetName())
    end
end


-- shoot
function SWEP:PrimaryAttack()
    if self:Clip1() < 1 then
	self:EmitSound("weapons/shotgun/shotgun_empty.wav", 50, 125, 1, CHAN_WEAPON)
	self:SetNextPrimaryFire(CurTime() + 0.1)
	return
    end
    if self:GetOwner():KeyDown(IN_SPEED) then return end
    local bullet = {}
	bullet.Attacker = self:GetOwner()
	bullet.Inflictor = self
	bullet.Damage = 35
	bullet.Num = 1
	bullet.Tracer = 0
	bullet.Force = 3.5

	if self.aimoffset == nil then
	    self.aimoffset = Angle(0, 0, 0)
	end
	local shootangles = self:GetOwner():EyeAngles()
	shootangles:RotateAroundAxis(shootangles:Up(), self.aimoffset.yaw * 2)
	shootangles:RotateAroundAxis(shootangles:Right(), self.aimoffset.pitch * 2)
	shootangles:RotateAroundAxis(shootangles:Forward(), self.aimoffset.roll * 2)

	bullet.Dir = shootangles:Forward()

	bullet.Src = self:GetOwner():GetShootPos()
	bullet.Spread = Vector(self.AccuracyMeter, self.AccuracyMeter, self.AccuracyMeter)
	self.AccuracyMeter = math.Clamp(self.AccuracyMeter + 0.01, 0, 0.05)
    self:FireBullets(bullet)
    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    self:GetOwner():SetAnimation(PLAYER_ATTACK1)
    self:EmitSound("weapons/357/357_fire2.wav", 140, 100, 1, CHAN_WEAPON)
    playsoundent(self, "weapons/pistol/pistol_fire2.wav", 140, 60, 1)
    playsoundent(self, "weapons/shotgun/shotgun_fire7.wav", 140, 100, 1)

    self:SetNextPrimaryFire(CurTime() + 0.125)
    self:TakePrimaryAmmo(1)
    if !self:GetOwner():IsNPC() then
	if self.ads == 0 then
    	    self:GetOwner():SetEyeAngles(self:GetOwner():EyeAngles() + Angle(math.Rand(-5, -3.5), math.Rand(-2, 2), 0))
	else
	    self:GetOwner():SetEyeAngles(self:GetOwner():EyeAngles() + Angle(math.Rand(-1.75, -1.5), math.Rand(-1, 1), 0))
	end
    end
end

function SWEP:SecondaryAttack()
    return
end

-- reload the magazine to shoot more bullets

function SWEP:Reload()
    if self:Ammo1() > 0 and self:Clip1() < self:GetMaxClip1() and !self:GetOwner():KeyDown(IN_SPEED) and self.ads == 0 then
        self:GetOwner():SetAnimation(PLAYER_RELOAD)
    end
    if self:Ammo1() == 0 or self:GetOwner():KeyDown(IN_SPEED) or CLIENT or self.ads == 1 or self.moveside < -4 or self.moveside > -3 or self.turn < 0 then return end
    shot = 0
    self:DefaultReload(ACT_VM_RELOAD)
    if self:Clip1() < self:GetMaxClip1() then
	if SERVER then
	    self:GetOwner():SprintDisable()
	end
	self:SetHoldType("revolver")
	self.sprinton = 0
	self:GetOwner():SetFOV(0, 0, self)
    	self.movevertical = 0
    	self.moveside = 0
	self.ads = 0
	self.canads = 0
	self.turn = 0
	self.reloading = self.reloading + 1
	timer.Simple(1.95, function()
	    if IsValid(self) and self.reloading < 2 then
	    	self.candothing = 1
	    end
	    if IsValid(self) then
	    	self.reloading = self.reloading - 1
	    end
	end)
	timer.Simple(2.05, function()
	    if IsValid(self) then
	    	self.candothing = 0
	    end
	end)
    	timer.Simple(2, function()
	    if IsValid(self) and self.candothing == 1 then
		self.canads = 1
		if SERVER and IsValid(self) and IsValid(self:GetOwner()) then
		    self:GetOwner():SprintEnable()
		end
		self.sprinton = 1
	    end
	end)
    end
end

function SWEP:Think()
    if self.AccuracyMeter > 0.00035 then
	self.AccuracyMeter = math.max(0, self.AccuracyMeter - (0.03 * FrameTime()))
    end
    if self:GetOwner():KeyPressed(IN_ATTACK2) and self.canads == 1 and !self:GetOwner():KeyDown(IN_SPEED) then
	self:SetNextPrimaryFire(CurTime() + 0.15)
	self.ads = 1
	self:EmitSound("player/footsteps/sand1.wav", 50, 100, 1, CHAN_BODY)
	self:GetOwner():SetFOV(70, 0.35, self)
	self.moveside = -4
	self.movevertical = 2
	self.turn = 0
    end
 
    if self:GetOwner():KeyReleased(IN_ATTACK2) or self:GetOwner():KeyPressed(IN_SPEED) then
	self:SetNextPrimaryFire(CurTime() + 0.2)
	self.ads = 0

	self:GetOwner():SetFOV(0, 0.25, self)
	if !self:GetOwner():KeyDown(IN_SPEED) and self.canads == 1 then
	    self:EmitSound("player/footsteps/sand4.wav", 50, 100, 1, CHAN_BODY)
	    self.moveside = -5.755
	    self.movevertical = 3
	    self.turn = 2.25
	end
    end
    if self:GetOwner():KeyDown(IN_SPEED) then
	self:SetHoldType("normal")
    end
    if self:GetOwner():KeyReleased(IN_SPEED) then
	self:SetNextPrimaryFire(CurTime() + 0.25)
	self:SetHoldType("revolver")
    end

    if self:GetOwner():KeyDown(IN_ATTACK2) and self.ads == 1 and !self:GetOwner():KeyDown(IN_SPEED) then

	local eyeangles = self:GetOwner():EyeAngles()

	self.aimoffset.pitch = Lerp(5 * FrameTime(), self.aimoffset.pitch, 0)
	self.aimoffset.yaw = Lerp(5 * FrameTime(), self.aimoffset.yaw, 0)
	self.aimoffset.roll = Lerp(5 * FrameTime(), self.aimoffset.roll, 0)

	self.turn = math.Approach(self.turn, 0, 5 * FrameTime())
	self.moveside = math.Approach(self.moveside, -5.6, 10 * FrameTime())
	self.movevertical = math.Approach(self.movevertical, 2.85, 5 * FrameTime())
    else
	if self:GetOwner():KeyDown(IN_SPEED) then
	    self.moveside = math.Approach(self.moveside, -1, 10 * FrameTime())
	    self.movevertical = math.Approach(self.movevertical, 2, 15 * FrameTime())

	    self.turn = math.Approach(self.turn, -5, 10 * FrameTime())
	else
	    self.moveside = math.Approach(self.moveside, -3, 15 * FrameTime())
	    self.movevertical = math.Approach(self.movevertical, 2, 5 * FrameTime())
	    self.turn = math.Approach(self.turn, 0, 10 * FrameTime())
	end
    end

    if self.aimoffset == nil then 
	self.aimoffset = Angle(0, 0, 0)
	return
    end
    local eyeangles = self:GetOwner():EyeAngles()

    eyeangles.pitch = eyeangles.pitch
    eyeangles.yaw = eyeangles.yaw
    eyeangles.roll = eyeangles.roll

    if self.lastaimangles ~= nil then
	self.aimspeed.pitch = math.AngleDifference(self.lastaimangles.pitch, eyeangles.pitch)
	self.aimspeed.yaw = math.AngleDifference(self.lastaimangles.yaw, eyeangles.yaw) * -1
	self.aimspeed.roll = math.AngleDifference(self.lastaimangles.roll, eyeangles.roll)
    end
    self.lastaimangles = eyeangles
    self.aimoffset = self.aimoffset + self.aimspeed * 0.25
    local function clamp(value)
	local clampvalue = math.Clamp(value, -15, 15)
	return clampvalue
    end
    self.aimoffset = Angle(clamp(self.aimoffset.pitch), clamp(self.aimoffset.yaw), clamp(self.aimoffset.roll))
    if IsValid(self) and IsValid(self:GetOwner()) then
    	local arm = self:GetOwner():LookupBone("ValveBiped.Bip01_R_UpperArm")
	if arm and SERVER then
	    self:GetOwner():ManipulateBoneAngles(arm, Angle(0, self.aimoffset.yaw * -1 + self.aimoffset.pitch * -2, self.aimoffset.yaw * -4 + self.aimoffset.pitch * 2))
	end
    end
end

function SWEP:Deploy()
    self.plr = self:GetOwner()

    local owner = self:GetOwner()

    if GetConVar("sv_myguns2_enabled"):GetFloat() < 1 then
	self:Remove()
	return
    end

    self.aimoffset = Angle(0, 0, 0)
    ResetAimAngles(self, self:GetOwner())
    self.aimspeed = Angle(0, 0, 0)

    if SERVER then
    	self:GetOwner():CrosshairDisable()
    end

    self:SetHoldType("revolver")

    hook.Add("DoPlayerDeath", self, function(plr)
	print(plr:GetPos())
	print(owner:GetPos())
	if IsValid(plr) and IsValid(owner) and plr:GetPos() == owner:GetPos() then
	    ResetSubMaterials(owner:GetViewModel(), owner)
	    hook.Remove("DoPlayerDeath", self)
    	end
    end)

    return true
end

function SWEP:Holster()
    if self.sprinton == 0 then
	if SERVER then
    	    self:GetOwner():SprintEnable()
	end
    end
    if IsValid(self) and IsValid(self:GetOwner()) then
    	local arm = self:GetOwner():LookupBone("ValveBiped.Bip01_R_UpperArm")
	if arm and SERVER then
	    self:GetOwner():ManipulateBoneAngles(arm, Angle(0, 0, 0))
	end
    end
    if !IsValid(self) or IsValid(self:GetOwner()) or self:GetOwner() ~= self.plr then
    	hook.Remove("DoPlayerDeath", self)
    end

    self:GetOwner():SetFOV(0, 0, self)
    self.movevertical = 0
    self.moveside = 0
    self.ads = 0
    self.turn = 0
    if SERVER then
	self:GetOwner():CrosshairEnable()
    end
    
    if CLIENT and LocalPlayer() == self:GetOwner() then
	local vm = self:GetOwner():GetViewModel()
    	vm:SetSubMaterial(1)
    	vm:SetSubMaterial(2)
    	vm:SetSubMaterial(3)
    end
    return true
end


SWEP.spronetime = 1
function SWEP:GetViewModelPosition(pos, ang)
    if self:GetOwner():KeyDown(IN_ATTACK2) and self.ads == 1 and !self:GetOwner():KeyDown(IN_SPEED) and self.reloading < 1 then
	self.spronetime = 1



    	pos = pos + ang:Right() * self.moveside + ang:Up() * self.movevertical + ang:Forward() * -5

	ang:RotateAroundAxis(ang:Right(), self.turn + self.aimoffset.pitch)

	ang:RotateAroundAxis(ang:Up(), self.aimoffset.yaw)

    	return pos, ang
    else
	if self:GetOwner():KeyDown(IN_SPEED) then
	    
	    if self.spronetime == 1 then
		if self.ads == 0 then
	    	    self.moveside = -4
		else
		    self.moveside = 2
		end
		self.spronetime = 0
	    end


    	    pos = pos + ang:Right() * self.moveside + ang:Up() * self.movevertical + ang:Forward() * -5

	    ang:RotateAroundAxis(ang:Right(), self.turn + self.aimoffset.pitch)

	    ang:RotateAroundAxis(ang:Up(), self.aimoffset.yaw)

    	    return pos, ang
	end
	self.spronetime = 1

    	pos = pos + ang:Right() * self.moveside + ang:Up() * self.movevertical + ang:Forward() * -5

	ang:RotateAroundAxis(ang:Right(), self.turn + self.aimoffset.pitch)

	ang:RotateAroundAxis(ang:Up(), self.aimoffset.yaw)

    	return pos, ang
    end
end

function SWEP:ShouldDrawViewModel()
    if self:GetOwner():GetActiveWeapon() == self then
    	local vm = self:GetOwner():GetViewModel(0)
    	vm:SetSubMaterial(1, "!" .. material:GetName())
    	vm:SetSubMaterial(2, "!" .. material:GetName())
    	vm:SetSubMaterial(3, "!" .. material:GetName())
    end
    return true
end

