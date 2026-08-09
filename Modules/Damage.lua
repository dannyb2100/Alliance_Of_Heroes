------------------------------
-- Alliance of Heroes: CE ----
-- FAF 3836 damage adapter ----
------------------------------

local ModPath = '/mods/Alliance_Of_Heroes_Community_Edition/'
local DM = import(ModPath..'Modules/DataManager.lua')
local CF = import(ModPath..'Modules/Calculate_Formula.lua')
local AoHBuff = import(ModPath..'Modules/AoHBuff.lua')
local BCbp = import(ModPath..'Modules/ClassDefinitions.lua').BaseClassBlueprint

local DamageContexts = {}
local DamageContextCount = 0

local DamageSpecializations = {
	'Damage to Experimentals',
	'Damage to SubCommanders',
	'Damage to High Aircrafts',
	'Damage to Ground Aircrafts',
	'Damage to Defenses',
	'Damage to Navals',
	'Damage to Bots',
	'Damage to Tanks',
	'Damage to Structures',
}

local function GetWeaponIndex(weapon)
	local unit = weapon.unit
	local unitBlueprint = unit:GetBlueprint()
	local weaponBlueprint = weapon:GetBlueprint()
	local weaponIndexes = CF.GetWeaponIndexList(unit)

	for _, weaponIndex in weaponIndexes do
		if unitBlueprint.Weapon[weaponIndex].Label == weaponBlueprint.Label then
			return weaponIndex
		end
	end

	return 0
end

local function GetDamageClassModifier(unit, id, promoted)
	if not promoted or DM.GetProperty(id, 'Stamina', 0) <= 5 then
		return 0
	end

	local baseClass = DM.GetProperty(id, 'BaseClass', 'Fighter')
	local classBlueprint = BCbp[baseClass]
	return classBlueprint and classBlueprint.DamagePromotionModifier or 0
end

--- Builds a per-shot damage table that inherits the current FAF weapon damage table.
--- AoH-specific values live under `AoH`; engine fields retain their normal meaning.
function BuildWeaponDamageTable(weapon, baseDamageTable, weaponNature)
	local unit = weapon.unit
	local id = unit:GetEntityId()
	local weaponBlueprint = weapon:GetBlueprint()
	local weaponIndex = GetWeaponIndex(weapon)
	local promoted = DM.GetProperty(id, 'PrestigeClassPromoted', 0) == 1
	local damageClassModifier = GetDamageClassModifier(unit, id, promoted)
	local damageUpgradeModifier = 0
	local damageRadius = baseDamageTable.DamageRadius or weaponBlueprint.DamageRadius or 0

	if promoted or weaponNature == 'Beam' then
		damageRadius = damageRadius + DM.GetProperty(id, 'Upgrade_Weapon_'..weaponIndex..'_Damage Area of Effect', 0)
		damageUpgradeModifier = DM.GetProperty(id, 'Upgrade_Weapon_'..weaponIndex..'_Damage to All Units', 0) / 100
	end

	local specializations = {}
	for _, specialization in DamageSpecializations do
		local upgrade = 0
		if promoted or weaponNature == 'Beam' then
			upgrade = DM.GetProperty(id, 'Upgrade_Weapon_'..weaponIndex..'_'..specialization, 0)
		end
		specializations[specialization] = upgrade + DM.GetProperty(id, 'Tech_'..specialization, 0) * 100
	end

	local executeWeaponBuff = DM.GetProperty(id, 'ExecuteWeaponBuffOnTarget')
	if executeWeaponBuff then
		DM.SetProperty(id, 'ExecuteWeaponBuffOnTarget', nil)
	end

	local armorPiercing = DM.GetProperty(id, 'Upgrade_Weapon_'..weaponIndex..'_Armor Piercing', 0)
		+ DM.GetProperty(id, 'Tech_AP', 0)
	local attackRatingUpgrade = DM.GetProperty(id, 'Upgrade_Weapon_'..weaponIndex..'_Attack Rating', 0)
	local accuracyTechnology = DM.GetProperty(id, 'Tech_Accuracy', 0)
	local distanceFromTarget = DM.GetProperty(id, 'DistanceFromTarget_Weapon_'..weaponIndex, 'No Target')
	local baseDamage = baseDamageTable.DamageAmount or 0
	local attackRating

	if promoted and distanceFromTarget != 'No Target' then
		attackRating = (CF.GetAttackRating(unit) + attackRatingUpgrade + accuracyTechnology)
			* math.pow(0.75, distanceFromTarget / 10)
			* (damageRadius * 2 + 1)
			* (1 + baseDamage / 4000)
	else
		attackRating = CF.GetAttackRating(unit) + attackRatingUpgrade + accuracyTechnology
	end

	local damageAmount
	if weaponNature == 'Beam' then
		damageAmount = baseDamage * (1 + damageUpgradeModifier)
			+ DM.GetProperty(id, 'Tech_Ammunitions High Velocity', 0)
	else
		local damageBuff = (AoHBuff.GetBuffValue(unit, 'Damage', 'ALL') or 0) / 100
		local damageTechnology = DM.GetProperty(id, 'Tech_Damage', 0) / 100
		damageAmount = baseDamage * (1 + CF.GetDamageRating(unit) + damageUpgradeModifier
			+ damageClassModifier + damageBuff + damageTechnology)
	end

	local damageTable = {
		DamageAmount = damageAmount,
		DamageRadius = damageRadius,
	}
	damageTable.__index = damageTable
	setmetatable(damageTable, baseDamageTable)

	damageTable.AoH = {
		Army = unit:GetArmy(),
		DamType = damageTable.DamageType or weaponBlueprint.DamageType or 'Normal',
		ShieldDamageMod = 1,
		DamageSpecialization = specializations,
		InstigatorId = id,
		DamageRadius = damageRadius,
		ExecuteWeaponBuff = executeWeaponBuff,
		ArmorPiercing = armorPiercing,
		AttackRating = attackRating,
		WeaponIndex = weaponIndex,
		Label = weaponBlueprint.Label,
		WeaponCategory = weaponBlueprint.WeaponCategory,
		DisplayName = weaponBlueprint.DisplayName,
		AoHBuffs = {},
		WeaponNature = weaponNature,
		ConversionToHealth = DM.GetProperty(id, 'Upgrade_Weapon_'..weaponIndex..'_Conversion To Health', 0),
		ConversionToEnergy = DM.GetProperty(id, 'Upgrade_Weapon_'..weaponIndex..'_Conversion To Energy', 0),
		Stance = DM.GetProperty(id, 'StanceState', 'Normal'),
	}

	return damageTable
end

function ApplyStrikeData(damageTable, strikeData)
	if not strikeData then
		return damageTable
	end

	local fields = {
		'InitialDamageAmount',
		'DamageAmount',
		'DamageRadius',
		'DamageFriendly',
		'CollideFriendly',
		'DoTTime',
		'DoTPulses',
	}
	for _, field in fields do
		if strikeData[field] != nil then
			damageTable[field] = strikeData[field]
		end
	end

	local metadata = damageTable.AoH
	if strikeData.DamType != nil then
		damageTable.DamageType = strikeData.DamType
		metadata.DamType = strikeData.DamType
	end
	if strikeData.ShieldDamageMod != nil then
		metadata.ShieldDamageMod = strikeData.ShieldDamageMod
	end
	if strikeData.Instigator != nil then
		metadata.Instigator = strikeData.Instigator
	end
	metadata.DamageRadius = damageTable.DamageRadius

	return damageTable
end

function PushContext(metadata)
	if not metadata then
		return
	end
	DamageContextCount = DamageContextCount + 1
	DamageContexts[DamageContextCount] = metadata
end

function PopContext(metadata)
	if not metadata then
		return
	end
	DamageContexts[DamageContextCount] = nil
	DamageContextCount = math.max(0, DamageContextCount - 1)
end

function GetCurrentContext()
	return DamageContexts[DamageContextCount]
end

--- Propagates both FAF damage data and the AoH metadata chain to child projectiles.
function PassToChildProjectile(projectile, damageData)
	if not projectile or not damageData then
		return projectile
	end

	local inheritedDamageTable = getmetatable(damageData)
	if not inheritedDamageTable then
		inheritedDamageTable = {}
		for key, value in damageData do
			inheritedDamageTable[key] = value
		end
		inheritedDamageTable.__index = inheritedDamageTable
	end

	projectile:PassMetaDamage(inheritedDamageTable)
	return projectile
end

--- FAF-compatible DoT workers that restore the AoH context for every delayed pulse.
function UnitDoTThread(metadata, instigator, target, pulses, pulseInterval, damage, damageType)
	if not target or EntityBeenDestroyed(target) then
		return
	end

	pulseInterval = 10 * pulseInterval + 1
	local accumulator = 0
	for pulse = 1, pulses do
		accumulator = accumulator + pulseInterval
		if accumulator > 1 then
			if pulse == pulses then
				WaitTicks(MATH_IRound(accumulator))
			else
				WaitTicks(accumulator)
				accumulator = MathMod(accumulator, 1)
			end
		end

		if target and not EntityBeenDestroyed(target) then
			PushContext(metadata)
			Damage(instigator, target:GetPosition(), target, damage, damageType)
			PopContext(metadata)
		else
			break
		end
	end
end

function AreaDoTThread(metadata, instigator, position, pulses, pulseInterval, radius, damage, damageType,
	damageFriendly, damageSelf)
	pulseInterval = 10 * pulseInterval + 1
	local accumulator = 0
	for pulse = 1, pulses do
		accumulator = accumulator + pulseInterval
		if accumulator > 1 then
			if pulse == pulses then
				WaitTicks(MATH_IRound(accumulator))
			else
				WaitTicks(accumulator)
				accumulator = MathMod(accumulator, 1)
			end
		end

		PushContext(metadata)
		DamageArea(instigator, position, radius, damage, damageType, damageFriendly, damageSelf)
		PopContext(metadata)
	end
end
