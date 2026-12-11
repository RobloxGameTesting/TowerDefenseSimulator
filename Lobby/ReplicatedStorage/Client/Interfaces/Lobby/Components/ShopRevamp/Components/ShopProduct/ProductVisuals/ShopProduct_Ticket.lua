local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage.Packages
local Shared = ReplicatedStorage.Shared
local Client = ReplicatedStorage.Client
local Modules = Shared.Modules
local Interfaces = Client.Interfaces

require(Modules.Enum)
local React = require(Packages.React)

local BattlepassItem = require(Interfaces.Lobby.Components.Battlepass.BattlepassItem)
local Button = require(Interfaces.Universal.Components.Inventory.Button)
local TextLabel = require(Client.Interfaces.Components.TextLabel)

local createElement = React.createElement
local ShopProduct_Base = require(script.Parent.ShopProduct_Base)
local memo = React.memo

local v = {
	aspectRatio = 2,
	productLabelSize = UDim2.fromScale(0.75, 0.15),
	productLabelPosition = UDim2.fromScale(0.05, 0.075),
	subLabelSize = UDim2.fromScale(0.75, 0.125),
	subLabelPosition = UDim2.fromScale(0.05, 0.25),
	priceLabelSize = UDim2.fromScale(1, 0.25),
	priceLabelPosition = UDim2.fromScale(0.05, 0.925),
	ownedLabelSize = UDim2.fromScale(0.9, 0.3),
	ownedLabelPosition = UDim2.fromScale(0.5, 0.6)
}

local v2 = {
	Size = UDim2.fromScale(0.7, 0.9),
	Position = UDim2.fromScale(0.5, 0.45),
	AnchorPoint = Vector2.new(0.5, 0.5)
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
	local v3 = {
		Size = props.iconSize or v2.Size,
		Position = props.iconPosition or v2.Position,
		AnchorPoint = v2.AnchorPoint
	}

	if item then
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

	return createElement("ImageLabel", {
		AnchorPoint = v3.AnchorPoint,
		BackgroundTransparency = 1,
		Position = v3.Position,
		Size = v3.Size,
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

local function ShopProduct_Ticket(props)
	local product = props.product
	local sequence = props.sequence
	local v3 = v
	v3.aspectRatio = product.aspectRatio or v3.aspectRatio

	local v4 = {
		["Spin Tickets"] = Color3.fromRGB(255, 251, 0),
		["Timescale Tickets"] = Color3.fromRGB(0, 255, 55),
		["Revive Tickets"] = Color3.fromRGB(0, 217, 255)
	}

	local v5 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 0,
		BackgroundColor3 = v4[product.productName] or Color3.fromRGB(75, 75, 75),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.9, 0.9)
	}
	local v6 = {
		UIGradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(175, 175, 175))
			})
		}),
		UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
			AspectRatio = v3.aspectRatio,
			AspectType = Enum.AspectType.FitWithinMaxSize,
			DominantAxis = Enum.DominantAxis.Width
		}),
		BackgroundShine = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			Image = "rbxassetid://84257058893696",
			ImageColor3 = v4[product.productName] or Color3.fromRGB(75, 75, 75),
			ImageTransparency = 0.85,
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = 4
		}, {
			UIGradient = createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(0.51, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Rotation = 0
			})
		}),
		Base = createElement(ShopProduct_Base, {
			rarityColor = v4[product.productName] or Color3.fromRGB(75, 75, 75),
			sequence = sequence,
			hideInnerShadow = true
		}),
		ProductTitle = createElement(TextLabel, {
			Name = "ProductTitle",
			Size = v3.productLabelSize,
			Position = v3.productLabelPosition,
			AnchorPoint = Vector2.new(0, 0),
			BackgroundTransparency = 1,
			Text = product.productName or "Product",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			FontWeight = "Bold",
			StrokeThickness = 0.125,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 9
		}, {}),
		SubLabelTitle = createElement(TextLabel, {
			Name = "SubLabelTitle",
			Size = v3.subLabelSize,
			Position = v3.subLabelPosition,
			AnchorPoint = Vector2.new(0, 0),
			BackgroundTransparency = 1,
			Text = product.subText or "",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextTransparency = 0.25,
			FontWeight = "Bold",
			StrokeThickness = 0.125,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 9
		}, {}),
		ImageFrame = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.65, 0.61),
			Size = UDim2.fromScale(1, 1),
			ClipsDescendants = true,
			ZIndex = 8
		}, {
			Preview = createProductPreview(product, sequence)
		}),
		PreviewButton = product.showSpinTicketPreview and product.onSpinTicketPreview and createElement(Button, {
			anchorPoint = Vector2.new(1, 1),
			color = Color3.fromRGB(0, 170, 255),
			dontScale = true,
			dontUseRatio = true,
			onClick = product.onSpinTicketPreview,
			position = UDim2.fromScale(0.95, 0.93),
			size = UDim2.fromScale(0.3, 0.2),
			text = "Preview",
			textSize = 16,
			zIndex = 10
		}) or nil,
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

	local v7 = {
		AnchorPoint = Vector2.new(0, 1),
		Position = v3.priceLabelPosition,
		Size = v3.priceLabelSize,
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
			UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 1 }),
			UIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(0, 0, 0),
				Thickness = 0.08,
				Transparency = 0,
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
			UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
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
	v6.PriceContainer = createElement("Frame", v7, v8)
	return createElement("Frame", v5, v6)
end

return memo(ShopProduct_Ticket)