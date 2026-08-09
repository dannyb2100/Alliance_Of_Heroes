local CommanderWeapons = import('/mods/Alliance_Of_Heroes_Community_Edition/Modules/CommanderWeapons.lua')

local OldUAL0301 = UAL0301
local ColdBeam = ClassWeapon(CommanderWeapons.ColdBeam) {}

UAL0301 = ClassUnit(OldUAL0301) {
    GetWeaponClass = function(self, label)
        if label == 'ColdBeam' then
            return ColdBeam
        end
        return OldUAL0301.GetWeaponClass(self, label)
    end,

    OnCreate = function(self)
        OldUAL0301.OnCreate(self)
        self:SetWeaponEnabledByLabel('ColdBeam', false)
    end,

    OnStopBeingBuilt = function(self, builder, layer)
        OldUAL0301.OnStopBeingBuilt(self, builder, layer)
        self:SetWeaponEnabledByLabel('ColdBeam', false)
    end,
}

TypeClass = UAL0301
