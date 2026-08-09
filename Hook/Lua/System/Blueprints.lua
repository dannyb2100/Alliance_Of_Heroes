-- Alliance of Heroes: Community Edition blueprint compatibility layer.
-- Add AoH data to the current FAF blueprints instead of replacing them with
-- historical copies.

local function ColdBeamBlueprint(muzzleBone, rackBone, turretBone)
    return {
        AboveWaterFireOnly = true,
        AboveWaterTargetsOnly = true,
        Audio = {
            BeamLoop = {
                Bank = 'URLWeapon',
                Cue = 'URL0402_Beam_Loop',
                LodCutoff = 'Weapon_LodCutoff',
            },
            BeamStart = {
                Bank = 'URLWeapon',
                Cue = 'URL0402_Beam_Start',
                LodCutoff = 'Weapon_LodCutoff',
            },
            BeamStop = {
                Bank = 'URLWeapon',
                Cue = 'URL0402_Beam_Stop',
                LodCutoff = 'Weapon_LodCutoff',
            },
            Unpack = {
                Bank = 'URLWeapon',
                Cue = 'URL0402_Beam_Charge',
                LodCutoff = 'Weapon_LodCutoff',
            },
        },
        BallisticArc = 'RULEUBA_None',
        BeamCollisionDelay = 0,
        BeamLifetime = 0,
        CanFireFromTransport = true,
        CollideFriendly = false,
        ContinuousBeam = true,
        Damage = 75,
        DamageRadius = 0.5,
        DamageType = 'Normal',
        DisplayName = 'Cold Beam',
        EnergyChargeForFirstShot = false,
        FireTargetLayerCapsTable = {
            Land = 'Land|Water|Seabed',
            Water = 'Land|Water|Seabed',
            Seabed = 'Land|Water|Seabed',
        },
        FiringTolerance = 0.25,
        HeadingArcCenter = 0,
        HeadingArcRange = 180,
        Label = 'ColdBeam',
        MaxRadius = 22,
        MuzzleChargeDelay = 0,
        MuzzleSalvoDelay = 0,
        MuzzleSalvoSize = 1,
        PrefersPrimaryWeaponTarget = true,
        ProjectilesPerOnFire = 1,
        RackBones = {
            {
                MuzzleBones = { muzzleBone },
                RackBone = rackBone,
            },
        },
        RackFireTogether = false,
        RackRecoilDistance = 0,
        RackReloadTimeout = 1,
        RackSalvoChargeTime = 0,
        RackSalvoReloadTime = 0,
        RackSalvoSize = 1,
        RackSlavedToTurret = false,
        RangeCategory = 'UWRC_DirectFire',
        RateOfFire = 10,
        TargetCheckInterval = 0.1,
        TargetPriorities = {
            'SPECIALHIGHPRI',
            'MOBILE',
            'STRUCTURE DEFENSE',
            'SPECIALLOWPRI',
            'ALLUNITS',
        },
        TargetRestrictDisallow = 'UNTARGETABLE',
        TrackingRadius = 1.15,
        TurretBoneMuzzle = turretBone,
        TurretBonePitch = turretBone,
        TurretBoneYaw = turretBone,
        TurretDualManipulators = false,
        TurretPitch = 0,
        TurretPitchRange = 80,
        TurretPitchSpeed = 90,
        TurretYaw = 0,
        TurretYawRange = 10,
        TurretYawSpeed = 110,
        Turreted = true,
        UseFiringSolutionInsteadOfAimBone = true,
        WeaponCategory = 'Direct Fire',
        WeaponRepackTimeout = 0,
        WeaponUnpacks = false,
    }
end

local function PhasonBeamBlueprint(bone, pitchRange, repackTimeout)
    return {
        AlwaysRecheckTarget = true,
        AboveWaterTargetsOnly = true,
        Audio = {
            Fire = {
                Bank = 'XSL_Weapon',
                Cue = 'XSL0402_Attack_Zap',
                LodCutoff = 'Weapon_LodCutoff',
            },
        },
        AutoInitiateAttackCommand = false,
        BallisticArc = 'RULEUBA_None',
        BeamCollisionDelay = 0.01,
        BeamLifetime = 0.6,
        CannotAttackGround = true,
        CollideFriendly = false,
        ContinuousBeam = false,
        Damage = 200,
        DamageFriendly = false,
        DamageRadius = 1,
        DamageType = 'Normal',
        DisplayName = 'Unstable Phason Laser',
        FireTargetLayerCapsTable = { Land = 'Air' },
        FiringRandomness = 0,
        FiringTolerance = 2,
        Label = 'PhasonBeamAir',
        LeadTarget = false,
        MaxRadius = 48,
        MinRadius = 0,
        MuzzleChargeDelay = 0,
        MuzzleSalvoDelay = 0,
        MuzzleSalvoSize = 1,
        RackBones = {
            {
                MuzzleBones = { bone },
                RackBone = bone,
            },
        },
        RackFireTogether = false,
        RackRecoilDistance = 0,
        RackReloadTimeout = 0,
        RackSalvoChargeTime = 0,
        RackSalvoReloadTime = 0,
        RackSalvoSize = 1,
        RackSlavedToTurret = false,
        RangeCategory = 'UWRC_AntiAir',
        RateOfFire = 1,
        ReTargetOnMiss = true,
        RequireTime = 0,
        TargetCheckInterval = 0.7,
        TargetPriorities = {
            'SPECIALHIGHPRI',
            'AIR MOBILE HIGHPRIAIR',
            'AIR MOBILE TECH3 BOMBER',
            'AIR MOBILE BOMBER',
            'AIR MOBILE GROUNDATTACK',
            'AIR MOBILE TRANSPORTATION',
            'AIR MOBILE',
            'SPECIALLOWPRI',
            'ALLUNITS',
        },
        TargetRestrictDisallow = 'UNTARGETABLE',
        TrackingRadius = 1.15,
        TurretBoneMuzzle = bone,
        TurretBonePitch = bone,
        TurretBoneYaw = bone,
        TurretDualManipulators = false,
        TurretPitch = 30,
        TurretPitchRange = pitchRange,
        TurretPitchSpeed = 1000,
        TurretYaw = 0,
        TurretYawRange = pitchRange,
        TurretYawSpeed = 1000,
        Turreted = false,
        WeaponCategory = 'Anti Air',
        WeaponRepackTimeout = repackTimeout,
        WeaponUnpacks = false,
    }
end

local CommanderBlueprints = {
    ual0001 = {
        cold = { 'Left_Turret_Muzzle', 'Left_Turret_Muzzle', 'Left_Turret_Muzzle' },
        phason = { 'Left_Turret_Muzzle', 360, 4 },
        prerequisite = 'CrysalisBeam',
        slot = 'LCH',
    },
    uel0001 = {
        cold = { 'Left_Arm_Muzzle', 'Left_Arm_Muzzle', 'Left_Arm_Muzzle' },
        phason = { 'Left_Arm_Muzzle', 180, 4 },
        prerequisite = 'HeavyAntiMatterCannon',
        slot = 'RCH',
    },
    url0001 = {
        cold = { 'Turret_Muzzle_01', 'Left_Turret', 'Turret_Muzzle_01' },
        phason = { 'Left_Turret', 180, 1 },
        prerequisite = 'CoolingUpgrade',
        slot = 'LCH',
    },
    xsl0001 = {
        cold = { 'Left_Turret_Muzzle', 'Left_Turret_Muzzle', 'Left_Turret_Muzzle' },
        phason = { 'Left_Turret_Muzzle', 180, 4 },
        prerequisite = 'RateOfFire',
        slot = 'RCH',
    },
}

local SupportCommanderBlueprints = {
    ual0301 = { 'Arm_Right_Build', 'Arm_Right_Build', 'Arm_Right_Build' },
    uel0301 = { 'Arm_Right_Build', 'Arm_Right_Build', 'Arm_Right_Build' },
    url0301 = { 'Build', 'Build', 'Build' },
    xsl0301 = { 'Left_Arm_Muzzle', 'Left_Arm_Muzzle', 'Left_Arm_Muzzle' },
}

local StorageUpgrades = {
    uab1105 = 'sab2105',
    uab1106 = 'sab2106',
    ueb1105 = 'seb2105',
    ueb1106 = 'seb2106',
    urb1105 = 'srb2105',
    urb1106 = 'srb2106',
    xsb1105 = 'ssb2105',
    xsb1106 = 'ssb2106',
}

local ResearchCenters = {
    uac1201 = { description = 'Aeon Research Center', regen = 5 },
    uec1201 = { description = 'UEF Research Center', regen = 0 },
    urc1201 = { description = 'Cybran Research Center', regen = 5 },
    xsc1301 = {
        description = 'Seraphim Research Center',
        helpText = 'Seraphim Research Center',
        regen = 5,
    },
}

local ResearchCenterCategories = {
    'TECH1',
    'RESEARCHCENTER',
    'DRAGBUILD',
    'SIZE12',
    'BUILTBYTIER1ENGINEER',
    'BUILTBYTIER2ENGINEER',
    'BUILTBYTIER3ENGINEER',
    'BUILTBYCOMMANDER',
}

local function FindWeaponInsertPosition(bp)
    for index, weapon in bp.Weapon or {} do
        if weapon.DummyWeapon then
            return index
        end
    end
end

local function AddCommanderWeapons(units)
    for id, data in CommanderBlueprints do
        local bp = units[id]
        if bp then
            MergeWeaponByLabel(
                bp,
                'ColdBeam',
                FindWeaponInsertPosition(bp),
                ColdBeamBlueprint(unpack(data.cold))
            )
            MergeWeaponByLabel(
                bp,
                'PhasonBeamAir',
                FindWeaponInsertPosition(bp),
                PhasonBeamBlueprint(unpack(data.phason))
            )

            bp.Enhancements = bp.Enhancements or {}
            bp.Enhancements.PhasonBeamAir = {
                BuildCostEnergy = 50000,
                BuildCostMass = 2400,
                BuildTime = 2400,
                Icon = 'pha',
                Name = '<LOC enhancements_0501>Phason Anti-Air Beam',
                Prerequisite = data.prerequisite,
                Slot = data.slot,
            }
            bp.Enhancements.PhasonBeamAirRemove = {
                BuildCostEnergy = 1,
                BuildCostMass = 1,
                BuildTime = 0.1,
                Icon = 'pha',
                Name = 'Remove Phason Anti-Air Beam',
                Prerequisite = 'PhasonBeamAir',
                RemoveEnhancements = {
                    data.prerequisite,
                    'PhasonBeamAir',
                    'PhasonBeamAirRemove',
                },
                Slot = data.slot,
            }
        end
    end

    for id, bones in SupportCommanderBlueprints do
        local bp = units[id]
        if bp then
            MergeWeaponByLabel(
                bp,
                'ColdBeam',
                FindWeaponInsertPosition(bp),
                ColdBeamBlueprint(unpack(bones))
            )
        end
    end
end

local function AddStorageUpgradePaths(units)
    for id, upgradeId in StorageUpgrades do
        local bp = units[id]
        if bp then
            bp.Economy = bp.Economy or {}
            bp.Economy.BuildableCategory = { upgradeId }
            bp.General = bp.General or {}
            bp.General.UpgradesTo = upgradeId
        end
    end
end

local function ConvertResearchCenters(units)
    for id, data in ResearchCenters do
        local bp = units[id]
        if bp then
            for _, category in ResearchCenterCategories do
                AddCategoryToBp(bp, category)
            end

            bp.Description = data.description
            bp.Defense = bp.Defense or {}
            bp.Defense.Health = 2500
            bp.Defense.MaxHealth = 2500
            bp.Defense.RegenRate = data.regen

            bp.Economy = bp.Economy or {}
            bp.Economy.BuildCostEnergy = 7500
            bp.Economy.BuildCostMass = 700
            bp.Economy.BuildTime = 800
            bp.Economy.RebuildBonusIds = { id }

            if data.helpText then
                bp.Interface = bp.Interface or {}
                bp.Interface.HelpText = data.helpText
            end
        end
    end
end

local OldModBlueprints = ModBlueprints

function ModBlueprints(blueprints)
    OldModBlueprints(blueprints)

    AddCommanderWeapons(blueprints.Unit)
    AddStorageUpgradePaths(blueprints.Unit)
    ConvertResearchCenters(blueprints.Unit)

    for _, bp in blueprints.Unit do
        local categories = bp.Categories or {}
        local isAirOrNaval = table.find(categories, 'AIR')
            or table.find(categories, 'HIGHAIR')
            or table.find(categories, 'NAVAL')

        if table.find(categories, 'COMMAND') and table.find(categories, 'SERAPHIM')
            and bp.Weapon and bp.Weapon[1]
        then
            bp.Weapon[1].MuzzleChargeDelay = 0.1
        end

        if not isAirOrNaval then
            for _, weapon in bp.Weapon or {} do
                weapon.ProjectileLifetimeUsesMultiplier = math.max(
                    4,
                    weapon.ProjectileLifetimeUsesMultiplier or 6
                )

                local isTech3Artillery = table.find(categories, 'ARTILLERY')
                    and table.find(categories, 'TECH3')
                if weapon.MuzzleVelocity and not isTech3Artillery then
                    weapon.MuzzleVelocity = weapon.MuzzleVelocity * 1.3
                end
            end
        end
    end
end
