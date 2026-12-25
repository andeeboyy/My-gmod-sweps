AddCSLuaFile()

CreateConVar("sv_myguns2_enabled", 1)

SWEP.AccuracyMeter = 0

SWEP.reloading = 0

SWEP.moveside = 0

SWEP.movevertical = 0

SWEP.turnhorizontal = 0

SWEP.turn = 0

SWEP.ads = 0

SWEP.canads = 1

SWEP.sprinton = 1

SWEP.candothing = 1

SWEP.nextReload = 0

if CLIENT then
    net.Receive("createscopert2", function()
	 local wpn = net.ReadEntity()
	 local plr = net.ReadPlayer()
	 if LocalPlayer() ~= plr or LocalPlayer():GetActiveWeapon() ~= wpn then return end
	 wpn.calcoffset = net.ReadVector()
	 wpn.scopeangoffset = net.ReadAngle()
	 wpn.viewsize = net.ReadFloat()
	 wpn.calcinvertyaw = net.ReadBool()
    end)
end

if CLIENT then
    net.Receive("createscopert3", function()
	 local wpn = net.ReadEntity()
	 local plr = net.ReadPlayer()
	 if LocalPlayer() ~= plr or LocalPlayer():GetActiveWeapon() ~= wpn then return end
	 wpn.viewoffset = net.ReadVector()
    end)
end


if CLIENT then
    net.Receive("createscopert", function()
	local wpn = net.ReadEntity()
	local plr = net.ReadPlayer()
	local offset = net.ReadVector()
	local angoffset = net.ReadAngle()
	local scale = net.ReadFloat()
	local lookupbone = net.ReadString()
	local zoom = net.ReadDouble()
	
        if LocalPlayer() ~= plr or LocalPlayer():GetActiveWeapon() ~= wpn or !wpn.calcoffset then return end

	if !wpn.viewoffset or !wpn.calcoffset or !wpn.viewsize or !wpn.scopeangoffset then return end

	local vm = plr:GetViewModel()

	if !IsValid(vm) then return end

    	local rt = GetRenderTargetEx("scope", 512, 512, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SHARED, bit.bor(2, 256), 0, IMAGE_FORMAT_RGBA8888)

    	local mat = CreateMaterial("3DScope", "UnlitGeneric", {
	    ["$basetexture"] = rt:GetName(),
	    ["$model"] = "1"
    	})



	local vignette = Material("vgui/white_additive_vignette")


	local bone = vm:LookupBone(lookupbone)

	local cmat = Material("vgui/circle")

	hook.Add("RenderScene", "Render3DScope", function(origin, angles, fov)
	    if !IsValid(plr) or plr:GetActiveWeapon() ~= wpn or bone == nil then
		hook.Remove("RenderScene", "Render3DScope")
	    	return 
	    end
	    local pos, ang = vm:GetBonePosition(bone)

	    local eyeang = plr:EyeAngles()
	    local eyepos = plr:GetShootPos()

	    ang:RotateAroundAxis(ang:Up(), wpn.scopeangoffset.y)
	    ang:RotateAroundAxis(ang:Right(), wpn.scopeangoffset.p)
	    ang:RotateAroundAxis(ang:Forward(), wpn.scopeangoffset.r)
	
	    scopepos = pos + ang:Forward() * wpn.calcoffset.x + ang:Right() * wpn.calcoffset.y + ang:Up() * wpn.calcoffset.z
	
	    render.PushRenderTarget(rt)
	    render.Clear(0, 0, 0, 255, true, true)
	    render.RenderView({
		origin = scopepos,
		angles = ang,
		fov = zoom,
		x = 0,
		y = 0,
		w = 512,
		h = 512,
		drawhud = false,
		drawviewmodel = false
	    })

	    cam.Start2D()

	    local size = wpn.viewsize



	    render.OverrideBlend(true, BLEND_ZERO, BLEND_SRC_ALPHA, BLENDFUNC_ADD)

	    pos = pos + ang:Forward() * wpn.calcoffset.x + ang:Right() * wpn.calcoffset.y + ang:Up() * wpn.calcoffset.z
	    
	    local eyedir = eyeang:Forward()

	    local dir = ang:Forward()

	    dir:Normalize()


	    local diff = eyepos - pos

	    local value = 30

	    if wpn.calcinvertyaw then
		value = value * -1
	    end

	    local xoff = math.Clamp(diff:Dot(eyeang:Right() * value), -350, 350)
	    local yoff = math.Clamp(diff:Dot(eyeang:Up() * 30), -350, 350)

	    surface.SetDrawColor(255, 255, 255, 255)
	    surface.SetMaterial(cmat)


	    surface.DrawTexturedRect((256 - size / 2) + xoff + wpn.viewoffset.x, (256 - size / 2) + yoff + wpn.viewoffset.y, size, size)

	    
	    render.OverrideBlend(false)
	    surface.SetDrawColor(0, 0, 0, 255)

	    surface.DrawRect(((256 - size / 2) + xoff) + size + wpn.viewoffset.x, (256 - size / 2) + yoff + wpn.viewoffset.y, size * 3, size * 3)
	    surface.DrawRect(((256 - size / 2) + xoff) + wpn.viewoffset.x, (256 - size / 2) + yoff + wpn.viewoffset.y, size * -3, size * 3)
	    surface.DrawRect(((256 - size / 2) + xoff) - size * 3 + wpn.viewoffset.x, ((256 - size / 2) + yoff) - size * 3 + wpn.viewoffset.y, size * 6, size * 3)
	    surface.DrawRect((256 - size / 2) + xoff + wpn.viewoffset.x, ((256 - size / 2) + yoff) + size + wpn.viewoffset.y, size, size * 3)



	    local retx, rety = 256, 256
	    local gap = 10
	    local length = 140

	    surface.SetDrawColor(0, 0, 0, 255)

	    surface.DrawLine(retx - length, rety, retx - gap, rety)
	    surface.DrawLine(retx + gap, rety, retx + length, rety)
	    surface.DrawLine(retx, rety + gap, retx, rety + length)


	    surface.SetMaterial(vignette)

	    surface.SetDrawColor(255, 255, 255, 75)

	    surface.DrawTexturedRect(256 - size / 2, 256 - size / 2, size, size)
	    surface.DrawTexturedRectRotated(256, 256, size, size, 90)

	    cam.End2D()

	    render.PopRenderTarget()
	end)

	local matrix = Matrix()
	matrix:Translate(Vector(0.5, 0.5, 0 ))
	matrix:Scale(Vector(0.1, 0.1, 0.1))
	matrix:Translate(Vector(-2, -2, 0))

	mat:SetMatrix("$basetexturetransform", matrix)

	local lens = ClientsideModel("models/props_phx/construct/metal_angle360.mdl")
	lens:SetNoDraw(true)
	lens:SetModelScale(scale)
	
	

	

	

	
	hook.Add("PostDrawViewModel", "Draw3DLens", function(vm, ply, weapon)
	    
	    if !IsValid(vm) or !IsValid(lens) or bone == nil or !IsValid(plr) or plr:GetActiveWeapon() ~= wpn then
		lens:Remove()
		hook.Remove("PostDrawViewModel", "Draw3DLens")
		return
	    end
	    local pos, ang = vm:GetBonePosition(bone)


	    if !pos then return end

	    pos = pos + ang:Forward() * offset.x + ang:Right() * offset.y + ang:Up() * offset.z

	    

	    ang:RotateAroundAxis(ang:Right(), angoffset.p)
	    ang:RotateAroundAxis(ang:Up(), angoffset.y)
	    ang:RotateAroundAxis(ang:Forward(), angoffset.r)
	
	    lens:SetPos(pos)
	    lens:SetAngles(ang)

	    lens:SetSubMaterial(1, "!" .. mat:GetName())
	    lens:SetSubMaterial(0, "models/props_combine/metal_combinebridge001")
	    lens:DrawModel()


	    render.SetStencilEnable(false)
	end)
    end)
end
    
local function CreateScope(wp, plr, offset, angoffset, scale, bone, zoom, calcoffset, scopeangoffset, viewsize, calcinvertyaw, viewoffset)
    if SERVER then
    	util.AddNetworkString("createscopert")
    	net.Start("createscopert")
    	net.WriteEntity(wp)
    	net.WritePlayer(plr)
	net.WriteVector(offset)
	net.WriteAngle(angoffset)
	net.WriteFloat(scale)
	net.WriteString(bone)
	net.WriteDouble(zoom)
    	net.Broadcast()
    end
    if SERVER then
    	util.AddNetworkString("createscopert2")
    	net.Start("createscopert2")
    	net.WriteEntity(wp)
    	net.WritePlayer(plr)
	net.WriteVector(calcoffset)
	net.WriteAngle(scopeangoffset)
	net.WriteFloat(viewsize)
	net.WriteBool(calcinvertyaw)
    	net.Broadcast()
    end
    if SERVER then
    	util.AddNetworkString("createscopert3")
    	net.Start("createscopert3")
    	net.WriteEntity(wp)
    	net.WritePlayer(plr)
	net.WriteVector(viewoffset)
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
SWEP.PrintName = "Crossbow"
SWEP.Purpose = "Secondary Fire to ADS."
SWEP.Base = "weapon_base"
SWEP.Category = "my guns 2 - Other"

-- viewmodel

SWEP.ViewModel = "models/weapons/c_crossbow.mdl"
SWEP.WorldModel = "models/weapons/w_crossbow.mdl"
SWEP.UseHands = true
SWEP.ViewModelFov = 50

-- slots

SWEP.SlotPos = 3
SWEP.Slot = 3

-- stats

SWEP.AccurateCrossHair = true
SWEP.Primary.Ammo = "XBowBolt"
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
    self:SetHoldType("ar2")
    self.aimoffset = Angle(0, 0, 0)
    self.aimspeed = Angle(0, 0, 0)
    self:SetDeploySpeed(0.8)
end

local hitmaterials = {
    [MAT_ANTLION] = true,
    [MAT_BLOODYFLESH] = true,
    [MAT_EGGSHELL] = true,
    [MAT_FLESH] = true,
    [MAT_ALIENFLESH] = true
}

local hitobjmaterials = {
    ["Alienflesh"] = true,
    ["Armorflesh"] = true,
    ["Bloodyflesh"] = true,
    ["Flesh"] = true,
    ["Watermelon"] = true,
    ["$MATERIAL_INDEX_SHADOW"] = true
}

-- shoot
function SWEP:PrimaryAttack()
    if CLIENT then return end
    local plr = self:GetOwner()
    if self:Clip1() < 1 then
	 self:SetNextPrimaryFire(CurTime() + 0.1)
	 return
    else
	emptyshot = 0
    end

    self.nextReload = CurTime() + 0.65

    if self.aimoffset == nil then
	self.aimoffset = Angle(0, 0, 0)
    end
    local shootangles = self:GetOwner():EyeAngles()
    shootangles:RotateAroundAxis(shootangles:Up(), self.aimoffset.yaw * 2)
    shootangles:RotateAroundAxis(shootangles:Right(), self.aimoffset.pitch * 2)
    shootangles:RotateAroundAxis(shootangles:Forward(), self.aimoffset.roll * 2)

    local dir = shootangles:Forward()

    if self:GetOwner():KeyDown(IN_SPEED) then return end

    local prop = ents.Create("prop_physics_override")
    local rebar = ents.Create("prop_dynamic")

    prop:SetModel("models/gibs/furniture_gibs/furnituretable002a_chunk08.mdl")
    rebar:SetModel("models/crossbow_bolt.mdl")
    prop:SetModelScale(0.6)
    prop:SetNoDraw(true)
    local tracepara = {}
    tracepara.start = self:GetOwner():GetShootPos()
    tracepara.endpos = self:GetOwner():GetShootPos() + dir * 75
    tracepara.filter = self:GetOwner()
    tracepara.mask = MASK_SOLID
    local trace = util.TraceLine(tracepara)

    if !trace.Hit then
        prop:SetPos(self:GetOwner():GetShootPos() + dir * 50)
	 rebar:SetPos(self:GetOwner():GetShootPos() + dir * 40)
    else
        prop:SetPos(self:GetOwner():GetShootPos())
	 rebar:SetPos(self:GetOwner():GetShootPos() + dir * -10)
    end
    
    
    rebar:SetAngles(shootangles)

    shootangles:RotateAroundAxis(shootangles:Right(), 270)

    prop:SetAngles(shootangles)
    prop:SetKeyValue("physdamagescale", 0.5)
    prop:AddSpawnFlags(1048576)
    prop:SetPhysicsAttacker(plr, 10)
    prop:SetKeyValue("health", 100)
    prop:SetKeyValue("massScale", 2)

    local function Damage(collider, colData)
	 local victim = colData.HitEntity
	 if colData.HitSpeed:Length() > 1000 then
	     prop:EmitSound("weapons/crossbow/hit1.wav", colData.HitSpeed:Length() / 50, 100, 1)
	 end
	 local soundplayed = false

	 local function filterfunc(ent)
	     if ent ~= colData.HitEntity then
	         return false
	     else
	         return true
	     end
	 end

	 local angle = (colData.HitPos - prop:WorldSpaceCenter()):Angle()
	 tracepara.start = colData.HitPos - angle:Forward() * 25
        tracepara.endpos = colData.HitPos + angle:Forward() * 500
	 tracepara.filter = filterfunc
	 trace = util.TraceLine(tracepara)

	 if colData.HitSpeed:Length() > 2500 then
	     local fx = EffectData()
	 
	     local entity = colData.HitEntity
	     fx:SetOrigin(trace.HitPos)
	     fx:SetSurfaceProp(trace.SurfaceProps)
	     fx:SetStart(trace.StartPos)
	     fx:SetHitBox(trace.HitBox)
	     fx:SetDamageType(DMG_CLUB)
	     fx:SetEntity(trace.Entity)

	     local clr = colData.HitEntity:GetBloodColor()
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
	     if hitmaterials[trace.MatType] then
	     	 util.Effect("BloodImpact", fx)
		 soundplayed = true
		 playsoundent(victim, "weapons/crossbow/bolt_skewer1.wav", 100, 100, 1)
	     end

	 end


	 if IsValid(victim) and !victim:IsWorld() then
	     local dmg = DamageInfo()


	     
	     local dmgvalue = colData.HitSpeed:Length() / 30

	     dmg:SetDamage(dmgvalue)
	     if trace.HitGroup == HITGROUP_HEAD then
		  dmg:SetDamage(dmgvalue * 5)
	     else
		  if trace.HitGroup > 3 then
		      dmg:SetDamage(dmgvalue * 0.25)
		  else
		      if trace.HitGroup == 10 then
			  dmg:SetDamage(dmgvalue * 0.01)
		      end
		  end
	     end
	     
	     dmg:SetDamageForce(colData.HitSpeed * -1)
	     dmg:SetDamagePosition(colData.HitPos)
	     if IsValid(plr) then
	    	 dmg:SetAttacker(plr)
	     end
	     if IsValid(self) then
	    	 dmg:SetInflictor(self)
	     end
	     dmg:SetDamageType(DMG_SLASH)

	     if dmg:GetDamage() > 20 then
	     	  colData.HitEntity:TakeDamageInfo(dmg)
		  if !soundplayed then
		      local targetpos = victim:GetBonePosition(0)
		      if !targetpos then
			   targetpos = victim:WorldSpaceCenter()
		      end
		      tracepara.start = targetpos - angle:Forward() * 25
		      tracepara.endpos = targetpos + angle:Forward() * 25
		      trace = util.TraceLine(tracepara)
		      if hitmaterials[trace.MatType] then
		          playsoundent(victim, "weapons/crossbow/bolt_skewer1.wav", 100, 100, 1)
		  	   local fx = EffectData()
			   fx:SetOrigin(colData.HitPos)
			   fx:SetSurfaceProp(trace.SurfaceProps)
			   fx:SetHitBox(trace.HitBox)
			   fx:SetEntity(victim)
	     		   local clr = colData.HitEntity:GetBloodColor()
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
			   util.Effect("BloodImpact", fx)
		      end
		  end
	     end
	 end
    end

    prop:AddCallback("PhysicsCollide", Damage)

    rebar:Spawn()
    prop:Spawn()
    prop:Activate()
    rebar:SetParent(prop)
 
    local physobj = prop:GetPhysicsObject()

    physobj:SetMaterial("Metal")

    physobj:ApplyForceCenter(plr:GetVelocity() + (dir * 50000000))

    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    self:GetOwner():SetAnimation(PLAYER_ATTACK1)
    playsoundent(self, "weapons/crossbow/bolt_fly4.wav", 75, 100, 1)
    playsoundent(self, "weapons/crossbow/reload1.wav", 75, 100, 1)

    self:SetNextPrimaryFire(CurTime() + 1.25)
    self:TakePrimaryAmmo(1)
    if !self:GetOwner():IsNPC() then
	if self.ads == 0 then
    	    self:GetOwner():SetEyeAngles(self:GetOwner():EyeAngles() + Angle(math.Rand(-4, -5), math.Rand(-2, 2), 0))
	else
	    self:GetOwner():SetEyeAngles(self:GetOwner():EyeAngles() + Angle(math.Rand(-0.5, -1), math.Rand(-1, 1), 0))
	end
    end
end

function SWEP:SecondaryAttack()
    return
end

-- reload the magazine to shoot more bullets

function SWEP:Reload()
    if self.nextReload > CurTime() then return end
    if self:Ammo1() > 0 and self:Clip1() < self:GetMaxClip1() and !self:GetOwner():KeyDown(IN_SPEED) and self.ads == 0 then
        self:GetOwner():SetAnimation(PLAYER_RELOAD)
    end
    if self:Ammo1() == 0 or self:GetOwner():KeyDown(IN_SPEED) or CLIENT or self.ads == 1 or self.moveside < -4.5 or self.moveside > -3 or self.turn < 0 then return end
    shot = 0
    self:DefaultReload(ACT_VM_RELOAD)
    if self:Clip1() < self:GetMaxClip1() then
	playsoundent(self, "weapons/crossbow/reload1.wav", 65, 100, 1)
	if SERVER then
	    self:GetOwner():SprintDisable()
	end
	self:SetHoldType("ar2")
	self.sprinton = 0
	self:GetOwner():SetFOV(0, 0, self)
    	self.movevertical = 0
    	self.moveside = 0
	self.ads = 0
	self.canads = 0
	self.turn = 0
	self.reloading = self.reloading + 1
	timer.Simple(0.95, function()
	    if IsValid(self) and self.reloading < 2 then
	    	self.candothing = 1
	    end
	    if IsValid(self) then
	    	self.reloading = self.reloading - 1
	    end
	end)
	timer.Simple(1.05, function()
	    if IsValid(self) then
	    	self.candothing = 0
	    end
	end)
    	timer.Simple(1, function()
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
    if self.AccuracyMeter > 0.00005 then
	self.AccuracyMeter = math.max(0, self.AccuracyMeter - (0.03 * FrameTime()))
    end
    if self.aimspeed == nil then
	self.aimspeed = Angle(0, 0, 0)
    end
    if self:GetOwner():KeyPressed(IN_ATTACK2) and self.canads == 1 and !self:GetOwner():KeyDown(IN_SPEED) then
	self.ads = 1
	if self.wait then
	    if self.wait < 0.3 + CurTime() then
	    	self:SetNextPrimaryFire(CurTime() + 0.3)
	    end
	    timer.Simple(self.wait, function()
		if IsValid(self) and self.wait then
	    	    self.wait = nil
		end
	    end)
	else
	    self:SetNextPrimaryFire(CurTime() + 0.3)
	end
	self:EmitSound("player/footsteps/sand1.wav", 50, 100, 1, CHAN_BODY)
	self:GetOwner():SetFOV(70, 0.35, self)
	self.moveside = -4.5
	self.movevertical = 3
	self.turn = 0
    end
 
    if self:GetOwner():KeyReleased(IN_ATTACK2) or self:GetOwner():KeyPressed(IN_SPEED) then
	if self.wait then
	    if self.wait < 0.4 + CurTime() then
	    	self:SetNextPrimaryFire(CurTime() + 0.4)
	    end
	    timer.Simple(self.wait, function()
		if IsValid(self) and self.wait then
	    	    self.wait = nil
		end
	    end)
	else
	    self:SetNextPrimaryFire(CurTime() + 0.4)
	end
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
	self:SetHoldType("ar2")
	if self.wait then
	    if self.wait < 0.4 + CurTime() then
	    	self:SetNextPrimaryFire(CurTime() + 0.4)
	    end
	    timer.Simple(self.wait, function()
		if IsValid(self) and self.wait then
	    	    self.wait = nil
		end
	    end)
	else
	    self:SetNextPrimaryFire(CurTime() + 0.4)
	end
    end

    if self:GetOwner():KeyDown(IN_ATTACK2) and self.ads == 1 and !self:GetOwner():KeyDown(IN_SPEED) then

	local eyeangles = self:GetOwner():EyeAngles()

	self.aimoffset.pitch = Lerp(3.5 * FrameTime(), self.aimoffset.pitch, 0)
	self.aimoffset.yaw = Lerp(3.5 * FrameTime(), self.aimoffset.yaw, 0)
	self.aimoffset.roll = Lerp(3.5 * FrameTime(), self.aimoffset.roll, 0)

	self.turn = math.Approach(self.turn, 0, 5 * FrameTime())
	self.turnhorizontal = math.Approach(self.turnhorizontal, 0, 10 * FrameTime())
	self.moveside = math.Approach(self.moveside, -7.9, 10 * FrameTime())
	self.movevertical = math.Approach(self.movevertical, 2, 5 * FrameTime())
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

    self:SetHoldType("ar2")
    timer.Simple(0.25, function()
	if IsValid(self) and IsValid(self:GetOwner()) then
    	    CreateScope(self, self:GetOwner(), Vector(0, -4.55, -5.5), Angle(180, -90, 0), 0.015, "ValveBiped.Crossbow_base", 16, Vector(0, 0, 4.2), Angle(90, 270, 0), 204, true, Vector(0, -11, 0))
	end
    end)
    if self:Clip1() < 1 then
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    end

    return true
end

function SWEP:Holster()
    if self.sprinton == 0 then
	if SERVER then
    	    self:GetOwner():SprintEnable()
	end
    end
    if IsValid(self) and IsValid(self:GetOwner()) then
    	local arm = self:GetOwner():LookupBone("Crossbow_model.Base")
	if arm and SERVER then
	    self:GetOwner():ManipulateBoneAngles(arm, Angle(0, 0, 0))
	end
    end

    self:GetOwner():SetFOV(0, 0, self)
    self.movevertical = 0
    self.moveside = 0
    self.ads = 0
    self.turn = 0
    if SERVER then
	self:GetOwner():CrosshairEnable()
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




