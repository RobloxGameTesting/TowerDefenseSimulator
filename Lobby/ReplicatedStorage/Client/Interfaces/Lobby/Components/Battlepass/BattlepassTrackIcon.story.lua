local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local BattlepassTrackIcon = require(script.Parent.BattlepassTrackIcon)

local createElement = React.createElement

return function(p)
	local element = createElement("Frame", {
		Size = UDim2.fromOffset(180, 300),
		BackgroundTransparency = 1
	}, {
		blue = createElement(BattlepassTrackIcon, {
			icon = "Blue",
			text = "Regular",
			clicked = function() end
		}),
		gold = createElement(BattlepassTrackIcon, {
			Position = UDim2.fromScale(0, 0.517),
			icon = "Golden",
			text = "Premium",
			clicked = function() end
		})
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end