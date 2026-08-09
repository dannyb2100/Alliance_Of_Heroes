----------------------------
-- Alliance of Heroes: CE --
-- Per-army progression -----
----------------------------

local ModPath = '/mods/Alliance_Of_Heroes_Community_Edition/'
local DM = import(ModPath..'Modules/DataManager.lua')
local CF = import(ModPath..'Modules/Calculate_Formula.lua')

local function InitializeProgressionData(brain)
	local armyIndex = brain:GetArmyIndex()
	local key = 'Global'..armyIndex
	if DM.GetProperty(key, 'MilitaryXP') == nil then
		DM.SetProperty(key, 'MilitaryXP', 0)
	end
	if DM.GetProperty(key, 'CivilianXP') == nil then
		DM.SetProperty(key, 'CivilianXP', 0)
	end
	if DM.GetProperty(key, 'EnergyStorage') == nil then
		DM.SetProperty(key, 'EnergyStorage', 0)
	end
	if DM.GetProperty(key, 'Logistics') == nil then
		DM.SetProperty(key, 'Logistics', 22)
	end

	brain.HeroesList = {}
	brain.AoHLogisticsThread = brain:ForkThread(brain.RefreshingLogistics)
end

local OldAIBrain = AIBrain
AIBrain = Class(OldAIBrain) {
	OnCreateHuman = function(self, planName)
		OldAIBrain.OnCreateHuman(self, planName)
		InitializeProgressionData(self)
	end,

	OnCreateAI = function(self, planName)
		OldAIBrain.OnCreateAI(self, planName)
		InitializeProgressionData(self)
	end,

	RefreshingLogistics = function(self)
		local key = 'Global'..self:GetArmyIndex()
		while not self:IsDefeated() do
			DM.SetProperty(key, 'Logistics', CF.GetLogisticAvailable(self))
			WaitSeconds(1)
		end
	end,
}
