local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FakeWaveText = require(ReplicatedStorage.Client.Interfaces.Game.Components.FakeWaveText)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local element = createElement(
		"Frame",
		{
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.2),
			Size = UDim2.fromOffset(386, 32),
			AnchorPoint = Vector2.new(0.5, 0)
		},
		{
			UIListLayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			Text = createElement(FakeWaveText, { text = "Wave ???", scale = 2 })
		}
	)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end