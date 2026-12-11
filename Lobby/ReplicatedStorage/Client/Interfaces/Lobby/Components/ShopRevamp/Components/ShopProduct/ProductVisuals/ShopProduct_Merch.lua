local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Client = ReplicatedStorage.Client
local Modules = Shared.Modules
local Interfaces = Client.Interfaces

require(Modules.CommerceProductInfo)
local React = require(Shared.UI.React)

local ProductFlair = require(script.Parent.Parent.Parent.ProductFlair)
local ShopProduct_Base = require(script.Parent.ShopProduct_Base)
local TextLabel = require(Interfaces.Components.TextLabel)

local createElement = React.createElement
local memo = React.memo

local color = Color3.fromRGB(0, 0, 0)

local function getRewardText(rewards)
	if #rewards == 0 then
		return "No in-game reward listed"
	end

	local texts = {}

	for _, item in rewards do
		table.insert(texts, item.text)
	end

	return `{table.concat(texts, ", ")}`
end

local function ShopProduct_Merch(p)
	local merchProduct = p.product.merchProduct
	local reward = merchProduct.rewards[1]

	local v = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		BackgroundTransparency = 0.75,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.825, 1)
	}
	local children = {
		VisualBase = createElement(ShopProduct_Base, { rarityColor = color, sequence = p.sequence }),
		CommerceName = createElement(TextLabel, {
			FontWeight = "Bold",
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.05, 0.05),
			AnchorPoint = Vector2.new(0, 0),
			Size = UDim2.fromScale(1.5, 0.11),
			Text = merchProduct.name,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 15,
			StrokeThickness = 0.125,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		}),
		CommerceProductType = createElement(TextLabel, {
			FontWeight = "Bold",
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.055, 0.16),
			AnchorPoint = Vector2.new(0, 0),
			Size = UDim2.fromScale(1.5, 0.075),
			Text = merchProduct.productType,
			TextColor3 = Color3.fromRGB(200, 200, 200),
			TextScaled = true,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 15,
			StrokeThickness = 0.15,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		}),
		CommerceFrame = 0,
		CommerceProductPrice = 0
	}

	local v2 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.525),
		Size = UDim2.fromScale(0.9, 0.9),
		BackgroundTransparency = 1,
		LayoutOrder = 1
	}

	local v3 = {
		UIListLayout = createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			FillDirection = Enum.FillDirection.Horizontal
		}),
		CommerceProductImage = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Image = `rbxassetid://{merchProduct.icon}`,
			Position = reward and UDim2.fromScale(0.075, 0.5) or UDim2.fromScale(0.5, 0.5),
			AnchorPoint = reward and Vector2.new(0, 0.5) or Vector2.new(0.5, 0.5),
			ScaleType = Enum.ScaleType.Crop,
			Size = reward and UDim2.fromScale(0.24, 0.7) or UDim2.fromScale(0.375, 0.7)
		}, {
			UIGradient = createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.6, 0),
					NumberSequenceKeypoint.new(1, 0.5)
				}),
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
					ColorSequenceKeypoint.new(0.6, Color3.new(1, 1, 1)),
					ColorSequenceKeypoint.new(1, Color3.new(0, 0, 0))
				}),
				Rotation = -90
			}),
			UIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(255, 255, 255),
				Thickness = 0.025,
				Transparency = 0.75,
				BorderStrokePosition = Enum.BorderStrokePosition.Inner,
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
			}),
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.125, 0) }),
			UIShadow = createElement("UIShadow", {
				Color = Color3.fromRGB(0, 0, 0),
				Transparency = 0.75,
				BlurRadius = UDim.new(0.1, 0),
				Offset = UDim2.fromScale(0, 0.025)
			})
		}),
		AdditionSymbol = reward and createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromScale(0.175, 0.175),
			ZIndex = 11,
			ScaleType = Enum.ScaleType.Fit,
			Image = "rbxassetid://12072054746",
			LayoutOrder = 2
		}, {
			UIShadow = createElement("UIShadow", {
				Color = Color3.fromRGB(0, 0, 0),
				Transparency = 0.75,
				BlurRadius = UDim.new(1, 0),
				Offset = UDim2.fromScale(0, 0.025)
			})
		}) or nil,
		CommerceRewardImage = 0
	}
	local commerceRewardImage

	if reward then
		commerceRewardImage = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			ImageTransparency = 1,
			Position = UDim2.fromScale(0.95, 0.5),
			AnchorPoint = Vector2.new(1, 0.5),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromScale(0.36, 0.7),
			ZIndex = 11,
			LayoutOrder = 3
		}, {
			CommerceImage = createElement("ImageLabel", {
				BackgroundTransparency = 1,
				Image = `rbxassetid://{reward.icon}`,
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromScale(0.75, 0.9),
				ZIndex = 11
			}),
			ProductFlair = createElement(ProductFlair, {
				native = {
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.fromScale(1.01, 0.05),
					Size = UDim2.fromScale(0.4, 0.4)
				},
				textLabelSize = UDim2.fromScale(1, 0.8),
				flipped = true,
				flairText = reward.banner or "FREE SKIN",
				textPosition = UDim2.fromScale(0.8, 0.5)
			}),
			UIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(255, 255, 255),
				Thickness = 0.025,
				Transparency = 0.75,
				BorderStrokePosition = Enum.BorderStrokePosition.Inner,
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
			}),
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.125, 0) }),
			UIShadow = createElement("UIShadow", {
				Color = Color3.fromRGB(0, 0, 0),
				Transparency = 0.75,
				BlurRadius = UDim.new(0.1, 0),
				Offset = UDim2.fromScale(0, 0.025)
			}),
			CommerceRewardName = createElement(TextLabel, {
				FontWeight = "Bold",
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.75),
				AnchorPoint = Vector2.new(0.5, 0),
				Size = UDim2.fromScale(0.925, 0.2),
				Text = getRewardText(merchProduct.rewards),
				TextColor3 = Color3.new(0.901961, 0.901961, 0.901961),
				TextScaled = true,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 15,
				StrokeThickness = 0.1,
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
			})
		}) or nil
	end

	v3.CommerceRewardImage = commerceRewardImage
	children.CommerceFrame = createElement("Frame", v2, v3)

	children.CommerceProductPrice = createElement(TextLabel, {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0.05, 0.94),
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 0.13),
		ZIndex = 100,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		Text = merchProduct.price or "Price unavailable",
		TextXAlignment = Enum.TextXAlignment.Left,
		StrokeThickness = 0.125,
		StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
		FontWeight = "Bold"
	}, {
		UIGradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 251, 228)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 238, 139))
			}),
			Rotation = 90
		})
	})
	return createElement("Frame", v, children)
end

return memo(ShopProduct_Merch)