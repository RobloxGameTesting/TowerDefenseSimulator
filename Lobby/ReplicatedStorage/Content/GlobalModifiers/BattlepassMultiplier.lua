local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)
local BattlepassMultiplier = {}
BattlepassMultiplier.displayName = "Battlepass Boost"
BattlepassMultiplier.description = "Enjoy a boost to your battle pass EXP!"
BattlepassMultiplier.icon = 16671756946
BattlepassMultiplier.sandboxDisabled = true

function BattlepassMultiplier.flavorText()
	return `x{1 + GameState.State.BattlepassMultiplier}`
end

function BattlepassMultiplier.onEnableServer(p, object, _, value)
	local v = value or 0.5

	local battlepassMultiplier = GameState.BattlepassMultiplier
	GameState.Replicator:Set("BattlepassMultiplier", v)

	object:Mark(function()
		GameState.Replicator:Set("BattlepassMultiplier", battlepassMultiplier)
	end)

	p.middleware(LegacyMiddleware:Hook(
		LegacyMiddleware.HookType.OnBattlepassRewardMultiplier,
		LegacyMiddleware.Boundedness.Inbound,
		function(_, p2: number)
			return p2 + v
		end
	))
end

return BattlepassMultiplier