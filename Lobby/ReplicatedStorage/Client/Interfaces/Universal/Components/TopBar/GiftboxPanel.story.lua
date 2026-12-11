local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GiftboxPanel = require(script.Parent.GiftboxPanel)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

local items = {
	{
		cover = 9361085943,
		sender = "Duck Hunting",
		reward = "Ducky Commander",
		rewardIcon = 9378098303
	},
	{ cover = 9361085943, sender = "Daily Gift", reward = "500 Coins", rewardIcon = 6031068426 },
	{ cover = 9361085943, reward = "Champion Tag", rewardIcon = 6031082533 }
}

local function App()
	return createElement(
		"Frame",
		{
			BackgroundColor3 = Color3.fromRGB(28, 31, 35),
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1)
		},
		{
			open = createElement(GiftboxPanel, {
				items = items,
				position = UDim2.fromOffset(360, 40),
				anchorPoint = Vector2.new(0, 0)
			}),
			empty = createElement(GiftboxPanel, {
				items = {},
				position = UDim2.fromOffset(720, 40),
				anchorPoint = Vector2.new(0, 0)
			}),
			closed = createElement(GiftboxPanel, {
				visible = false,
				items = items,
				position = UDim2.fromOffset(1080, 40),
				anchorPoint = Vector2.new(0, 0)
			})
		}
	)
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(App))

	return function()
		root:unmount()
	end
end