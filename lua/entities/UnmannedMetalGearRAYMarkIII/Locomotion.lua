ENT.m_sIdleSequence = "idle"
ENT.m_sIdleSequenceAir = "fly_loop"

ENT.vHullMins = Vector( -200, -200, 0 )
ENT.vHullMaxs = Vector( 200, 200, 800 )

ENT.flBodyStiffness = 2
ENT.flBodyDamping = 8

ENT.flGravityMultiplierInAir = 1.5

ENT.flTopSpeed = 280
ENT.flJogSpeed = ENT.flTopSpeed
ENT.flWalkSpeed = 280
ENT.flPowerWalkSpeed = 280

ENT.flJumpHeight = 8192

function ENT:WarmupJump( MyTable )
	MyTable = MyTable || self

	MyTable.AnimationSystemHalt( self, MyTable )

	MyTable.PlaySequenceAndMove( self, "fly_start", math.Rand( 1, 1.5 ), nil, function()
		MyTable.Look( self, MyTable )
		MyTable.HandleTurning( self, MyTable )
	end )
end

function ENT:MoveAlongPath( pPath, flSpeed, _, tFilter )
	local pLocomotion = self.loco

	pLocomotion:SetJumpHeight( self.flJumpHeight )

	if self:IsOnGround() then self:DoRootMotion( "walk", flSpeed, nil, nil, self:GetCrouchTarget() ) end

	self:GroundMovement( pPath, tFilter )
end
