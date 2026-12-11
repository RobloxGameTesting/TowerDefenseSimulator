local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local React = require(ReplicatedStorage.Shared.UI.React)
local useContext = React.useContext
local context = React.createContext(UserInputService.KeyboardEnabled)

UserInputService:GetPropertyChangedSignal("KeyboardEnabled"):Connect(function() end)

return function()
	useContext(context)

	return state
end