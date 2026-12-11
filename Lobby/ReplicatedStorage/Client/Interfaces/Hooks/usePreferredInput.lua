local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local React = require(ReplicatedStorage.Shared.UI.React)

local useEffect = React.useEffect

local function usePreferredInput()
	local state, setState = React.useState(UserInputService.PreferredInput)

	useEffect(function()
		local v = Maid.new()

		setState(UserInputService.PreferredInput)

		v:Mark(UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
			setState(UserInputService.PreferredInput)
		end))

		return function()
			v:Sweep()
		end
	end, {})

	return state
end

return usePreferredInput