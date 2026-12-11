// TODO: The other melee attacks

RegisterSchedule( "GRADMeleeSlap", { Execute = function( self, pSchedule, MyTable )
	local pEnemy, pTrueEnemy = MyTable.Enemy

	if IsValid( pEnemy ) then
		local pE, pTE = self:SetupEnemy( pEnemy )
		pEnemy, pTrueEnemy = pE, pTE
		local f = self:BoundingRadius()
		f = f * f
		local v = self:GetPos()
		if pEnemy.__ACTOR_BULLSEYE__ && v:DistToSqr( pEnemy:NearestPoint( v ) ) <= f && ( pEnemy == pTrueEnemy || pTrueEnemy:NearestPoint( pEnemy:GetPos() ):DistToSqr( pEnemy:GetPos() ) > f ) then
			self:ReportPositionAsClear( pEnemy:GetPos() )
			return
		end
	end

	MyTable.AnimationSystemHalt( self, MyTable )

	local sSequence = "attack1"
	local flMultiplier = math.Rand( .9, 1 )

	MyTable.MELEE_flStart = CurTime()
	MyTable.MELEE_flHit = 1.2 / flMultiplier
	MyTable.MELEE_flEnd = CurTime() + self:SequenceDuration( sSequence ) / flMultiplier
	MyTable.MELEE_flDamage = 10240 * flMultiplier
	MyTable.MELEE_fvStart = function( self ) return self:GetPos() end
	MyTable.MELEE_fvEnd = function( self ) return self:GetPos() + self:GetForward() * ( self:OBBMaxs()[ 1 ] * 3 ) end

	local vMins, vMaxs = Vector( MyTable.vHullMins ), Vector( MyTable.vHullMaxs )
	local flModelScale = self:GetModelScale()
	vMins:Mul( flModelScale )
	vMaxs:Mul( flModelScale )
	vMins[ 3 ] = vMins[ 3 ] + 24

	MyTable.MELEE_fvMins = function() return vMins end
	MyTable.MELEE_fvMaxs = function() return vMaxs end

	local bInterrupt

	timer.Simple( MyTable.MELEE_flHit, function()
		if !IsValid( self ) || bInterrupt then return end

		local bHit

		if util.TraceHull( {
			start = MyTable.MELEE_fvStart( self ),
			endpos = MyTable.MELEE_fvEnd( self ),
			mins = vMins,
			maxs = vMaxs,
			filter = function( pEntity )
				if IsBullshitNonSolidEntity( pEntity ) || MyTable.Disposition( self, pEntity, MyTable ) == D_LI then return false end

				local pDamage = DamageInfo()
				pDamage:SetAttacker( self )
				pDamage:SetDamageType( DMG_CLUB + DMG_BURN )
				pDamage:SetDamage( MyTable.MELEE_flDamage )

				local v = self:GetForward()
				v = LerpVector( math.Rand( 0, .2 ), v, VectorRand() )
				v:Normalize()
				v:Rotate( Angle( 0, 60, 0 ) )
				v[ 3 ] = v[ 3 ] + math.Rand( .15, .3 )
				v:Normalize()
				v:Mul( math.Rand( 3000 * 85, 3200 * 85 ) * flMultiplier )

				pDamage:SetDamageForce( v )

				pEntity:TakeDamageInfo( pDamage )

				if !bHit then self:EmitSound "UnmannedGearGRADImpact" bHit = true end

				return false
			end,
			mask = MASK_SOLID
		// In case we hit the world
		} ).Hit && !bHit then self:EmitSound "UnmannedGearGRADImpact" bHit = true end

		if !bHit then self:EmitSound "UnmannedGearGRADWhoosh" end

		util.ScreenShake( self:GetPos() + self:OBBCenter(), bHit && 512 || 24, 1, 1, 4096, true )
	end )

	MyTable.AnimationSystemHalt( self, MyTable )

	MyTable.PlaySequenceAndMove( self, sSequence, flMultiplier, true, function( _, flCycle )
		if IsValid( pEnemy ) then MyTable.vaAimTargetBody = pEnemy:GetPos() + pEnemy:OBBCenter() end

		MyTable.Look( self, MyTable )
		MyTable.HandleTurning( self, MyTable )

		if IsActiveDefenseAction( MyTable.HandleDefense( self, MyTable ) ) then bInterrupt = true return true end
	end )

	local f = pSchedule.fOnComplete
	if f && f( self, pSchedule, MyTable ) then return end

	return true
end } )

// If you're happy and you know it
// and you really want to show it
// If you're happy and you know it
// clap your hands
// (CLANG)
// (CLANG)
RegisterSchedule( "GRADMeleeClap", { Execute = function( self, pSchedule, MyTable )
	local pEnemy, pTrueEnemy = MyTable.Enemy

	if IsValid( pEnemy ) then
		local pE, pTE = self:SetupEnemy( pEnemy )
		pEnemy, pTrueEnemy = pE, pTE
		local f = self:BoundingRadius()
		f = f * f
		local v = self:GetPos()
		if pEnemy.__ACTOR_BULLSEYE__ && v:DistToSqr( pEnemy:NearestPoint( v ) ) <= f && ( pEnemy == pTrueEnemy || pTrueEnemy:NearestPoint( pEnemy:GetPos() ):DistToSqr( pEnemy:GetPos() ) > f ) then
			self:ReportPositionAsClear( pEnemy:GetPos() )
			return
		end
	end

	MyTable.AnimationSystemHalt( self, MyTable )

	local sSequence = "attack4"
	local flMultiplier = math.Rand( .9, 1 )

	MyTable.MELEE_flStart = CurTime()
	MyTable.MELEE_flHit = 1.5 / flMultiplier
	MyTable.MELEE_flEnd = CurTime() + self:SequenceDuration( sSequence ) / flMultiplier
	MyTable.MELEE_flDamage = 9216 * flMultiplier
	MyTable.MELEE_fvStart = function( self ) return self:GetPos() end
	MyTable.MELEE_fvEnd = function( self ) return self:GetPos() + self:GetForward() * ( self:OBBMaxs()[ 1 ] * 3.5 ) end

	local vMins, vMaxs = Vector( MyTable.vHullMins ), Vector( MyTable.vHullMaxs )
	local flModelScale = self:GetModelScale()
	vMins:Mul( flModelScale )
	vMaxs:Mul( flModelScale )
	vMins[ 1 ] = vMins[ 1 ] * .5
	vMins[ 2 ] = vMins[ 2 ] * .5
	vMaxs[ 1 ] = vMaxs[ 1 ] * .5
	vMaxs[ 2 ] = vMaxs[ 2 ] * .5
	vMins[ 3 ] = vMins[ 3 ] + 24

	MyTable.MELEE_fvMins = function() return vMins end
	MyTable.MELEE_fvMaxs = function() return vMaxs end

	local bInterrupt

	timer.Simple( MyTable.MELEE_flHit, function()
		if !IsValid( self ) || bInterrupt then return end

		local bHit

		if util.TraceHull( {
			start = MyTable.MELEE_fvStart( self ),
			endpos = MyTable.MELEE_fvEnd( self ),
			mins = vMins,
			maxs = vMaxs,
			filter = function( pEntity )
				if IsBullshitNonSolidEntity( pEntity ) || MyTable.Disposition( self, pEntity, MyTable ) == D_LI then return false end

				local pDamage = DamageInfo()
				pDamage:SetAttacker( self )
				pDamage:SetDamageType( DMG_CLUB + DMG_BURN )
				pDamage:SetDamage( MyTable.MELEE_flDamage )

				local v = self:GetForward()
				v = LerpVector( math.Rand( 0, .2 ), v, VectorRand() )
				v:Normalize()
				v:Mul( math.Rand( 200 * 85, 300 * 85 ) * flMultiplier )

				pDamage:SetDamageForce( v )

				pEntity:TakeDamageInfo( pDamage )

				self:EmitSound "UnmannedGearGRADImpact" bHit = true

				return false
			end,
			mask = MASK_SOLID
		// In case we hit the world
		} ).Hit && !bHit then bHit = true end

		self:EmitSound "UnmannedGearGRADImpact"

		util.ScreenShake( self:GetPos() + self:OBBCenter(), bHit && 512 || 24, 1, 1, 4096, true )
	end )

	MyTable.AnimationSystemHalt( self, MyTable )

	MyTable.PlaySequenceAndMove( self, sSequence, flMultiplier, true, function( _, flCycle )
		if IsValid( pEnemy ) then MyTable.vaAimTargetBody = pEnemy:GetPos() + pEnemy:OBBCenter() end

		MyTable.Look( self, MyTable )
		MyTable.HandleTurning( self, MyTable )

		if IsActiveDefenseAction( MyTable.HandleDefense( self, MyTable ) ) then bInterrupt = true return true end
	end )

	local f = pSchedule.fOnComplete
	if f && f( self, pSchedule, MyTable ) then return end

	return true
end } )

RegisterSchedule( "GRADMeleeCrush", { Execute = function( self, pSchedule, MyTable )
	local pEnemy, pTrueEnemy = MyTable.Enemy

	if IsValid( pEnemy ) then
		local pE, pTE = self:SetupEnemy( pEnemy )
		pEnemy, pTrueEnemy = pE, pTE
		local f = self:BoundingRadius()
		f = f * f
		local v = self:GetPos()
		if pEnemy.__ACTOR_BULLSEYE__ && v:DistToSqr( pEnemy:NearestPoint( v ) ) <= f && ( pEnemy == pTrueEnemy || pTrueEnemy:NearestPoint( pEnemy:GetPos() ):DistToSqr( pEnemy:GetPos() ) > f ) then
			self:ReportPositionAsClear( pEnemy:GetPos() )
			return
		end
	end

	MyTable.AnimationSystemHalt( self, MyTable )

	local sSequence = "attack3"
	local flMultiplier = math.Rand( .9, 1 )

	MyTable.MELEE_flStart = CurTime()
	MyTable.MELEE_flHit = 1 / flMultiplier
	MyTable.MELEE_flEnd = CurTime() + self:SequenceDuration( sSequence ) / flMultiplier
	MyTable.MELEE_flDamage = 12288 * flMultiplier
	MyTable.MELEE_fvStart = function( self ) return self:GetPos() end
	MyTable.MELEE_fvEnd = function( self ) return self:GetPos() + self:GetForward() * ( self:OBBMaxs()[ 1 ] * 3 ) end

	local vMins, vMaxs = Vector( MyTable.vHullMins ), Vector( MyTable.vHullMaxs )
	local flModelScale = self:GetModelScale()
	vMins:Mul( flModelScale )
	vMaxs:Mul( flModelScale )
	vMins[ 3 ] = vMins[ 3 ] + 24

	MyTable.MELEE_fvMins = function() return vMins end
	MyTable.MELEE_fvMaxs = function() return vMaxs end

	local bInterrupt

	timer.Simple( MyTable.MELEE_flHit, function()
		if !IsValid( self ) || bInterrupt then return end

		local bHit

		if util.TraceHull( {
			start = MyTable.MELEE_fvStart( self ),
			endpos = MyTable.MELEE_fvEnd( self ),
			mins = vMins,
			maxs = vMaxs,
			filter = function( pEntity )
				if IsBullshitNonSolidEntity( pEntity ) || MyTable.Disposition( self, pEntity, MyTable ) == D_LI then return false end

				local pDamage = DamageInfo()
				pDamage:SetAttacker( self )
				pDamage:SetDamageType( DMG_CLUB + DMG_BURN )
				pDamage:SetDamage( MyTable.MELEE_flDamage )

				local v = self:GetForward()
				v = LerpVector( math.Rand( 0, .2 ), v, VectorRand() )
				v[ 3 ] = v[ 3 ] - math.Rand( .15, .3 )
				v:Normalize()
				v:Mul( math.Rand( 2000 * 85, 2400 * 85 ) * flMultiplier )

				pDamage:SetDamageForce( v )

				pEntity:TakeDamageInfo( pDamage )

				if !bHit then self:EmitSound "UnmannedGearGRADImpact" bHit = true end

				return false
			end,
			mask = MASK_SOLID
		// In case we hit the world
		} ).Hit && !bHit then self:EmitSound "UnmannedGearGRADImpact" bHit = true end

		if !bHit then self:EmitSound "UnmannedGearGRADWhoosh" end

		util.ScreenShake( self:GetPos() + self:OBBCenter(), bHit && 512 || 24, 1, 1, 4096, true )
	end )

	MyTable.AnimationSystemHalt( self, MyTable )

	MyTable.PlaySequenceAndMove( self, sSequence, flMultiplier, true, function( _, flCycle )
		if IsValid( pEnemy ) then MyTable.vaAimTargetBody = pEnemy:GetPos() + pEnemy:OBBCenter() end

		MyTable.Look( self, MyTable )
		MyTable.HandleTurning( self, MyTable )

		if IsActiveDefenseAction( MyTable.HandleDefense( self, MyTable ) ) then bInterrupt = true return true end
	end )

	local f = pSchedule.fOnComplete
	if f && f( self, pSchedule, MyTable ) then return end

	return true
end } )

ENT.flDesiredAttackTime = -1

function ENT:CheckAndDoDumbMelee( MyTable, pEnemy, pTrueEnemy )
	if CurTime() > MyTable.flDesiredAttackTime then
		MyTable.flDesiredAttackTime = CurTime() + math.random() * math.random() * 16

		if math.random( 6 ) == 1 then
			// This means legspin
			MyTable.sDesiredAttack = ""
		else
			local i = math.random( 3 )
			if i == 1 then
				MyTable.sDesiredAttack = "GRADMeleeSlap"
			elseif i == 2 then
				MyTable.sDesiredAttack = "GRADMeleeClap"
			elseif i == 3 then
				MyTable.sDesiredAttack = "GRADMeleeCrush"
			end
		end
	end

	local dDirection = ( pEnemy:GetPos() + pEnemy:OBBCenter() - self:GetPos() ):GetNormalized()

	local sDesiredAttack = MyTable.sDesiredAttack
	if sDesiredAttack != "" then
		local dFlat = Vector( dDirection )
		dFlat[ 3 ] = 0
		dFlat:Normalize()
		if dFlat:Dot( self:GetForward() ) <= 0 then return end
	end

	local flDistance = self:OBBMaxs()[ 1 ] * 3

	local bHit

	util.TraceLine( {
		start = self:GetPos(),
		endpos = self:GetPos() + dDirection * flDistance,
		filter = function( pHit )
			if pHit == self || IsBullshitNonSolidEntity( pHit ) then return false end

			if pHit == pTrueEnemy then
				bHit = true
				return true
			end

			return true
		end,
		mask = MASK_SHOT
	} )

	if bHit then
		MyTable.sDesiredAttack = nil
		MyTable.flDesiredAttackTime = -1

		if sDesiredAttack == "" then
			local _, pSpinnyData = next( MyTable.LegSpin )
			if pSpinnyData then
				local pSpin = MyTable.SetSchedule( self, "LegSpin", MyTable )
				pSpin.pSpinnyData = pSpinnyData
				return pSpin
			end
		end

		return MyTable.SetSchedule( self, sDesiredAttack, MyTable )
	end
end
