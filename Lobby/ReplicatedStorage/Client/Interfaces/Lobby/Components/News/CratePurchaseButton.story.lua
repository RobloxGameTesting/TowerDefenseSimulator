local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CratePurchaseButton = require(script.Parent.CratePurchaseButton)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

local function Story()
	return createElement("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, {
		button = createElement(CratePurchaseButton, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			crateName = "Sun Moon",
			productId = 3717388263
		})
	})
end

return { react = React, reactRoblox = ReactRoblox, controls = {}, story = Story }