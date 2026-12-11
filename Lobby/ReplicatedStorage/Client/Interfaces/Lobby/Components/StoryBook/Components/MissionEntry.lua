local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local NewMaps = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.NewMaps)

local createElement = React.createElement

local numberSequence = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.3508, 0.3944),
	NumberSequenceKeypoint.new(0.6011, 0.0111),
	NumberSequenceKeypoint.new(1, 0)
})

return function(props)
	local selected = props.selected
	local locked = props.locked
	local color

	if selected then
		color = Color3.fromRGB(255, 255, 255)
	else
		color = Color3.fromRGB(157, 157, 157)
	end

	local v = props.map and NewMaps(props.map)
	local image = not (v and v.ImageID) and "rbxassetid://138924286251630" or `rbxassetid://{v.ImageID}`

	local v2 = {
		BackgroundColor3 = Color3.fromRGB(36, 35, 32),
		BorderSizePixel = 0,
		Size = UDim2.fromScale(0.985, 0.142),
		LayoutOrder = props.layoutOrder,
		AutoButtonColor = not locked,
		Active = not locked,
		Selectable = not locked,
		[React.Event.Activated] = function()
			if locked then
				return
			end

			if props.onActivate then
				props.onActivate()
			end
		end
	}
	local v3 = {
		Preview = createElement("ImageLabel", {
			BackgroundColor3 = Color3.fromRGB(80, 80, 80),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.299, 0),
			Size = UDim2.fromScale(0.7, 1),
			ZIndex = 0,
			Image = image,
			ScaleType = Enum.ScaleType.Crop
		}, {
			UIGradient = createElement("UIGradient", { Transparency = numberSequence }),
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.123, 0) })
		}),
		MissionName = createElement("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.702, 0.371),
			Size = UDim2.fromScale(0.693, 0.411),
			FontFace = Font.fromName("Montserrat", Enum.FontWeight.Bold),
			Text = props.title,
			TextColor3 = color,
			TextScaled = true,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Right
		}, {
			UIStroke = createElement("UIStroke", { Thickness = 2 }),
			UITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 27 })
		}),
		SubLabel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.502, 0.676),
			Size = UDim2.fromScale(0.44, 0.411),
			FontFace = Font.fromName("Montserrat", Enum.FontWeight.Bold),
			Text = props.subtitle,
			TextColor3 = color,
			TextScaled = true,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Right
		}, {
			UIStroke = createElement("UIStroke", { Thickness = 2 }),
			UITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 27 })
		}),
		UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.159, 0) }),
		OuterStroke = createElement("UIStroke", {
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = 0.03,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			Enabled = selected == true
		}),
		UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 3.24 }),
		InnerStroke = createElement("UIStroke", {
			Color = Color3.fromRGB(109, 109, 109),
			Thickness = 0.05,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		}),
		Darken = 0
	}
	local darken

	if not selected then
		local v4 = {
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = locked and 0.5 or 0.8,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ZIndex = locked and 2 or 1
		}

		local v5 = {
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.123, 0) }),
			Lock = 0
		}
		local lock

		if locked then
			lock = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.261, 0.845),
				Image = "rbxassetid://137052204118126",
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 2
			})
		end

		v5.Lock = lock
		darken = createElement("Frame", v4, v5)
	end

	v3.Darken = darken
	return createElement("ImageButton", v2, v3)
end