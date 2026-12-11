local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local BattlepassTrackValue = require(script.Parent.BattlepassTrackValue)

local createElement = React.createElement

return function(p)
	local element = createElement("Frame", {
		Size = UDim2.fromOffset(882, 391),
		BackgroundTransparency = 1
	}, {
		layout = createElement("UIListLayout", {
			Padding = UDim.new(0, 20),
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		one = createElement(BattlepassTrackValue, {
			LayoutOrder = 1,
			regular = { completed = true },
			premium = { completed = true }
		}),
		two = createElement(BattlepassTrackValue, { LayoutOrder = 2, regular = {}, premium = {} }),
		three = createElement(BattlepassTrackValue, {
			LayoutOrder = 3,
			regular = { locked = true }
		}),
		four = createElement(BattlepassTrackValue, {
			LayoutOrder = 4,
			locked = true,
			regular = { locked = true },
			premium = { locked = true }
		})
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end