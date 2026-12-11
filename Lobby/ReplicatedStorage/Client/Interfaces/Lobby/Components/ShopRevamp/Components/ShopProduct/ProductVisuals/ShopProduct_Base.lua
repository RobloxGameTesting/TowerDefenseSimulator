local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)

local createElement = React.createElement

local function transformValue(p: number, p2: number, p3: number, p4: number, p5: number)
	return p4 + (p - p2) * (p5 - p4) / (p3 - p2)
end

local function adjustColor(rarityColor: Color3, value: number)
	local v = (math.clamp)(value, -1, 1)

	if v >= 0 then
		return rarityColor:Lerp(Color3.new(1, 1, 1), v)
	end

	return rarityColor:Lerp(Color3.new(0, 0, 0), -v)
end

local function ShopProduct_Base(props)
	local rarityColor = props.rarityColor
	local sequence = props.sequence
	local uiCornerRadius = props.UICornerRadius

	local fragment = React.Fragment
	local children = {
		UICorner = createElement("UICorner", {
			CornerRadius = uiCornerRadius or UDim.new(0.05, 0)
		}),
		UIScale = createElement("UIScale", { Scale = sequence.buttonScale }),
		ContentGradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(1, adjustColor(rarityColor, -0.25))
			}),
			Rotation = -90
		}),
		UIShadow = createElement("UIShadow", {
			BlurRadius = UDim.new(0.05, 0),
			Offset = UDim2.fromOffset(0, 5),
			Spread = UDim2.fromOffset(4, 4),
			Transparency = 0.5
		}),
		InnerShadowImage = 0,
		ShineImage = 0,
		BackgroundShine = 0,
		BottomFadeFrame = 0,
		InnerGlowImage = 0,
		ProductStrokeFrame = 0,
		SelectedStrokeFrame = 0
	}
	local innerShadowImage

	if not props.hideInnerShadow then
		innerShadowImage = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			Image = "rbxassetid://88103380194506",
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			ImageTransparency = 0,
			ScaleType = Enum.ScaleType.Stretch,
			ZIndex = -2
		}, {
			UICorner = createElement("UICorner", {
				CornerRadius = uiCornerRadius or UDim.new(0.05, 0)
			})
		}) or nil
	end

	children.InnerShadowImage = innerShadowImage

	children.ShineImage = createElement("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		Image = "rbxassetid://70784928442253",
		ImageColor3 = adjustColor(rarityColor, 0.25),
		ImageTransparency = 0,
		Visible = true,
		ScaleType = Enum.ScaleType.Stretch,
		ZIndex = 10
	}, {
		UIGradient = createElement("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.4),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(1, 0.4)
			}),
			Rotation = 45
		}),
		UICorner = createElement("UICorner", {
			CornerRadius = uiCornerRadius or UDim.new(0.05, 0)
		})
	})

	children.BackgroundShine = createElement("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		Image = "rbxassetid://84257058893696",
		ImageColor3 = adjustColor(props.rarityColor, 0.5),
		ImageTransparency = 0.85,
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 0
	}, {
		UIGradient = createElement("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.5, 0.95),
				NumberSequenceKeypoint.new(1, 0)
			}),
			Rotation = 0
		}),
		UICorner = createElement("UICorner", {
			CornerRadius = uiCornerRadius or UDim.new(0.05, 0)
		})
	})

	children.BottomFadeFrame = createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromScale(1, 0.5),
		BorderSizePixel = 0,
		BackgroundTransparency = 0.8,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		Position = UDim2.fromScale(0.5, 0),
		ZIndex = 0
	}, {
		UIGradient = createElement("UIGradient", {
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }),
			Rotation = 90
		}),
		UICorner = createElement("UICorner", {
			CornerRadius = uiCornerRadius or UDim.new(0.065, 0)
		})
	})

	children.InnerGlowImage = createElement("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1.01),
		Image = "rbxassetid://88103380194506",
		ImageColor3 = Color3.fromRGB(255, 255, 255),
		ImageTransparency = sequence.outlineTransparency:map(function(p: number)
			return (p - 0) * 0.30000000000000004 / 1 + 0.7
		end),
		ScaleType = Enum.ScaleType.Stretch,
		Visible = true,
		ZIndex = 2
	}, {
		UICorner = createElement("UICorner", {
			CornerRadius = uiCornerRadius or UDim.new(0.065, 0)
		})
	})

	children.ProductStrokeFrame = createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 6
	}, {
		UIStroke = createElement("UIStroke", {
			Color = adjustColor(rarityColor, 0.25),
			Transparency = sequence.borderTransparency,
			Thickness = 2,
			StrokeSizingMode = Enum.StrokeSizingMode.FixedSize
		}),
		UICorner = createElement("UICorner", {
			CornerRadius = uiCornerRadius or UDim.new(0.05, 0)
		})
	})

	children.SelectedStrokeFrame = createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 7
	}, {
		UIStroke = createElement("UIStroke", {
			Color = Color3.fromRGB(255, 255, 255),
			Transparency = sequence.outlineTransparency,
			Thickness = 3,
			StrokeSizingMode = Enum.StrokeSizingMode.FixedSize
		}),
		UICorner = createElement("UICorner", {
			CornerRadius = uiCornerRadius or UDim.new(0.05, 0)
		})
	})
	return createElement(fragment, nil, children)
end

return React.memo(ShopProduct_Base)