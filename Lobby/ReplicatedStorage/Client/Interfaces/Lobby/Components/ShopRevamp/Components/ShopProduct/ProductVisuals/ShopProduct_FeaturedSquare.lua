local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage.Packages
local Client = ReplicatedStorage.Client
local Interfaces = Client.Interfaces

local React = require(Packages.React)

local BattlepassItem = require(Interfaces.Lobby.Components.Battlepass.BattlepassItem)
local ProductFlair = require(script.Parent.Parent.Parent.ProductFlair)
local TextLabel = require(Client.Interfaces.Components.TextLabel)

local createElement = React.createElement
local LockedProductContent = require(script.Parent.Parent.LockedProductContent)
local ShopProduct_Base = require(script.Parent.ShopProduct_Base)
local memo = React.memo

local v = {
	aspectRatio = 1,
	productLabelSize = UDim2.fromScale(0.75, 0.11),
	productLabelPosition = UDim2.fromScale(0.5, 0.035),
	subLabelSize = UDim2.fromScale(0.75, 0.085),
	subLabelPosition = UDim2.fromScale(0.5, 0.15),
	priceLabelSize = UDim2.fromScale(1, 0.2),
	priceLabelPosition = UDim2.fromScale(0.05, 0.96)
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

local function createPriceRows(priceRows)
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
		children[`PriceRow_{k}`] = createElement("Frame", {
			BackgroundTransparency = 1,
			LayoutOrder = k,
			Size = UDim2.fromScale(1, 1 / math.max(#priceRows, 1)),
			ZIndex = 9
		}, {
			ListLayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0.02, 0)
			}),
			Icon = createPriceIcon(item),
			Text = createElement(TextLabel, {
				Name = "PriceTextLabel",
				Size = UDim2.fromScale(0.8, 0.78),
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = 1,
				Text = item.text or "",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				FontWeight = "Bold",
				StrokeThickness = 0.125,
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 9,
				LayoutOrder = 1
			}, {})
		})
	end

	return children
end

local v3 = {
	skin = {
		Size = UDim2.fromScale(1.1, 1.1),
		Position = UDim2.fromScale(0.5, 0.625),
		AnchorPoint = Vector2.new(0.5, 0.5)
	},
	emote = {
		Size = UDim2.fromScale(1.1, 1.1),
		Position = UDim2.fromScale(0.5, 0.625),
		AnchorPoint = Vector2.new(0.5, 0.5)
	},
	sticker = {
		Size = UDim2.fromScale(0.72, 0.72),
		Position = UDim2.fromScale(0.5, 0.56),
		AnchorPoint = Vector2.new(0.5, 0.5)
	},
	nametag = {
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.52),
		AnchorPoint = Vector2.new(0.5, 0.5)
	}
}

local function formatImage(icon) -- 1 equivalent call inferred from this helper
	if type(icon) == "number" then
		return `rbxassetid://{icon}`
	end

	return icon or "rbxassetid://86420908708799"
end

local function getPreviewName(item) -- 1 equivalent call inferred from this helper
	if item then
		return item.name or item.tower or item.stat
	end

	return nil
end

local function createProductPreview(props, sequence)
	local item = props.item
	local v4

	if item and item.type then
		v4 = tostring(item.type)
	else
		v4 = props.ItemType
	end

	local v5 = v3[v4] or v2
	local iconSize = props.iconSize or v5.Size
	local iconPosition = props.iconPosition or v5.Position
	local iconAnchorPoint = props.iconAnchorPoint or v5.AnchorPoint

	if item then
		local previewName = getPreviewName(item) -- inferred equivalent call
		return createElement(BattlepassItem, {
			Size = iconSize,
			Position = iconPosition,
			AnchorPoint = iconAnchorPoint,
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

	return createElement("ImageLabel", {
		AnchorPoint = iconAnchorPoint,
		BackgroundTransparency = 1,
		Position = iconPosition,
		Size = iconSize,
		Image = formatImage(props.icon), -- inferred equivalent call
		ScaleType = Enum.ScaleType.Fit
	}, {
		UIGradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(0.35, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
			}),
			Rotation = 90
		}),
		UIScale = createElement("UIScale", { Scale = sequence.iconScale })
	})
end

local function ShopProduct_FeaturedSquare(props)
	local product = props.product
	local rarityColor = props.rarityColor
	local sequence = props.sequence
	local v4 = v
	local kind = product.item and product.item.type or product.ItemType
	local v5

	if product.owned == true then
		v5 = kind == "skin" or kind == "emote" or kind == "sticker" or kind == "nametag"
	else
		v5 = false
	end

	local priceRows = props.priceRows or {
		{ icon = props.priceIcon, isRobux = props.isRobuxPrice, text = props.priceText }
	}

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 0,
		BackgroundColor3 = rarityColor,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.9, 0.9)
	}, {
		UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
			AspectRatio = v4.aspectRatio,
			AspectType = Enum.AspectType.FitWithinMaxSize,
			DominantAxis = Enum.DominantAxis.Width
		}),
		Base = createElement(ShopProduct_Base, { rarityColor = rarityColor, sequence = sequence }),
		LockedFadeFrame = props.locked and createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.4,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			ZIndex = 10
		}, {
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.05, 0) })
		}) or nil,
		ProductFlair = v5 and createElement(ProductFlair, {
			flairText = "Owned",
			theme = "Green",
			native = {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(-0.02, v4.priceLabelPosition.Y.Scale),
				Size = UDim2.fromScale(0.4, 0.4)
			},
			textPosition = UDim2.fromScale(0.45, 0.5)
		}),
		FlairDarkeningFrame = v5 and createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			ZIndex = 99
		}, {
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.05, 0) })
		}),
		ProductTitle = createElement(TextLabel, {
			Name = "ProductTitle",
			Size = UDim2.fromScale(1, 0.125),
			Position = UDim2.fromScale(0.5, 0.05),
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			Text = product.productName or "Product",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			FontWeight = "Bold",
			StrokeThickness = 0.125,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 9
		}, {}),
		SubLabelTitle = createElement(TextLabel, {
			Name = "SubLabelTitle",
			Size = UDim2.fromScale(1, 0.09),
			Position = UDim2.fromScale(0.5, 0.185),
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			Text = product.subText or "",
			TextColor3 = rarityColor,
			FontWeight = "Bold",
			StrokeThickness = 0.125,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 9
		}, {}),
		ImageFrame = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			ClipsDescendants = true,
			ZIndex = 8
		}, {
			Preview = createProductPreview(product, sequence)
		}),
		PriceBackgroundFrame = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 1.23),
			Size = UDim2.fromScale(1.475, 1.475),
			ScaleType = Enum.ScaleType.Fit,
			Image = "rbxassetid://91405171197410",
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			ImageTransparency = 1,
			BackgroundTransparency = 1,
			ZIndex = 5
		}),
		PriceFadeFrame = createElement("Frame", {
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
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.065, 0) })
		}),
		PriceContainer = not v5 and not props.locked and createElement("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = v4.priceLabelPosition,
			Size = v4.priceLabelSize,
			BackgroundTransparency = 1,
			ZIndex = 50
		}, createPriceRows(priceRows)),
		LockedContainer = props.locked and createElement(LockedProductContent, {
			message = props.lockedMessage,
			onRequirementClick = props.onUnlockRequirementClick,
			robuxPrice = props.lockedRobuxPrice
		})
	})
end

return memo(ShopProduct_FeaturedSquare)