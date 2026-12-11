local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("ServerStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)
local ExplodingEnemies = {}
ExplodingEnemies.displayName = "Exploding Enemies"
ExplodingEnemies.description = "Enemies explode on death"
ExplodingEnemies.icon = 93424071036499
ExplodingEnemies.rewardMultiplier = 0.1
ExplodingEnemies.canToggle = true

function ExplodingEnemies.onEnableServer(p, _, _)
	p.middleware(LegacyMiddleware:Hook(
		LegacyMiddleware.HookType.SpawnEnemy,
		LegacyMiddleware.Boundedness.Outbound,
		function(_, data)
			if not data then
				return nil
			end

			local TeamOctrees = require(ReplicatedStorage.Shared.Modules.TeamOctrees)

			data.Destroyed:Connect(function()
				local position = data.Position

				if not position then
					return
				end

				local targets = TeamOctrees.getTargets(data.Team, position, 8)

				for _, target in targets do
					if target.Type == "Towers" then
						target:Stun(1, Enum2.StunType.Normal)
					elseif target.Type == "Units" then
						target:Damage(20, Enum2.DamageType.Explosion)
					end
				end
			end)

			return data
		end
	))
end

function ExplodingEnemies.onEnableClient(p, _, _)
	p.middleware(LegacyMiddleware:Hook(
		LegacyMiddleware.HookType.SpawnEnemy,
		LegacyMiddleware.Boundedness.Outbound,
		function(_, object)
			if not object then
				return nil
			end

			object:EquipHat(ReplicatedStorage.Assets.Effects.Misc.PirateHat, true)

			object.OnDestroy:Connect(function()
				if not object.LastPosition then
					return
				end

				EmitterManager.Emit("BigExplosion", CFrame.new(object.LastPosition), 8)
			end)

			return object
		end
	))
end

return ExplodingEnemies