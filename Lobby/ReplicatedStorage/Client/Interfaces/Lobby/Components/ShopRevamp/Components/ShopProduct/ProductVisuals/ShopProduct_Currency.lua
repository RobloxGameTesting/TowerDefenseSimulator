local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage.Packages
local Shared = ReplicatedStorage.Shared
local Client = ReplicatedStorage.Client
local Modules = Shared.Modules
local Interfaces = Client.Interfaces
local Components = Interfaces.Universal.Components

local Enum2 = require(Modules.Enum)
local React = require(Packages.React)

local Button = require(Interfaces.Universal.Components.Inventory.Button)
local Icons = require(Client.Interfaces.LegacyInterface.Icons)
require(Client.Interfaces.Components.TextLabel)
local ViewController = require(Client.Interfaces.LegacyInterface.Controllers.ViewController)

local CustomSkinRarityComponent = require(Components.CustomSkinRarityComponent)
local ProductFlair = require(script.Parent.Parent.Parent.ProductFlair)
local ShopProduct_Base = require(script.Parent.ShopProduct_Base)

local createElement = React.createElement
local memo = React.memo

local v = {
	[Enum2.ShopProductSize.Currency_Vertical] = {
		aspectRatio = 0.7,
		productLabelSize = UDim2.fromScale(0.75, 0.125),
		productLabelPosition = UDim2.fromScale(0.05, 0.15),
		subLabelSize = UDim2.fromScale(0.75, 0.085),
		subLabelPosition = UDim2.fromScale(0.05, 0.21),
		priceLabelSize = UDim2.fromScale(1, 0.15),
		priceLabelPosition = UDim2.fromScale(0.05, 0.925),
		ownedLabelSize = UDim2.fromScale(0.9, 0.3),
		ownedLabelPosition = UDim2.fromScale(0.5, 0.6),
		imagePosition = UDim2.fromScale(0.525, 0.575),
		imageSize = UDim2.fromScale(0.975, 0.975),
		shopButtonAnchorPoint = Vector2.new(0, 1),
		shopButtonAlignment = Enum.HorizontalAlignment.Left,
		shopButtonPosition = UDim2.fromScale(0.05, 0.965),
		shopButtonSize = UDim2.fromScale(0.9, 0.085),
		productFlairPosition = UDim2.fromScale(1.015, 0.05),
		sizeY = 0.0775,
		positionY = 0.145
	},
	[Enum2.ShopProductSize.Currency_Horizontal] = {
		aspectRatio = 1.5,
		productLabelSize = UDim2.fromScale(0.75, 0.2),
		productLabelPosition = UDim2.fromScale(0.05, 0.25),
		subLabelSize = UDim2.fromScale(0.75, 0.085),
		subLabelPosition = UDim2.fromScale(0.05, 0.21),
		priceLabelSize = UDim2.fromScale(1, 0.15),
		priceLabelPosition = UDim2.fromScale(0.05, 0.925),
		ownedLabelSize = UDim2.fromScale(0.9, 0.3),
		ownedLabelPosition = UDim2.fromScale(0.5, 0.6),
		imagePosition = UDim2.fromScale(0.7, 0.525),
		imageSize = UDim2.fromScale(1.4, 1.4),
		shopButtonAnchorPoint = Vector2.new(0, 1),
		shopButtonAlignment = Enum.HorizontalAlignment.Left,
		shopButtonPosition = UDim2.fromScale(0.05, 0.925),
		shopButtonSize = UDim2.fromScale(0.9, 0.175),
		sizeY = 0.165,
		positionY = 0.3,
		productFlairPosition = UDim2.fromScale(1.015, 0.1)
	}
}

local function formatImage(value) -- 3 equivalent calls inferred from this helper
	if type(value) == "number" then
		return `rbxassetid://{value}`
	end

	return value or "rbxassetid://86420908708799"
end

local function ShopProduct_Currency(props)
	local product = props.product
	local sequence = props.sequence

	local v2 = v[product.shopProductSize] or v[Enum2.ShopProductSize.Currency_Horizontal]
	local v3 = props.product.subText == "Gems"
	local v4 = props.priceText == "" and "..." or props.priceText
	local formatted = `{utf8.char(57346)} {v4}`
	local owned = product.owned == true

	local colors = {
		[Icons.Coins] = Color3.fromRGB(255, 216, 42),
		[Icons.Gems] = Color3.fromHex("#bc76e7")
	}

	local colors2 = {
		[Icons.Coins] = Color3.fromRGB(255, 238, 0),
		[Icons.Gems] = Color3.fromRGB(240, 25, 255)
	}

	local gemsSet = { [Icons.Gems] = true }

	local v5 = { ["$1,000"] = false, ["$2,500"] = false, ["$5,000"] = true, ["$10,000"] = true }

	local backgroundColor = colors[product.currencyIcon]
	local productFlairText

	if type(product.productFlairText) == "string" and product.productFlairText ~= "" then
		productFlairText = product.productFlairText
	end

	local v6 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 0,
		BackgroundColor3 = backgroundColor or Color3.fromRGB(75, 75, 75),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.95, 0.95)
	}
	local children = {
		UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
			AspectRatio = v2.aspectRatio,
			AspectType = Enum.AspectType.FitWithinMaxSize,
			DominantAxis = Enum.DominantAxis.Width
		}),
		RarityBackground = (v3 and ({
			["$100"] = false,
			["$500"] = false,
			["$1,500"] = true,
			["$2,500"] = true
		} or v5) or v5)[product.productName] and createElement(CustomSkinRarityComponent, {
			Rarity = v3 and Enum2.SkinRarity.Gem or Enum2.SkinRarity.Golden,
			LayoutOrder = 0
		}, {
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.05, 0) })
		}),
		Base = createElement(ShopProduct_Base, {
			rarityColor = backgroundColor or Color3.fromRGB(75, 75, 75),
			sequence = sequence,
			hideInnerShadow = true
		}),
		ProductFlair = 0,
		ImageFrame = 0,
		PriceFadeFrame = 0,
		CurrencyDisplayFrame = 0,
		pattern = 0,
		ShopButtons = 0
	}
	local productFlair

	if productFlairText then
		productFlair = createElement(ProductFlair, {
			flairText = productFlairText,
			native = { Position = v2.productFlairPosition },
			flipped = true
		}) or nil
	end

	children.ProductFlair = productFlair

	children.ImageFrame = createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ClipsDescendants = true,
		ZIndex = 8
	}, {
		PreviewImage = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = v2.imagePosition,
			Size = v2.imageSize,
			Image = formatImage(product.icon), -- inferred equivalent call
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 9
		}, {
			UIScale = createElement("UIScale", { Scale = sequence.iconScale })
		}),
		PreviewImageShadow = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.4875),
			BackgroundTransparency = 1,
			Position = v2.imagePosition,
			Size = v2.imageSize,
			Image = formatImage(product.icon), -- inferred equivalent call
			ScaleType = Enum.ScaleType.Fit,
			ImageTransparency = 0.5,
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			ZIndex = 8
		}, {
			UIScale = createElement("UIScale", { Scale = sequence.iconScale })
		})
	})

	children.PriceFadeFrame = createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		BackgroundTransparency = 0.25,
		BackgroundColor3 = backgroundColor,
		Position = UDim2.fromScale(0.5, 1),
		ZIndex = 7
	}, {
		UIGradient = createElement("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.7, 1),
				NumberSequenceKeypoint.new(1, 0)
			}),
			Rotation = 90
		}),
		UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.045, 0) })
	})

	children.CurrencyDisplayFrame = createElement("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.05, v2.positionY),
		Size = UDim2.fromScale(0.75, v2.sizeY),
		ZIndex = 15
	}, {
		priceTextLabel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.ExtraBold,
				Enum.FontStyle.Normal
			),
			LayoutOrder = -1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 0.85),
			Text = props.subText,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 6
		}, {
			stroke = createElement("UIStroke", {
				LineJoinMode = Enum.LineJoinMode.Bevel,
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				Thickness = 0.1,
				Transparency = 0.25
			}),
			uIGradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, colors2[product.currencyIcon] or Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1))
				}),
				Rotation = 90
			})
		}),
		listLayout = createElement("UIListLayout", {
			Padding = UDim.new(0.225, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		frame = createElement(
			"Frame",
			{ BackgroundTransparency = 1, LayoutOrder = 1, Size = UDim2.fromScale(1, 0.8) },
			{
				currency = createElement("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					FontFace = Font.new(
						"rbxasset://fonts/families/Montserrat.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					LayoutOrder = 1,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(0.9, 0.9),
					Text = product.productName,
					TextColor3 = Color3.fromRGB(255, 252, 252),
					TextScaled = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 6
				}, {
					stroke = createElement("UIStroke", {
						LineJoinMode = Enum.LineJoinMode.Bevel,
						StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
						Thickness = 0.1,
						Transparency = 0.15
					})
				}),
				uIListLayout = createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0.01, 0),
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center
				}),
				currencyIcon = createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundTransparency = 1,
					Image = formatImage(product.currencyIcon), -- inferred equivalent call
					Position = UDim2.fromScale(0.05, 0.5),
					ScaleType = Enum.ScaleType.Crop,
					Size = UDim2.fromScale(1.45, 1.45)
				}, {
					uIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
				})
			}
		)
	})

	children.pattern = gemsSet[product.currencyIcon]
		and createElement(
			"Frame",
			{ BackgroundTransparency = 1, ClipsDescendants = true, Size = UDim2.fromScale(1, 1) },
			{
				imageLabel = createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = "rbxassetid://128413790932853",
					ImageColor3 = Color3.new(),
					ImageTransparency = 0.91,
					Position = UDim2.fromScale(0.5, 0.5),
					ScaleType = Enum.ScaleType.Crop,
					Size = UDim2.fromScale(1.35, 1.35)
				})
			}
		)

	local v7 = {
		AnchorPoint = v2.shopButtonAnchorPoint,
		Position = v2.shopButtonPosition,
		Size = v2.shopButtonSize,
		BackgroundTransparency = 1,
		ZIndex = 20
	}

	local v8 = {
		UIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = v2.shopButtonAlignment,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0.035, 0)
		}),
		RobuxButton = 0,
		GiftButton = 0
	}

	local v9 = {
		size = UDim2.fromScale(0.3, 1),
		textSize = 20,
		text = owned and "OWNED" or formatted,
		layoutOrder = 1,
		color = 0,
		disabled = 0,
		dontScale = true,
		dontUseRatio = true,
		scaleMultiplier = 0.5,
		zIndex = 5,
		onClick = 0
	}
	local color

	if owned then
		color = Color3.fromRGB(90, 90, 90)
	else
		color = Color3.fromRGB(10, 220, 80)
	end

	v9.color = color
	v9.disabled = owned

	function v9.onClick()
		if product.purchase then
			product.purchase()
		end
	end

	v8.RobuxButton = createElement(Button, v9)

	v8.GiftButton = product.giftId and createElement(Button, {
		aspectRatio = 1,
		size = UDim2.fromScale(0.25, 1),
		icon = Icons.Gift,
		iconSize = UDim2.fromScale(1, 1),
		text = "",
		color = Color3.fromRGB(10, 220, 80),
		layoutOrder = 2,
		dontScale = true,
		dontUseRatio = true,
		scaleMultiplier = 0.5,
		zIndex = 5,
		onClick = function()
			ViewController:setView(`GiftProduct:{product.giftId}`)
		end,
		padding = {
			top = UDim.new(0, 0),
			bottom = UDim.new(0, 0),
			left = UDim.new(0, 0),
			right = UDim.new(0, 0)
		}
	}) or nil
	children.ShopButtons = createElement("Frame", v7, v8)
	return createElement("Frame", v6, children)
end

return memo(ShopProduct_Currency)