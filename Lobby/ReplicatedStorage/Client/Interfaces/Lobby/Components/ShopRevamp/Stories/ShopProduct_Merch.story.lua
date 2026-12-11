local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local ShopProduct = require(script.Parent.Parent.Components.ShopProduct)

local createElement = React.createElement

local function ShopProductMerchStory(p)
	local merchProduct = {
		id = "story-dj-plush",
		name = "Mini DJ Booth Plush",
		productType = "Plush",
		description = "A DJ Booth plush with a bonus skin.",
		price = "$29.99",
		icon = 138200902492872,
		purchasable = p.controls.Purchasable,
		rewards = {
			{ icon = 107057329781154, text = "Plush DJ Skin", banner = "FREE SKIN!" }
		}
	}

	return createElement(
		"Frame",
		{
			BackgroundColor3 = Color3.fromRGB(20, 20, 20),
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1)
		},
		{
			Product = createElement(ShopProduct, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(340, 200),
				componentType = "Merch",
				merchProduct = merchProduct,
				price = merchProduct.price,
				purchase = merchProduct.purchasable and function() end or nil
			})
		}
	)
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = { Purchasable = true },
	story = ShopProductMerchStory
}