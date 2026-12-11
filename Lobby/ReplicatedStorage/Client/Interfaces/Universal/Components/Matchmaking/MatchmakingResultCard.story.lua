local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MatchmakingResultCard = require(script.Parent.MatchmakingResultCard)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

local towers = { "Scout", "Sniper", "Minigunner", "Commander", "Farm", "DJ Booth" }

local function App()
	return createElement(
		"Frame",
		{
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(520, 340)
		},
		{
			Card = createElement(MatchmakingResultCard, {
				title = "@Paradoxum",
				levelText = "Lv. 75",
				lossesText = "12",
				triumphsText = "24",
				playerImage = "rbxthumb://type=AvatarHeadShot&id=1&w=420&h=420",
				towers = towers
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