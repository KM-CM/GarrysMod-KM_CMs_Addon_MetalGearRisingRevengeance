// NOTE: We desperately need to rely on more than just UnmannedGearGRAD.Kord.TactileLaser!
// But I didn't code those bone helpers into the base yet, so yeah...
// TODO: I did now so MAKE THIS SOMETIME

// TODO: Remake all the weapons up to standard!

DEFINE_BASECLASS "BaseActor"

if !CLASS_DESPERADO_WORLD_MARSHAL then Add_NPC_Class "CLASS_DESPERADO_WORLD_MARSHAL" end
ENT.m_iDefaultClass = CLASS_DESPERADO_WORLD_MARSHAL

ENT.bNightVision = true

ENT.vHullMins = Vector( -100, -100 )
ENT.vHullMaxs = Vector( 100, 100, 240 )
ENT.vHullDuckMins = ENT.vHullMins
ENT.vHullDuckMaxs = ENT.vHullMaxs

ENT.bCannotCarryWeapons = true

ENT.flVisionYaw = 90
ENT.flVisionPitch = 60

local util_ScreenShake = util.ScreenShake

ENT.tSequenceEvents = {
	wall_enter = {
		[ .1 ] = function( self )
			self:EmitSound "UnmannedGearGRADTransformingSetup"
			self:EmitSound "UnmannedGearGRADTransformingChargeup"
		end,
		[ .3 ] = function( self ) self:EmitSound "UnmannedGearGRADTransformingSetup" end,
		[ .4 ] = function( self )
			self:EmitSound "UnmannedGearGRADTransformingSetup"
			self:EmitSound "UnmannedGearGRADTransformingMetal"
		end,
		[ .46 ] = function( self )
			self:EmitSound "UnmannedGearGRADTransformingShift"
			self:EmitSound "UnmannedGearGRADTransformingMetal"
		end,
		[ .5 ] = function( self )
			self:EmitSound "UnmannedGearGRADTransformingShift"
		end,
		[ .75 ] = function( self )
			self:EmitSound "UnmannedGearGRADTransformingShift"
		end,
		[ .85 ] = function( self )
			self:EmitSound "UnmannedGearGRADTransformingMetal"
		end
	},

	wall_exit = {
		[ .1 ] = function( self )
			self:EmitSound "UnmannedGearGRADTransformingSetup"
			self:EmitSound "UnmannedGearGRADTransformingChargeup"
		end,
		[ .4 ] = function( self )
			self:EmitSound "UnmannedGearGRADTransformingSetup"
		end,
		[ .6 ] = function( self )
			self:EmitSound "UnmannedGearGRADTransformingSetup"
		end,
		[ .72 ] = function( self )
			self:EmitSound "UnmannedGearGRADTransformingMetal"
		end,
		[ .8 ] = function( self )
			self:EmitSound "UnmannedGearGRADTransformingShift"
		end
	},

	walk_f = {
		[ .1 ] = function( self )
			util_ScreenShake( self:GetPos() + self:OBBCenter(), 3, 1, 1, 4096, true )
			self:EmitSound "UnmannedGearGRADWalkShift"
			self:EmitSound "UnmannedGearGRADWalkMetal"
		end,
		[ .4 ] = function( self )
			util_ScreenShake( self:GetPos() + self:OBBCenter(), 3, 1, 1, 4096, true )
			self:EmitSound "UnmannedGearGRADWalkShift"
			self:EmitSound "UnmannedGearGRADWalkMetal"
		end,
	},

	attack1 = {
		[ 0 ] = function( self ) self:EmitSound "UnmannedGearGRADTransformingSetup" end,
		[ .1 ] = function( self ) self:EmitSound "UnmannedGearGRADTransformingShift" end,
		[ .48 ] = function( self ) self:EmitSound "UnmannedGearGRADTransformingShift" end,
		[ .65 ] = function( self ) self:EmitSound "UnmannedGearGRADTransformingShift" end,
		[ .8 ] = function( self ) self:EmitSound "UnmannedGearGRADTransformingSetup" end
	},

	attack3 = {
		[ 0 ] = function( self ) self:EmitSound "UnmannedGearGRADTransformingSetup" end,
		[ .2 ] = function( self ) self:EmitSound "UnmannedGearGRADTransformingShift" end,
		[ .5 ] = function( self ) self:EmitSound "UnmannedGearGRADTransformingShift" end,
		[ .6 ] = function( self ) self:EmitSound "UnmannedGearGRADTransformingSetup" end,
		[ .8 ] = function( self ) self:EmitSound "UnmannedGearGRADTransformingSetup" end
	},

	attack4 = {
		[ 0 ] = function( self ) self:EmitSound "UnmannedGearGRADTransformingSetup" end,
		[ .15 ] = function( self ) self:EmitSound "UnmannedGearGRADTransformingShift" end,
		[ .65 ] = function( self ) self:EmitSound "UnmannedGearGRADTransformingShift" end,
		[ .75 ] = function( self ) self:EmitSound "UnmannedGearGRADTransformingSetup" end,
		[ .9 ] = function( self ) self:EmitSound "UnmannedGearGRADTransformingShift" end
	},

	attack_legspin_start = {
		[ .25 ] = function( self )
			self:EmitSound "UnmannedGearGRADTransformingSetup"
		end,

		[ .7 ] = function( self )
			self:EmitSound "UnmannedGearGRADWhoosh"
		end,
	},

	attack_legspin = {
		[ .3 ] = function( self )
			self:EmitSound "UnmannedGearGRADWhoosh"
		end,
	},

	attack_legspin_end = {
		[ 0 ] = function( self )
			self:EmitSound "UnmannedGearGRADTransformingWhoosh"
		end,

		[ .05 ] = function( self )
			self:EmitSound "UnmannedGearGRADTransformingSetup"
		end,

		[ .65 ] = function( self )
			self:EmitSound "UnmannedGearGRADWalkShift"
			self:EmitSound "UnmannedGearGRADWalkMetal"
		end
	},
}

function ENT:GrantDefaultSkills()
	local MyTable = BaseClass.GrantDefaultSkills( self )
	if !MyTable then return end
	MyTable.GrantSkill( self, "UnmannedGearGRAD.Kord.TactileLaser", MyTable )
end

function ENT:Initialize()
	self:SetModel "models/dughoo/mgrr2025/grad.mdl"

	self:SetHealth( 65536 )
	self:SetMaxHealth( 65536 )

	self:SetCollisionBounds( self.vHullMins, self.vHullMaxs )

	self:SetBloodColor( BLOOD_COLOR_MECH )

	if self:PhysicsInitShadow( false, false ) then self:GetPhysicsObject():SetMass( 36288 ) end

	self:GrantDefaultSkills()

	self.aKordAngles = Angle()
	self.vKordVelocity = Vector()

	self.aCannonAngles = Angle()
	self.vCannonVelocity = Vector()

	BaseClass.Initialize( self )
end

function ENT:OnKilled( ... )
	if BaseClass.OnKilled( self, ... ) then return end
	self:Remove()
end

function ENT:OnRemove()
	local p = self.m_pSkateLoop
	if p then p:Stop() self.m_pSkateLoop = nil end
	BaseClass.OnRemove( self )
end

function ENT:Stand() self.loco:SetJumpHeight( 0 ) BaseClass.Stand( self ) end

ENT.m_sDefaultCombatSchedule = "SkatePlatform"

local math_Rand = math.Rand

local WALL_MELEE_MINS = Vector( -48, -48, 12 )
local WALL_MELEE_MAXS = Vector( 48, 48, 64 )

local function BunkerFire( self, pSchedule, MyTable, pEnemy, pTrueEnemy )
	MyTable.vaAimTargetKord = pEnemy:GetPos() + pEnemy:OBBCenter()
	MyTable.vaAimTargetCannon = MyTable.vaAimTargetKord

	MyTable.flWeaponPrimaryVolleyTimeMin = 0
	MyTable.flWeaponPrimaryVolleyTimeMax = 4
	
	MyTable.flWeaponPrimaryVolleyBreakMin = 0
	MyTable.flWeaponPrimaryVolleyBreakMax = 1
	
	if MyTable.WeaponPrimaryVolleyContainer( self, "Kord", true, MyTable ) && MyTable.CanFireKord( self, pEnemy, pTrueEnemy, MyTable ) then MyTable.FireKord( self, MyTable ) end

	// Autocannon is handled differently!
end

RegisterSchedule( "GRADBunker", {
	Execute = function( self, pSchedule, MyTable )
		MyTable.flAnimationSystemStopFor = CurTime() + 1

		MyTable.flOverrideAimStiffnessThisTick = 0

		MyTable.vaAimTargetBody = self:GetAngles()

		local pEnemy = MyTable.Enemy
		local bIdle = !IsValid( pEnemy ) || table.IsEmpty( MyTable.tEnemies )
		if !MyTable.m_bInBunkerMode then
			MyTable.AnimationSystemHalt( self, MyTable )
			MyTable.m_bInBunkerMode = true
			MyTable.PlaySequenceAndWait( self, "wall_enter", bIdle && math_Rand( .5, 1 ) || math_Rand( 1, 1.5 ), true )
			MyTable.flAnimationSystemStopFor = CurTime() + 1
			return
		end

		if bIdle then
			if math.random() <= .01 * MyTable.m_flFrameTime then return true end
			return
		end

		local pEnemy, pTrueEnemy = MyTable.SetupEnemy( self, pEnemy )


		BunkerFire( self, pSchedule, MyTable, pEnemy, pTrueEnemy )


		MyTable.flWeaponPrimaryVolleyTimeMin = 0
		MyTable.flWeaponPrimaryVolleyTimeMax = 3

		MyTable.flWeaponPrimaryVolleyBreakMin = 0
		MyTable.flWeaponPrimaryVolleyBreakMax = 1

		if MyTable.WeaponPrimaryVolleyContainer( self, "Cannon", true, MyTable ) && MyTable.CanFireCannon( self, pEnemy, pTrueEnemy, MyTable ) then MyTable.FireCannon( self, MyTable ) end


		local bHit
		if util.TraceHull( {
			start = self:GetPos() + self:GetForward() * 160 - self:GetRight() * 96,
			endpos = self:GetPos() + self:GetForward() * 160 + self:GetRight() * 96,
			mins = WALL_MELEE_MINS,
			maxs = WALL_MELEE_MAXS,
			filter = function( pEntity )
				if MyTable.Disposition( self, pEntity ) == D_HT then bHit = true return true end
				return false
			end,
			mask = MASK_SOLID
		} ).Hit && bHit then
			local flMultiplier = math_Rand( 2 / 3, 1.5 )

			timer.Simple( .8 / flMultiplier, function()
				if !IsValid( self ) then return end
				local bHit
				self:EmitSound "UnmannedGearGRADWhoosh"
				if util.TraceHull( {
					start = self:GetPos() + self:GetForward() * 160 - self:GetRight() * 96,
					endpos = self:GetPos() + self:GetForward() * 160 + self:GetRight() * 96,
					mins = WALL_MELEE_MINS,
					maxs = WALL_MELEE_MAXS,
					filter = function( pEntity )
						if MyTable.Disposition( self, pEntity, MyTable ) == D_LI then return false end
						local dDamage = DamageInfo()
						dDamage:SetAttacker( self )
						dDamage:SetDamageType( DMG_CLUB )
						dDamage:SetDamage( 16384 / flMultiplier )
						local v = pEntity:GetPos()
						v:Add( pEntity:OBBCenter() )
						v:Sub( self:GetPos() )
						v:Normalize()
						v[ 3 ] = v[ 3 ] + math.Rand( .15, .3 )
						v = LerpVector( math.Rand( 0, .2 ), v, VectorRand() )
						v:Normalize()
						v:Mul( math.Rand( 384 * 85, 768 * 85 ) / flMultiplier )
						dDamage:SetDamageForce( v )
						pEntity:TakeDamageInfo( dDamage )
						if !bHit then self:EmitSound "UnmannedGearGRADImpact" bHit = true end
						return false
					end,
					mask = MASK_SOLID
				// In case we hit the world
				} ).Hit && !bHit then self:EmitSound "UnmannedGearGRADImpact" bHit = true end
				if bHit then
					util_ScreenShake( self:GetPos() + self:OBBCenter(), 64, 48, 2, 4096, true )
				else
					util_ScreenShake( self:GetPos() + self:OBBCenter(), 24, 1, 1, 4096, true )
				end
			end )

			MyTable.AnimationSystemHalt( self, MyTable )
			MyTable.PlaySequenceAndWait( self, "wall_attack1", flMultiplier, true, function()
				if !IsValid( pEnemy ) || !IsValid( pTrueEnemy ) then return end
				BunkerFire( self, pSchedule, MyTable, pEnemy, pTrueEnemy )
			end )
			MyTable.flAnimationSystemStopFor = CurTime() + 1
		end
	end,

	OnLeave = function( self, pSchedule, MyTable )
		MyTable.sCallMeInRunBehaviour = "UnmannedGearGRADBunkerLeave"
		MyTable.fCallMeInRunBehaviour = function()
			if MyTable.m_bInBunkerMode then
				MyTable.AnimationSystemHalt( self, MyTable )
				MyTable.m_bInBunkerMode = nil
				MyTable.PlaySequenceAndWait( self, "wall_exit", ( !IsValid( MyTable.Enemy ) || table.IsEmpty( MyTable.tEnemies ) ) && math_Rand( .5, 1 ) || math_Rand( 1, 1.5 ), true )
			end
		end
	end
} )

function ENT:OnTakeDamage( dDamage )
	dDamage:ScaleDamage( math.Remap( dDamage:GetDamage(), 0, self:Health(), .1, 1 / 3 ) )

	BaseClass.OnTakeDamage( self, dDamage )
end

local LEG_MINS = Vector( -96, -96, 12 )
local LEG_MAXS = Vector( 96, 96, 80 )

ENT.LegSpin = {
	LegSpin = {
		BeginSequence = function() return "attack_legspin_start" end,
		LoopSequence = function() return "attack_legspin" end,
		EndSequence = function() return "attack_legspin_end" end,

		GetMinimumSpinSpeed = function() return .8 end,
		GetMaximumSpinSpeed = function() return 1.2 end,

		GetMinimumMoveSpeed = function() return 0 end,
		GetMaximumMoveSpeed = function() return 1400 end,

		GetMinimumMoveAcceleration = function() return 0 end,
		GetMaximumMoveAcceleration = function() return 1400 end,

		GetMinimumMoveDeceleration = function() return 0 end,
		GetMaximumMoveDeceleration = function() return 1400 end,

		Legs = {
			Leg = {
				SlapSound = function() return "UnmannedGearGRADImpact" end,

				Start = function( self ) return self:GetPos() end,
				End = function( self )
					local v = self:GetBonePosition( self:LookupBone "bone038" )
					v:Sub( self:GetPos() )
					v:Rotate( Angle( 0, -45, 0 ) )
					v:Add( self:GetPos() )
					return v
				end,

				Mins = function( self ) return LEG_MINS end,
				Maxs = function( self ) return LEG_MAXS end,

				SendEmFlying = function( self, pEntity, flMultiplier )
					local pDamage = DamageInfo()
					pDamage:SetAttacker( self )
					pDamage:SetDamageType( DMG_CLUB )
					pDamage:SetDamage( 2048 * flMultiplier )

					local v = self:GetBonePosition( self:LookupBone "bone038" )
					v:Sub( self:GetPos() )
					v:Rotate( Angle( 0, -45, 0 ) )
					v:Normalize()
					v = LerpVector( math.Rand( 0, .2 ), v, VectorRand() )
					v:Normalize()
					v[ 3 ] = v[ 3 ] + math.Rand( .15, .3 )
					v:Normalize()
					v:Mul( math.Rand( 3000 * 85, 3200 * 85 ) * flMultiplier )

					pDamage:SetDamageForce( v )

					pEntity:TakeDamageInfo( pDamage )
				end
			}
		}
	}
}

include "Locomotion.lua"
include "OrdinaryMelees.lua"
include "Weapons.lua"
