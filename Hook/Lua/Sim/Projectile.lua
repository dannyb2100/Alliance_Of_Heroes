----------------------------
-- Alliance of Heroes: CE --
-- FAF 3836 projectile hook -
----------------------------

local ModPath = '/mods/Alliance_Of_Heroes_Community_Edition/'
local AoHDamage = import(ModPath..'Modules/Damage.lua')

local OldProjectile = Projectile
Projectile = ClassProjectile(OldProjectile) {
	OnImpact = function(self, targetType, targetEntity)
		local damageData = self.DamageData
		if targetEntity and targetEntity.GetOrientation and damageData and damageData.AoH
			and damageData.DamageAmount
		then
			local qx, qy, qz, qw = unpack(targetEntity:GetOrientation())
			local targetAngle = math.atan2(2.0 * (qx * qz + qw * qy), qw * qw + qx * qx - qz * qz - qy * qy)
			local targetYaw = math.floor(targetAngle * (180 / math.pi) + 0.5) + 180

			local pqx, pqy, pqz, pqw = unpack(self:GetOrientation())
			local projectileAngle = math.atan2(2.0 * (pqx * pqz + pqw * pqy),
				pqw * pqw + pqx * pqx - pqz * pqz - pqy * pqy)
			local projectileYaw = math.floor(projectileAngle * (180 / math.pi) + 0.5) + 180
			local angle = math.mod(math.abs(projectileYaw - targetYaw), 360)

			if angle < 30 or angle > 330 then
				damageData.DamageAmount = damageData.DamageAmount * 1.10
			elseif (angle > 70 and angle < 110) or (angle > 250 and angle < 290) then
				damageData.DamageAmount = damageData.DamageAmount * 1.05
			elseif angle > 150 and angle < 210 then
				damageData.DamageAmount = damageData.DamageAmount * 0.95
			end
		end

		OldProjectile.OnImpact(self, targetType, targetEntity)
	end,

	DoDamage = function(self, instigator, damageData, targetEntity, cachedPosition)
		local metadata = damageData and damageData.AoH
		local dotTime = metadata and damageData.DoTTime or 0
		local dotPulses = metadata and damageData.DoTPulses or 0
		local dotPosition
		if dotTime > 0 and dotPulses > 1 and (damageData.DamageRadius or 0) > 0 then
			dotPosition = self:GetPosition()
		end

		-- FAF's stock DoT worker only receives primitive damage fields. Suppress
		-- it for AoH shots and start the context-aware equivalent below.
		if dotTime > 0 then
			damageData.DoTTime = 0
		end
		AoHDamage.PushContext(metadata)
		OldProjectile.DoDamage(self, instigator, damageData, targetEntity, cachedPosition)
		AoHDamage.PopContext(metadata)
		if dotTime > 0 then
			damageData.DoTTime = nil
		end

		local remainingPulses = dotPulses - 1
		if metadata and dotTime > 0 and remainingPulses >= 1 then
			local pulseInterval = dotTime / remainingPulses
			local radius = damageData.DamageRadius or 0
			if radius > 0 then
				ForkThread(AoHDamage.AreaDoTThread, metadata, instigator, dotPosition, remainingPulses,
					pulseInterval, radius, damageData.DamageAmount, damageData.DamageType,
					damageData.DamageFriendly, damageData.DamageSelf or false)
			elseif targetEntity then
				ForkThread(AoHDamage.UnitDoTThread, metadata, instigator, targetEntity, remainingPulses,
					pulseInterval, damageData.DamageAmount, damageData.DamageType)
			end
		end
	end,
}
