ENT.flBodyStiffness = 40
ENT.flBodyDamping = 15

ENT.flTopSpeed = 1750
ENT.flJogSpeed = ENT.flTopSpeed
ENT.flWalkSpeed = 100

ENT.flSkateTime = 0

ENT.m_sIdleSequence = "idle"

local GRAD_WIGGLE_RATE = 15

function ENT:MoveAlongPath( pPath, flSpeed, _, tFilter )
	local vVelocity = GetVelocity( self )

	local flVelocity = vVelocity:Length()

	local bWalking = flSpeed <= ( self.flWalkSpeed * 1.1 )
	if !bWalking then
		local pLocomotion = self.loco
		pLocomotion:SetDesiredSpeed( flSpeed )
		local flAccelDecel = self.flTopSpeed * .5
		pLocomotion:SetAcceleration( flAccelDecel )
		pLocomotion:SetDeceleration( flAccelDecel )
		pLocomotion:SetJumpHeight( 0 )
	end

	if !bWalking && ( flVelocity <= 12 || !self:IsOnGround() ) then self:PromoteSequence( self.m_sIdleSequence, nil, nil, nil, GRAD_WIGGLE_RATE, GRAD_WIGGLE_RATE )
	elseif bWalking then
		self:DoRootMotion( "walk_f", flSpeed )
	else
		self.flSkateTime = CurTime() + .1

		local dVelocity = vVelocity:GetNormalized()

		local flTilt = math.Clamp( ( flVelocity / self.flTopSpeed ) ^ .01, 0, 1 )

		local flDot = dVelocity:Dot( self:GetForward() )
		if flDot > 0 then
			self:PromoteSequence( "dash_f", flVelocity / self:GetSequenceGroundSpeed( self:LookupSequence "dash_f" ), flTilt * flDot, nil, GRAD_WIGGLE_RATE, GRAD_WIGGLE_RATE )
		else
			self:PromoteSequence( "dash_b", flVelocity / self:GetSequenceGroundSpeed( self:LookupSequence "dash_b" ), flTilt * -flDot, nil, GRAD_WIGGLE_RATE, GRAD_WIGGLE_RATE )
		end

		flDot = dVelocity:Dot( self:GetRight() )
		if flDot > 0 then
			self:PromoteSequence( "dash_r", flVelocity / self:GetSequenceGroundSpeed( self:LookupSequence "dash_r" ), flTilt * flDot, nil, GRAD_WIGGLE_RATE, GRAD_WIGGLE_RATE )
		else
			self:PromoteSequence( "dash_l", flVelocity / self:GetSequenceGroundSpeed( self:LookupSequence "dash_l" ), flTilt * -flDot, nil, GRAD_WIGGLE_RATE, GRAD_WIGGLE_RATE )
		end

		local flWeight = 1

		local iLayer = self.tSequences.dash_f
		if iLayer then flWeight = flWeight - self:GetLayerWeight( iLayer ) end
		local iLayer = self.tSequences.dash_b
		if iLayer then flWeight = flWeight - self:GetLayerWeight( iLayer ) end
		local iLayer = self.tSequences.dash_r
		if iLayer then flWeight = flWeight - self:GetLayerWeight( iLayer ) end
		local iLayer = self.tSequences.dash_l
		if iLayer then flWeight = flWeight - self:GetLayerWeight( iLayer ) end

		self:PromoteSequence( self.m_sIdleSequence, nil, math.Clamp( flWeight, 0, 1 ), nil, GRAD_WIGGLE_RATE, GRAD_WIGGLE_RATE )
	end

	self:GroundMovement( pPath, tFilter )
end
