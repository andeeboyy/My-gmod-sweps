AddCSLuaFile()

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

local function ragdollmass(ent)
    if SERVER then
	local mass = 0
	for i = 0, ent:GetPhysicsObjectCount() - 1 do
	    local physbone = ent:GetPhysicsObjectNum(i)
	    mass = mass + physbone:GetMass()
	    if i == ent:GetPhysicsObjectCount() - 1 then
		return mass
	    end
	end
    end
end

SWEP.viewmode = 1
SWEP.candeploy = 1
SWEP.timerRunning = 0

-- spawnmenu
SWEP.Spawnable = true
SWEP.PrintName = "Ragdoll"
SWEP.Base = "weapon_base"
SWEP.Category = "my guns - Other"
SWEP.Purpose = "\nRagdoll!\n\nHold jump to bring your head up.\n\nHold sprint to move slightly.\n\nPrimary and Secondary attack lunge the corresponding arm on the side forward.\n\nUse left and right movement keys to grab things.\n\nUse no-clip flight,\nwith your no-clip key,\nyou can use run to move,\nand hold duck to slow down.\n\nUse the reload key to change view mode.\n\nUse the forward movement key to climb forward."
-- self.viewmodel
SWEP.ViewModel = "models/props_junk/PopCan01a.mdl"
SWEP.WorldModel = "models/props_junk/PopCan01a.mdl"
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
function SWEP:Initialize()
    if SERVER then
    	self.camfollow = ents.Create("prop_physics")
    	self.ignoreblock = 0
    end
end
function SWEP:Deploy()
    if CLIENT then return end
    local plr = self:GetOwner()
    if !plr:Alive() then return end
    if self.candeploy == 0 then
	timer.Simple(0, function()
	    plr:Give("weapon_swep")
	    plr:SelectWeapon("weapon_swep")
	    plr:StripWeapon("weapon_swep")
	    return true
    	end)
    end
    
    
    self.camfollow = ents.Create("prop_physics")
    self.camfollow:SetModel("models/props_junk/PopCan01a.mdl")
    self.camfollow:SetMaterial("Models/effects/vol_light001")
    self.ragname = "ragdoll" .. self:EntIndex()
    self.hookname2 = "damage" .. self:EntIndex()
    plr:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
    self.hookname = "hook" .. self:EntIndex()
    local ragdoll = ents.Create("prop_ragdoll")
    local bullseye = ents.Create("npc_bullseye")

    for _, ent in ipairs(ents.FindByName(self.ragname)) do
    	if IsValid(ent) then
	    ent:Remove()
	    ent:SetVelocity(ragdoll:GetVelocity() - plr:GetVelocity())
    	end
    end
    local plrdamage = false
    hook.Add("EntityTakeDamage", self.hookname2, function(hit, dmginfo)
	if hit == plr and plrdamage == false then
	    dmginfo:SetDamage(0)
	end
	if hit == ragdoll and IsValid(ragdoll) then
	    local tracepara = {}
	    local dmgangle = (dmginfo:GetDamagePosition() - dmginfo:GetAttacker():WorldSpaceCenter()):Angle()
	    tracepara.start = dmginfo:GetDamagePosition() - dmgangle:Forward() * 5
            tracepara.endpos = dmginfo:GetDamagePosition() + dmgangle:Forward() * 5
	    tracepara.mask = MASK_SHOT
	    tracepara.filter = function(ent)
		if ent == ragdoll then
		    return true
		else
		    return false
		end
	    end
	    local trace = util.TraceLine(tracepara)
	    if trace.PhysicsBone == ragdoll:TranslateBoneToPhysBone(ragdoll:LookupBone("ValveBiped.Bip01_Head1")) then
		dmginfo:SetDamage(dmginfo:GetDamage() * 2)
	    else
		if trace.PhysicsBone > 1 and trace.PhysicsBone < 10 then
		    dmginfo:SetDamage(dmginfo:GetDamage() * 0.25)
		end
	    end
	    if dmginfo:GetDamageType() == DMG_CRUSH then
		dmginfo:SetDamage(dmginfo:GetDamage() * 0.5)
		if dmginfo:GetDamage() < 20 then
		    dmginfo:SetDamage(0)
		end
	    end
	    if (plr:Health() < dmginfo:GetDamage() or plr:Health() == dmginfo:GetDamage()) and bit.band(dmginfo:GetDamageType(), DMG_DISSOLVE) == DMG_DISSOLVE then
		ragdoll:Dissolve()
	    else
		plrdamage = true
	    	plr:TakeDamageInfo(dmginfo)
		plrdamage = false
	    end
	end
    end)
    local pangles = plr:GetAngles()
    pangles.roll = 0


    ragdoll:SetModel(plr:GetModel())

    bullseye:SetPos(ragdoll:WorldSpaceCenter())
    ragdoll:Spawn()
    ragdoll:SetCollisionGroup(COLLISION_GROUP_BREAKABLE_GLASS)

    bullseye:Spawn()
    bullseye:SetHealth(100000)
    bullseye:SetNotSolid(true)
    hook.Add("Think", bullseye, function()
	if IsValid(bullseye) and IsValid(ragdoll) and plr:Alive() then
	    bullseye:SetPos(ragdoll:WorldSpaceCenter())
	else
	    if IsValid(bullseye) then
	    	bullseye:Remove()
	    end
	end
    end)
    TransferBodygroups(plr, ragdoll)
    if SERVER then
	for i = 0, ragdoll:GetPhysicsObjectCount() - 1 do
	    local physbone = ragdoll:GetPhysicsObjectNum(i)
	    physbone:SetVelocity(plr:GetVelocity())
	    physbone:SetPos(plr:GetBonePosition(ragdoll:TranslatePhysBoneToBone(i)))
	    physbone:SetAngles(plr:GetBoneMatrix(ragdoll:TranslatePhysBoneToBone(i)):GetAngles())
	end
    end

    local savedhookname = "hook" .. self:EntIndex()
    local savedhookname2 = "damage" .. self:EntIndex()

    plr:DrawWorldModel(false)
    plr:SetNoDraw(true)

    hook.Add("Tick", self.hookname, function()



	if !IsValid(ragdoll) or ragdoll:IsMarkedForDeletion() then

	    self.candeploy = 1
	    self.ignoreblock = 1
    	    hook.Remove("Tick", savedhookname)
	    hook.Remove("EntityTakeDamage", savedhookname2)

	    if IsValid(plr) then
    	    	plr:SetNoDraw(false)
    	    	plr:SetCollisionGroup(COLLISION_GROUP_NONE)
	    	plr:SetViewEntity(plr)
	    end

	    if IsValid(self) and IsValid(self.camfollow) then
		self.camfollow:Remove()
	    end
	    if plr:Alive() or IsValid(plr) then
            	plr:Give("weapon_swep")
            	plr:SelectWeapon("weapon_swep")
            	plr:StripWeapon("weapon_ragdoll")
	    end 

	    timer.Simple(0, function()
		if IsValid(plr) and plr:Alive() then
	    	    plr:Kill()
	    	    if IsValid(plr:GetRagdollEntity()) then
	    	    	plr:GetRagdollEntity():Remove()
	    	    end
		end
	    end)

	    return
	end

	self.ignoreblock = 0
	if SERVER then
	    for i = 0, ragdoll:GetPhysicsObjectCount() - 1 do
	    	local physbone = ragdoll:GetPhysicsObjectNum(i)
	    	if plr:GetMoveType() == MOVETYPE_NOCLIP then
		    physbone:EnableGravity(false)
		    physbone:EnableCollisions(false)
		    if plr:KeyDown(IN_SPEED) then
			physbone:SetDragCoefficient(25)
		    else
			physbone:SetDragCoefficient(250)
		    end
	    	else
		    physbone:EnableGravity(true)
		    physbone:EnableCollisions(true)
		    physbone:SetDragCoefficient(10)
	    	end
	    end
	end
	
	if !IsValid(ragdoll) and !IsValid(plr) then return end


	for _, ent in ents.Iterator() do
	    if ent:IsNPC() then
		if ent:GetEnemy() == plr then
		    ent:SetEnemy(bullseye, true)
		    ent:AddEntityRelationship(bullseye, D_HT, 99)
		end
	    end
	end
	local min, max = ragdoll:WorldSpaceAABB()
	for _, ent in ipairs(ents.FindInBox(min, max)) do
	    if ent:GetCollisionGroup() == COLLISION_GROUP_BREAKABLE_GLASS then
		ragdoll:SetCollisionGroup(COLLISION_GROUP_NONE)
	    else
		ragdoll:SetCollisionGroup(COLLISION_GROUP_BREAKABLE_GLASS)
	    end
	end

	local head = ragdoll:LookupBone("ValveBiped.Bip01_Head1")
	local headmatrix = ragdoll:GetBoneMatrix(head)
	local headang = headmatrix:GetAngles()
	headang:RotateAroundAxis(headang:Up(), -90)
	headang:RotateAroundAxis(headang:Forward(), 90)

        plr:SetPos(ragdoll:GetPos())
	plr:SetViewEntity(self.camfollow)
	headang:RotateAroundAxis(headang:Forward(), 180)
	plr:SetNoDraw(true)
	if plr:KeyPressed(IN_RELOAD) then
	    self.viewmode = self.viewmode + 1
	    if self.viewmode > 3 then
		self.viewmode = 1
	    end
	end
	
	if IsValid(self) and IsValid(self.camfollow) then
	    if IsValid(self) and IsValid(plr) and self.viewmode == 1 then
	    	self.camfollow:SetAngles(Angle(plr:EyeAngles().pitch, plr:EyeAngles().yaw, plr:EyeAngles().roll))
		self.camfollow:SetPos(ragdoll:GetBonePosition(head) + plr:EyeAngles():Forward() * 5)
	    end
	    if IsValid(self) and IsValid(plr) and self.viewmode == 2 then
	    	self.camfollow:SetAngles(Angle(plr:EyeAngles().pitch, plr:EyeAngles().yaw, headang.roll))
		self.camfollow:SetPos(ragdoll:GetBonePosition(head) + plr:EyeAngles():Forward() * 5)
	    end
	    if IsValid(self) and IsValid(plr) and self.viewmode == 3 then
		self.camfollow:SetAngles(headang)
		self.camfollow:SetPos(ragdoll:GetBonePosition(head) + self.camfollow:GetForward() * 5)
	    end
	end

	local headphysobjnum = ragdoll:TranslateBoneToPhysBone(ragdoll:LookupBone("ValveBiped.Bip01_Head1"))
	local headphysobj = ragdoll:GetPhysicsObjectNum(headphysobjnum)

	local aim = plr:EyeAngles():Forward()
	local facedir = headang:Forward()
	local rotateaxis = facedir:Cross(aim)

	headphysobj:ApplyTorqueCenter(rotateaxis * 20)

	headphysobj:AddAngleVelocity(headphysobj:GetAngleVelocity() * -0.5)

	if plr:KeyDown(IN_JUMP) then
	    headphysobj:ApplyForceCenter(plr:EyeAngles():Up() * 250)
	end



	if plr:KeyDown(IN_MOVELEFT) then
	    if !IsValid(self.weldL) then
	    	local hand = ragdoll:LookupBone("ValveBiped.Bip01_L_Hand")
	    	local handmatrix = ragdoll:GetBoneMatrix(hand)
	    	local handang = handmatrix:GetAngles()
	    	local handphys = ragdoll:TranslateBoneToPhysBone(hand)

	    	local tracepara = {}
	    	tracepara.mask = MASK_PLAYERSOLID
	    	tracepara.filter = ragdoll
	    	tracepara.start = ragdoll:GetBonePosition(hand)
            	tracepara.endpos = handang:Forward() * 15 + ragdoll:GetBonePosition(hand)
		tracepara.maxs = Vector(10, 10, 10)
		tracepara.mins = Vector(-10, -10, -10)
	    	local trace = util.TraceHull(tracepara)
	    	if trace.Hit then
		    self.weldL = constraint.Weld(ragdoll, trace.Entity, handphys, trace.PhysicsBone, 3000)
		    for i = 1, 4 do
		    	local bone = ragdoll:LookupBone("ValveBiped.Bip01_L_Finger" .. i)
		    	if bone then
		    	    ragdoll:ManipulateBoneAngles(bone, Angle(0, -45, 0))
		   	end
		    end
		    self.weldL:CallOnRemove("letgo", function()
			if IsValid(ragdoll) then
		    	    for i = 1, 4 do
		    	    	local bone = ragdoll:LookupBone("ValveBiped.Bip01_L_Finger" .. i)
		    	    	if bone then
		    	    	    ragdoll:ManipulateBoneAngles(bone, Angle(0, 0, 0))
				end
		    	    end
		    	end
	    	    end)
	    	end
	    end
	else
	    if IsValid(self.weldL) then
		self.weldL:Remove()
	    end
	end

	if plr:KeyDown(IN_MOVERIGHT) then
	    if !IsValid(self.weldR) then
	    	local hand = ragdoll:LookupBone("ValveBiped.Bip01_R_Hand")
	    	local handmatrix = ragdoll:GetBoneMatrix(hand)
	    	local handang = handmatrix:GetAngles()
	    	local handphys = ragdoll:TranslateBoneToPhysBone(hand)

	    	local tracepara = {}
	    	tracepara.mask = MASK_PLAYERSOLID
	    	tracepara.filter = ragdoll
	    	tracepara.start = ragdoll:GetBonePosition(hand)
            	tracepara.endpos = handang:Forward() * 15 + ragdoll:GetBonePosition(hand)
		tracepara.maxs = Vector(10, 10, 10)
		tracepara.mins = Vector(-10, -10, -10)
	    	local trace = util.TraceHull(tracepara)
	    	if trace.Hit then
		    self.weldR = constraint.Weld(ragdoll, trace.Entity, handphys, trace.PhysicsBone, 3000)
		    for i = 1, 4 do
		    	local bone = ragdoll:LookupBone("ValveBiped.Bip01_R_Finger" .. i)
		    	if bone then
		    	    ragdoll:ManipulateBoneAngles(bone, Angle(0, -45, 0))
		   	end
		    end
		    self.weldR:CallOnRemove("letgo", function()
			if IsValid(ragdoll) then
		    	    for i = 1, 4 do
		    	    	local bone = ragdoll:LookupBone("ValveBiped.Bip01_R_Finger" .. i)
		    	    	if bone then
		    	    	    ragdoll:ManipulateBoneAngles(bone, Angle(0, 0, 0))
				end
		    	    end
		    	end
	    	    end)
		end
	    end
	else
	    if IsValid(self.weldR) then
		self.weldR:Remove()
	    end
	end




	if plr:KeyDown(IN_SPEED) then
	    local torso = ragdoll:GetPhysicsObjectNum(0)
	    if plr:GetMoveType() == MOVETYPE_NOCLIP and !plr:KeyDown(IN_DUCK) then
		torso:ApplyForceCenter(plr:EyeAngles():Forward() * 3000)
	    else
		torso:ApplyForceCenter(plr:EyeAngles():Forward() * 300)
	    end
	    
	end

    end)

    self.camfollow:Spawn()
    self.camfollow:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)



    ragdoll:SetKeyValue("targetname", self.ragname)

    self.candeploy = 0
    self.timerRunning = self.timerRunning + 1
    timer.Simple(2, function()
	if IsValid(self) then
	    self.timerRunning = self.timerRunning - 1
	end
    end)
    timer.Simple(2, function()
	if IsValid(self) then
	    if self.timerRunning == 0 then
	    	self.candeploy = 1
	    end
	end
    end)

    return true
end

function SWEP:Holster()
    if CLIENT then return end
    local plr = self:GetOwner()
    local ragdoll = plr
    local dissolving = 0
    for _, ent in ipairs(ents.FindByName(self.ragname)) do
	ragdoll = ent
    end

    for _, dsent in ipairs(ragdoll:GetChildren()) do
	if dsent:GetClass() == "env_entity_dissolver" then 
	    dissolving = 1
	end
    end

    if self.candeploy == 0 or ragdoll:GetVelocity():Length() > 150 or dissolving == 1 or ragdoll:IsOnFire() then
	if plr:Alive() then
	    if plr:GetUseEntity():IsVehicle() and plr:KeyDown(IN_USE) then
		self.candeploy = 1
	    else
		if self.ignoreblock == 1 then
 	    	    self.candeploy = 1
		else
		    return
		end
	    end
	end
    end
    if !plr:Alive() then
	if plr:GetActiveWeapon() == self then
	    if IsValid(plr:GetRagdollEntity()) then
	    	plr:GetRagdollEntity():Remove()
	    end
	end

	self.candeploy = 1




	if IsValid(self.weldR) then
	    self.weldR:Remove()
	end
	if IsValid(self.weldL) then
	    self.weldL:Remove()
	end
    	for _, ent in ipairs(ents.FindByName(self.ragname)) do
    	    if IsValid(ent) then
		plr:SetViewEntity(plr)
	    	ent:SetKeyValue("targetname", "")
    	    end
    	end
    	if SERVER then
    	    hook.Remove("Tick", self.hookname)
	    hook.Remove("EntityTakeDamage", self.hookname2)
	    if IsValid(self.camfollow) then
	    	self.camfollow:Remove()
	    end
    	end
	return
    end

    for _, dsent in ipairs(ragdoll:GetChildren()) do
	if dsent:GetClass() == "env_entity_dissolver" then return end
    end
    plr:SetNoDraw(false)
    plr:SetCollisionGroup(COLLISION_GROUP_NONE)

    if IsValid(self.camfollow) then
	self.camfollow:Remove()
    end

    local angle = plr:EyeAngles()
    angle.pitch = 0

    plr:SetEyeAngles(angle)


    if SERVER then
    	hook.Remove("Tick", self.hookname)
	hook.Remove("EntityTakeDamage", self.hookname2)
    	plr:SetViewEntity(plr)
    end

    for _, ent in ipairs(ents.FindByName(self.ragname)) do
    	if IsValid(ent) then
	    ent:Remove()
	    plr:SetVelocity(ent:GetVelocity() - plr:GetVelocity())
    	end
    end

    return true
end

function SWEP:Reload()
    return
end

function SWEP:PrimaryAttack()
    if CLIENT then return end
    local plr = self:GetOwner()
    for _, ent in ipairs(ents.FindByName(self.ragname)) do
	if !IsValid(ent) then return end
	local force = 100

	if IsValid(self.weldL) and plr:KeyDown(IN_FORWARD) then
 	    force = force * -2
	end

	local armnum = ent:TranslateBoneToPhysBone(ent:LookupBone("ValveBiped.Bip01_L_UpperArm"))
	local arm = ent:GetPhysicsObjectNum(armnum)
	if !IsValid(arm) then return end
	local aim = plr:EyeAngles():Forward()
	local armdir = arm:GetAngles():Forward()
	local rotateaxis = armdir:Cross(aim)
	if IsValid(self.weldL) and plr:KeyDown(IN_FORWARD) then
	    arm:SetVelocity(rotateaxis * force)
	else
	    arm:ApplyTorqueCenter(rotateaxis * force)
	end

	armnum = ent:TranslateBoneToPhysBone(ent:LookupBone("ValveBiped.Bip01_L_ForeArm"))
	arm = ent:GetPhysicsObjectNum(armnum)
	if !IsValid(arm) then return end
	aim = plr:EyeAngles():Forward()
	armdir = arm:GetAngles():Forward()
	rotateaxis = armdir:Cross(aim)
	if IsValid(self.weldL) and plr:KeyDown(IN_FORWARD) then
	    arm:SetVelocity(rotateaxis * force)
	else
	    arm:ApplyTorqueCenter(rotateaxis * force)
	end

	armnum = ent:TranslateBoneToPhysBone(ent:LookupBone("ValveBiped.Bip01_L_Hand"))
	arm = ent:GetPhysicsObjectNum(armnum)
	if !IsValid(arm) then return end
	aim = plr:EyeAngles():Forward()
	armdir = arm:GetAngles():Forward()
	rotateaxis = armdir:Cross(aim)
	if IsValid(self.weldL) and plr:KeyDown(IN_FORWARD) then
	    arm:SetVelocity(rotateaxis * force)
	else
	    arm:ApplyTorqueCenter(rotateaxis * force)
	end

	if IsValid(self.weldL) and plr:KeyDown(IN_FORWARD) then
	    local supportmass = 0

	    if !IsValid(self.weldL) then return end
	    welded = self.weldL:GetConstrainedEntities()
	    if IsValid(welded) and IsValid(welded:GetPhysicsObject()) and !welded:IsWorld() then

	         local blockedthings = {welded, ent}
	         local function stacktrace(thing)
		    local minb, maxb = thing:GetRotatedAABB(thing:OBBMins(), thing:OBBMaxs())
		    local stackedtracepara = {}
		    stackedtracepara.start = thing:WorldSpaceCenter()
  		    stackedtracepara.endpos = thing:WorldSpaceCenter() + plr:EyeAngles():Forward() * (maxb.z * -1)
		    local tracefilter = table.Copy(blockedthings)
		    table.insert(tracefilter, thing)
		    stackedtracepara.filter = blockedthings
		    stackedtracepara.maxs = maxb
		    stackedtracepara.mins = Vector(minb.x, minb.y, 0)
		    stackedtracepara.mask = MASK_SOLID
		    local stackedtrace = util.TraceHull(stackedtracepara)
		    if stackedtrace.Entity:IsWorld() then
			supportmass = supportmass + math.huge
		    end
		    if !IsValid(stackedtrace.Entity) and !stackedtrace.Hit then
		    	return
		    end
		    if IsValid(stackedtrace.Entity) and stackedtrace.Hit then

		    	table.insert(blockedthings, stackedtrace.Entity)

		    	if stackedtrace.Entity:GetMoveType() == MOVETYPE_WALK then
			    supportmass = supportmass + 85
		    	end
		    	if stackedtrace.Entity:GetMoveType() == MOVETYPE_STEP then
			    supportmass = supportmass + stackedtrace.Entity:GetPhysicsObject():GetMass()
		    	end
		    	if stackedtrace.Entity:GetMoveType() == MOVETYPE_VPHYSICS then
			    if stackedtrace.Entity:IsRagdoll() then
			    	supportmass = supportmass + ragdollmass(stackedtrace.Entity)
			    else
			    	if IsValid(stackedtrace.Entity:GetPhysicsObject()) then
				    supportmass = supportmass + stackedtrace.Entity:GetPhysicsObject():GetMass()
			    	end
			    end
		    	end
		    	stacktrace(stackedtrace.Entity)
		    end
	        end

	    	stacktrace(welded)
	    	supportmass = supportmass + ragdollmass(welded)
	    end


	    armnum = ent:TranslateBoneToPhysBone(ent:LookupBone("ValveBiped.Bip01_Head1"))
	    arm = ent:GetPhysicsObjectNum(armnum)
	    if !IsValid(arm) then return end


	    

	    
	    if welded:IsWorld() then
		supportmass = supportmass + math.huge
	    end

	    arm:SetVelocity(plr:EyeAngles():Forward() * math.Clamp(supportmass / 20, 0, 150) + arm:GetVelocity())
	    

	end
    end
end

function SWEP:SecondaryAttack()
    if CLIENT then return end
    local plr = self:GetOwner()
    for _, ent in ipairs(ents.FindByName(self.ragname)) do
	if !IsValid(ent) then return end
	local force = 100

	if IsValid(self.weldR) and plr:KeyDown(IN_FORWARD) then
 	    force = force * -2
	end

	local armnum = ent:TranslateBoneToPhysBone(ent:LookupBone("ValveBiped.Bip01_R_UpperArm"))
	local arm = ent:GetPhysicsObjectNum(armnum)
	if !IsValid(arm) then return end
	local aim = plr:EyeAngles():Forward()
	local armdir = arm:GetAngles():Forward()
	local rotateaxis = armdir:Cross(aim)
	if IsValid(self.weldR) and plr:KeyDown(IN_FORWARD) then
	    arm:SetAngleVelocity(rotateaxis * force)
	else
	    arm:ApplyTorqueCenter(rotateaxis * force)
	end

	armnum = ent:TranslateBoneToPhysBone(ent:LookupBone("ValveBiped.Bip01_R_ForeArm"))
	arm = ent:GetPhysicsObjectNum(armnum)
	if !IsValid(arm) then return end
	aim = plr:EyeAngles():Forward()
	armdir = arm:GetAngles():Forward()
	rotateaxis = armdir:Cross(aim)
	if IsValid(self.weldR) and plr:KeyDown(IN_FORWARD) then
	    arm:SetAngleVelocity(rotateaxis * force)
	else
	    arm:ApplyTorqueCenter(rotateaxis * force)
	end

	armnum = ent:TranslateBoneToPhysBone(ent:LookupBone("ValveBiped.Bip01_R_Hand"))
	arm = ent:GetPhysicsObjectNum(armnum)
	if !IsValid(arm) then return end
	aim = plr:EyeAngles():Forward()
	armdir = arm:GetAngles():Forward()
	rotateaxis = armdir:Cross(aim)
	if IsValid(self.weldR) and plr:KeyDown(IN_FORWARD) then
	    arm:SetAngleVelocity(rotateaxis * force)
	else
	    arm:ApplyTorqueCenter(rotateaxis * force)
	end

	if IsValid(self.weldR) and plr:KeyDown(IN_FORWARD) then
	    local supportmass = 0

	    if !IsValid(self.weldR) then return end
	    welded = self.weldR:GetConstrainedEntities()
	    if IsValid(welded) and IsValid(welded:GetPhysicsObject()) and !welded:IsWorld() then

	         local blockedthings = {welded, ent}

	         local function stacktrace(thing)
		    local minb, maxb = thing:GetRotatedAABB(thing:OBBMins(), thing:OBBMaxs())
		    local stackedtracepara = {}
		    stackedtracepara.start = thing:WorldSpaceCenter()
  		    stackedtracepara.endpos = thing:WorldSpaceCenter() + plr:EyeAngles():Forward() * (maxb.z * -1)
		    local tracefilter = table.Copy(blockedthings)
		    table.insert(tracefilter, thing)
		    stackedtracepara.filter = blockedthings
		    stackedtracepara.maxs = maxb
		    stackedtracepara.mins = Vector(minb.x, minb.y, 0)
		    stackedtracepara.mask = MASK_SOLID
		    local stackedtrace = util.TraceHull(stackedtracepara)
		    if stackedtrace.Entity:IsWorld() then
			supportmass = supportmass + math.huge
		    end
		    if !IsValid(stackedtrace.Entity) and !stackedtrace.Hit then
		    	return
		    end
		    if IsValid(stackedtrace.Entity) and stackedtrace.Hit then

		    	table.insert(blockedthings, stackedtrace.Entity)

		    	if stackedtrace.Entity:GetMoveType() == MOVETYPE_WALK then
			    supportmass = supportmass + 85
		    	end
		    	if stackedtrace.Entity:GetMoveType() == MOVETYPE_STEP then
			    supportmass = supportmass + stackedtrace.Entity:GetPhysicsObject():GetMass()
		    	end
		    	if stackedtrace.Entity:GetMoveType() == MOVETYPE_VPHYSICS then
			    if stackedtrace.Entity:IsRagdoll() then
			    	supportmass = supportmass + ragdollmass(stackedtrace.Entity)
			    else
			    	if IsValid(stackedtrace.Entity:GetPhysicsObject()) then
				    supportmass = supportmass + stackedtrace.Entity:GetPhysicsObject():GetMass()
			    	end
			    end
		    	end
		    	stacktrace(stackedtrace.Entity)
		    end
	        end

	    	stacktrace(welded)
	    	supportmass = supportmass + ragdollmass(welded)
	    end


	    armnum = ent:TranslateBoneToPhysBone(ent:LookupBone("ValveBiped.Bip01_Head1"))
	    arm = ent:GetPhysicsObjectNum(armnum)
	    if !IsValid(arm) then return end


	    

	    
	    if welded:IsWorld() then
		supportmass = supportmass + math.huge
	    end

	    arm:SetVelocity(plr:EyeAngles():Forward() * math.Clamp(supportmass / 20, 0, 150) + arm:GetVelocity())


	end
    end
end

