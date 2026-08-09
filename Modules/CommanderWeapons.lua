----------------------------
-- Alliance of Heroes: CE --
-- Shared commander weapons -
----------------------------

local ModPath = '/mods/Alliance_Of_Heroes_Community_Edition/'
local DM = import(ModPath..'Modules/DataManager.lua')
local HeavyColdBeam = import('/lua/cybranweapons.lua').HeavyColdBeam
local DefaultBeamWeapon = import('/lua/sim/DefaultWeapons.lua').DefaultBeamWeapon
local UnstablePhasonLaserCollisionBeam = import('/lua/defaultcollisionbeams.lua').UnstablePhasonLaserCollisionBeam

ColdBeam = ClassWeapon(HeavyColdBeam) {
	OnWeaponFired = function(self)
		local id = self.unit:GetEntityId()
		DM.IncProperty(id, 'Stamina', -1)
		if DM.GetProperty(id, 'Stamina', 0) < 5 then
			self:SetWeaponEnabled(false)
			if DM.GetProperty(id, 'ColdBeam_AutoCast', 0) == 1 and not self.AoHCapacitorThread then
				self.AoHCapacitorThread = self:ForkThread(self.OnWeaponCapacitorRegen)
			end
		end
	end,

	OnWeaponCapacitorRegen = function(self)
		local id = self.unit:GetEntityId()
		while not self.unit.Dead and DM.GetProperty(id, 'Stamina', 0) <= 20 do
			self:SetWeaponEnabled(false)
			WaitSeconds(0.3)
		end
		self.AoHCapacitorThread = nil
		if not self.unit.Dead and DM.GetProperty(id, 'ColdBeam_AutoCast', 0) == 1 then
			self:SetWeaponEnabled(true)
		end
	end,
}

PhasonBeamAir = ClassWeapon(DefaultBeamWeapon) {
	BeamType = UnstablePhasonLaserCollisionBeam,
}
