local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local LoginReward = require(script.Parent.LoginReward)
local createElement = React.createElement

return function(p)
	local element = createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1
	}, {
		layout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 10),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		coins = createElement(LoginReward, {
			Position = UDim2.fromOffset(20, 20),
			AnchorPoint = Vector2.new(0, 0),
			title = "50 Coins",
			day = 1,
			icon = 3720654515,
			claimed = true
		}),
		gems = createElement(LoginReward, {
			Position = UDim2.fromOffset(20, 20),
			AnchorPoint = Vector2.new(0, 0),
			title = "100 Gems",
			amount = 1,
			day = 2,
			icon = 3720654515
		})
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end