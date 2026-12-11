local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local React = require(ReplicatedStorage.Shared.UI.React)

local function isBind(input, key): boolean -- 2 equivalent calls inferred from this helper
	return input.KeyCode == key or input.UserInputType == key
end

return function(p)
	local v, v2 = React.useBinding(false)

	React.useEffect(function()
		local v3 = Maid.new()

		v3:Mark(UserInputService.InputBegan:Connect(function(input)
			if isBind(input, p.Key) then -- inferred equivalent call
				v2(true)
			end
		end))
		v3:Mark(UserInputService.InputEnded:Connect(function(input)
			if isBind(input, p.Key) then -- inferred equivalent call
				v2(false)
			end
		end))

		return function()
			v3:Sweep()
		end
	end, {})

	return v
end