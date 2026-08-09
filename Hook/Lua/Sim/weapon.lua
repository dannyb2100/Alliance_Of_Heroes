----------------------------
-- Alliance of Heroes: CE --
-- FAF 3836 weapon adapter -
----------------------------

local ModPath = '/mods/Alliance_Of_Heroes_Community_Edition/'
local DM = import(ModPath..'Modules/DataManager.lua')
local AoHDamage = import(ModPath..'Modules/Damage.lua')

local StrikeWeaponCategories = {
	['Direct Fire'] = true,
	['Direct Fire Naval'] = true,
	['Direct Fire Experimental'] = true,
	['Anti Air'] = true,
}

local OldWeapon = Weapon
Weapon = ClassWeapon(OldWeapon) {
	GetDamageTable = function(self)
		-- Preserve the current FAF cache and all engine-owned fields, then add a
		-- per-shot AoH overlay. This is intentionally not cached: powers and
		-- upgrades may change between shots.
		local baseDamageTable = OldWeapon.GetDamageTable(self)
		local damageTable = AoHDamage.BuildWeaponDamageTable(self, baseDamageTable, 'Projectile')
		return AoHDamage.ApplyStrikeData(damageTable, self.AoHStrikeData)
	end,

	CreateProjectileForWeapon = function(self, bone)
		local weaponBlueprint = self:GetBlueprint()
		local unitId = self.unit:GetEntityId()
		local powerName = DM.GetProperty(unitId, 'ExecuteStrikeAtBone')

		if not powerName or not StrikeWeaponCategories[weaponBlueprint.WeaponCategory] then
			return OldWeapon.CreateProjectileForWeapon(self, bone)
		end

		local strikeData = self.unit:GetStrikeData(powerName)
		if not strikeData then
			DM.SetProperty(unitId, 'ExecuteStrikeAtBone', nil)
			return OldWeapon.CreateProjectileForWeapon(self, bone)
		end

		local oldFxTrails = self.FxTrails
		local oldFxTrailScale = self.FxTrailScale
		if strikeData.ProjectileBp then
			self:ChangeProjectileBlueprint(strikeData.ProjectileBp)
			self.FxTrails = strikeData.FxTrails or self.FxTrails
			self.FxTrailScale = strikeData.FxTrailScale or self.FxTrailScale
		end

		self.AoHStrikeData = strikeData
		local projectile = OldWeapon.CreateProjectileForWeapon(self, bone)
		self.AoHStrikeData = nil

		if strikeData.ProjectileBp then
			self:ChangeProjectileBlueprint(weaponBlueprint.ProjectileId)
			self.FxTrails = oldFxTrails
			self.FxTrailScale = oldFxTrailScale
		end
		DM.SetProperty(unitId, 'ExecuteStrikeAtBone', nil)

		return projectile
	end,
}
