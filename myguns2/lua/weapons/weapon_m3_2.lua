AddCSLuaFile()

CreateConVar("sv_myguns2_enabled", 1)

local timeleft = 0
local reloading = 0
local AccuracyMeter = 0.1

local moveside = 0

local movevertical = 0

local turn = 0

local AccuracyMeter = 0

local ads = 0

local canads = 1

local sprinton = 1

local candothing = 1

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
SWEP.PrintName = "Benelli M3"
SWEP.Purpose = "Benelli M3 Super 90\nSecondary Attack to ADS"
SWEP.Base = "weapon_base"
SWEP.Category = "my guns 2 - Shotguns"

-- viewmodel

SWEP.ViewModel = "models/weapons/cstrike/c_shot_m3super90.mdl"
SWEP.WorldModel = "models/weapons/w_shot_m3super90.mdl"
SWEP.UseHands = true
SWEP.ViewModelFov = 50

-- slots

SWEP.SlotPos = 1
SWEP.Slot = 3

-- stats

SWEP.AccurateCrossHair = true
SWEP.Primary.Ammo = "Buckshot"
SWEP.Primary.ClipSize = 8
SWEP.Primary.DefaultClip = 8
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
    self.aimoffset = Angle(0, 0, 0)
    self.aimspeed = Angle(0, 0, 0)
    self:SetDeploySpeed(0.8)
end


-- shoot
function SWEP:PrimaryAttack()
    if reloading == 1 then
	reloading = 0
	self:SetNextPrimaryFire(CurTime() + 1.25)
	return
    end
    if self:GetSequenceActivity(self:GetSequence()) == 183 and CLIENT then
	reloading = 0
	self:SetNextPrimaryFire(CurTime() + 1.25)
	return
    end
    if self:Clip1() < 1 then
	self:EmitSound("weapons/shotgun/shotgun_empty.wav", 50, 100, 1, CHAN_WEAPON)
	self:SetNextPrimaryFire(CurTime() + 0.1)
	return
    end

    if self:GetOwner():KeyDown(IN_SPEED) then return end

    timer.Simple(0.5, function()
	if IsValid(self) and IsValid(self:GetOwner()) and self:GetOwner():GetActiveWeapon() == self then
	    self:EmitSound("weapons/shotgun/shotgun_cock.wav", 140, 100, 1, CHAN_WEAPON)
	end
    end)
    local bullet = {}
	bullet.Attacker = self:GetOwner()
	bullet.Inflictor = self
	bullet.Damage = 25
	bullet.Tracer = 0
	bullet.Num = 9
	bullet.Force = 1

	if self.aimoffset == nil then
	    self.aimoffset = Angle(0, 0, 0)
	end
	local shootangles = self:GetOwner():EyeAngles()
	shootangles:RotateAroundAxis(shootangles:Up(), self.aimoffset.yaw * 2)
	shootangles:RotateAroundAxis(shootangles:Right(), self.aimoffset.pitch * 2)
	shootangles:RotateAroundAxis(shootangles:Forward(), self.aimoffset.roll * 2)

	bullet.Dir = shootangles:Forward()

	bullet.Src = self:GetOwner():GetShootPos()
	bullet.Spread = Vector(AccuracyMeter, AccuracyMeter, AccuracyMeter)
    self:FireBullets(bullet)

    AccuracyMeter = math.Clamp(AccuracyMeter + 0.065, 0, 0.03)
    local vm = self:GetOwner():GetViewModel()
    if IsValid(vm) then
    	self:GetOwner():GetViewModel():SendViewModelMatchingSequence(2)
    end
    self:GetOwner():SetAnimation(PLAYER_ATTACK1)
    self:EmitSound("weapons/shotgun/shotgun_fire7.wav", 140, 80, 1, CHAN_WEAPON)
    playsoundent(self, "weapons/shotgun/shotgun_dbl_fire.wav", 140, 100, 1, CHAN_WEAPON)

    self:SetNextPrimaryFire(CurTime() + 1)

    self.wait = CurTime() + 1

    self:TakePrimaryAmmo(1)
    if !self:GetOwner():IsNPC() then
    	if ads == 1 then
	    self:GetOwner():SetEyeAngles(self:GetOwner():EyeAngles() + Angle(math.Rand(-30, -5), math.Rand(-15, 15), 0))
	else
	    self:GetOwner():SetEyeAngles(self:GetOwner():EyeAngles() + Angle(math.Rand(-50, -35), math.Rand(-35, 35), 0))
	end
    end
end

function SWEP:SecondaryAttack()
    return
end

-- reload the magazine to shoot more bullets
local sprinton = 1
function SWEP:Reload()
    if self:Ammo1() == 0 or self:GetOwner():KeyDown(IN_SPEED) or CLIENT or ads == 1 or moveside < -5 or moveside > -3 or turn < 0 then
	return
    end
    if self:Clip1() > self:GetMaxClip1() - 1 then return end
    if reloading == 1 then
	return
    else
	if self:Ammo1() == 0 then
	    return
	end
    	movevertical = 0
    	moveside = 0
	ads = 0
	canads = 0
	canceled = 0
	turn = 0
	reloading = 1
        self:SetHoldType("Shotgun")
	self:SendWeaponAnim(ACT_SHOTGUN_RELOAD_START)
	self:ReloadLoop()
    end
end
function SWEP:ReloadLoop()
    if IsValid(self) and IsValid(self:GetOwner()) and self:Ammo1() == 1 then
	self:SetNextPrimaryFire(CurTime() + (1.25 + 0.45))
	reloading = 0
    end

    if IsValid(self) and IsValid(self:GetOwner()) and self:Clip1() > self:GetMaxClip1() - 1 then
	self:SetNextPrimaryFire(CurTime() + (1.25 + 0.45))
	reloading = 0
    end
    timer.Simple(0.45, function()
        canads = 0
	if SERVER and IsValid(self) and IsValid(self:GetOwner()) then
	    self:GetOwner():SprintDisable()
	end
	if reloading == 0 and IsValid(self) and IsValid(self:GetOwner()) then
	    canads = 1
	    self:SetNextPrimaryFire(CurTime() + 0.4)
	    self:SendWeaponAnim(ACT_SHOTGUN_RELOAD_FINISH)
	    if SERVER then
	    	self:GetOwner():SprintEnable()
	    end
	    self:SetHoldType("Shotgun")
	    self:GetOwner():SetFOV(0, 0, self)
	    return
	end
    	
	timer.Simple(0.3, function()
	    local randsound = math.random(1, 3)
	    if randsound == 1 and IsValid(self) and IsValid(self:GetOwner()) then
	    	self:EmitSound("weapons/shotgun/shotgun_reload1.wav", 100, 110, 1, CHAN_WEAPON)
	    end
	    if randsound == 2 and IsValid(self) and IsValid(self:GetOwner()) then
	    	self:EmitSound("weapons/shotgun/shotgun_reload2.wav", 100, 110, 1, CHAN_WEAPON)
	    end
	    if randsound == 3 and IsValid(self) and IsValid(self:GetOwner()) then
	    	self:EmitSound("weapons/shotgun/shotgun_reload3.wav", 100, 110, 1, CHAN_WEAPON)
	    end
	    if IsValid(self) and IsValid(self:GetOwner()) then
	    	self:SetClip1(self:Clip1() + 1)
	    	self:GetOwner():RemoveAmmo(1, "Buckshot")
	    	self:ReloadLoop()
	    end
	end)
	if IsValid(self) and IsValid(self:GetOwner()) then
	    self:SendWeaponAnim(ACT_VM_RELOAD)
	    self:GetOwner():SetAnimation(PLAYER_RELOAD)
	end
    end)
end

function SWEP:Holster()
    self:SetHoldType("ar2")
    if SERVER then
    	self:GetOwner():SprintEnable()
	self:GetOwner():CrosshairEnable()
    end
    if IsValid(self) and IsValid(self:GetOwner()) then
    	local arm = self:GetOwner():LookupBone("ValveBiped.Bip01_R_UpperArm")
	if arm and SERVER then
	    self:GetOwner():ManipulateBoneAngles(arm, Angle(0, 0, 0))
	end
    end

    self:GetOwner():SetFOV(0, 0, self)
    canads = 1
    movevertical = 0
    moveside = 0
    reloaded = 0
    ads = 0
    turn = 0
    reloading = 0
    return true
end

function SWEP:Deploy()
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

    canceled = 1
    self:SetHoldType("ar2")
    return true
end

function SWEP:Think()
    if self:Clip1() > self:GetMaxClip1() then
	self:SetClip1(self:GetMaxClip1())
    end
    if AccuracyMeter > 0.01 then
	AccuracyMeter = math.max(0, AccuracyMeter - (0.015 * FrameTime()))
    end

    if self:GetOwner():KeyPressed(IN_ATTACK2) and canads == 1 and !self:GetOwner():KeyDown(IN_SPEED) then
	ads = 1
	if self.wait then
	    if self.wait < 0.25 + CurTime() then
	    	self:SetNextPrimaryFire(CurTime() + 0.25)
	    end
	    self.wait = nil
	else
	    self:SetNextPrimaryFire(CurTime() + 0.25)
	end
	self:EmitSound("player/footsteps/sand1.wav", 50, 100, 1, CHAN_BODY)
	self:GetOwner():SetFOV(70, 0.35, self)
	moveside = -4.25
	movevertical = 3
	turn = 0
    end
 
    if self:GetOwner():KeyReleased(IN_ATTACK2) or self:GetOwner():KeyPressed(IN_SPEED) then
	if self.wait then
	    if self.wait < 0.35 + CurTime() then
	    	self:SetNextPrimaryFire(CurTime() + 0.35)
	    end
	    self.wait = nil
	else
	    self:SetNextPrimaryFire(CurTime() + 0.35)
	end
	ads = 0
	self:GetOwner():SetFOV(0, 0.25, self)
	if !self:GetOwner():KeyDown(IN_SPEED) and canads == 1 then
	    self:EmitSound("player/footsteps/sand4.wav", 50, 100, 1, CHAN_BODY)
	    moveside = -6.62
	    movevertical = 2.25
	    turn = 2.25
	end
    end

    if self:GetOwner():KeyDown(IN_SPEED) then
	if self:GetOwner():Crouching() then
	    self:SetHoldType("shotgun")
	else
	    self:SetHoldType("passive")
	end
    end

    if self:GetOwner():KeyReleased(IN_SPEED) then
	self:SetHoldType("ar2")
	self:SetNextPrimaryFire(CurTime() + 0.4)
    end

    if self:GetOwner():KeyDown(IN_ATTACK2) and ads == 1 and !self:GetOwner():KeyDown(IN_SPEED) then

	local eyeangles = self:GetOwner():EyeAngles()

	self.aimoffset.pitch = Lerp(3.5 * FrameTime(), self.aimoffset.pitch, 0)
	self.aimoffset.yaw = Lerp(3.5 * FrameTime(), self.aimoffset.yaw, 0)
	self.aimoffset.roll = Lerp(3.5 * FrameTime(), self.aimoffset.roll, 0)

	turn = math.Approach(turn, 0, 5 * FrameTime())
	moveside = math.Approach(moveside, -7.65, 10 * FrameTime())
	movevertical = math.Approach(movevertical, 3.6, 5 * FrameTime())
	
	
	if self:GetOwner():Crouching() then
	    self:SetHoldType("ar2")
	else
	    self:SetHoldType("rpg")
	end
    else
	if self:GetOwner():KeyDown(IN_SPEED) or self:GetActivity() == 183 then
	    moveside = math.Approach(moveside, -1, 5 * FrameTime())
	    movevertical = math.Approach(movevertical, 6, 5 * FrameTime())
	    movevertical = math.Approach(movevertical, 1, 5 * FrameTime())
	    turn = math.Approach(turn, -10, 15 * FrameTime())
	else
	    self:SetHoldType("ar2")
	    if self:GetSequenceActivity(self:GetSequence()) == 183 and CLIENT then
	    	turn = math.Approach(turn, -35, 40 * FrameTime())
	    	moveside = math.Approach(moveside, -2, 5 * FrameTime())
	    	movevertical = math.Approach(movevertical, 5, 15 * FrameTime())
	    else
	    	turn = math.Approach(turn, 0, 25 * FrameTime())
	    	moveside = math.Approach(moveside, -5, 7.5 * FrameTime())
	    	movevertical = math.Approach(movevertical, 2, 3.5 * FrameTime())
	    end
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
	    self:GetOwner():ManipulateBoneAngles(arm, Angle(0, self.aimoffset.yaw * -0.65 + self.aimoffset.pitch * -3, self.aimoffset.yaw * -2))
	end
    end
end

local spronetime = 1
function SWEP:GetViewModelPosition(pos, ang)
    if self:GetOwner():KeyDown(IN_ATTACK2) and ads == 1 and !self:GetOwner():KeyDown(IN_SPEED) then
	spronetime = 1


	

    	pos = pos + ang:Right() * moveside + ang:Up() * movevertical + ang:Forward() * -13.5

	ang:RotateAroundAxis(ang:Right(), turn + self.aimoffset.pitch)

	ang:RotateAroundAxis(ang:Up(), self.aimoffset.yaw)

    	return pos, ang
    else
	if self:GetOwner():KeyDown(IN_SPEED) then
	    if spronetime == 1 then
		if ads == 0 then
	    	    moveside = -5
		else
		    moveside = -3.5
		end
		spronetime = 0
	    end

	    

    	    pos = pos + ang:Right() * moveside + ang:Up() * movevertical + ang:Forward() * -13.5

	    ang:RotateAroundAxis(ang:Right(), turn + self.aimoffset.pitch)

	    ang:RotateAroundAxis(ang:Up(), self.aimoffset.yaw)

    	    return pos, ang
	end
	spronetime = 1
	
    	pos = pos + ang:Right() * moveside + ang:Up() * movevertical + ang:Forward() * -13.5

	ang:RotateAroundAxis(ang:Right(), turn + self.aimoffset.pitch)

	ang:RotateAroundAxis(ang:Up(), self.aimoffset.yaw)

    	return pos, ang
    end
end