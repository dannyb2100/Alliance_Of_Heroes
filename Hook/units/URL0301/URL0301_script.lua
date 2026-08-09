local CommanderWeapons = import('/mods/Alliance_Of_Heroes_Community_Edition/Modules/CommanderWeapons.lua')

local OldURL0301 = URL0301
local ColdBeam = ClassWeapon(CommanderWeapons.ColdBeam) {}

URL0301 = ClassUnit(OldURL0301) {
    GetWeaponClass = function(self, label)
        if label == 'ColdBeam' then
            return ColdBeam
        end
        return OldURL0301.GetWeaponClass(self, label)
    end,

    OnCreate = function(self)
        OldURL0301.OnCreate(self)
        self:SetWeaponEnabledByLabel('ColdBeam', false)
    end,

    OnStopBeingBuilt = function(self, builder, layer)
        OldURL0301.OnStopBeingBuilt(self, builder, layer)
        self:SetWeaponEnabledByLabel('ColdBeam', false)
    end,
}

TypeClass = URL0301
