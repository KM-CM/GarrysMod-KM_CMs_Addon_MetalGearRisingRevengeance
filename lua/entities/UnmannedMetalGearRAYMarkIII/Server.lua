DEFINE_BASECLASS "BaseActor"

if !CLASS_DESPERADO_WORLD_MARSHAL then Add_NPC_Class "CLASS_DESPERADO_WORLD_MARSHAL" end

ENT.m_iDefaultClass = CLASS_DESPERADO_WORLD_MARSHAL

ENT.bCannotCarryWeapons = true

ENT.flVisionYaw = 120
ENT.flVisionPitch = 80

function ENT:OnTakeDamage( dDamage )
	dDamage:ScaleDamage( math.Clamp( dDamage:GetDamage() / 2000, 0, 1 ) )

	return BaseClass.OnTakeDamage( self, dDamage )
end

local LEFT_FOOT_BONE = "bone032"
local RIGHT_FOOT_BONE = "bone043"

local Shake = util.ScreenShake

ENT.SequenceEvents = {
	walk = {
		[ .16 ] = function( self, _, flWeight )
			if flWeight <= .75 then return end

			local vFoot = self:GetBonePosition( self:LookupBone( RIGHT_FOOT_BONE ) )

			local pData = EffectData()
			pData:SetOrigin( vFoot )
			pData:SetStart( GetVelocity( self ) )
			util.Effect( "MetalGearRAYWalkStep", pData )

			self.SOUND_vOrigin = vFoot
			self:EmitSound "MetalGearRAYWalkHydraulics"

			self.SOUND_vOrigin = vFoot
			self.SOUND_flFakeTerrorDecibels = 150
			self:EmitSound "MetalGearRAYWalkStep"

			local pData = EffectData()
			pData:SetOrigin( vFoot )
			util.Effect( "MetalGearRAYLandFoot", pData )

			function self:GAME_OnHurtSomething( pEntity, dDamage )
				if self:Disposition( pEntity ) == D_LI then return true end
				dDamage:SetDamage( 8192 )
				dDamage:SetDamageType( DMG_RAYLEIGH )
			end

			util.BlastDamage( self, self, vFoot, 128, 1 )
			Shake( vFoot, 16, 1, 1, 8192, true )
			self.GAME_OnHurtSomething = nil
		end,

		[ .7 ] = function( self, _, flWeight )
			if flWeight <= .75 then return end

			local vFoot = self:GetBonePosition( self:LookupBone( LEFT_FOOT_BONE ) )

			local pData = EffectData()
			pData:SetOrigin( vFoot )
			pData:SetStart( GetVelocity( self ) )
			util.Effect( "MetalGearRAYWalkStep", pData )

			self.SOUND_vOrigin = vFoot
			self:EmitSound "MetalGearRAYWalkHydraulics"

			self.SOUND_vOrigin = vFoot
			self.SOUND_flFakeTerrorDecibels = 150
			self:EmitSound "MetalGearRAYWalkStep"

			local pData = EffectData()
			pData:SetOrigin( vFoot )
			util.Effect( "MetalGearRAYLandFoot", pData )

			function self:GAME_OnHurtSomething( pEntity, dDamage )
				if self:Disposition( pEntity ) == D_LI then return true end
				dDamage:SetDamage( 8192 )
				dDamage:SetDamageType( DMG_RAYLEIGH )
			end

			util.BlastDamage( self, self, vFoot, 128, 1 )
			Shake( vFoot, 16, 1, 1, 8192, true )
			self.GAME_OnHurtSomething = nil
		end
	}
}

function ENT:Initialize()
	self:SetModel "models/ray.mdl"

	self:SetHealth( 131072 )
	self:SetMaxHealth( 131072 )

	self:SetCollisionBounds( self.vHullMins, self.vHullMaxs )

	if self:PhysicsInitShadow( false, false ) then self:GetPhysicsObject():SetMass( 505000 ) end

	self.aHeadAngles = Angle()
	self.vHeadVelocity = Vector()

	self:SetBloodColor( BLOOD_COLOR_MECH )

	BaseClass.Initialize( self )
end

function ENT:OnKilled( dDamage )
	if BaseClass.OnKilled( self, dDamage ) then return end
	self:Remove()
end

function ENT:OnLandOnGround()
	if CurTime() <= self:GetCreationTime() + .1 then return end

	self.sCallMeInRunBehaviour = "Land"
	self.fCallMeInRunBehaviour = function( self, MyTable )
		MyTable.AnimationSystemHalt( self, MyTable )

		local bLanded, bSmoked
		MyTable.PlaySequenceAndWait( self, "fly_end", math.Rand( .75, 1.25 ), nil, function( _, flCycle )
			if bSmoked || flCycle < .1 then return end

			if !bLanded then
				bLanded = true

				self.SOUND_flFakeTerrorDecibels = 200
				self:EmitSound "MetalGearRAYLand"
			end

			if flCycle < .12 then return end

			bSmoked = true

			local vFoot = self:GetBonePosition( self:LookupBone( LEFT_FOOT_BONE ) )

			local pData = EffectData()
			pData:SetOrigin( vFoot )
			util.Effect( "MetalGearRAYLandFoot", pData )

			function self:GAME_OnHurtSomething( pEntity, dDamage )
				if self:Disposition( pEntity ) == D_LI then return true end
				local v = pEntity:GetPos()
				v:Add( pEntity:OBBCenter() )
				v:Sub( vFoot )
				v:Normalize()
				v[ 3 ] = v[ 3 ] + math.Rand( .15, .3 )
				v = LerpVector( math.Rand( 0, .2 ), v, VectorRand() )
				v:Normalize()
				v:Mul( math.Rand( 760 * 85, 780 * 85 ) )
				dDamage:SetDamageForce( v )
				dDamage:SetDamage( 8192 )
				dDamage:SetDamageType( DMG_RAYLEIGH )
			end

			util.BlastDamage( self, self, vFoot, 512, 1 )
			Shake( vFoot, 8, 40, 1.5, 8192, true )
			self.GAME_OnHurtSomething = nil

			local vFoot = self:GetBonePosition( self:LookupBone( RIGHT_FOOT_BONE ) )

			function self:GAME_OnHurtSomething( pEntity, dDamage )
				if self:Disposition( pEntity ) == D_LI then return true end
				local v = pEntity:GetPos()
				v:Add( pEntity:OBBCenter() )
				v:Sub( vFoot )
				v:Normalize()
				v[ 3 ] = v[ 3 ] + math.Rand( .15, .3 )
				v = LerpVector( math.Rand( 0, .2 ), v, VectorRand() )
				v:Normalize()
				v:Mul( math.Rand( 760 * 85, 780 * 85 ) )
				dDamage:SetDamageForce( v )
				dDamage:SetDamage( 8192 )
				dDamage:SetDamageType( DMG_RAYLEIGH )
			end

			util.BlastDamage( self, self, vFoot, 512, 1 )
			Shake( vFoot, 8, 40, 1.5, 8192, true )
			self.GAME_OnHurtSomething = nil

			local pData = EffectData()
			pData:SetOrigin( vFoot )
			util.Effect( "MetalGearRAYLandFoot", pData )
		end )

		return true
	end
end

ENT.m_sDefaultCombatSchedule = "IntimidationWalk"

include "Locomotion.lua"
