local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage.Packages
local Client = ReplicatedStorage.Client
local Interfaces = Client.Interfaces
local Components = Interfaces.Universal.Components

local React = require(Packages.React)

local BattlepassItem = require(Interfaces.Lobby.Components.Battlepass.BattlepassItem)
local ProductFlair = require(script.Parent.Parent.Parent.ProductFlair)
local TextLabel = require(Client.Interfaces.Components.TextLabel)
local TextMarquee = require(Components.TextMarquee)

local createElement = React.createElement
local ShopProduct_Base = require(script.Parent.ShopProduct_Base)
local memo = React.memo

local v = {
	aspectRatio = 1,
	productLabelSize = UDim2.fromScale(0.75, 0.11),
	productLabelPosition = UDim2.fromScale(0.5, 0.035),
	subLabelSize = UDim2.fromScale(0.75, 0.085),
	subLabelPosition = UDim2.fromScale(0.5, 0.15),
	priceLabelSize = UDim2.fromScale(1, 0.225),
	priceLabelPosition = UDim2.fromScale(0.05, 0.96),
	ownedLabelSize = UDim2.fromScale(0.9, 0.3),
	ownedLabelPosition = UDim2.fromScale(0.5, 0.6)
}

local v2 = {
	Size = UDim2.fromScale(1, 1),
	Position = UDim2.fromScale(0.5, 0.52),
	AnchorPoint = Vector2.new(0.5, 0.5)
}

local v3 = {
	Size = UDim2.fromScale(0.72, 0.72),
	Position = UDim2.fromScale(0.5, 0.56),
	AnchorPoint = Vector2.new(0.5, 0.5)
}

local rbxassetfontsfamiliesGothamSSmjson = Font.new(
	"rbxasset://fonts/families/GothamSSm.json",
	Enum.FontWeight.Bold,
	Enum.FontStyle.Normal
)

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

	local v5 = if v4 == "sticker" then v3 else v2

	if item then
		local previewName = getPreviewName(item) -- inferred equivalent call
		return createElement(BattlepassItem, {
			Size = v5.Size,
			Position = v5.Position,
			AnchorPoint = v5.AnchorPoint,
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
		AnchorPoint = v5.AnchorPoint,
		BackgroundTransparency = 1,
		Position = v5.Position,
		Size = v5.Size,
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

local function ShopProduct_Square(props)
	local product = props.product
	local rarityColor = props.rarityColor
	local sequence = props.sequence
	local kind = product.item and product.item.type or product.ItemType
	local v4

	if product.owned == true then
		v4 = kind == "sticker" or kind == "nametag"
	else
		v4 = false
	end

	local v5 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 0,
		BackgroundColor3 = rarityColor,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.9, 0.9)
	}
	local v6 = {
		UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
			AspectRatio = v.aspectRatio,
			AspectType = Enum.AspectType.FitWithinMaxSize,
			DominantAxis = Enum.DominantAxis.Width
		}),
		Base = createElement(ShopProduct_Base, { rarityColor = rarityColor, sequence = sequence }),
		ProductFlair = v4 and createElement(ProductFlair, {
			flairText = "Owned",
			theme = "Green",
			native = {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(-0.02, v.priceLabelPosition.Y.Scale),
				Size = UDim2.fromScale(0.4, 0.4)
			},
			textPosition = UDim2.fromScale(0.45, 0.5)
		}),
		FlairDarkeningFrame = v4 and createElement("Frame", {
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
		ProductTitle = createElement(TextMarquee, {
			Name = "ProductTitle",
			Size = v.productLabelSize,
			Position = v.productLabelPosition,
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			Text = product.productName or "Product",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			FontFace = rbxassetfontsfamiliesGothamSSmjson,
			TextScaled = true,
			alwaysMarquee = true,
			ZIndex = 9
		}, {
			UIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(0, 0, 0),
				Transparency = 0,
				Thickness = 0.125,
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
			})
		}),
		SubLabelTitle = createElement(TextLabel, {
			Name = "SubLabelTitle",
			Size = v.subLabelSize,
			Position = v.subLabelPosition,
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			Text = product.subText or "",
			TextColor3 = rarityColor,
			FontWeight = "Bold",
			StrokeThickness = 0.125,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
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
		PriceContainer = 0
	}

	local priceContainer = not v4

	if priceContainer then
		local v7 = {
			AnchorPoint = Vector2.new(0, 1),
			Position = v.priceLabelPosition,
			Size = v.priceLabelSize,
			BackgroundTransparency = 1,
			ZIndex = 9
		}

		local v8 = {
			ListLayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0.02, 0)
			}),
			RobuxIcon = props.isRobuxPrice and createElement("TextLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				Size = UDim2.fromScale(0.9, 0.9),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.05, 0.5),
				Text = utf8.char(57346),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				FontFace = Font.fromName("Montserrat", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
				LayoutOrder = 0
			}, {
				UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
					AspectRatio = 1
				}),
				UIStroke = createElement("UIStroke", {
					Color = Color3.fromRGB(0, 0, 0),
					Thickness = 0.08,
					Transparency = 0.6,
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
				})
			}) or nil,
			CurrencyIcon = 0,
			PriceTextLabel = 0
		}
		local currencyIcon

		if not props.isRobuxPrice then
			currencyIcon = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				Size = UDim2.fromScale(0.9, 0.9),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.05, 0.5),
				Image = props.priceIcon,
				ScaleType = Enum.ScaleType.Crop,
				LayoutOrder = 0
			}, {
				UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
					AspectRatio = 1
				})
			}) or nil
		end

		v8.CurrencyIcon = currencyIcon

		v8.PriceTextLabel = createElement(TextLabel, {
			Name = "PriceTextLabel",
			Size = UDim2.fromScale(0.8, 0.6),
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			Text = props.priceText,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			FontWeight = "Bold",
			StrokeThickness = 0.125,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 6,
			LayoutOrder = 1
		}, {})
		priceContainer = createElement("Frame", v7, v8)
	end

	v6.PriceContainer = priceContainer
	return createElement("Frame", v5, v6)
end

return memo(ShopProduct_Square)