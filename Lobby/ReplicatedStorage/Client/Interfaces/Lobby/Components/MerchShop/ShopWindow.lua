local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks
local Components = ReplicatedStorage.Client.Interfaces.Components

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local IconButton = require(ReplicatedStorage.Client.Interfaces.Components.IconButton)
local ImageLabel = require(Components.ImageLabel)
local Loader = require(ReplicatedStorage.Client.Interfaces.Components.Loader)

local useScale = require(Hooks.useScale)

local Tween = ReactFlow.Tween
local useGroupAnimation = ReactFlow.useGroupAnimation
local useAnimation = ReactFlow.useAnimation

local createElement = React.createElement
local useState = React.useState
local memo = React.memo

local v = memo(function(props)
	return createElement("Frame", {
		AnchorPoint = props.anchorPoint or Vector2.new(0.5, 0),
		Position = props.position or UDim2.fromScale(0.5, 0),
		Size = props.size or UDim2.fromScale(1.015, 0.10717),
		BackgroundTransparency = 1,
		ZIndex = props.zIndex or 4,
		Visible = props.visible
	}, {
		icon = createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = typeof(props.icon) == "number" and `rbxassetid://{props.icon}` or props.icon,
			Position = UDim2.fromScale(0.0497276, 0.134729),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromScale(0.128402, 1.71716),
			ZIndex = 3
		}),
		title = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.ExtraBold,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(0.102945, 0.5),
			Size = UDim2.fromScale(0.322132, 0.705851),
			Text = props.text,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Left
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 3 })
		}),
		leave = createElement(IconButton, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			LayoutOrder = 6,
			Position = UDim2.fromScale(0.959651, 0.500866),
			Color = Color3.fromRGB(255, 60, 60),
			Size = UDim2.fromScale(0.7, 0.7),
			Clicked = props.onClose
		}, {
			aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
		}),
		dropShadow = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = "rbxassetid://9239716855",
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Slice,
			Size = UDim2.new(1, 14, 1, 14),
			SliceCenter = Rect.new(14, 14, 64, 24),
			ZIndex = -2
		}),
		background = createElement(
			"Frame",
			{
				BackgroundColor3 = Color3.fromRGB(56, 56, 56),
				Size = UDim2.fromScale(1, 1),
				ZIndex = -1
			},
			{
				uIStroke = createElement(
					"UIStroke",
					{ Color = Color3.new(1, 1, 1), Thickness = 2, Transparency = 0.4 },
					{
						uIGradient = createElement("UIGradient", {
							Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
								ColorSequenceKeypoint.new(0.466321, Color3.fromRGB(54, 54, 54)),
								ColorSequenceKeypoint.new(1, Color3.new())
							}),
							Rotation = 90
						})
					}
				),
				uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 10) }),
				uIGradient = createElement("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 130, 130))
					}),
					Rotation = 90
				})
			}
		)
	})
end)

local v2 = memo(function(p)
	local v2, v3 = useGroupAnimation({
		enable = useAnimation({
			transparency = Tween({ target = 0, info = TweenInfo.new(0.2) }),
			position = Tween({ target = UDim2.fromScale(0.5, 0.5), info = TweenInfo.new(0.2) })
		}),
		disable = useAnimation({
			transparency = Tween({ target = 1, info = TweenInfo.new(0.2) }),
			position = Tween({ target = UDim2.fromScale(0.5, 0.8), info = TweenInfo.new(0.2) })
		})
	}, { transparency = 1, position = UDim2.fromScale(0.5, 0.8) })

	v3(p.Visible and "enable" or "disable")

	return createElement(
		"Frame",
		{
			Size = UDim2.fromScale(0.6, 0.6),
			Position = v2.position,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1
		},
		{
			listLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 0),
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			frame = createElement(
				"Frame",
				{
					Size = UDim2.fromScale(0.5, 0.5),
					SizeConstraint = Enum.SizeConstraint.RelativeYY,
					BackgroundTransparency = 1
				},
				{
					image = createElement(ImageLabel, {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromScale(1, 1),
						SizeConstraint = Enum.SizeConstraint.RelativeYY,
						BackgroundTransparency = 1,
						ImageTransparency = v2.transparency,
						ScaleType = Enum.ScaleType.Fit,
						Image = "rbxassetid://104789469370491",
						ZIndex = 1,
						LayoutOrder = 0
					})
				},
				{
					padding = createElement("UIPadding", { PaddingBottom = UDim.new(0.1, 0) })
				}
			),
			title = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Normal
				),
				Size = UDim2.fromScale(0.7, 0.09),
				Text = "Uh oh...",
				TextTransparency = v2.transparency,
				TextColor3 = Color3.fromRGB(165, 165, 165),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 1,
				LayoutOrder = 1
			}),
			subTitle = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Medium,
					Enum.FontStyle.Normal
				),
				Size = UDim2.fromScale(0.7, 0.09),
				Text = "what happened to all the items?",
				TextTransparency = v2.transparency,
				TextColor3 = Color3.fromRGB(165, 165, 165),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 1,
				LayoutOrder = 2
			})
		}
	)
end)

return (memo(function(props)
	local state, setState = useState(Vector2.zero)
	local v3 = useScale(1, nil, true)

	local loading = props.loading == true
	local v4 = props.children and next(props.children) ~= nil

	local v5 = {
		AnchorPoint = props.anchorPoint or Vector2.new(0.5, 0.5),
		Position = props.position or UDim2.fromScale(0.5, 0.5),
		Size = props.size or UDim2.fromScale(0.762025, 0.773931),
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = 0.2,
		BorderColor3 = Color3.new(),
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder,
		ZIndex = props.zIndex or 1,
		Visible = props.visible
	}
	local v6 = {
		aspectRatio = createElement("UIAspectRatioConstraint", {
			AspectRatio = props.aspectRatio or 1.5
		}),
		sizeConstraint = createElement("UISizeConstraint", { MaxSize = Vector2.new(1e999, 700) }),
		header = createElement(v, {
			text = props.header,
			onClose = props.onClose,
			icon = props.icon
		}),
		corner = createElement("UICorner", {
			CornerRadius = props.cornerRadius or UDim.new(0.02, 0)
		}),
		empty = 0,
		loader = 0,
		scrollingFrame = 0
	}
	local empty

	if not (v4 or loading) then
		empty = createElement(v2, { Visible = true })
	end

	v6.empty = empty
	local loader

	if loading then
		loader = createElement(Loader, {
			Size = UDim2.fromScale(0.2, 0.2),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Visible = true
		})
	end

	v6.loader = loader

	v6.scrollingFrame = createElement("ScrollingFrame", {
		Active = true,
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		BottomImage = "",
		Position = UDim2.fromScale(0.5, 0.10717),
		Size = UDim2.fromScale(1, 0.89283),
		BorderSizePixel = 0,
		TopImage = "",
		CanvasSize = UDim2.new(0, 0, 0, state.Y + 50 * v3),
		Visible = not loading
	}, {
		listLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			HorizontalFlex = Enum.UIFlexAlignment.SpaceAround,
			Padding = UDim.new(0, 20 * v3),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Wraps = true,
			[React.Change.AbsoluteContentSize] = function(p)
				setState(p.AbsoluteContentSize)
			end
		}),
		padding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 16),
			PaddingLeft = UDim.new(0, 16),
			PaddingRight = UDim.new(0, 16),
			PaddingTop = UDim.new(0, 30 * v3)
		})
	}, props.children)
	return createElement("Frame", v5, v6)
end))