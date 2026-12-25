// Purpose: cow
// See TM 9-2350-274-10 Operator's Manual for Unmanned Infantry Fighting Vehicle, IRVING for more information
// (That thing is my headcanon and doesn't exist lmfao)

AddCSLuaFile()
DEFINE_BASECLASS "BaseActor"

scripted_ents.Register( ENT, "UnmannedGearIRVING" )

ENT.CATEGORIZE = { Gekko = true, IRVING = true }

ENT.__CONTROLLABLE__ = true

sound.Add {
	name = "GekkoExcrementSplash",
	sound = {
		"vehicles/airboat/pontoon_splash1.wav",
		"vehicles/airboat/pontoon_splash2.wav"
	},
	level = 90,
	pitch = { 100, 120 },
	channel = CHAN_STATIC
}

sound.Add {
	name = "GekkoImpact",
	channel = CHAN_AUTO,
	level = 120,
	pitch = { 90, 100 },
	sound = {
		"^IRVING/ImpactA.wav",
		"^IRVING/ImpactB.wav"
	}
}

sound.Add {
	name = "GekkoNuclearDetonation",
	channel = CHAN_STATIC,
	level = 150,
	pitch = { 90, 110 },
	sound = {
		"phx/explode00.wav",
		"phx/explode01.wav",
		"phx/explode02.wav",
		"phx/explode03.wav",
		"phx/explode04.wav",
		"phx/explode05.wav",
		"phx/explode06.wav"
	}
}

// Keep these soundlevels semi low as there's no far sound variation
sound.Add {
	name = "GekkoStompA",
	channel = CHAN_STATIC,
	level = 120,
	pitch = 100,
	sound = "physics/concrete/concrete_break2.wav"
}
sound.Add {
	name = "GekkoStompB",
	channel = CHAN_STATIC,
	level = 120,
	pitch = { 90, 100 },
	sound = "physics/concrete/concrete_break3.wav"
}

local GEKKO_HOOVES = {
	"IRVING/Hoof1.wav",
	"IRVING/Hoof2.wav",
	"IRVING/Hoof3.wav",
	"IRVING/Hoof4.wav",
	"IRVING/Hoof5.wav",
	"IRVING/Hoof6.wav",
	"IRVING/Hoof7.wav"
}

sound.Add {
	name = "GekkoJumpThud",
	channel = CHAN_STATIC,
	level = 100,
	pitch = { 80, 100 },
	volume = 1 / 3,
	sound = {
		"IRVING/Thud1.wav",
		"IRVING/Thud2.wav",
		"IRVING/Thud3.wav"
	}
}

sound.Add {
	name = "GekkoJumpHoof",
	channel = CHAN_STATIC,
	level = 100,
	pitch = { 90, 110 },
	sound = { "IRVING/JumpHoof1.wav", "IRVING/JumpHoof2.wav" }
}

sound.Add {
	name = "GekkoLand",
	channel = CHAN_STATIC,
	level = 110,
	pitch = { 80, 100 },
	volume = .5,
	sound = {
		"IRVING/Land1.wav",
		"IRVING/Land2.wav",
		"IRVING/Land3.wav"
	}
}

sound.Add {
	name = "GekkoLandThud",
	channel = CHAN_STATIC,
	level = 110,
	pitch = { 80, 100 },
	sound = {
		"IRVING/Thud1.wav",
		"IRVING/Thud2.wav",
		"IRVING/Thud3.wav"
	}
}

sound.Add {
	name = "GekkoSwing",
	channel = CHAN_STATIC,
	volume = .5,
	level = 120,
	pitch = { 90, 110 },
	sound = {
		"^IRVING/SwingA.wav",
		"^IRVING/SwingB.wav"
	}
}

sound.Add {
	name = "GekkoTaunt",
	channel = CHAN_STATIC,
	level = 120,
	pitch = { 90, 110 },
	sound = {
		"IRVING/Taunt1.wav",
		"IRVING/Taunt2.wav",
		"IRVING/Taunt3.wav",
		"IRVING/Taunt4.wav",
		"IRVING/Taunt5.wav",
		"IRVING/Taunt6.wav",
		"IRVING/Taunt7.wav"
	}
}

sound.Add {
	name = "GekkoDistressed",
	channel = CHAN_STATIC,
	level = 120,
	pitch = { 90, 110 },
	sound = {
		"^IRVING/DistressA.wav",
		"^IRVING/DistressB.wav"
	}
}

sound.Add {
	name = "GekkoStepTiptoes",
	channel = CHAN_STATIC,
	level = 85,
	pitch = { 90, 110 },
	sound = GEKKO_HOOVES
}

sound.Add {
	name = "GekkoStepJog",
	channel = CHAN_STATIC,
	level = 100,
	pitch = { 90, 110 },
	sound = {
		"^IRVING/StepA.wav",
		"^IRVING/StepB.wav"
	}
}

sound.Add {
	name = "GekkoStepCharge",
	channel = CHAN_STATIC,
	level = 110,
	pitch = { 90, 110 },
	sound = {
		"^IRVING/StepA.wav",
		"^IRVING/StepB.wav"
	}
}

sound.Add {
	name = "GekkoDodgeJump",
	channel = CHAN_STATIC,
	level = 110,
	pitch = { 90, 110 },
	sound = {
		"^IRVING/StepA.wav",
		"^IRVING/StepB.wav"
	}
}

sound.Add {
	name = "GekkoDodgeLand",
	channel = CHAN_STATIC,
	level = 100,
	pitch = { 90, 110 },
	sound = GEKKO_HOOVES
}

sound.Add {
	name = "GekkoGrunt",
	channel = CHAN_VOICE,
	level = 100,
	pitch = { 75, 100 },
	sound = {
		"^IRVING/Grunt1.wav",
		"^IRVING/Grunt2.wav",
		"^IRVING/Grunt3.wav",
		"^IRVING/Grunt4.wav"
	}
}

sound.Add {
	name = "GekkoChirpLoop",
	channel = CHAN_STATIC,
	level = 110,
	sound = "^IRVING/ChirpLoop.wav"
}

// TODO: Chirp louder when we are aware of an enemy and are heading to attack
sound.Add {
	name = "GekkoChirpLoopLoud",
	channel = CHAN_STATIC,
	level = 130,
	sound = "^IRVING/ChirpLoop.wav"
}

sound.Add {
	name = "GekkoMachineGunFire",
	channel = CHAN_WEAPON,
	level = 150,
	pitch = { 85, 100 },
	sound = "^IRVING/Fire.wav"
}

sound.Add {
	name = "GekkoMachineGunFireAuto",
	channel = CHAN_STATIC,
	level = 150,
	pitch = { 85, 100 },
	sound = "^IRVING/Fire.wav"
}

function ENT:GetMuzzleFlashPosition( sMuzzleFlash )
	local vPos, aAngles = self:GetBonePosition( self:LookupBone "bone006" )
	return vPos + aAngles:Up() * 47 + aAngles:Right() * -12 + aAngles:Forward() * 2.7
end

function ENT:GetMuzzleFlashAngles( sMuzzleFlash )
	return self:GetMachineGunAngles()
end

function ENT:SetupDataTables()
	self:NetworkVar( "Angle", "MachineGunAngles" )
end

if SERVER then include "Server.lua" end
