----------------------------
-- Alliance of Heroes: CE --
-- FAF 3836 beam adapter ----
----------------------------

local ModPath = '/mods/Alliance_Of_Heroes_Community_Edition/'
local AoHDamage = import(ModPath..'Modules/Damage.lua')

local OldCollisionBeam = CollisionBeam
CollisionBeam = Class(OldCollisionBeam) {
	SetDamageTable = function(self)
		-- Let FAF construct its current beam table first so new engine fields and
		-- collision semantics are retained.
		OldCollisionBeam.SetDamageTable(self)
		self.DamageTable = AoHDamage.BuildWeaponDamageTable(self.Weapon, self.DamageTable, 'Beam')
		self.CollideFriendly = self.DamageTable.CollideFriendly == true
	end,

	DoDamage = function(self, instigator, damageData, targetEntity)
		local metadata = damageData and damageData.AoH
		local dotTime = metadata and damageData.DoTTime or 0
		if dotTime > 0 then
			local damage = damageData.DamageAmount or 0
			if damage <= 0 then
				return
			end

			if self.Weapon.DamageModifiers then
				for _, modifier in self.Weapon.DamageModifiers do
					damage = damage * modifier
				end
			end

			if not instigator then
				LOG('*ERROR: THERE IS NO INSTIGATOR FOR DAMAGE ON THIS COLLISIONBEAM = ', repr(damageData))
				return
			end

			local pulses = damageData.DoTPulses or 1
			local pulseInterval = dotTime / pulses
			local radius = damageData.DamageRadius or 0
			if radius > 0 then
				ForkThread(AoHDamage.AreaDoTThread, metadata, instigator, self:GetPosition(1), pulses,
					pulseInterval, radius, damage, damageData.DamageType, damageData.DamageFriendly)
			elseif targetEntity then
				ForkThread(AoHDamage.UnitDoTThread, metadata, instigator, targetEntity, pulses,
					pulseInterval, damage, damageData.DamageType)
			else
				AoHDamage.PushContext(metadata)
				DamageArea(instigator, self:GetPosition(1), 0.25, damage, damageData.DamageType,
					damageData.DamageFriendly)
				AoHDamage.PopContext(metadata)
			end
			return
		end

		AoHDamage.PushContext(metadata)
		OldCollisionBeam.DoDamage(self, instigator, damageData, targetEntity)
		AoHDamage.PopContext(metadata)
	end,
}
