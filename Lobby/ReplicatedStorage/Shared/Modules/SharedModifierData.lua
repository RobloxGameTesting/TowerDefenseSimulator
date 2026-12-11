local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local v = { Act1 = true, Act2 = true, Act3 = true }
return {
	getPathChance = function(value: number?)
		local v2 = value or 1

		if v[GameState.Difficulty or ""] == true then
			return v2
		end

		return v2 / #(next(GameState.Paths) or {})
	end
}