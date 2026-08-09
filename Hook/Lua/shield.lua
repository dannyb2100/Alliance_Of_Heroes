local ModPath = '/mods/Alliance_Of_Heroes_Community_Edition/'
local DM = import(ModPath..'Modules/DataManager.lua')
local CF = import(ModPath..'Modules/Calculate_Formula.lua')
local AoHBuff = import(ModPath..'Modules/AoHBuff.lua')
local AoHDamage = import(ModPath..'Modules/Damage.lua')
local BCbp = import(ModPath..'Modules/ClassDefinitions.lua').BaseClassBlueprint
local LesserShield = import(ModPath..'Modules/Powers/LesserShield.lua')

local OldShield = Shield
Shield = ClassShield(OldShield) {

	OldOnCreate = Shield.OnCreate,
	OnCreate = function(self, spec)
		-- AOH Custom shield data
		-- modding specs
		local Power_Shield_MaxHealth = DM.GetProperty(spec.Owner.EntityId, 'Power_Shield_MaxHealth', 0)
		local Power_Shield_RegenRate = DM.GetProperty(spec.Owner.EntityId, 'Power_Shield_RegenRate', 0)
		if Power_Shield_MaxHealth > 0 then spec.ShieldMaxHealth = spec.ShieldMaxHealth + Power_Shield_MaxHealth end
		if Power_Shield_RegenRate > 0 then spec.ShieldRegenRate = spec.ShieldRegenRate + Power_Shield_RegenRate end
		if DM.GetProperty(spec.Owner.EntityId,'PrestigeClassPromoted') == 1 then
			local Update = LesserShield.GetShieldPower(spec.Owner, true)
		end
		if DM.GetProperty(spec.Owner.EntityId,'PrestigeClassPromoted') != 1 then
			local Tech_Shield_MaxHealth = DM.GetProperty(spec.Owner.EntityId, 'Tech_Shield_MaxHealth', 0)
			local Tech_Shield_RegenRate = DM.GetProperty(spec.Owner.EntityId, 'Tech_Shield_RegenRate', 0)
			if Tech_Shield_MaxHealth > 0 then spec.ShieldMaxHealth = spec.ShieldMaxHealth + Tech_Shield_MaxHealth end
			if Tech_Shield_RegenRate > 0 then spec.ShieldRegenRate = spec.ShieldRegenRate + Tech_Shield_RegenRate end
		end
		-- LOG(spec.ShieldMaxHealth)
		Shield.OldOnCreate(self, spec)
	end,

	OldOnDamage = Shield.OnDamage,
	OnDamage = function(self, instigator, amount, vector, damageType)
		if instigator then 
			instigator.HasFired = true 
		end
		local id =  self.Owner:GetEntityId()
		if not self.Owner:GetTargetEntity() then
			if self.Owner.MissionState == 'Free' and DM.GetProperty(id,'PrestigeClassPromoted', nil) == 1 and DM.GetProperty(id, 'Behaviour', 'Standing') ~= 'Standing' then
				self.Owner.PreviousPosition = self.Owner:GetPosition()
				local bp = self.Owner:GetBlueprint()
				if instigator and CF.GetUnitLayerType(instigator) == 'LAND' and table.find(bp.Categories, 'DIRECTFIRE') then
					self.Owner.MissionState = 'InMission'
					self.Owner.PursueThread = self.Owner:ForkThread(self.Owner.PursueInstigator, instigator)
				end
			end
		end
		local amountMod = amount
		
		-- EnergyDrain Feature
		local Army = self:GetArmy()
		if DM.GetProperty('Global'..Army, 'Energy Drain')	then
			local DrainAmount =  DM.GetProperty('Global'..self:GetArmy(), 'Energy Drain')
			DrainAmount = DrainAmount/100 * amount
			self.Owner:GetAIBrain():GiveResource('Energy', DrainAmount)
		end
		
		
		local Projectile = AoHDamage.GetCurrentContext()
		if not Projectile then
			Shield.OldOnDamage(self, instigator, amountMod, vector, damageType)
			return
		end
		
		-- Shield Damage Modifier
		-- LOG(repr(Projectile.ShieldDamageMod))
		amountMod = amountMod * (Projectile.ShieldDamageMod or 1)
		
		if Projectile.WeaponNature == 'Beam' then
			if instigator then
				local idi = instigator:GetEntityId()
				local BaseClass =  DM.GetProperty(idi, 'BaseClass', 'Fighter')
				local PrestigeClass =  DM.GetProperty(idi, 'PrestigeClass', 'Elite')
				local DamageRating =  CF.GetDamageRating(instigator) or 0
				local DamageBuff = (AoHBuff.GetBuffValue(instigator, 'Damage', 'ALL') or 0) / 100
				local DamageClassMod = 0
				if DM.GetProperty(idi,'PrestigeClassPromoted') == 1 then
					if DM.GetProperty(idi, 'Stamina', 0) > 5 then
						DamageClassMod = (BCbp[BaseClass] and BCbp[BaseClass].DamagePromotionModifier) or 0
					end
				end
				amountMod = amountMod * (1 + DamageClassMod + DamageBuff + DamageRating)
				if Projectile.DisplayName == 'Cold Beam' then
					local ColdBeamDamMod = 1
					local BCMod = {Fighter = 1, Rogue = 0.75, Support = 0.25, Ardent = 0.25}
					local PCMod = {Elite = 0, Guardian = 0.25, Dreadnought = 0.75, Bard = 0}
					ColdBeamDamMod = ((BCMod[BaseClass] or 0.25) + (PCMod[PrestigeClass] or 0.25)) / 2
					amountMod = amountMod * ColdBeamDamMod
				end
			end
		end
		-- Shield Abs. Values
		local ShieldAbs = 1
		local WeaponCategoryList = {'Direct Fire', 'Direct Fire Naval', 'Direct Fire Experimental',  'Artillery', 'Bomb', 'Missile'}
		if DM.GetProperty(id, 'Upgrade_Armor_Shield Absorb') then
			ShieldAbs =  1 + DM.GetProperty(id, 'Upgrade_Armor_Shield Absorb', 0) / 100
		end
		if table.find(WeaponCategoryList, Projectile.WeaponCategory) then
			local ModWc = string.gsub(Projectile.WeaponCategory, 'Direct Fire', 'DF')
			ShieldAbs =  ShieldAbs + (DM.GetProperty(id, 'Upgrade_Armor_Shield Absorb '..ModWc, 0)) / 100
		end
		amountMod = amountMod / ShieldAbs
		Shield.OldOnDamage(self, instigator, amountMod, vector, damageType)
    end,

}
