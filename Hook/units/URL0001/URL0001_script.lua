local CommanderWeapons = import('/mods/Alliance_Of_Heroes_Community_Edition/Modules/CommanderWeapons.lua')

local OldURL0001 = URL0001
local ColdBeam = ClassWeapon(CommanderWeapons.ColdBeam) {}
local PhasonBeamAir = ClassWeapon(CommanderWeapons.PhasonBeamAir) {}

URL0001 = ClassUnit(OldURL0001) {
    GetWeaponClass = function(self, label)
        if label == 'ColdBeam' then
            return ColdBeam
        elseif label == 'PhasonBeamAir' then
            return PhasonBeamAir
        end
        return OldURL0001.GetWeaponClass(self, label)
    end,

    OnStopBeingBuilt = function(self, builder, layer)
        OldURL0001.OnStopBeingBuilt(self, builder, layer)
        self:SetWeaponEnabledByLabel('ColdBeam', false)
        self:SetWeaponEnabledByLabel('PhasonBeamAir', false)
    end,

    CreateEnhancement = function(self, enhancement)
        OldURL0001.CreateEnhancement(self, enhancement)
        if enhancement == 'PhasonBeamAir' then
            self:SetWeaponEnabledByLabel('PhasonBeamAir', true)
        elseif enhancement == 'PhasonBeamAirRemove' then
            self:SetWeaponEnabledByLabel('PhasonBeamAir', false)
        end
    end,
}

TypeClass = URL0001
