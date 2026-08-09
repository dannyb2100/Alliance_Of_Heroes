------------------------------
-- Alliance of Heroes Mod ----
-- Franck83 [2016-2017] ------
------------------------------

local ModPath = '/mods/Alliance_Of_Heroes_Community_Edition/'
local CF = import('/mods/Alliance_Of_Heroes_Community_Edition/Modules/Calculate_Formula.lua')
local Prefs = import('/lua/user/prefs.lua')
local ArmorModifiers =  import(ModPath..'Modules/ArmorModifiers.lua')
local WeaponModifiers =  import(ModPath..'Modules/WeaponModifiers.lua')

local TemplateProfilePrefix = 'AOHCE_'
local LegacyTemplateMigrationFlag = TemplateProfilePrefix..'LegacyTemplatesImported'

local function NewSyncState()
	return {
		updates = {
			global = {},
			units = {},
		},
		removals = {
			global = {},
			units = {},
		},
	}
end

local function GetSyncState()
	if not Sync.AoHCE then
		Sync.AoHCE = NewSyncState()
	end
	return Sync.AoHCE
end

MyData = {
	global = {},
}

local function EnsureUnitData(id)
	if not MyData[id] then
		MyData[id] = {
			data = {},
		}
	elseif not MyData[id].data then
		MyData[id].data = {}
	end
	return MyData[id].data
end

function SetProperty(id, key, value)
	if not key then
		return
	end

	local syncState = GetSyncState()
	if id == nil then
		if value == nil then
			MyData.global[key] = nil
			syncState.updates.global[key] = nil
			syncState.removals.global[key] = true
		else
			MyData.global[key] = value
			syncState.updates.global[key] = value
			syncState.removals.global[key] = nil
		end
	else
		local unitData = EnsureUnitData(id)
		if not syncState.updates.units[id] then
			syncState.updates.units[id] = {}
		end
		if not syncState.removals.units[id] then
			syncState.removals.units[id] = {}
		end

		if value == nil then
			unitData[key] = nil
			syncState.updates.units[id][key] = nil
			syncState.removals.units[id][key] = true
		else
			unitData[key] = value
			syncState.updates.units[id][key] = value
			syncState.removals.units[id][key] = nil
		end
	end
end

function GetProperty(id, key, fallbackValue)
	local value
	if id == nil then
		value = MyData.global[key]
	elseif MyData[id] and MyData[id].data then
		value = MyData[id].data[key]
	end

	if value == nil then
		return fallbackValue
	end
	return value
end

function IncProperty(id, key, incValue)
	local value = GetProperty(id, key)
	if value then
		value = value + incValue
		SetProperty(id, key, value)
	end
end

function SetSync(data)
	if not data then
		return
	end

	local updates = data.updates or {}
	for key, value in updates.global or {} do
		MyData.global[key] = value
	end
	for id, values in updates.units or {} do
		local unitData = EnsureUnitData(id)
		for key, value in values do
			unitData[key] = value
		end
	end

	local removals = data.removals or {}
	for key, _ in removals.global or {} do
		MyData.global[key] = nil
	end
	for id, values in removals.units or {} do
		if MyData[id] and MyData[id].data then
			for key, _ in values do
				MyData[id].data[key] = nil
			end
		end
	end
end

function RemoveId(id)
	if not MyData[id] or not MyData[id].data then
		return
	end

	local keys = {}
	for key, _ in MyData[id].data do
		table.insert(keys, key)
	end
	for _, key in keys do
		SetProperty(id, key, nil)
	end
	MyData[id] = nil
end

function GetUnitBp(unit, id) -- we cannot get too much data from this way. Because this capped system.
	local UnitData = {}
	if unit then 
		UnitData.id = unit:GetEntityId()
		UnitData.unit = unit
	elseif id then 
		UnitData.id = id
		UnitData.unit = GetUnitById(id)
	end
	if UnitData.unit then
		UnitData.bp = UnitData.unit:GetBlueprint()
		UnitData.description = LOC(UnitData.bp.Description)	
		UnitData.Level, UnitData.LevelP =  CF.GetUnitLevel(UnitData.unit)
		UnitData.BaseClass = GetProperty(UnitData.id,'BaseClass','Fighter')
		UnitData.PrestigeClass = GetProperty(UnitData.id,'PrestigeClass','Dreadnought')
		-- UnitData.classid = UnitData.unit:GetUnitId()
		UnitData.army = UnitData.unit:GetArmy()
		UnitData.Puissance = GetProperty(UnitData.id,'Puissance')
		UnitData.Dexterity = GetProperty(UnitData.id,'Dexterity')
		UnitData.Hull = GetProperty(UnitData.id,'Hull')
		UnitData.Intelligence = GetProperty(UnitData.id,'Intelligence')
		UnitData.Energy = GetProperty(UnitData.id,'Energy')
		return UnitData, UnitData.unit
	end
end

function SetMouseCoordonnates(x, y, z, protected)
	SetProperty(nil, 'MousePosX',x)
	SetProperty(nil, 'MousePosY',y)
	SetProperty(nil, 'MousePosZ',z)
	if protected then
		SetProperty(nil, 'PMousePosX',x)
		SetProperty(nil, 'PMousePosY',y)
		SetProperty(nil, 'PMousePosZ',z)
	end
end

function GetMouseCoordonnates(protected)
	local Mouse = {}
	Mouse[1] = GetProperty(nil, 'MousePosX')
	Mouse[2] = GetProperty(nil, 'MousePosY')
	Mouse[3] = GetProperty(nil, 'MousePosZ')
	if protected then
		Mouse[1] = GetProperty(nil, 'PMousePosX')
		Mouse[2] = GetProperty(nil, 'PMousePosY')
		Mouse[3] = GetProperty(nil, 'PMousePosZ')
	end
	return Mouse
end

local function MigrateLegacyTemplates()
	if Prefs.GetFromCurrentProfile(LegacyTemplateMigrationFlag) then
		return
	end

	local keys = {
		'WeaponsTemplate',
		'WeaponsTemplateLevels',
		'ArmorsTemplate',
		'ArmorsTemplateLevels',
		'GeneralTemplateTable',
	}

	for _, legacyKey in keys do
		local communityKey = TemplateProfilePrefix..legacyKey
		local communityValue = Prefs.GetFromCurrentProfile(communityKey)
		if communityValue == nil then
			local legacyValue = Prefs.GetFromCurrentProfile(legacyKey)
			if type(legacyValue) == 'table' then
				Prefs.SetToCurrentProfile(communityKey, table.deepcopy(legacyValue))
			end
		end
	end

	Prefs.SetToCurrentProfile(LegacyTemplateMigrationFlag, true)
end

function SaveTemplates(templateType, tablemodifiers, tablelevels, Generaltable)
	MigrateLegacyTemplates()
	if templateType == 'Weapons' then
		if tablemodifiers != nil then Prefs.SetToCurrentProfile(TemplateProfilePrefix..'WeaponsTemplate', tablemodifiers) end
		if tablelevels != nil then Prefs.SetToCurrentProfile(TemplateProfilePrefix..'WeaponsTemplateLevels', tablelevels) end
	elseif templateType == 'Armors' then
		if tablemodifiers != nil then Prefs.SetToCurrentProfile(TemplateProfilePrefix..'ArmorsTemplate', tablemodifiers) end
		if tablelevels != nil then Prefs.SetToCurrentProfile(TemplateProfilePrefix..'ArmorsTemplateLevels', tablelevels) end
	end
	if Generaltable != nil then Prefs.SetToCurrentProfile(TemplateProfilePrefix..'GeneralTemplateTable', Generaltable) end
end

function GetTemplates(Type)
	MigrateLegacyTemplates()
	return Prefs.GetFromCurrentProfile(TemplateProfilePrefix..Type..'Template') or {}, Prefs.GetFromCurrentProfile(TemplateProfilePrefix..Type..'TemplateLevels') or {}, Prefs.GetFromCurrentProfile(TemplateProfilePrefix..'GeneralTemplateTable') or {}
end
