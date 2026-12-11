local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ActionButton = require(script.Parent.ActionButton)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, {
		Claim = createElement(ActionButton, {
			Label = "Claim",
			Position = UDim2.fromOffset(120, 60),
			Size = UDim2.fromOffset(160, 44),
			Variant = "primary",
			OnActivated = function() end
		}),
		Purchase = createElement(ActionButton, {
			Label = "1,200",
			Position = UDim2.fromOffset(120, 124),
			Size = UDim2.fromOffset(160, 44),
			Variant = "purchase",
			OnActivated = function() end
		}),
		Abandon = createElement(ActionButton, {
			Label = "Abandon Mission",
			Position = UDim2.fromOffset(120, 188),
			Size = UDim2.fromOffset(220, 44),
			Variant = "danger",
			OnActivated = function() end
		})
	}))

	return function()
		root:unmount()
	end
end