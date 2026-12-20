AddCSLuaFile()

CreateConVar("sv_myguns2_enabled", 1)

SWEP.timeleft = 0
SWEP.reloading = 0

SWEP.moveside = 0

SWEP.reloaded = 0

SWEP.movevertical = 0

SWEP.turn = 0

SWEP.turnhorizontal = 0

SWEP.AccuracyMeter = 0

SWEP.ads = 0

SWEP.canads = 1

SWEP.sprinton = 1

SWEP.candothing = 1

SWEP.spronetime = 1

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
SWEP.PrintName = "Benelli M4"
SWEP.Purpose = "Benelli M4 Super 90\nSecondary Attack to ADS"
SWEP.Base = "weapon_base"
SWEP.Category = "my guns 2 - Shotguns"

-- viewmodel

SWEP.ViewModel = "models/weapons/cstrike/c_shot_xm1014.mdl"
SWEP.WorldModel = "models/weapons/w_shot_xm1014.mdl"
SWEP.UseHands = true
SWEP.ViewModelFov = 50

-- slots

SWEP.SlotPos = 1
SWEP.Slot = 3

-- stats

SWEP.AccurateCrossHair = true
SWEP.Primary.Ammo = "Buckshot"
SWEP.Primary.ClipSize = 7
SWEP.Primary.DefaultClip = 7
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
    if self.reloading == 1 then
	self.reloading = 0
	self:SetNextPrimaryFire(CurTime() + 1.25)
	return
    end
    if self:GetSequenceActivity(self:GetSequence()) == 183 and CLIENT then
	self.reloading = 0
	self:SetNextPrimaryFire(CurTime() + 1.25)
	return
    end
    if self:Clip1() < 1 then
	self:EmitSound("weapons/shotgun/shotgun_empty.wav", 50, 100, 1, CHAN_WEAPON)
	self:SetNextPrimaryFire(CurTime() + 0.1)
	return
    end

    if self:GetOwner():KeyDown(IN_SPEED) then return end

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
	bullet.Spread = Vector(self.AccuracyMeter, self.AccuracyMeter, self.AccuracyMeter)
    self:FireBullets(bullet)
    self.AccuracyMeter = math.Clamp(self.AccuracyMeter + 0.015, 0, 0.03)
    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    self:GetOwner():SetAnimation(PLAYER_ATTACK1)
    self:EmitSound("weapons/shotgun/shotgun_fire6.wav", 140, 80, 1)
    playsoundent(self, "weapons/shotgun/shotgun_dbl_fire.wav", 140, 100, 1)

    self:SetNextPrimaryFire(CurTime() + 0.125)
    self:TakePrimaryAmmo(1)
    if !self:GetOwner():IsNPC() then
    	if self.ads == 1 then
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

function SWEP:Reload()
    if self:Ammo1() == 0 or self:GetOwner():KeyDown(IN_SPEED) or CLIENT or self.ads == 1 or self.moveside < -5 or self.moveside > -3 or self.turn < 0 or self.reloaded == 1 then
	return
    end
    if self:Clip1() > self:GetMaxClip1() - 1 then return end
    if self.reloading == 1 then
	return
    else
	if self:Ammo1() == 0 then
	    return
	end
	self.reloaded = 1
    	self.movevertical = 0
    	self.moveside = 0
	self.ads = 0
	self.canads = 0
	canceled = 0
	self.turn = 0
	self.reloading = 1
        self:SetHoldType("Shotgun")
	self:SendWeaponAnim(ACT_SHOTGUN_RELOAD_START)
	self:ReloadLoop()
    end
end
function SWEP:ReloadLoop()
    if IsValid(self) and IsValid(self:GetOwner()) and self:Ammo1() == 1 then
	self:SetNextPrimaryFire(CurTime() + (1.25 + 0.45))
	self.reloading = 0
    end

    if IsValid(self) and IsValid(self:GetOwner()) and self:Clip1() > self:GetMaxClip1() - 1 then
	self:SetNextPrimaryFire(CurTime() + (1.25 + 0.45))
	self.reloading = 0
    end
    timer.Simple(0.45, function()
        self.canads = 0
	if SERVER and IsValid(self) and IsValid(self:GetOwner()) then
	    self:GetOwner():SprintDisable()
	end
	if self.reloading == 0 and IsValid(self) and IsValid(self:GetOwner()) then
	    self.canads = 1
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
	    	self:EmitSound("weapons/shotgun/shotgun_reload1.wav", 100, 120, 1, CHAN_WEAPON)
	    end
	    if randsound == 2 and IsValid(self) and IsValid(self:GetOwner()) then
	    	self:EmitSound("weapons/shotgun/shotgun_reload2.wav", 100, 120, 1, CHAN_WEAPON)
	    end
	    if randsound == 3 and IsValid(self) and IsValid(self:GetOwner()) then
	    	self:EmitSound("weapons/shotgun/shotgun_reload3.wav", 100, 120, 1, CHAN_WEAPON)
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
    self.canads = 1
    self.movevertical = 0
    self.moveside = 0
    self.ads = 0
    self.reloaded = 0
    self.turn = 0
    self.reloading = 0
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
    if self.AccuracyMeter > 0.012 then
	self.AccuracyMeter = math.max(0, self.AccuracyMeter - (0.015 * FrameTime()))
    end

    if self:GetOwner():KeyPressed(IN_ATTACK2) and self.canads == 1 and !self:GetOwner():KeyDown(IN_SPEED) then
	self.ads = 1
	self:SetNextPrimaryFire(CurTime() + 0.25)
	self:EmitSound("player/footsteps/sand1.wav", 50, 100, 1, CHAN_BODY)
	self:GetOwner():SetFOV(70, 0.35, self)
	self.moveside = -4.25
	self.movevertical = 3
	self.turn = 0
    end
 
    if self:GetOwner():KeyReleased(IN_ATTACK2) or self:GetOwner():KeyPressed(IN_SPEED) then
	self:SetNextPrimaryFire(CurTime() + 0.3)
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

    if self:GetOwner():KeyReleased(IN_RELOAD) then
	self.reloaded = 0
    end

    if self:GetOwner():KeyReleased(IN_SPEED) then
	self:SetHoldType("ar2")
	self:SetNextPrimaryFire(CurTime() + 0.4)
    end

    if self:GetOwner():KeyDown(IN_ATTACK2) and self.ads == 1 and !self:GetOwner():KeyDown(IN_SPEED) then

	local eyeangles = self:GetOwner():EyeAngles()

	self.aimoffset.pitch = Lerp(3.5 * FrameTime(), self.aimoffset.pitch, 0)
	self.aimoffset.yaw = Lerp(3.5 * FrameTime(), self.aimoffset.yaw, 0)
	self.aimoffset.roll = Lerp(3.5 * FrameTime(), self.aimoffset.roll, 0)

	self.turn = math.Approach(self.turn, 0, 5 * FrameTime())
	self.moveside = math.Approach(self.moveside, -6.985, 10 * FrameTime())
	self.movevertical = math.Approach(self.movevertical, 2.625, 5 * FrameTime())
	self.turnhorizontal = math.Approach(self.turnhorizontal, -0.7265, 10 * FrameTime())
	
	if self:GetOwner():Crouching() then
	    self:SetHoldType("ar2")
	else
	    self:SetHoldType("rpg")
	end
    else
	if self:GetOwner():KeyDown(IN_SPEED) then
	    self.moveside = math.Approach(self.moveside, -1, 5 * FrameTime())
	    self.movevertical = math.Approach(self.movevertical, 1, 5 * FrameTime())
	    self.turn = math.Approach(self.turn, -10, 15 * FrameTime())
	    self.turnhorizontal = math.Approach(self.turnhorizontal, 0, 10 * FrameTime())
	else
	    self:SetHoldType("ar2")
	    self.turn = math.Approach(self.turn, 0, 10 * FrameTime())
	    self.turnhorizontal = math.Approach(self.turnhorizontal, 0, 10 * FrameTime())
	    self.moveside = math.Approach(self.moveside, -4.5, 7.5 * FrameTime())
	    self.movevertical = math.Approach(self.movevertical, 2, 3.5 * FrameTime())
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


function SWEP:GetViewModelPosition(pos, ang)
    if self:GetOwner():KeyDown(IN_ATTACK2) and self.ads == 1 and !self:GetOwner():KeyDown(IN_SPEED) then
	self.spronetime = 1


	

    	pos = pos + ang:Right() * self.moveside + ang:Up() * self.movevertical + ang:Forward() * -13.5

	ang:RotateAroundAxis(ang:Right(), self.turn + self.aimoffset.pitch)

	ang:RotateAroundAxis(ang:Up(), self.turnhorizontal + self.aimoffset.yaw)

    	return pos, ang
    else
	if self:GetOwner():KeyDown(IN_SPEED) then
	    if self.spronetime == 1 then
		if self.ads == 0 then
	    	    self.moveside = -5
		else
		    self.moveside = -3.5
		end
		self.spronetime = 0
	    end

	    

    	    pos = pos + ang:Right() * self.moveside + ang:Up() * self.movevertical + ang:Forward() * -13.5


	    ang:RotateAroundAxis(ang:Right(), self.turn + self.aimoffset.pitch)

	    ang:RotateAroundAxis(ang:Up(), self.turnhorizontal + self.aimoffset.yaw)

    	    return pos, ang
	end
	self.spronetime = 1

	

    	pos = pos + ang:Right() * self.moveside + ang:Up() * self.movevertical + ang:Forward() * -13.5


	ang:RotateAroundAxis(ang:Right(), self.turn + self.aimoffset.pitch)

	ang:RotateAroundAxis(ang:Up(), self.turnhorizontal + self.aimoffset.yaw)

    	return pos, ang
    end
end