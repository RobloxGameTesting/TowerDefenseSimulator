local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)

local ShopItemButton = require(script.Parent.ShopItemButton)
local ShopWindow = require(script.Parent.ShopWindow)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		local v = 200 * useScale(1)

		return createElement(ShopWindow, {
			anchorPoint = Vector2.new(0.5, 0.5),
			position = UDim2.fromScale(0.5, 0.5),
			size = UDim2.fromScale(0.8, 0.8),
			icon = 138497422942213,
			header = "MERCH SHOP",
			aspectRatio = 1.5
		}, {
			btn1 = createElement(ShopItemButton, {
				size = UDim2.fromOffset(v, v),
				anchorPoint = Vector2.new(0.5, 0.5),
				banner = "LIMITED!",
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
				anchorPoint = Vector2.new(0.5, 0.5),
				aspectRatio = 1,
				size = UDim2.fromOffset(v, v),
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