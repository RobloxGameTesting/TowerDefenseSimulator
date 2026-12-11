local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage.Packages
local Client = ReplicatedStorage.Client
local Interfaces = Client.Interfaces

local React = require(Packages.React)

local BattlepassItem = require(Interfaces.Lobby.Components.Battlepass.BattlepassItem)
local Button = require(Interfaces.Universal.Components.Inventory.Button)
local Icons = require(Interfaces.LegacyInterface.Icons)
local LockedProductContent = require(script.Parent.Parent.LockedProductContent)
local ProductFlair = require(script.Parent.Parent.Parent.ProductFlair)
local TextLabel = require(Client.Interfaces.Components.TextLabel)
local ViewController = require(Interfaces.LegacyInterface.Controllers.ViewController)

local createElement = React.createElement
local ShopProduct_Base = require(script.Parent.ShopProduct_Base)
local memo = React.memo

local v = {
	aspectRatio = 1.9,
	productLabelSize = UDim2.fromScale(0.75, 0.125),
	productLabelPosition = UDim2.fromScale(0.7, 0.065),
	subLabelSize = UDim2.fromScale(0.75, 0.06),
	subLabelPosition = UDim2.fromScale(0.5, 0.13),
	priceLabelSize = UDim2.fromScale(1, 0.175),
	priceLabelPosition = UDim2.fromScale(0.025, 0.975),
	giftButtonSize = UDim2.fromScale(0.09, 0.175),
	giftButtonPosition = UDim2.fromScale(0.975, 0.95)
}

local v2 = {
	Size = UDim2.fromScale(1.1, 1.1),
	Position = UDim2.fromScale(0.5, 0.625),
	AnchorPoint = Vector2.new(0.5, 0.5)
}

local formatted = `<font color="rgb(255,255,255)">{utf8.char(57346)}</font>`

local function createPriceIcon(item)
	if item.isRobux then
		return createElement("TextLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			Size = UDim2.fromScale(0.9, 0.9),
			BackgroundTransparency = 1,
			RichText = true,
			Text = formatted,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			FontFace = Font.fromName("Montserrat", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			LayoutOrder = 0
		}, {
			UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 1 }),
			UIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(0, 0, 0),
				Thickness = 0.08,
				Transparency = 0.6,
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
			})
		})
	end

	return createElement("ImageLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.fromScale(0.9, 0.9),
		BackgroundTransparency = 1,
		Image = item.icon,
		ScaleType = Enum.ScaleType.Crop,
		LayoutOrder = 0
	}, {
		UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
	})
end

local function createPriceRows(priceRows, priceRowsAreAlternatives: boolean?, flag: boolean)
	local v3 = not priceRowsAreAlternatives and 0 or math.max(#priceRows - 1, 0)
	local v4 = 1 / math.max(#priceRows + v3 * 0.35, 1)
	local children = {
		ListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0.01, 0)
		})
	}

	for k, item in priceRows do
		if priceRowsAreAlternatives and k > 1 then
			children[`PriceSeparator_{k}`] = createElement(TextLabel, {
				Name = "PriceSeparatorTextLabel",
				BackgroundTransparency = 1,
				FontWeight = "Bold",
				LayoutOrder = k * 2 - 1,
				Size = UDim2.fromScale(0.2, v4 * 0.6),
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				TextXAlignment = Enum.TextXAlignment.Left,
				StrokeThickness = 0.125,
				TextTransparency = 0.25,
				Text = "OR",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				ZIndex = 9
			}, {})
		end

		local formatted2 = `PriceRow_{k}`
		local v5 = {
			BackgroundTransparency = 1,
			LayoutOrder = k * 2,
			Size = UDim2.fromScale(1, v4),
			ZIndex = 9
		}

		local children2 = {
			ListLayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0.02, 0)
			}),
			Icon = 0,
			Text = 0
		}
		local icon

		if item.isRobux or item.icon ~= nil and item.icon ~= "" then
			icon = createPriceIcon(item) or nil
		end

		children2.Icon = icon

		children2.Text = createElement(TextLabel, {
			Name = "PriceTextLabel",
			Size = UDim2.fromScale(0.8, 0.78),
			AnchorPoint = Vector2.new(flag and 0 or 0.5, 0),
			BackgroundTransparency = 1,
			Text = item.text or "",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			FontWeight = "Bold",
			StrokeThickness = 0.125,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 9,
			LayoutOrder = 1
		}, {
			UIGradient = flag and createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 251, 228)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 238, 139))
				}),
				Rotation = 90
			}) or nil
		})
		children[formatted2] = createElement("Frame", v5, children2)
	end

	return children
end

local function formatImage(value) -- 2 equivalent calls inferred from this helper
	if type(value) == "number" then
		return `rbxassetid://{value}`
	end

	return value or "rbxassetid://86420908708799"
end

local function getPreviewName(item) -- 1 equivalent call inferred from this helper
	if item then
		return item.name or item.tower or item.stat
	end

	return nil
end

local function createProductPreview(props, sequence)
	local v3 = {
		Size = props.iconSize or v2.Size,
		Position = props.iconPosition or v2.Position,
		AnchorPoint = props.iconAnchorPoint or v2.AnchorPoint
	}

	if props.icon then
		return createElement("ImageLabel", {
			AnchorPoint = v3.AnchorPoint,
			BackgroundTransparency = 1,
			Position = v3.Position,
			Size = v3.Size,
			Image = formatImage(props.icon), -- inferred equivalent call
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 8
		}, {
			UIScale = createElement("UIScale", { Scale = sequence.iconScale })
		})
	else
		local item = props.item

		if not item then
			return nil
		end

		local previewName = getPreviewName(item) -- inferred equivalent call
		return createElement(BattlepassItem, {
			Size = v3.Size,
			Position = v3.Position,
			AnchorPoint = v3.AnchorPoint,
			ZIndex = 8,
			type = item.type,
			playing = false,
			selection = false,
			showPlayer = false,
			showText = false,
			name = previewName,
			stat = item.stat or previewName,
			tower = item.tower or previewName,
			skin = item.skin,
			amount = item.amount,
			icon = item.icon
		}, {
			UIScale = createElement("UIScale", { Scale = sequence.iconScale })
		})
	end
end

local udim = UDim.new(0.025, 0)

local function ShopProduct_FeaturedHero(props)
	local product = props.product
	local rarityColor = props.rarityColor
	local sequence = props.sequence
	local backgroundColor = product.backgroundColor or rarityColor
	local glowColor = product.glowColor or rarityColor
	local owned = product.owned == true
	local productFlairText

	if type(product.productFlairText) == "string" and product.productFlairText ~= "" then
		productFlairText = product.productFlairText
	end

	local v3 = not owned and (productFlairText ~= nil or product.new)
	local priceRows = props.priceRows or {
		{ icon = props.priceIcon, isRobux = props.isRobuxPrice, text = props.priceText }
	}

	local v4 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 0,
		BackgroundColor3 = backgroundColor,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.95, 0.95)
	}
	local children = {
		UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
			AspectRatio = v.aspectRatio,
			AspectType = Enum.AspectType.FitWithinMaxSize,
			DominantAxis = Enum.DominantAxis.Width
		}),
		Base = createElement(ShopProduct_Base, {
			rarityColor = glowColor,
			sequence = sequence,
			UICornerRadius = udim
		}),
		CustomBackground = 0,
		ProductFlair = 0,
		FlairDarkeningFrame = 0,
		NewFlair = 0,
		FadeFrameRight = 0,
		FadeFrameBottom = 0,
		ProductTitle = 0,
		SubLabelTitle = 0,
		ImageFrame = 0,
		PriceBackgroundFrame = 0,
		PriceFadeFrame = 0,
		LockedFadeFrame = 0,
		PriceContainer = 0,
		GiftButton = 0,
		LockedContainer = 0
	}
	local customBackground

	if product.background then
		customBackground = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			Image = formatImage(product.background), -- inferred equivalent call
			ImageColor3 = backgroundColor,
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = 1
		}, {
			UICorner = createElement("UICorner", { CornerRadius = udim })
		}) or nil
	end

	children.CustomBackground = customBackground

	children.ProductFlair = owned and createElement(ProductFlair, {
		flairText = "Owned",
		theme = "Green",
		native = {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(-0.02, v.priceLabelPosition.Y.Scale),
			Size = UDim2.fromScale(0.22, 0.22),
			ZIndex = 100
		},
		textPosition = UDim2.fromScale(0.5, 0.5)
	})

	children.FlairDarkeningFrame = owned and createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 99
	}, {
		UICorner = createElement("UICorner", { CornerRadius = udim })
	})
	local newFlair

	if v3 then
		newFlair = createElement(ProductFlair, {
			flairText = productFlairText or "New",
			theme = "Red",
			textLabelSize = UDim2.fromScale(0.8, 0.55),
			native = {
				Position = product.productFlairPosition or UDim2.fromScale(0.145, 0.075),
				Size = product.productFlairSize or UDim2.fromScale(0.175, 0.175),
				ZIndex = 100
			},
			flipped = false,
			textPosition = UDim2.fromScale(0.475, 0.5),
			custom = true
		}) or nil
	end

	children.NewFlair = newFlair

	children.FadeFrameRight = createElement("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromScale(0.5, 1),
		ZIndex = 7
	}, {
		UIGradient = createElement("UIGradient", {
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }),
			Rotation = 180
		}),
		UICorner = createElement("UICorner", { CornerRadius = udim })
	})

	children.FadeFrameBottom = createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.fromScale(1, 0.25),
		ZIndex = 7
	}, {
		UIGradient = createElement("UIGradient", {
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }),
			Rotation = -90
		}),
		UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.15, 0) })
	})

	children.ProductTitle = createElement(TextLabel, {
		Name = "ProductTitle",
		Size = v.productLabelSize,
		Position = UDim2.fromScale(0.975, 0.05),
		AnchorPoint = Vector2.new(1, 0),
		BackgroundTransparency = 1,
		Text = product.productName or "Product",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		FontWeight = "Bold",
		StrokeThickness = 0.125,
		StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 9
	}, {})

	children.SubLabelTitle = createElement(TextLabel, {
		Name = "SubLabelTitle",
		Size = UDim2.fromScale(1, 0.1),
		Position = UDim2.fromScale(0.975, 0.175),
		AnchorPoint = Vector2.new(1, 0),
		BackgroundTransparency = 1,
		Text = product.subText or "",
		TextColor3 = rarityColor,
		FontWeight = "Bold",
		StrokeThickness = 0.125,
		StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 9
	}, {})

	children.ImageFrame = createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ClipsDescendants = true,
		ZIndex = 8
	}, {
		Preview = createProductPreview(product, sequence)
	})

	children.PriceBackgroundFrame = createElement("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 1.23),
		Size = UDim2.fromScale(1.475, 1.475),
		ScaleType = Enum.ScaleType.Fit,
		Image = "rbxassetid://91405171197410",
		ImageColor3 = Color3.fromRGB(0, 0, 0),
		ImageTransparency = 1,
		BackgroundTransparency = 1,
		ZIndex = 5
	})

	children.PriceFadeFrame = createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromScale(1, 0.4),
		BorderSizePixel = 0,
		BackgroundTransparency = 0.5,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		Position = UDim2.fromScale(0.5, 1),
		ZIndex = 6
	}, {
		UIGradient = createElement("UIGradient", {
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }),
			Rotation = -90
		}),
		UICorner = createElement("UICorner", { CornerRadius = udim })
	})

	children.LockedFadeFrame = props.locked and createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 10
	}, {
		UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.05, 0) })
	}) or nil

	local priceContainer = not (owned or props.locked)

	if priceContainer then
		priceContainer = createElement("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = v.priceLabelPosition,
			Size = v.priceLabelSize,
			BackgroundTransparency = 1,
			ZIndex = 9
		}, {
			UIScale = #priceRows > 1 and createElement("UIScale", { Scale = 2 }),
			PriceRows = createElement(
				"Frame",
				{ BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) },
				createPriceRows(priceRows, props.priceRowsAreAlternatives, product.merchProduct ~= nil)
			)
		})
	end

	children.PriceContainer = priceContainer

	children.GiftButton = product.giftId and createElement(Button, {
		anchorPoint = Vector2.new(1, 1),
		aspectRatio = 1,
		size = v.giftButtonSize,
		position = v.giftButtonPosition,
		icon = Icons.Gift,
		iconSize = UDim2.fromScale(1, 1),
		text = "",
		color = Color3.fromRGB(10, 220, 80),
		dontScale = true,
		dontUseRatio = true,
		scaleMultiplier = 0.5,
		zIndex = 101,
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

	children.LockedContainer = props.locked and createElement(LockedProductContent, {
		message = props.lockedMessage,
		onRequirementClick = props.onUnlockRequirementClick,
		robuxPrice = props.lockedRobuxPrice,
		native = { Size = UDim2.fromScale(0.6, 0.8) }
	})
	return createElement("Frame", v4, children)
end

return memo(ShopProduct_FeaturedHero)