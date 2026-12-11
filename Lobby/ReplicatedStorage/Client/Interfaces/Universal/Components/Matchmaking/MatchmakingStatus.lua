local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local createElement = React.createElement
local useEffect = React.useEffect
local useTween = ReactFlow.useTween

local color = Color3.fromRGB(12, 215, 70)

local function getText(value: string?) -- 2 equivalent calls inferred from this helper
	return value or ""
end

local function MatchmakingStatus(props)
	local completed = props.completed == true
	local canClose = props.canClose ~= false

	local scale, v = useTween({
		info = TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		start = completed and 1.1 or 1,
		target = completed and 1.1 or 1
	})

	useEffect(function()
		v({
			target = completed and 1.1 or 1
		})
	end, { completed })

	local v2 = {
		Name = "MatchStatus",
		AnchorPoint = props.anchorPoint or Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = props.position or UDim2.new(0.5, 0, 0, 20),
		Size = props.size or UDim2.new(0, 450, 0, 90),
		SizeConstraint = Enum.SizeConstraint.RelativeXX,
		Visible = props.visible ~= false,
		ZIndex = 1
	}

	local children = {
		UIScale = createElement("UIScale", { Name = "UIScale", Scale = scale }),
		Background = createElement("ImageLabel", {
			Name = "Background",
			BackgroundColor3 = Color3.fromRGB(99, 99, 99),
			BackgroundTransparency = 1,
			ImageColor3 = Color3.fromRGB(255, 255, 255),
			ImageTransparency = 0.5,
			Position = UDim2.new(0, 4, 0, 4),
			ScaleType = Enum.ScaleType.Crop,
			Size = UDim2.new(1, -8, 1, -8),
			ZIndex = 2
		}, {
			Frame = createElement(
				"Frame",
				{
					Name = "Frame",
					BackgroundColor3 = Color3.new(),
					BackgroundTransparency = 0.4,
					Size = UDim2.fromScale(1, 1)
				},
				{
					UIStroke = createElement("UIStroke", {
						Name = "UIStroke",
						Thickness = 3,
						Transparency = 0.4
					}),
					UICorner = createElement("UICorner", {
						Name = "UICorner",
						CornerRadius = UDim.new(0, 8)
					})
				}
			),
			UICorner = createElement("UICorner", {
				Name = "UICorner",
				CornerRadius = UDim.new(0, 8)
			})
		}),
		Content = 0,
		DropShadow = 0,
		Children = 0
	}

	local v3 = {
		Name = "Content",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 3
	}

	local v4 = {
		Icon = createElement("ImageLabel", {
			Name = "Icon",
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Image = props.icon or "",
			Position = UDim2.fromScale(0.03, 0.5),
			Size = UDim2.fromScale(0.7, 0.7),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			ZIndex = 2
		}),
		Overlay = 0
	}
	local backgroundColor

	if completed then
		backgroundColor = color
	else
		backgroundColor = Color3.new()
	end

	v4.Overlay = createElement("Frame", {
		Name = "Overlay",
		BackgroundColor3 = backgroundColor,
		BackgroundTransparency = completed and 0.8 or 1,
		Size = UDim2.fromScale(1, 1)
	}, {
		Time = createElement("TextLabel", {
			Name = "Time",
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Font = Enum.Font.Code,
			LayoutOrder = 1,
			Position = props.titlePosition or UDim2.fromScale(0.2, 0.62),
			Size = UDim2.fromScale(1, 0.4),
			Text = getText(props.text), -- inferred equivalent call
			TextColor3 = props.titleColor or color,
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left
		}, {
			UIStroke = createElement("UIStroke", {
				Name = "UIStroke",
				Thickness = 2,
				Transparency = 0.6
			})
		}),
		Title = createElement("TextLabel", {
			Name = "Title",
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Font = Enum.Font.SourceSansBold,
			LayoutOrder = 1,
			Position = UDim2.fromScale(0.2, 0.08),
			Size = UDim2.fromScale(1, 0.4),
			Text = getText(props.title), -- inferred equivalent call
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 28,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left
		}, {
			UIStroke = createElement("UIStroke", {
				Name = "UIStroke",
				Thickness = 2,
				Transparency = 0.6
			})
		}),
		Close = createElement("TextButton", {
			Name = "Close",
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(252, 72, 24),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.87, 0.5),
			Size = UDim2.fromScale(0.09, 0.09),
			SizeConstraint = Enum.SizeConstraint.RelativeXX,
			Text = "",
			Visible = not completed and canClose,
			[React.Event.Activated] = props.onClose
		}, {
			ImageLabel = createElement("ImageLabel", {
				Name = "ImageLabel",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Image = props.closeIcon or "rbxassetid://6031094678",
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.8, 0.8),
				SizeConstraint = Enum.SizeConstraint.RelativeXX
			})
		}),
		UICorner = createElement("UICorner", { Name = "UICorner", CornerRadius = UDim.new(0, 12) })
	})
	children.Content = createElement("Frame", v3, v4)

	children.DropShadow = createElement("ImageLabel", {
		Name = "DropShadow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Image = "rbxassetid://9239716855",
		ImageTransparency = 0.2,
		Position = UDim2.fromScale(0.5, 0.5),
		ScaleType = Enum.ScaleType.Slice,
		Size = UDim2.new(1, 7, 1, 7),
		SliceCenter = Rect.new(14, 14, 64, 24),
		ZIndex = -1
	})

	children.Children = createElement(React.Fragment, {}, props.children)
	return createElement("Frame", v2, children)
end

return MatchmakingStatus