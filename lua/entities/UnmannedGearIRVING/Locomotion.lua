ENT.m_sIdleSequence = "idle"
ENT.m_sIdleSequenceAir = "jump"

ENT.flGravityMultiplierInAir = 3

ENT.flBodyStiffness = 28
ENT.flBodyDamping = 20

ENT.vHullMins = Vector( -30, -30 )
ENT.vHullMaxs = Vector( 30, 30, 160 )

ENT.vHullDuckMins = Vector( -20, -20 )
ENT.vHullDuckMaxs = Vector( 20, 20, 95 )

function ENT:ForceTurnAroundLeft( MyTable )
	MyTable.flBoneActuatorsTime = 0
	MyTable.AnimationSystemHalt( self, MyTable )
	local f = -math.Rand( .8, 1.2 )
	MyTable.PlaySequenceAndMove( self, "turn_b", -math.Rand( .75, 1 ), nil, function()
		MyTable.vaAimTargetBody = nil
		MyTable.Look( self, MyTable )
		MyTable.HandleTurning( self, MyTable )
	end, nil, f, f )
end

function ENT:ForceTurnAroundRight( MyTable )
	MyTable.flBoneActuatorsTime = 0
	MyTable.AnimationSystemHalt( self, MyTable )
	local f = math.Rand( .8, 1.2 )
	MyTable.PlaySequenceAndMove( self, "turn_b", math.Rand( .75, 1 ), nil, function()
		MyTable.vaAimTargetBody = nil
		MyTable.Look( self, MyTable )
		MyTable.HandleTurning( self, MyTable )
	end, nil, f, f )
end

function ENT:ForceTurnLeft( MyTable )
	MyTable.flBoneActuatorsTime = 0
	MyTable.AnimationSystemHalt( self, MyTable )
	local f = math.Rand( .8, 1.2 )
	MyTable.PlaySequenceAndMove( self, "turn_l", math.Rand( .75, 1 ), nil, function()
		MyTable.vaAimTargetBody = nil
		MyTable.Look( self, MyTable )
		MyTable.HandleTurning( self, MyTable )
	end, nil, f, f )
end

function ENT:ForceTurnRight( MyTable )
	local f = math.Rand( .75, 1 )
	MyTable.flBoneActuatorsTime = 0
	MyTable.AnimationSystemHalt( self, MyTable )
	local f = math.Rand( .8, 1.2 )
	MyTable.PlaySequenceAndMove( self, "turn_r", math.Rand( .75, 1 ), nil, function()
		MyTable.vaAimTargetBody = nil
		MyTable.Look( self, MyTable )
		MyTable.HandleTurning( self, MyTable )
	end, nil, f, f )
end

ENT.flTopSpeed = 512
ENT.flJogSpeed = ENT.flTopSpeed
ENT.flWalkSpeed = 70
ENT.flPurposeWalkSpeed = 75
ENT.flPowerWalkSpeed = 100

ENT.flChargeSpeed = 820

ENT.flJumpHeight = 1536

ENT.flSpeedUpAnimationsTime = 0
ENT.flSpeedUpAnimationsWeight = 0

// TODO: Implement dynamic turning, I guess
function ENT:MoveAlongPath( pPath, flSpeed, flHeight, tFilter, bAllowSliding, flToleranceOverride, bNoAvoid, fJump, fDrop )
	local pLocomotion = self.loco

	pLocomotion:SetJumpHeight( self.flJumpHeight )

	local f = GetVelocity( self ):Length()
	local flMultiplier = 1
	if CurTime() <= self.flSpeedUpAnimationsTime then flMultiplier = 1 / ( 1 - self.flSpeedUpAnimationsWeight ) end

	if self:IsOnGround() then self.flBoneActuatorsTime = math.max( self.flBoneActuatorsTime, CurTime() + .2 ) end

	if !self:IsOnGround() then
	elseif flSpeed <= ( self.flPowerWalkSpeed * 1.1 ) then
		if flSpeed <= self.flWalkSpeed * 1.1 then
			self.LATW_flValidTime = CurTime() + 1 / 3
			self.LATW_sActivity = "Walk"
		elseif flSpeed <= self.flPurposeWalkSpeed * 1.1 then
			self.LATW_flValidTime = CurTime() + 1 / 3
			self.LATW_sActivity = "PurposeWalk"
		else
			self.LATW_flValidTime = CurTime() + 1 / 3
			self.LATW_sActivity = "PowerWalk"
		end

		self:DoRootMotion( "walk", flSpeed * flMultiplier, nil, nil, flHeight )
	else
		self.LATW_flValidTime = CurTime() + 1
		self.LATW_sActivity = "Sprint"

		self:DoRootMotion( "run", flSpeed * flMultiplier, nil, nil, flHeight )
	end

	self:GroundMovement( pPath, tFilter, flToleranceOverride, bNoAvoid, fJump, fDrop )
end

ENT.flBoneActuatorsTime = 0
ENT.flBoneActuatorsStand = 0
ENT.flBoneActuatorsCrouch = 0

local vTemp = Vector()
local aTemp = Angle()

ENT.m_flCrouchTarget = 1

function ENT:Crouching() return self.m_flCrouchTarget end
function ENT:SetCrouchTarget( flTarget ) self.m_flCrouchTarget = flTarget end
function ENT:GetCrouchTarget() return self.m_flCrouchTarget end

function ENT:ApplyGoddamnBonesFix()
	local flCrouchTarget = self.m_flCrouchTarget

	local vMins = self.vHullMins

	local vWithOffset = Vector( vMins )
	vWithOffset[ 3 ] = vWithOffset[ 3 ] + 12

	if self.m_bLastRealCrouch && util.TraceHull( {
		start = self:GetPos(),
		endpos = self:GetPos(),
		mins = vWithOffset,
		maxs = self.vHullMaxs,
		filter = function( pEntity )
			if pEntity == self || IsBullshitNonSolidEntity( pEntity ) then return false end
			return true
		end,
		mask = MASK_SOLID
	} ).Hit then flCrouchTarget = 0 end

	self.m_bLastRealCrouch = flCrouchTarget < 1

	local flStand = math.Approach( self.flBoneActuatorsStand, CurTime() <= self.flBoneActuatorsTime && flCrouchTarget || 0, 2 * FrameTime() )
	self.flBoneActuatorsStand = flStand

	local flCrouch = math.Approach( self.flBoneActuatorsCrouch, CurTime() <= self.flBoneActuatorsTime && ( 1 - flCrouchTarget ) || 0, 2 * FrameTime() )
	self.flBoneActuatorsCrouch = flCrouch

	do
		// I guess this is a hack?
		local flCrouch = flCrouch
		if self.Schedule && self.Schedule.m_sName == "GekkoCharge" then flCrouch = 1 end
		local vTargetMins, vTargetMaxs = LerpVector( flCrouch, vMins, self.vHullDuckMins ), LerpVector( flCrouch, self.vHullMaxs, self.vHullDuckMaxs )
		local vCurrentMins, vCurrentMaxs = self:GetCollisionBounds()
		if vCurrentMins != vTargetMins || vCurrentMaxs != vTargetMaxs then
			self:SetCollisionBounds( vTargetMins, vTargetMaxs )
	
			local flMass = self:GetPhysicsObject():GetMass()
	
			if !IsValid( self:GetParent() ) && self:PhysicsInitShadow( false, false ) then
				local pPhys = self:GetPhysicsObject()
				if IsValid( pPhys ) then pPhys:SetMass( flMass ) end
			end
		end
	end

	local flMove = 0

	local iLayer = self.tSequences.walk
	if iLayer then flMove = flMove + self:GetLayerWeight( iLayer ) end
	
	local iLayer = self.tSequences.run
	if iLayer then flMove = flMove + self:GetLayerWeight( iLayer ) end

	local i = self:LookupBone "bone081"
	aTemp[ 1 ] = 0
	aTemp[ 2 ] = 0
	aTemp[ 3 ] = -10 * flStand + 70 * flCrouch
	self:ManipulateBoneAngles( i, aTemp )

	local i = self:LookupBone "bone049"
	aTemp[ 1 ] = 0
	aTemp[ 2 ] = 0
	aTemp[ 3 ] = -10 * flStand + 70 * flCrouch
	self:ManipulateBoneAngles( i, aTemp )

	local i = self:LookupBone "bone083"
	vTemp[ 1 ] = 0
	vTemp[ 2 ] = 0
	vTemp[ 3 ] = -26 * flCrouch
	self:ManipulateBonePosition( i, vTemp )
	aTemp[ 1 ] = 0
	aTemp[ 2 ] = 0
	aTemp[ 3 ] = 40 * flStand - 55 * flCrouch
	self:ManipulateBoneAngles( i, aTemp )

	local i = self:LookupBone "bone051"
	vTemp[ 1 ] = 0
	vTemp[ 2 ] = 0
	vTemp[ 3 ] = -26 * flCrouch
	self:ManipulateBonePosition( i, vTemp )
	aTemp[ 1 ] = 0
	aTemp[ 2 ] = 0
	aTemp[ 3 ] = 40 * flStand - 55 * flCrouch
	self:ManipulateBoneAngles( i, aTemp )

	local i = self:LookupBone "bone004"
	aTemp[ 1 ] = 0
	aTemp[ 2 ] = 0
	aTemp[ 3 ] = -30 * flStand - 30 * flCrouch
	self:ManipulateBoneAngles( i, aTemp )
	vTemp[ 1 ] = 1
	vTemp[ 2 ] = 1
	vTemp[ 3 ] = 1 - .5 * flStand
	self:ManipulateBoneScale( i, vTemp )
	vTemp[ 1 ] = 0
	vTemp[ 2 ] = -5 * flStand
	vTemp[ 3 ] = -5 * flStand
	self:ManipulateBonePosition( i, vTemp )
	local i = self:LookupBone "bone005"
	aTemp[ 1 ] = 0
	aTemp[ 2 ] = 0
	aTemp[ 3 ] = 32 * flStand + 30 * flCrouch
	self:ManipulateBoneAngles( i, aTemp )

	local i = self:LookupBone "bone000"
	aTemp[ 1 ] = 0
	aTemp[ 2 ] = 0
	aTemp[ 3 ] = -22.5 * math.max( flStand, flCrouch )
	self:ManipulateBoneAngles( i, aTemp )

	vTemp[ 1 ] = 0
	vTemp[ 2 ] = 0
	vTemp[ 3 ] = ( 20 - flMove * 7 ) * flStand - 50 * flCrouch
	self:ManipulateBonePosition( i, vTemp )
end
