local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameType = require(ReplicatedStorage.Shared.Modules.GameType)
local React = require(ReplicatedStorage.Shared.UI.React)
local useEvent = require(script.Parent.useEvent)

local isRunning = RunService:IsRunning()

local v = GameType:Get() == "Game"

return function(p: string, p2, flag: boolean?, flag2: boolean?)
	if isRunning and v then
		local GameRules = require(ReplicatedStorage.Shared.Modules.GameRules)

		local v2 = GameRules.Get(p)

		if v2 == nil then
			v2 = p2
		end

		local state, setState

		if flag2 then
			state, setState = React.useBinding(v2)
		else
			state, setState = React.useState(v2)
		end

		useEvent(GameRules.GetRuleChangedEvent(p), function(p3)
			if flag and p3 == nil then
				setState(p2)
			else
				setState(p3)
			end
		end)

		return state
	elseif flag2 then
		return (React.useBinding(p2))
	else
		return (React.useState(p2))
	end
end