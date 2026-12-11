local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local ui = ReplicatedStorage.Shared.UI
local React = require(ui.React)

local useState = React.useState

return function()
	local state, setState = useState(UserInputService:GetLastInputType())

	React.useEffect(function()
		local lastInputTypeChangedConnection = UserInputService.LastInputTypeChanged:Connect(setState)

		return function()
			lastInputTypeChangedConnection:Disconnect()
			lastInputTypeChangedConnection = nil
		end
	end, {})

	return state
end