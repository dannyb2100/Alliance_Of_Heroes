local DM = import('/mods/Alliance_Of_Heroes_Community_Edition/Modules/DataManager.lua')

local oldOnSync = OnSync
function OnSync()
	oldOnSync()
	if Sync.AoHCE then
		DM.SetSync(Sync.AoHCE)
	end
end
