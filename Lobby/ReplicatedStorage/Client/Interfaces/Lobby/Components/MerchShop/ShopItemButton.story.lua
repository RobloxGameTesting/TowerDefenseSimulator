local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ShopItemButton = require(script.Parent.ShopItemButton)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		local state, setState = React.useState(true)

		React.useEffect(function()
			local thread = task.delay(3, function()
				setState(false)
			end)

			return function()
				task.cancel(thread)
			end
		end, {})

		return createElement(React.Fragment, {}, {
			btn1 = createElement(ShopItemButton, {
				position = UDim2.fromScale(0.5, 0.4),
				size = UDim2.fromScale(0.2, 0.2),
				anchorPoint = Vector2.new(0.5, 0.5),
				aspectRatio = 2,
				banner = "LIMITED!",
				loading = state,
				items = {
					{
						icon = 138200902492872,
						iconSize = UDim2.fromScale(1, 1),
						iconScaleType = Enum.ScaleType.Crop,
						text = "Mini DJ Booth Plush"
					},
					{ icon = 107057329781154, text = "Plush DJ Skin", banner = "FREE SKIN!" }
				}
			}),
			btn2 = createElement(ShopItemButton, {
				position = UDim2.fromScale(0.5, 0.65),
				size = UDim2.fromScale(0.15, 0.2),
				anchorPoint = Vector2.new(0.5, 0.5),
				aspectRatio = 1,
				banner = "LIMITED!",
				items = {
					{ icon = 138200902492872, text = "Mini DJ\nBooth Plush" }
				}
			})
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end