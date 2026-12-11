local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ActionButton = require(ReplicatedStorage.Client.Interfaces.Components.ActionButton)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local useProductInfo = require(ReplicatedStorage.Client.Interfaces.Hooks.useProductInfo)

local createElement = React.createElement
local Event = React.Event

local currencyGlyph = utf8.char(57346)

local function LargeUpsell(props)
	local disabled, v = useProductInfo(Enum.InfoType.Product, props.ProductId)
	local v2 = not v and 0 or v.PriceInRobux
	local originalPrice = props.OriginalPrice
	local v3 = not disabled

	if v3 then
		if originalPrice == nil or not (originalPrice > 0) then
			v3 = false
		else
			v3 = v2 < originalPrice
		end
	end

	local v4 = not (v3 and originalPrice) and 0 or math.round(v2 / originalPrice * 100)

	local onActivatedsByActivated = {
		Active = true,
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(36, 36, 36),
		BorderSizePixel = 0,
		ClipsDescendants = false,
		Image = "",
		Selectable = true,
		Size = UDim2.fromScale(1, 1),
		Visible = props.Visible,
		ZIndex = 1,
		[Event.Activated] = props.OnActivated
	}
	local children = {
		BackgroundGradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(58, 58, 58)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 22, 22))
			}),
			Rotation = 90
		}),
		BackgroundStroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(255, 255, 255),
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			Thickness = 0.012,
			Transparency = 0.55
		}),
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
		DropShadow = createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = "rbxassetid://9239716855",
			ImageTransparency = 0.2,
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Slice,
			Size = UDim2.new(1, 14, 1, 14),
			SliceCenter = Rect.new(14, 14, 64, 24),
			ZIndex = 0
		}),
		Artwork = 0,
		OfferPanel = 0
	}

	local v5 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(18, 18, 18),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Image = props.Artwork,
		Position = UDim2.fromScale(0.315, 0.5),
		ScaleType = Enum.ScaleType.Crop,
		Size = UDim2.fromScale(0.55, 0.84),
		ZIndex = 2
	}
	local foregroundArtwork

	if props.ForegroundArtwork then
		foregroundArtwork = createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = props.ForegroundArtwork,
			Position = UDim2.fromScale(0.4, 0.55),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromScale(0.8, 1),
			ZIndex = 3
		}, {
			Gradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.5),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(1, 0.5)
				}),
				Rotation = 90
			})
		})
	end

	children.Artwork = createElement(ImageLabel, v5, {
		ForegroundArtwork = foregroundArtwork,
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
		Stroke = createElement("UIStroke", {
			Color = Color3.fromRGB(255, 255, 255),
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			Thickness = 0.012,
			Transparency = 0.7
		}),
		ArtworkGradient = createElement("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.1),
				NumberSequenceKeypoint.new(0.7, 0.1),
				NumberSequenceKeypoint.new(1, 0.55)
			}),
			Rotation = 90
		})
	})

	local v6 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(24, 24, 24),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.79, 0.5),
		Size = UDim2.fromScale(0.34, 0.84),
		ZIndex = 3
	}

	local v7 = {
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
		Gradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(46, 46, 46)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 18, 18))
			}),
			Rotation = 90
		}),
		Stroke = createElement("UIStroke", {
			Color = Color3.fromRGB(255, 255, 255),
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			Thickness = 0.02,
			Transparency = 0.72
		}),
		Eyebrow = createElement(TextLabel, {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			FontWeight = "Bold",
			Position = UDim2.fromScale(0.5, 0.045),
			Size = UDim2.fromScale(0.82, 0.07),
			Text = "LIMITED-TIME OFFER",
			TextColor3 = Color3.fromRGB(255, 190, 94),
			TextScaled = true,
			ZIndex = 4
		}),
		Title = createElement(TextLabel, {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			FontWeight = "Black",
			Position = UDim2.fromScale(0.5, 0.12),
			Size = UDim2.fromScale(0.86, 0.17),
			Text = props.Title,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			StrokeColor = Color3.fromRGB(0, 0, 0),
			StrokeThickness = 2,
			StrokeTransparency = 0.2,
			TextWrapped = true,
			ZIndex = 4
		}),
		Divider = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.8,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.3),
			Size = UDim2.fromScale(0.82, 0.008),
			ZIndex = 4
		}),
		Timer = 0,
		Discount = 0,
		OriginalPrice = 0,
		Purchase = 0
	}
	local timer

	if props.Duration then
		timer = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(13, 13, 13),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.345),
			Size = UDim2.fromScale(0.82, 0.15),
			ZIndex = 4
		}, {
			Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
			Stroke = createElement("UIStroke", {
				Color = Color3.fromRGB(255, 255, 255),
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				Thickness = 0.025,
				Transparency = 0.82
			}),
			Caption = createElement(TextLabel, {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				FontWeight = "Bold",
				Position = UDim2.fromScale(0.06, 0.5),
				Size = UDim2.fromScale(0.5, 0.45),
				Text = "ENDS IN",
				TextColor3 = Color3.fromRGB(170, 170, 170),
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 5
			}),
			Duration = createElement(TextLabel, {
				AnchorPoint = Vector2.new(1, 0.5),
				BackgroundTransparency = 1,
				FontWeight = "Black",
				Position = UDim2.fromScale(0.94, 0.5),
				Size = UDim2.fromScale(0.45, 0.5),
				Text = props.Duration,
				TextColor3 = Color3.fromRGB(255, 190, 94),
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 5
			})
		})
	end

	v7.Timer = timer
	local discount

	if v3 then
		discount = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 176, 157),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.535),
			Size = UDim2.fromScale(0.82, 0.13),
			ZIndex = 4
		}, {
			Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
			Gradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 159, 48)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 52, 62))
				}),
				Rotation = 90
			}),
			Label = createElement(TextLabel, {
				BackgroundTransparency = 1,
				FontWeight = "Black",
				Size = UDim2.fromScale(1, 1),
				StrokeColor = Color3.fromRGB(91, 24, 10),
				StrokeThickness = 2,
				StrokeTransparency = 0.15,
				Text = `{v4}% OFF`,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				ZIndex = 5
			}, {
				Padding = createElement("UIPadding", {
					PaddingBottom = UDim.new(0.12, 0),
					PaddingLeft = UDim.new(0.08, 0),
					PaddingRight = UDim.new(0.08, 0),
					PaddingTop = UDim.new(0.12, 0)
				})
			})
		})
	end

	v7.Discount = discount
	local originalPrice2

	if v3 and originalPrice then
		originalPrice2 = createElement(TextLabel, {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			FontWeight = "Bold",
			Position = UDim2.fromScale(0.5, 0.68),
			Size = UDim2.fromScale(0.66, 0.08),
			Text = `WAS {currencyGlyph} {originalPrice}`,
			TextColor3 = Color3.fromRGB(178, 178, 178),
			TextScaled = true,
			ZIndex = 4
		}, {
			Strike = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 68, 68),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.5),
				Rotation = -5,
				Size = UDim2.fromScale(0.9, 0.07),
				ZIndex = 5
			})
		})
	end

	v7.OriginalPrice = originalPrice2

	v7.Purchase = createElement(ActionButton, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		CurrencyGlyph = currencyGlyph,
		Disabled = disabled,
		Label = disabled and "..." or tostring(v2),
		Position = UDim2.fromScale(0.5, 0.865),
		ReducedMotion = true,
		ShowCurrency = true,
		Size = UDim2.fromScale(0.82, 0.15),
		TextSize = 35,
		Variant = "purchase",
		ZIndex = 4,
		OnActivated = props.OnActivated
	})
	children.OfferPanel = createElement("Frame", v6, v7)
	return createElement("ImageButton", onActivatedsByActivated, children)
end

return LargeUpsell