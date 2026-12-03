AddCSLuaFile()
local randsound = math.random(1, 2)
local canfire = 1
-- spawnmenu
SWEP.Spawnable = true
SWEP.PrintName = "Shovel"
SWEP.Base = "weapon_base"
SWEP.Category = "my guns - Melee"

-- viewmodel
SWEP.ViewModel = "models/props_junk/Shovel01a.mdl"
SWEP.WorldModel = "models/props_junk/Shovel01a.mdl"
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
    self:SetHoldType("melee2")
end
local hitmaterials = {
    [MAT_ANTLION] = true,
    [MAT_BLOODYFLESH] = true,
    [MAT_EGGSHELL] = true,
    [MAT_FLESH] = true,
    [MAT_ALIENFLESH] = true
}
-- shoot
function SWEP:PrimaryAttack()
    timer.Simple(0.25, function()
	if canfire == 0 then return end
	local tracepara = {}
	tracepara.start = self:GetOwner():GetShootPos()
        tracepara.endpos = self:GetOwner():GetShootPos() + self:GetOwner():GetAimVector() * 85
	tracepara.filter = self:GetOwner()
	tracepara.mask = MASK_SOLID
	local trace = util.TraceLine(tracepara)
    	if trace.Hit and IsValid(self) and IsValid(self:GetOwner()) then

	    local entity = trace.Entity
	    local dmg = DamageInfo()
	    local dmgvalue = 40
	    dmg:SetDamage(dmgvalue)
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


	    if SERVER then
	    	local keyvalues = trace.Entity:GetKeyValues()
	    	if keyvalues["ExplodeDamage"] then 
	    	    local explodedamage = keyvalues["ExplodeDamage"]
	    	    if keyvalues["ExplodeDamage"] > 0 then
		    	dmg:SetDamage(0)
		    end
	    	end
	    	dmg:SetDamageForce(self:GetOwner():GetAimVector() * 5000)
	    	dmg:SetDamagePosition(trace.HitPos)
	    	dmg:SetAttacker(self:GetOwner())
	    	dmg:SetInflictor(self)
	    	dmg:SetDamageType(DMG_CLUB)

		local fx = EffectData()

		fx:SetOrigin(trace.HitPos)
		fx:SetSurfaceProp(trace.SurfaceProps)
		fx:SetStart(trace.StartPos)
		fx:SetHitBox(trace.HitBox)
		fx:SetDamageType(DMG_CLUB)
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
		util.Effect("Impact", fx)

	    	entity:TakeDamageInfo(dmg)
	    	if hitmaterials[trace.MatType] then
		    util.Effect("BloodImpact", fx)
	    	    randsound = math.random(1, 3)
	    	    if randsound == 1 then
	    	    	self:EmitSound("physics/flesh/flesh_strider_impact_bullet1.wav", 50, 100, 1, CHAN_AUTO)
    			if SERVER then
    			    local extrasound = ents.Create("base_gmodentity")
    			    extrasound:Spawn()
    			    extrasound:SetPos(self:GetOwner():GetShootPos())
			    if IsFirstTimePredicted() then
				randsound = math.random(1, 6)
	    	    		if randsound == 1 then
	    	    		    self:EmitSound("physics/body/body_medium_impact_hard1.wav", 75, 100, 1, CHAN_AUTO)
	    	    		end
	    	    		if randsound == 2 then
	    	    		    self:EmitSound("physics/body/body_medium_impact_hard2.wav", 75, 100, 1, CHAN_AUTO)
	    	    		end
	    	    		if randsound == 3 then
	    	    		    self:EmitSound("physics/body/body_medium_impact_hard3.wav", 75, 100, 1, CHAN_AUTO)
	    	    		end
	    	    		if randsound == 4 then
	    	    		    self:EmitSound("physics/body/body_medium_impact_hard4.wav", 75, 100, 1, CHAN_AUTO)
	    	    		end
	    	    		if randsound == 5 then
	    	    		    self:EmitSound("physics/body/body_medium_impact_hard5.wav", 75, 100, 1, CHAN_AUTO)
	    	    		end
	    	    		if randsound == 6 then
	    	    		    self:EmitSound("physics/body/body_medium_impact_hard6.wav", 75, 100, 1, CHAN_AUTO)
	    	    		end
			    end
    			    extrasound:Remove()
    			end
	    	    end
	    	    if randsound == 2 then
	    	    	self:EmitSound("physics/flesh/flesh_strider_impact_bullet2.wav", 50, 100, 1, CHAN_AUTO)
    			if SERVER then
    			    local extrasound = ents.Create("base_gmodentity")
    			    extrasound:Spawn()
    			    extrasound:SetPos(self:GetOwner():GetShootPos())
			    if IsFirstTimePredicted() then
				randsound = math.random(1, 6)
	    	    		if randsound == 1 then
	    	    		    self:EmitSound("physics/body/body_medium_impact_hard1.wav", 75, 100, 1, CHAN_AUTO)
	    	    		end
	    	    		if randsound == 2 then
	    	    		    self:EmitSound("physics/body/body_medium_impact_hard2.wav", 75, 100, 1, CHAN_AUTO)
	    	    		end
	    	    		if randsound == 3 then
	    	    		    self:EmitSound("physics/body/body_medium_impact_hard3.wav", 75, 100, 1, CHAN_AUTO)
	    	    		end
	    	    		if randsound == 4 then
	    	    		    self:EmitSound("physics/body/body_medium_impact_hard4.wav", 75, 100, 1, CHAN_AUTO)
	    	    		end
	    	    		if randsound == 5 then
	    	    		    self:EmitSound("physics/body/body_medium_impact_hard5.wav", 75, 100, 1, CHAN_AUTO)
	    	    		end
	    	    		if randsound == 6 then
	    	    		    self:EmitSound("physics/body/body_medium_impact_hard6.wav", 75, 100, 1, CHAN_AUTO)
	    	    		end
			    end
    			    extrasound:Remove()
    			end
	    	    end
	    	    if randsound == 3 then
	    	    	self:EmitSound("physics/flesh/flesh_strider_impact_bullet3.wav", 50, 100, 1, CHAN_AUTO)
    			if SERVER then
    			    local extrasound = ents.Create("base_gmodentity")
    			    extrasound:Spawn()
    			    extrasound:SetPos(self:GetOwner():GetShootPos())
			    if IsFirstTimePredicted() then
				randsound = math.random(1, 6)
	    	    		if randsound == 1 then
	    	    		    self:EmitSound("physics/body/body_medium_impact_hard1.wav", 75, 100, 1, CHAN_AUTO)
	    	    		end
	    	    		if randsound == 2 then
	    	    		    self:EmitSound("physics/body/body_medium_impact_hard2.wav", 75, 100, 1, CHAN_AUTO)
	    	    		end
	    	    		if randsound == 3 then
	    	    		    self:EmitSound("physics/body/body_medium_impact_hard3.wav", 75, 100, 1, CHAN_AUTO)
	    	    		end
	    	    		if randsound == 4 then
	    	    		    self:EmitSound("physics/body/body_medium_impact_hard4.wav", 75, 100, 1, CHAN_AUTO)
	    	    		end
	    	    		if randsound == 5 then
	    	    		    self:EmitSound("physics/body/body_medium_impact_hard5.wav", 75, 100, 1, CHAN_AUTO)
	    	    		end
	    	    		if randsound == 6 then
	    	    		    self:EmitSound("physics/body/body_medium_impact_hard6.wav", 75, 100, 1, CHAN_AUTO)
	    	    		end
			    end
    			    extrasound:Remove()
    			end
	    	    end
	    	else
	    	    randsound = math.random(1, 2)
	    	    if randsound == 1 then
	    		self:EmitSound("physics/metal/metal_sheet_impact_bullet2.wav", 70, math.Rand(75, 125), 1, CHAN_AUTO)
	    	    end
	    	    if randsound == 2 then
	    		self:EmitSound("physics/metal/metal_sheet_impact_bullet2.wav", 70, math.Rand(75, 125), 1, CHAN_AUTO)
	    	    end
	    	end
	    end
	end	
    end)
    self:GetOwner():SetAnimation(PLAYER_ATTACK1)
    self:EmitSound("weapons/iceaxe/iceaxe_swing1.wav", 70, 80, 1, CHAN_AUTO)
    self:SetNextPrimaryFire(CurTime() + 2.15)
end

function SWEP:SecondaryAttack()
    return
end

function SWEP:Deploy()
    self:SetNextPrimaryFire(CurTime() + 1.5 / GetConVar("sv_defaultdeployspeed"):GetFloat())
    canfire = 1
    return true
end
function SWEP:Holster()
    canfire = 0
    return true
end

function SWEP:GetViewModelPosition(pos, ang)
    pos = pos + ang:Right() * 7 + ang:Up() * -6 + ang:Forward() * 25
    ang:RotateAroundAxis(ang:Right(), 180)
    ang:RotateAroundAxis(ang:Up(), -10)
    ang:RotateAroundAxis(ang:Forward(), -5)
    return pos, ang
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
            pos = pos + ang:Forward() * 2 + ang:Right() * 1 + ang:Up() * -17
            ang:RotateAroundAxis(ang:Forward(), 0)
            ang:RotateAroundAxis(ang:Right(), 0)
            ang:RotateAroundAxis(ang:Up(), 0)
            
            self.WMProp:SetRenderOrigin(pos)
            self.WMProp:SetRenderAngles(ang)
        end
        
        self.WMProp:DrawModel()
    end
end
