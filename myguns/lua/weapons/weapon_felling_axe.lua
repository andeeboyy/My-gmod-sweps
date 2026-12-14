AddCSLuaFile()
local randsound = math.random(1, 2)
local canfire = 1

local function TransferBodygroups(source, target)
    for i, bg in ipairs(source:GetBodyGroups()) do
	local id = bg.id
	local state = source:GetBodygroup(id)
	target:SetBodygroup(id, state)
    end

    if target.SetSkin and source.GetSkin then
	target:SetSkin(source:GetSkin())
    end
end

-- spawnmenu
SWEP.Spawnable = true
SWEP.PrintName = "Felling Axe"
SWEP.Purpose = "Not just for cutting down trees.\n\nThis can bust down doors, and also chop things up."
SWEP.Base = "weapon_base"
SWEP.Category = "my guns - Melee"

-- viewmodel
SWEP.ViewModel = "models/props_forest/axe.mdl"
SWEP.WorldModel = "models/props_forest/axe.mdl"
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



local function playsoundent(ent, soundname, sndlevel, pitch, vol, channel, dsp, filter)
    if SERVER then
    	local extrasound = ents.Create("base_gmodentity")
    	extrasound:Spawn()
	extrasound:SetNoDraw(true)
	extrasound:SetPos(ent:WorldSpaceCenter())
	extrasound:SetParent(ent)
	if IsFirstTimePredicted() then
	    extrasound:EmitSound(soundname, sndlevel, pitch, vol, dsp, filter)
	end
	timer.Simple((SoundDuration(soundname) * 100) / pitch, function()
	    if IsValid(extrasound) then
    	    	extrasound:Remove()
	    end
	end)
    end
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
    timer.Simple(0.45, function()
	if canfire == 0 then return end
	local tracepara = {}
	tracepara.start = self:GetOwner():GetShootPos()
        tracepara.endpos = self:GetOwner():GetShootPos() + self:GetOwner():GetAimVector() * 75
	tracepara.filter = self:GetOwner()
	tracepara.mask = MASK_SOLID
	local trace = util.TraceLine(tracepara)
    	if trace.Hit and IsValid(self) and IsValid(self:GetOwner()) then

	    local entity = trace.Entity
	    local dmg = DamageInfo()
	    local dmgvalue = 65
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
	    	dmg:SetDamageForce(self:GetOwner():GetAimVector() * 10000)
	    	dmg:SetDamagePosition(trace.HitPos)
	    	dmg:SetAttacker(self:GetOwner())
	    	dmg:SetInflictor(self)
	    	dmg:SetDamageType(DMG_CLUB + DMG_SLASH)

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
		local function sound()
		    randsound = math.random(1, 2)
	    	    if randsound == 1 then
			playsoundent(self, "player/pl_fallpain1.wav", 125, 100, 1, CHAN_AUTO)
	    	    end
	    	    if randsound == 2 then
	    	    	playsoundent(self, "player/pl_fallpain3.wav", 125, 100, 1, CHAN_AUTO)
	    	    end
		end
		local function sound2()
		    randsound = math.random(1, 3)
	    	    if randsound == 1 then
			playsoundent(self, "physics/metal/metal_canister_impact_hard1.wav", 125, 100, 1, CHAN_AUTO)
	    	    end
	    	    if randsound == 2 then
	    	    	playsoundent(self, "physics/metal/metal_canister_impact_hard2.wav", 125, 100, 1, CHAN_AUTO)
	    	    end
	    	    if randsound == 3 then
	    	    	playsoundent(self, "physics/metal/metal_canister_impact_hard3.wav", 125, 100, 1, CHAN_AUTO)
	    	    end
		end
	    	if hitmaterials[trace.MatType] then
		    util.Effect("BloodImpact", fx)
		    fx:SetDamageType(DMG_BULLET)
	    	    randsound = math.random(1, 3)
	    	    if randsound == 1 then
	    	    	self:EmitSound("physics/flesh/flesh_strider_impact_bullet1.wav", 50, 100, 1, CHAN_AUTO)
  			sound()
	    	    end
	    	    if randsound == 2 then
	    	    	self:EmitSound("physics/flesh/flesh_strider_impact_bullet2.wav", 50, 100, 1, CHAN_AUTO)
  			sound()
	    	    end
	    	    if randsound == 3 then
	    	    	self:EmitSound("physics/flesh/flesh_strider_impact_bullet3.wav", 50, 100, 1, CHAN_AUTO)
   			sound()
	    	    end
	    	else
	    	    randsound = math.random(1, 2)
	    	    if randsound == 1 then
	    		self:EmitSound("physics/flesh/flesh_strider_impact_bullet1.wav", 50, 100, 1, CHAN_AUTO)
			sound2()
	    	    end
	    	    if randsound == 2 then
	    		self:EmitSound("physics/flesh/flesh_strider_impact_bullet2.wav", 50, 100, 1, CHAN_AUTO)
			sound2()
	    	    end
	    	    if randsound == 3 then
	    		self:EmitSound("physics/flesh/flesh_strider_impact_bullet3.wav", 50, 100, 1, CHAN_AUTO)
			sound2()
	    	    end
	    	end
		util.Effect("Impact", fx)
		function GetBoxVolume(minsize, maxsize)
		    local boundsX = maxsize.x - minsize.x
		    local boundsY = maxsize.y - minsize.y
		    local boundsZ = maxsize.z - minsize.z
		    return boundsX * boundsY * boundsZ
		end
		if (entity:GetClass() == "func_door_rotating" or entity:GetClass() == "func_door") and GetBoxVolume(entity:GetCollisionBounds()) < 1000000 then
		    local model = entity:GetModel()
		    
		    local brokendoor = ents.Create("func_physbox")
		    brokendoor:SetModel(model)
		    brokendoor:SetPos(entity:GetPos())
		    brokendoor:SetAngles(entity:GetAngles())
		    brokendoor:SetName(entity:GetName())
		    brokendoor:SetHealth(200)
		    local mat = trace.MatType
		    if mat == MAT_GLASS then
		        brokendoor:SetKeyValue("material", 0)
	            elseif mat == MAT_WOOD then
		        brokendoor:SetKeyValue("material", 1)
		    elseif mat == MAT_METAL or mat == MAT_VENT or mat then
		        brokendoor:SetKeyValue("material", 2)
		    elseif hitmaterials[mat] then
		        brokendoor:SetKeyValue("material", 3)
		    elseif mat == MAT_CONCRETE then
		        brokendoor:SetKeyValue("material", 4)
		    elseif mat == MAT_TILE then
		        brokendoor:SetKeyValue("material", 5)
	            elseif mat == MAT_COMPUTER then
		        brokendoor:SetKeyValue("material", 6)
		    elseif mat == MAT_DIRT or mat == MAT_GRASS then
		        brokendoor:SetKeyValue("material", 8)
		    else
		        brokendoor:SetKeyValue("material", 10)
		    end
		    for _, child in ipairs(entity:GetChildren()) do
			child:SetParent()
			child:SetParent(brokendoor)
		    end

		    entity:Remove()
		    brokendoor:Spawn()
		    local physobj = brokendoor:GetPhysicsObject()
		    if IsValid(physobj) then
			brokendoor:SetHealth(physobj:GetMass())
			physobj:Wake()
		    	physobj:ApplyForceCenter(self:GetOwner():GetAimVector() * 35000)
		    end
		    brokendoor:EmitSound("physics/wood/wood_panel_impact_hard1.wav", 125, 100, 1, CHAN_AUTO)
		end
		if entity:GetClass() == "prop_door_rotating" and GetBoxVolume(entity:GetCollisionBounds()) < 1000000 then
		    local model = entity:GetModel()
		    
		    local brokendoor = ents.Create("prop_physics_override")
		    brokendoor:SetModel(model)
		    brokendoor:SetPos(entity:GetPos())
		    brokendoor:SetAngles(entity:GetAngles())
		    brokendoor:SetName(entity:GetName())
		    brokendoor:SetKeyValue("health", 200)
		    TransferBodygroups(entity, brokendoor)
		    entity:Remove()
		    brokendoor:Spawn()
		    local physobj = brokendoor:GetPhysicsObject()
		    if IsValid(physobj) then
			brokendoor:SetHealth(physobj:GetMass())
			physobj:Wake()
		    	physobj:ApplyForceCenter(self:GetOwner():GetAimVector() * 35000)
		    end
		    brokendoor:EmitSound("physics/wood/wood_panel_impact_hard1.wav", 125, 100, 1, CHAN_AUTO)
		end
	    end
	end	
    end)
    self:GetOwner():SetAnimation(PLAYER_ATTACK1)
    randsound = math.random(1, 2)
    if randsound == 1 then
    	self:EmitSound("npc/zombie/claw_miss1.wav", 100, 80, 1, CHAN_AUTO)
    else
	self:EmitSound("npc/zombie/claw_miss2.wav", 100, 80, 1, CHAN_AUTO)
    end
    self:SetNextPrimaryFire(CurTime() + 1.5)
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
    ang:RotateAroundAxis(ang:Right(), 0)
    ang:RotateAroundAxis(ang:Up(), 10)
    ang:RotateAroundAxis(ang:Forward(), -100)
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
            pos = pos + ang:Forward() * 2 + ang:Right() * 1 + ang:Up() * -5
            ang:RotateAroundAxis(ang:Forward(), 90)
            ang:RotateAroundAxis(ang:Right(), 0)
            ang:RotateAroundAxis(ang:Up(), 0)
            
            self.WMProp:SetRenderOrigin(pos)
            self.WMProp:SetRenderAngles(ang)
        end
        
        self.WMProp:DrawModel()
    end
end
