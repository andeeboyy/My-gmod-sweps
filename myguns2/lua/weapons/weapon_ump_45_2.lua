AddCSLuaFile()

CreateConVar("sv_myguns2_enabled", 1)
SWEP.canchamber = 0

SWEP.timerRunning = 0

SWEP.moveside = 0

SWEP.movevertical = 0

SWEP.turnhorizontal = 0

SWEP.turn = 0

SWEP.AccuracyMeter = 0

SWEP.ads = 0

SWEP.canads = 1

SWEP.mode = 1

SWEP.canceled = 0

SWEP.emptyshot = 0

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
SWEP.PrintName = "UMP-45"
SWEP.Purpose = "Heckler & Koch UMP45\nSecondary attack to ADS.\n Secondary attack while sprinting cycles through full-auto, semi-auto, and burst."
SWEP.Base = "weapon_base"
SWEP.Category = "my guns 2 - Submachine Guns"

-- viewself.model

SWEP.ViewModel = "models/weapons/cstrike/c_smg_ump45.mdl"
SWEP.WorldModel = "models/weapons/w_smg_ump45.mdl"
SWEP.UseHands = true
SWEP.ViewModelFov = 50
-- slots

SWEP.SlotPos = 3
SWEP.Slot = 2

-- stats
SWEP.AccurateCrossHair = true
SWEP.Primary.Ammo = "pistol"
SWEP.Primary.ClipSize = 25
SWEP.Primary.DefaultClip = 25
SWEP.Primary.Automatic = true

-- secondary

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

-- function stuff

-- anim
function SWEP:Initialize()
    self:SetDeploySpeed(0.8)
    self.aimoffset = Angle(0, 0, 0)
    self.aimspeed = Angle(0, 0, 0)
    self:SetHoldType("smg")
end


-- shoot
function SWEP:PrimaryAttack()


    if self:GetOwner():KeyDown(IN_SPEED) then return end

    if (self.mode == 2 or self.mode == 3) and self.shot == 1 then return end

    local function shoot(burst)
	if !IsValid(self) or !IsValid(self:GetOwner()) then return end
    	if self:Clip1() < 1 then
	    if self.emptyshot == 0 and self.shot == 0 and burst == 0 then
	    	self:EmitSound("weapons/pistol/pistol_empty.wav", 50, 100, 1, CHAN_WEAPON)
	    	self.emptyshot = 1
	    	self.shot = 1
	    end
	    self:SetNextPrimaryFire(CurTime() + 0.1)
	    return
    	else
	    self.emptyshot = 0
    	end
	self.shot = 1
        local bullet = {}
	    bullet.Damage = 35
	    bullet.Attacker = self:GetOwner()
	    bullet.Inflictor = self
	    bullet.Tracer = 0
	    bullet.Num = 1
	    bullet.Force = 3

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
	    self.AccuracyMeter = math.Clamp(self.AccuracyMeter + 0.0075, 0, 0.035)
        self:FireBullets(bullet)
        local vm = self:GetOwner():GetViewModel()
        self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
        idletime = CurTime() + 0.25
        self:GetOwner():SetAnimation(PLAYER_ATTACK1)
        self:EmitSound("weapons/smg1/smg1_fire1.wav", 140, 80, 1, CHAN_WEAPON)
    	playsoundent(self, "weapons/shotgun/shotgun_fire6.wav", 140, 125, 1)

        self:TakePrimaryAmmo(1)
    	if !self:GetOwner():IsNPC() then
	    if self.ads == 0 then
            	self:GetOwner():SetEyeAngles(self:GetOwner():EyeAngles() + Angle(math.Rand(-4.35, -1.5), math.Rand(-1, 1), 0))
	    else
	    	self:GetOwner():SetEyeAngles(self:GetOwner():EyeAngles() + Angle(math.Rand(-1.5, -0.5), math.Rand(-1, 1), 0))
	    end
    	end
    end
    if self.mode == 3 then
	shoot(0)
	timer.Simple(0.1, function()
	    shoot(1)
	end)
	self:SetNextPrimaryFire(CurTime() + 0.3)
    else
	shoot(0)
	if self.mode == 1 then
	    self:SetNextPrimaryFire(CurTime() + 0.1)
	else
	    self:SetNextPrimaryFire(CurTime() + 0.125)
	end
    end
end

function SWEP:SecondaryAttack()
    if self:GetOwner():KeyDown(IN_SPEED) then
	self.mode = self.mode + 1
	if self.mode > 3 then
	    self.mode = 1
	end

	if self.mode == 1 then
	    self:EmitSound("weapons/ar2/ar2_empty.wav", 50, 100, 1, CHAN_WEAPON)
	    self:GetOwner():PrintMessage(HUD_PRINTCENTER, "Full-Auto")
	end
	if self.mode == 2 then
	    self:EmitSound("weapons/ar2/ar2_empty.wav", 50, 100, 1, CHAN_WEAPON)
	    self:GetOwner():PrintMessage(HUD_PRINTCENTER, "Semi-Auto")
	end
	if self.mode == 3 then
	    self:EmitSound("weapons/ar2/ar2_empty.wav", 50, 100, 1, CHAN_WEAPON)
	    self:GetOwner():PrintMessage(HUD_PRINTCENTER, "Burst")
	end
	self:SetNextSecondaryFire(CurTime() + 0.5)
	self:SetNextPrimaryFire(CurTime() + 0.5)
    end
end

-- reload the magazine to shoot more bullets
local sprinton = 1
function SWEP:Reload()
    if self:Ammo1() > 0 and self:Clip1() < self:GetMaxClip1() and !self:GetOwner():KeyDown(IN_SPEED) and self.ads == 0 then
        self:GetOwner():SetAnimation(PLAYER_RELOAD)
    end
    if self:Ammo1() == 0 or self:GetOwner():KeyDown(IN_SPEED) or CLIENT or self.ads == 1 or self.moveside < -5 or self.moveside > -3 or self.turn < 0 then return end
    self.shot = 0
    self:DefaultReload(ACT_VM_RELOAD)
    if self:Clip1() < self:GetMaxClip1() then
	if SERVER then
	    self:GetOwner():SprintDisable()
	end
	self:SetHoldType("ar2")
	sprinton = 0
	self:GetOwner():SetFOV(0, 0, self)
    	self.movevertical = 0
    	self.moveside = 0
	self.ads = 0
	self.canads = 0
	self.canceled = 0
	self.turn = 0
	self:SetNextPrimaryFire(CurTime() + 3)
	self.timerRunning = self.timerRunning + 1
	timer.Simple(1.95, function()
	    if IsValid(self) and self.timerRunning < 2 then
	    	self.canchamber = 1
	    end
	    if IsValid(self) then
	    	self.timerRunning = self.timerRunning - 1
	    end
	end)
	timer.Simple(2.05, function()
	    if IsValid(self) then
	    	self.canchamber = 0
	    end
	end)
    	timer.Simple(2, function()
	    if IsValid(self) and self.canchamber == 1 and self.canceled == 0 then
		self.canads = 1
		if SERVER and IsValid(self) and IsValid(self:GetOwner()) then
		    self:GetOwner():SprintEnable()
		end
		sprinton = 1
	    end
	end)
    end
end


function SWEP:Holster()
    self.shot = 0
    if sprinton == 0 then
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

    self:GetOwner():SetFOV(0, 0, self)
    self.canchamber = 0
    self.movevertical = 0
    self.moveside = 0
    self.canceled = 1
    self.ads = 0
    self.turn = 0
    if SERVER then
    	self:GetOwner():CrosshairEnable()
    end
    return true
end

SWEP.timerRunning2 = 0

SWEP.cansetads = 0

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

    self.canceled = 1
    self:SetHoldType("smg")
    return true
end

function SWEP:Think()
    if self.AccuracyMeter > 0.0001 then
	self.AccuracyMeter = math.max(0, self.AccuracyMeter - (0.03 * FrameTime()))
    end

    if self:GetOwner():KeyPressed(IN_ATTACK2) and self.canads == 1 and !self:GetOwner():KeyDown(IN_SPEED) then
	self.ads = 1
	self:SetNextPrimaryFire(CurTime() + 0.3)
	self:EmitSound("player/footsteps/sand1.wav", 50, 100, 1, CHAN_BODY)
	self:GetOwner():SetFOV(70, 0.35, self)
	self.moveside = -4.25
	self.movevertical = 3
	self.turn = 0

    end
 
    if self:GetOwner():KeyReleased(IN_ATTACK2) or self:GetOwner():KeyPressed(IN_SPEED) then
	self:SetNextPrimaryFire(CurTime() + 0.4)
	self.ads = 0
	self:GetOwner():SetFOV(0, 0.25, self)

	if !self:GetOwner():KeyDown(IN_SPEED) and self.canads == 1 then
	    self:EmitSound("player/footsteps/sand4.wav", 50, 100, 1, CHAN_BODY)
	    self.moveside = -6.62
	    self.movevertical = 2.25
	    self.turn = 2.25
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
	self:SetHoldType("smg")
	self:SetNextPrimaryFire(CurTime() + 0.4)
    end

    if self:GetOwner():KeyReleased(IN_ATTACK) then
	self.shot = 0
    end

    if self:GetOwner():KeyDown(IN_ATTACK2) and self.ads == 1 and !self:GetOwner():KeyDown(IN_SPEED) then

	local eyeangles = self:GetOwner():EyeAngles()

	self.aimoffset.pitch = Lerp(4 * FrameTime(), self.aimoffset.pitch, 0)
	self.aimoffset.yaw = Lerp(4 * FrameTime(), self.aimoffset.yaw, 0)
	self.aimoffset.roll = Lerp(4 * FrameTime(), self.aimoffset.roll, 0)

	self.turn = math.Approach(self.turn, -1.6, 5 * FrameTime())
	self.moveside = math.Approach(self.moveside, -8.85, 12 * FrameTime())
	self.movevertical = math.Approach(self.movevertical, 4.5, 5 * FrameTime())
	self.turnhorizontal = math.Approach(self.turnhorizontal, -0.35, 10 * FrameTime())
	
	if self:GetOwner():Crouching() then
	    self:SetHoldType("smg")
	else
	    self:SetHoldType("rpg")
	end
    else
	if self:GetOwner():KeyDown(IN_SPEED) then
	    self.moveside = math.Approach(self.moveside, -1, 5 * FrameTime())
	    self.movevertical = math.Approach(self.movevertical, 6, 5 * FrameTime())
	    self.turnhorizontal = math.Approach(self.turnhorizontal, 0, 10 * FrameTime())
	    self.turn = math.Approach(self.turn, -10, 15 * FrameTime())
	else
	    self:SetHoldType("smg")
	    self.turn = math.Approach(self.turn, 0, 10 * FrameTime())
	    self.turnhorizontal = math.Approach(self.turnhorizontal, 0, 10 * FrameTime())
	    self.moveside = math.Approach(self.moveside, -5, 7.5 * FrameTime())
	    self.movevertical = math.Approach(self.movevertical, 3, 3.5 * FrameTime())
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

SWEP.spronetime = 1
function SWEP:GetViewModelPosition(pos, ang)
    if self:GetOwner():KeyDown(IN_ATTACK2) and self.ads == 1 and !self:GetOwner():KeyDown(IN_SPEED) then
	self.spronetime = 1


	

    	pos = pos + ang:Right() * self.moveside + ang:Up() * self.movevertical + ang:Forward() * -8

	ang:RotateAroundAxis(ang:Right(), self.turn + self.aimoffset.pitch)

	ang:RotateAroundAxis(ang:Up(), self.turnhorizontal + self.aimoffset.yaw)

    	return pos, ang
    else
	if self:GetOwner():KeyDown(IN_SPEED) then
	    if self.spronetime == 1 then
		if self.ads == 0 then
	    	    self.moveside = -4.25
		else
		    self.moveside = -6.62
		end
		self.spronetime = 0
	    end

	    

    	    pos = pos + ang:Right() * self.moveside + ang:Up() * self.movevertical + ang:Forward() * -8

	    ang:RotateAroundAxis(ang:Right(), self.turn + self.aimoffset.pitch)

	    ang:RotateAroundAxis(ang:Up(), self.turnhorizontal + self.aimoffset.yaw)

    	    return pos, ang
	end
	self.spronetime = 1

	

    	pos = pos + ang:Right() * self.moveside + ang:Up() * self.movevertical + ang:Forward() * -8

	ang:RotateAroundAxis(ang:Right(), self.turn + self.aimoffset.pitch)

	ang:RotateAroundAxis(ang:Up(), self.turnhorizontal + self.aimoffset.yaw)
    	return pos, ang
    end
end