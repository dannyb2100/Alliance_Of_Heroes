----------------------------
-- Alliance of Heroes: CE --
-- Custom cold-beam weapon --
----------------------------

local DefaultBeamWeapon = import('/lua/sim/DefaultWeapons.lua').DefaultBeamWeapon
local CollisionBeamFile = import('/lua/defaultcollisionbeams.lua')

HeavyColdBeam = ClassWeapon(DefaultBeamWeapon) {
	BeamType = CollisionBeamFile.ColdBeam,
	FxMuzzleFlash = {},
	FxChargeMuzzleFlash = {},
}
