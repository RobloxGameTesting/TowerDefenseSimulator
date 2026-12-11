local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local ToastNotification = require(script.Parent.ToastNotification)

local v = {
	"First toast message",
	"Second toast message",
	"Third toast message",
	"Fourth toast message",
	"Fifth toast message",
	"Sixth toast message",
	"Seventh toast message",
	"Eighth toast message"
}

return {
	react = React,
	reactRoblox = ReactRoblox,
	story = function()
		local onEvent = React.useMemo(function()
			return Signal.new()
		end, {})

		React.useEffect(function()
			local flag = true

			task.spawn(function()
				while flag do
					onEvent:Fire(v[math.random(1, #v)])

					task.wait(math.random(2, 5))
				end
			end)

			return function()
				flag = false
			end
		end, {})

		return React.createElement(ToastNotification, {
			native = {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromScale(0.8, 0.3),
				Position = UDim2.fromScale(0.5, 0.5)
			},
			onEvent = onEvent
		})
	end
}