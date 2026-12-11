local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CurrencyBar = require(script.Parent.CurrencyBar)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

local _ = {
	Coins = "rbxassetid://131637335676840",
	Gems = "rbxassetid://80540700708777",
	Spin = "rbxassetid://18493073533"
}

return function(p)
	local root = ReactRoblox.createRoot(p)

	root:render(createElement(
		"Frame",
		{
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.1),
			Size = UDim2.fromOffset(100, 40)
		},
		{
			bar = createElement(CurrencyBar, {
				items = {
					{
						key = "gems",
						amount = "1,250",
						baseValue = 1250,
						icon = "rbxassetid://80540700708777",
						layoutOrder = 1,
						visible = true
					},
					{
						key = "coins",
						amount = "42,000",
						baseValue = 42000,
						icon = "rbxassetid://131637335676840",
						layoutOrder = 2,
						visible = true
					},
					{
						key = "spin",
						amount = "3",
						baseValue = 3,
						hideBuyButton = true,
						icon = "rbxassetid://18493073533",
						layoutOrder = 6,
						visible = true
					}
				}
			})
		}
	))

	return function()
		root:unmount()
	end
end