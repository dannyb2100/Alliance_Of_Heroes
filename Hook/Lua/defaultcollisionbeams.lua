----------------------------
-- Alliance of Heroes: CE --
-- Custom cold beam ---------
----------------------------

local MicrowaveLaserCollisionBeam01 = import('/lua/sim/collisionbeams/MicrowaveLaserCollisionBeam01.lua').MicrowaveLaserCollisionBeam01
local EffectTemplate = import('/lua/EffectTemplates.lua')
local EmitterPath = '/mods/Alliance_Of_Heroes_Community_Edition/Graphics/Emitters/'

ColdBeam = Class(MicrowaveLaserCollisionBeam01) {
	TerrainImpactScale = 1,
	FxBeamStartPoint = EffectTemplate.ColdwaveLaserMuzzle01,
	FxBeam = { EmitterPath..'Cold_laser_beam_01_emit.bp' },
	FxBeamEndPoint = EffectTemplate.ColdwaveLaserEndPoint01,
}
