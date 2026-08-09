local CommanderWeapons = import('/mods/Alliance_Of_Heroes_Community_Edition/Modules/CommanderWeapons.lua')

local OldXSL0301 = XSL0301
local ColdBeam = ClassWeapon(CommanderWeapons.ColdBeam) {}

XSL0301 = ClassUnit(OldXSL0301) {
    GetWeaponClass = function(self, label)
        if label == 'ColdBeam' then
            return ColdBeam
        end
        return OldXSL0301.GetWeaponClass(self, label)
    end,

    OnCreate = function(self)
        OldXSL0301.OnCreate(self)
        self:SetWeaponEnabledByLabel('ColdBeam', false)
    end,

    OnStopBeingBuilt = function(self, builder, layer)
        OldXSL0301.OnStopBeingBuilt(self, builder, layer)
        self:SetWeaponEnabledByLabel('ColdBeam', false)
    end,
}

TypeClass = XSL0301
