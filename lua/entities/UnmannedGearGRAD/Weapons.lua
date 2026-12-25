DEFINE_BASECLASS "BaseActor"

local MACHINEGUN_BASE_BONE = "bone055"
local MACHINEGUN_BONE = "bone056"
local AUTOCANNON_BONE = "bone010"

ENT.flKordStiffness = 55
ENT.flKordDamping = 14

ENT.flCannonStiffness = 30
ENT.flCannonDamping = 10

local ScreenShake = util.ScreenShake

ENT.pActiveWeaponTemplates = {
	Kord = {
		Attachment = function() return "Kord" end,

		BarrelVector = function( self )
			local vPos, aAngles = self:GetBonePosition( self:LookupBone( MACHINEGUN_BONE ) )
			return vPos + aAngles:Up() * 57 - aAngles:Right() * 3.1
		end,

		BarrelDirection = function( self )
			local _, aAngles = self:GetBonePosition( self:LookupBone( MACHINEGUN_BONE ) )
			return aAngles:Up()
		end,

		SpreadX = function() return .00188 end,
		SpreadY = function() return .00188 end,

		Automatic = function() return true end,

		Delay = function() return 60 / 750 end,

		Sound = function() return "UnmannedGearGRADKordFire" end,
		SoundAuto = function() return "UnmannedGearGRADKordFireAuto" end,

		Damage = function() return 70 end,

		// TODO: HMG reverb
		//	ReverbRoomScale = function() return 800 ^ 3 end,
		//	
		//	ReverbAtmosphereInside = function() return "WeaponAtmosphereAssaultRifleInside" end,
		//	ReverbAtmosphereOutside = function() return "WeaponAtmosphereAssaultRifleOutside" end,
		//	
		//	ReverbReflectionInside = function() return "WeaponReflectionAssaultRifleInside" end,
		//	ReverbReflectionOutside = function() return "WeaponReflectionAssaultRifleOutside" end,
		//	
		//	ReverbReflectionInsideVolume = function() return	.35 end,
		//	ReverbReflectionOutsideVolume = function() return	.35 end,
		//	ReverbAtmosphereInsideVolume = function() return	.35 end,
		//	ReverbAtmosphereOutsideVolume = function() return	.35 end
	},

	Autocannon = {
		Attachment = function() return "Autocannon" end,

		BarrelVector = function( self )
			local vPos, aAngles = self:GetBonePosition( self:LookupBone( AUTOCANNON_BONE ) )
			return vPos + aAngles:Up() * 73 + aAngles:Right() * 5
		end,

		BarrelDirection = function( self )
			local _, aAngles = self:GetBonePosition( self:LookupBone( AUTOCANNON_BONE ) )
			return aAngles:Up()
		end,

		SpreadX = function() return .012 end,
		SpreadY = function() return .012 end,

		Automatic = function() end,

		Delay = function() return 60 / 200 end,

		Sound = function() return "GRADCannonFire" end,

		MuzzleFlash = function() return "UnmannedGearGRAD76mmMuzzleFlash" end,

		Projectile = function() return "UnmannedGearGRAD76mmShell" end,

		Effects = function( self, vShoot ) ScreenShake( vShoot, 48, 250, .18, 3000, true ) end,

		// TODO: Cannon reverb
		//	ReverbRoomScale = function() return 800 ^ 3 end,
		//	
		//	ReverbAtmosphereInside = function() return "WeaponAtmosphereAssaultRifleInside" end,
		//	ReverbAtmosphereOutside = function() return "WeaponAtmosphereAssaultRifleOutside" end,
		//	
		//	ReverbReflectionInside = function() return "WeaponReflectionAssaultRifleInside" end,
		//	ReverbReflectionOutside = function() return "WeaponReflectionAssaultRifleOutside" end,
		//	
		//	ReverbReflectionInsideVolume = function() return	.35 end,
		//	ReverbReflectionOutsideVolume = function() return	.35 end,
		//	ReverbAtmosphereInsideVolume = function() return	.35 end,
		//	ReverbAtmosphereOutsideVolume = function() return	.35 end
	}
}

ENT.pActiveBodyTemplates = {
	Kord = {
		SetAimTarget = function( self, vaAimTarget ) self.vaAimTargetKord = vaAimTarget end,
		GetAimTarget = function( self ) return self.vaAimTargetKord end
	},

	Autocannon = {
		SetAimTarget = function( self, vaAimTarget ) self.vaAimTargetCannon = vaAimTarget end,
		GetAimTarget = function( self ) return self.vaAimTargetCannon end
	}
}

function ENT:SlideSoundContext()
	self.SOUND_bSmoothEntry = true
end

// TODO: Will using RotateBone improve turning, since it accounts for parallax aim?
function ENT:Think( ... )
	local pSkateLoop = self.m_pSkateLoop

	if !pSkateLoop then
		pSkateLoop = CreateSound( self, "UnmannedGearGRADSkateLoop" )
		self:SlideSoundContext()
		pSkateLoop:Play()
		self:SlideSoundContext()
		pSkateLoop:ChangeVolume( 0 )
		self.m_pSkateLoop = pSkateLoop
	end

	local b = CurTime() <= self.flSkateTime
	if b then
		self:SlideSoundContext()
		pSkateLoop:ChangeVolume( math.Approach( pSkateLoop:GetVolume(), 1, FrameTime() ) )
		local flSlide = GetVelocity( self ):Length() / self.flTopSpeed
		self:SlideSoundContext()
		pSkateLoop:ChangePitch( flSlide ^ .5 * 125 )
	else
		self:SlideSoundContext()
		pSkateLoop:ChangeVolume( math.Approach( pSkateLoop:GetVolume(), 0, FrameTime() ) )
	end

	local iBoneID = self:LookupBone( AUTOCANNON_BONE )
	if iBoneID && self.aCannonAngles then
		local vPos, aAngles = self:GetBonePosition( iBoneID )

		local aDesAim

		local vShoot = vPos + aAngles:Up() * 73 + aAngles:Right() * 5

		local vaCannonTarget = self.vaAimTargetCannon
		if isvector( vaCannonTarget ) then
			aDesAim = ( vaCannonTarget - vShoot ):Angle()
		elseif isangle( vaCannonTarget ) then
			aDesAim = vaCannonTarget
		else aDesAim = self:GetAngles() end

		local aCurrentAngles = self:GetAngles()
		//	if self.m_bInBunkerMode then
		//		// I don't know why, but for some reason, this simple inversion actually works :D
		//		aDesAim[ 1 ] = math.NormalizeAngle( aCurrentAngles[ 1 ] + math.Clamp( math.AngleDifference( aCurrentAngles[ 1 ], aDesAim[ 1 ] ), -60, 60 ) )
		//		aDesAim[ 2 ] = math.NormalizeAngle( aCurrentAngles[ 2 ] + math.Clamp( math.AngleDifference( aCurrentAngles[ 2 ], aDesAim[ 2 ] ), -60, 60 ) )
		//	else
			aDesAim[ 1 ] = math.NormalizeAngle( aCurrentAngles[ 1 ] + math.Clamp( math.AngleDifference( aDesAim[ 1 ], aCurrentAngles[ 1 ] ), -60, 60 ) )
			aDesAim[ 2 ] = math.NormalizeAngle( aCurrentAngles[ 2 ] + math.Clamp( math.AngleDifference( aDesAim[ 2 ], aCurrentAngles[ 2 ] ), -60, 60 ) )
		//	end

		local aCannonAngles = self.aCannonAngles
		aCurrentAngles:Add( aCannonAngles )

		local vCannonVelocity = self.vCannonVelocity
		vCannonVelocity:Add( Vector(
			math.AngleDifference( aDesAim[ 1 ], aCurrentAngles[ 1 ] ),
			math.AngleDifference( aDesAim[ 2 ], aCurrentAngles[ 2 ] )
		) * self.flCannonStiffness * FrameTime() )
		vCannonVelocity:Mul( math.exp( -self.flCannonDamping * FrameTime() ) )

		aCannonAngles[ 1 ] = aCannonAngles[ 1 ] + vCannonVelocity[ 1 ] * FrameTime()
		aCannonAngles[ 2 ] = aCannonAngles[ 2 ] + vCannonVelocity[ 2 ] * FrameTime()

		self:ManipulateBoneAngles( iBoneID, Angle( aCannonAngles[ 2 ], 0, aCannonAngles[ 1 ] ) )
	end

	if self.aKordAngles then
		local iBoneID = self:LookupBone( MACHINEGUN_BONE )

		local vPos, aAngles = self:GetBonePosition( iBoneID )

		local aDesAim

		local vShoot = vPos + aAngles:Up() * 57 - aAngles:Right() * 3.1

		local vaKordTarget = self.vaAimTargetKord
		if isvector( vaKordTarget ) then
			aDesAim = ( vaKordTarget - vShoot ):Angle()
		elseif isangle( vaKordTarget ) then
			aDesAim = vaKordTarget
		else aDesAim = self:GetAngles() end

		local aCurrentAngles = self:GetAngles()
		aDesAim[ 1 ] = math.NormalizeAngle( aCurrentAngles[ 1 ] + math.Clamp( math.AngleDifference( aDesAim[ 1 ], aCurrentAngles[ 1 ] ), -45, 45 ) )

		local aKordAngles = self.aKordAngles
		aCurrentAngles:Add( aKordAngles )

		local vKordVelocity = self.vKordVelocity
		vKordVelocity:Add( Vector(
			math.AngleDifference( aDesAim[ 1 ], aCurrentAngles[ 1 ] ),
			math.AngleDifference( aDesAim[ 2 ], aCurrentAngles[ 2 ] )
		) * self.flKordStiffness * FrameTime() )
		vKordVelocity:Mul( math.exp( -self.flKordDamping * FrameTime() ) )

		aKordAngles[ 1 ] = aKordAngles[ 1 ] + vKordVelocity[ 1 ] * FrameTime()
		aKordAngles[ 2 ] = aKordAngles[ 2 ] + vKordVelocity[ 2 ] * FrameTime()

		if self:HasSkill "UnmannedGearGRAD.Kord.TactileLaser" then
			local tr = util.TraceLine {
				start = vShoot,
				endpos = vShoot + aAngles:Up() * 999999,
				filter = self,
				mask = MASK_OPAQUE_AND_NPCS
			}
			local pEntity = tr.Entity
			// This used to be here, and I guess that's cool, however.
			// It made the GRAD shoot during melees. I find that dumb,
			// as it's supposed to be processing, well, the melee, lore wise.
			// I could, of course, add a whole ass permission system...
			// but now that I think about it, this feature is just... mid.
			// The spotting is neat, sure, but the instant shoot was an old
			// hacky ass thing I made when I didn't have proper weapon
			// can shoot checks. So I guess that's why I thought that
			// this was such a cool feature back then? Either way, I don't now.
			//	if IsValid( pEntity ) && self:UpdateMemory( pEntity ) == "Hostile" then FireWeapon( self, "Kord", self.pActiveWeaponTemplates.Kord ) end
			if IsValid( pEntity ) then self:UpdateMemory( pEntity ) end
		end

		self:SetKordAngles( self:GetAngles() + Angle( aKordAngles[ 1 ], aKordAngles[ 2 ] ) )

		self:ManipulateBoneAngles( self:LookupBone( MACHINEGUN_BASE_BONE ), Angle( aKordAngles[ 2 ] ) )
		self:ManipulateBoneAngles( iBoneID, Angle( 0, 0, aKordAngles[ 1 ] ) )
	end

	return BaseClass.Think( self, ... )
end

