AddCSLuaFile()
-- my first melee weapon!, based on the mp5.
local randsound = math.random(1, 4)
local canfire = 1

-- spawnmenu
SWEP.Spawnable = true
SWEP.PrintName = "Knife"
SWEP.Purpose = "Hold down reload to slash.\nSecondary attack does a fast stab, but shorter."
SWEP.Base = "weapon_base"
SWEP.Category = "my guns - Melee"

-- viewmodel
SWEP.ViewModel = "models/weapons/cstrike/c_knife_t.mdl"
SWEP.WorldModel = "models/weapons/w_knife_t.mdl"
SWEP.UseHands = true
SWEP.ViewModelFov = 50
-- slots

SWEP.SlotPos = 1
SWEP.Slot = 0

-- stats
SWEP.AccurateCrossHair = true
SWEP.Primary.Ammo = "none"
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true

-- secondary

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = true
SWEP.Secondary.Ammo        = "none"

-- function stuff

-- anim
function SWEP:Initialize()
    self:SetHoldType("knife")
    self.stabcooldown = CurTime()
end

local function callback(attacker, table, dmg)
    dmg:SetDamageType(DMG_SLASH)
end

local hitmaterials = {
    [MAT_ANTLION] = true,
    [MAT_BLOODYFLESH] = true,
    [MAT_EGGSHELL] = true,
    [MAT_FLESH] = true,
    [MAT_ALIENFLESH] = true
}
-- shoot
function SWEP:Attack(delay, cooldown, cooldown2, damage, dist, pitch, anim)
    self:SetNextPrimaryFire(CurTime() + cooldown)
    self:SetNextSecondaryFire(CurTime() + cooldown2)
    timer.Simple(delay, function()
        if canfire == 0 then return end
	local tracepara = {}
	tracepara.start = self:GetOwner():GetShootPos()
        tracepara.endpos = self:GetOwner():GetShootPos() + self:GetOwner():GetAimVector() * dist
	tracepara.filter = self:GetOwner()
	tracepara.mask = MASK_SOLID
	local trace = util.TraceLine(tracepara)
    	if trace.Hit and IsValid(self) and IsValid(self:GetOwner()) then

	    local entity = trace.Entity
	    local dmg = DamageInfo()
	    local dmgvalue = damage
	    dmg:SetDamage(dmgvalue)
	    if SERVER then
	    	local keyvalues = trace.Entity:GetKeyValues()
	    	if keyvalues["ExplodeDamage"] then 
	    	    local explodedamage = keyvalues["ExplodeDamage"]
	    	    if keyvalues["ExplodeDamage"] > 0 then
		    	dmg:SetDamage(0)
		    end
	    	end
	    	if trace.HitGroup == HITGROUP_HEAD then
		    dmg:SetDamage(dmgvalue * 2)
	        else
		    if trace.HitGroup > 3 then
		    	dmg:SetDamage(dmgvalue * 0.25)
		    else
		    	if trace.HitGroup == 10 then
			    dmg:SetDamage(dmgvalue * 0.01)
		    	end
		    end
	    	end
	    	dmg:SetDamageForce(self:GetOwner():GetAimVector() * 500)
	    	dmg:SetDamagePosition(trace.HitPos)
	    	dmg:SetAttacker(self:GetOwner())
	    	dmg:SetInflictor(self)
	    	dmg:SetDamageType(DMG_SLASH)

		local fx = EffectData()
		fx:SetOrigin(trace.HitPos)
		fx:SetSurfaceProp(trace.SurfaceProps)
		fx:SetStart(trace.StartPos)
		fx:SetHitBox(trace.HitBox)
		fx:SetDamageType(DMG_SLASH)
		fx:SetEntity(trace.Entity)
		local clr = trace.Entity:GetBloodColor()
		if clr then
		    fx:SetColor(clr)
		else
		    local bloodmatclr = {
			[MAT_FLESH] = BLOOD_COLOR_RED,
			[MAT_BLOODYFLESH] = BLOOD_COLOR_RED,
			[MAT_ALIENFLESH] = BLOOD_COLOR_YELLOW,
			[MAT_ANTLION] = BLOOD_COLOR_ANTLION
		    }
		    fx:SetColor(bloodmatclr[trace.MatType] or DONT_BLEED)
		end
	    	entity:TakeDamageInfo(dmg)

	    	if hitmaterials[trace.MatType] then
	    	    randsound = math.random(1, 2)
		    util.Effect("BloodImpact", fx)
		    fx:SetDamageType(DMG_BULLET)
	    	    if randsound == 1 then
	    	    	self:EmitSound("weapons/crossbow/hitbod1.wav", 50, pitch, 1, CHAN_AUTO)
	    	    end
	    	    if randsound == 2 then
	    	    	self:EmitSound("weapons/crossbow/hitbod2.wav", 50, pitch, 1, CHAN_AUTO)
	    	    end
	    	else
	            self:EmitSound("weapons/crossbow/hit1.wav", 60, pitch, 1, CHAN_AUTO)
	    	end

		util.Effect("Impact", fx)

	    end
	end
    end)
    self:SendWeaponAnim(anim)
    self:GetOwner():SetAnimation(PLAYER_ATTACK1)
    self:EmitSound("npc/vort/claw_swing2.wav", 50, 100, 1, CHAN_AUTO)
end

function SWEP:PrimaryAttack()
    if self:GetOwner():KeyDown(IN_RELOAD) and self.stabcooldown < CurTime() then
	self.stabcooldown = CurTime() + 0.6
	self:Attack(0.2, 0.6, 0.8, 25, 65, 100, ACT_VM_PRIMARYATTACK)
    else
	if self.stabcooldown ~= nil and self.stabcooldown + 0.075 < CurTime() then
	    self:Attack(0.1, 0.675, 0.8, 35, 72.5, 110, ACT_VM_MISSCENTER)
	end
    end
end
function SWEP:SecondaryAttack()
    self:Attack(0.05, 0.8, 0.8, 50, 60, 125, ACT_VM_SECONDARYATTACK)
end

function SWEP:Deploy()
    canfire = 1
    return true
end
function SWEP:Holster()
    canfire = 0
    return true
end

function SWEP:GetViewModelPosition(pos, ang)
    pos = pos + ang:Right() * 1 + ang:Up() * -2 + ang:Forward() * -2
    return pos, ang
end