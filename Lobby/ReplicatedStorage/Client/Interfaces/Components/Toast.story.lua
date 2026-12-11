local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local Toast = require(script.Parent.Toast)

return function(p)
	local element = React.createElement(function()
		return React.createElement("Frame", {
			Size = UDim2.fromOffset(500, 400),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BorderSizePixel = 0,
			BackgroundTransparency = 1
		}, {
			toast = React.createElement(Toast, {
				title = "Achievement Completed!",
				description = "You have completed the \"Test Quest\" achievement!",
				duration = -1
			})
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end