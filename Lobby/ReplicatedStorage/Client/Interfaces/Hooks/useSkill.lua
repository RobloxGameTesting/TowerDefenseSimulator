local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local SkillsUtil = require(ReplicatedStorage.Shared.Modules.SkillsUtil)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)

local LocalPlayer = Players.LocalPlayer

local function useSkill(p, userId: number?)
	local v = { useGameStateValue("Skills", {}), p, userId }
	local v2 = React.useMemo(function()
		local v2

		if userId then
			v2 = { UserId = userId }
		else
			v2 = LocalPlayer
		end

		local skill = SkillsUtil.skill(v2, p)
		return { level = skill, value = SkillsUtil.evaluate(p, skill) }
	end, v)

	return v2.level, v2.value
end

return useSkill