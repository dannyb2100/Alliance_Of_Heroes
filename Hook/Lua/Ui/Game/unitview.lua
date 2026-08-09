----------------------------
-- Alliance of Heroes: CE --
-- Shield detail extension --
----------------------------

local ModPath = '/mods/Alliance_Of_Heroes_Community_Edition/'
local DM = import(ModPath..'Modules/DataManager.lua')
local EnhancementCommon = import('/lua/enhancementcommon.lua')

local OldUpdateWindow = UpdateWindow
function UpdateWindow(info)
	OldUpdateWindow(info)

	if not info or info.blueprintId == 'unknown' or info.shieldRatio <= 0 or not info.userUnit
		or not options or options.gui_detailed_unitview == 0 or not controls or not controls.shieldText
	then
		return
	end

	local unitBlueprint = info.userUnit:GetBlueprint()
	local shield = unitBlueprint.Defense.Shield or {}
	if not shield.ShieldMaxHealth then
		local enhancements = EnhancementCommon.GetEnhancements(info.entityId)
		local enhancementBlueprints = unitBlueprint.Enhancements or {}
		for _, enhancementName in enhancements do
			local enhancement = enhancementBlueprints[enhancementName]
			if enhancement and (enhancement.ShieldMaxHealth or 0) > 0 then
				shield = enhancement
				break
			end
		end
	end

	local shieldMaxHealth = shield.ShieldMaxHealth or 0
	local shieldRegenRate = shield.ShieldRegenRate or 0
	shieldMaxHealth = shieldMaxHealth + DM.GetProperty(info.entityId, 'Power_Shield_MaxHealth', 0)
	shieldRegenRate = shieldRegenRate + DM.GetProperty(info.entityId, 'Power_Shield_RegenRate', 0)

	if DM.GetProperty(info.entityId, 'PrestigeClassPromoted', 0) != 1 then
		shieldMaxHealth = shieldMaxHealth + DM.GetProperty(info.entityId, 'Tech_Shield_MaxHealth', 0)
		shieldRegenRate = shieldRegenRate + DM.GetProperty(info.entityId, 'Tech_Shield_RegenRate', 0)
	end

	if shieldMaxHealth > 0 then
		local shieldHealth = math.floor(shieldMaxHealth * info.shieldRatio)
		local shieldText = string.format('%d / %d', shieldHealth, shieldMaxHealth)
		if shieldRegenRate > 0 then
			shieldText = shieldText..string.format(' +%d/s', shieldRegenRate)
		end
		controls.shieldText:SetText(shieldText)
		controls.shieldText:Show()
	end
end
