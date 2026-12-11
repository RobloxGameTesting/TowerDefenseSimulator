local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local SkillsUtil = require(ReplicatedStorage.Shared.Modules.SkillsUtil)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)

local function useSkillAverage(p)
	local v = { useGameStateValue("Skills", {}), p }
	local v2 = React.useMemo(function()
		local avgSkill = SkillsUtil.avgSkill(p)
		return {
			level = avgSkill,
			value = SkillsUtil.evaluate(p, avgSkill)
		}
	end, v)

	return v2.level, v2.value
end

return useSkillAverage