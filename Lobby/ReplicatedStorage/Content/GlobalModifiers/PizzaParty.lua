local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)
local SharedModifierData = require(ReplicatedStorage.Shared.Modules.SharedModifierData)

local random = Random.new()

return {
	displayName = "Pizza Party",
	description = "Mobs are replaced with pizzeria variants.",
	icon = 11416882364,
	rewardMultiplier = 0.1,
	onEnableServer = function(p, _, _)
		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.ManagerCreatedEnemy,
			LegacyMiddleware.Boundedness.Inbound,
			function(_, p2, p3, p4, p5, p6, p7, p8, options)
				if
					not (random:NextNumber() <= SharedModifierData.getPathChance(0.6))
					or p4 ~= GameState.EnemyDirectorPlayer
					or options and options.replacedEnemy
				then
					return p2, p3, p4, p5, p6, p7, p8, options
				end

				options = options or {}

				if not options.LayeredHats then
					options.LayeredHats = {}
				end

				local children = ReplicatedStorage.Assets.Hats.Layered.Pizzeria:GetChildren()

				table.insert(options.LayeredHats, children[random:NextInteger(1, #children)])

				return p2, p3, p4, p5, p6, p7, p8, options
			end
		))
	end
}