local CommanderWeapons = import('/mods/Alliance_Of_Heroes_Community_Edition/Modules/CommanderWeapons.lua')

local OldUEL0301 = UEL0301
local ColdBeam = ClassWeapon(CommanderWeapons.ColdBeam) {}

UEL0301 = ClassUnit(OldUEL0301) {
    GetWeaponClass = function(self, label)
        if label == 'ColdBeam' then
            return ColdBeam
        end
        return OldUEL0301.GetWeaponClass(self, label)
    end,

    OnCreate = function(self)
        OldUEL0301.OnCreate(self)
        self:SetWeaponEnabledByLabel('ColdBeam', false)
    end,

    OnStopBeingBuilt = function(self, builder, layer)
        OldUEL0301.OnStopBeingBuilt(self, builder, layer)
        self:SetWeaponEnabledByLabel('ColdBeam', false)
    end,
}

TypeClass = UEL0301
