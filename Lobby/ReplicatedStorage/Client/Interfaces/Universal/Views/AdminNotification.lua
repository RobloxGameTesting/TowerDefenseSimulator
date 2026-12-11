local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local ToastNotification = require(ReplicatedStorage.Client.Interfaces.Universal.Components.ToastNotification)

local channel = NewNetwork.Channel("Notifications")

local createElement = React.createElement
local useEffect = React.useEffect
local useMemo = React.useMemo

return function()
	local onEvent = useMemo(function()
		return Signal.new()
	end, {})

	useEffect(function()
		return channel:onEvent("PushToast", function(...)
			onEvent:Fire(...)
		end)
	end, {})

	return createElement(ToastNotification, {
		native = {
			AnchorPoint = Vector2.new(0.5, 0),
			Size = UDim2.fromScale(0.3, 0.2),
			Position = UDim2.fromScale(0.5, 0.05)
		},
		onEvent = onEvent
	})
end