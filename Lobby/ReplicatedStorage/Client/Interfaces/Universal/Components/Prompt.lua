local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local Sift = require(ReplicatedStorage.Packages.Sift)

local Button = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Inventory.Button)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)

local useFontScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)
local useScreenSize = require(ReplicatedStorage.Client.Interfaces.Hooks.useScreenSize)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local createElement = React.createElement
local useEffect = React.useEffect
local useRef = React.useRef
local memo = React.memo

local useGroupAnimation = ReactFlow.useGroupAnimation
local useAnimation = ReactFlow.useAnimation
local Tween = ReactFlow.Tween
local Spring = ReactFlow.Spring

local v = memo(function(props)
	local v = useTransparencyModifier(props.transparency)

	local v2 = {
		Active = true,
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = v(0),
		Position = UDim2.new(0.5, 0, 1, -94),
		Selectable = true
	}

	local v3 = {
		corner = createElement("UICorner", { CornerRadius = UDim.new(0.102434, 0) }),
		listLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			ItemLineAlignment = Enum.ItemLineAlignment.Center,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		padding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 5),
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 15),
			PaddingTop = UDim.new(0, 5)
		}),
		value = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			LayoutOrder = 1,
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(0, 40),
			Text = props.value,
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 20,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTransparency = v(0)
		}, {
			gradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(184, 184, 184))
				}),
				Rotation = 90
			})
		}),
		gradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new()),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 15, 15))
			}),
			Rotation = 90,
			Transparency = v(NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.4),
				NumberSequenceKeypoint.new(1, 0.4)
			}))
		}),
		icon = 0
	}
	local icon

	if props.icon then
		icon = createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = typeof(props.icon) == "number" and `rbxassetid://{props.icon}` or props.icon,
			ImageTransparency = v(0),
			Position = UDim2.new(0, 16, 0.5, 0),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(35, 35),
			SizeConstraint = Enum.SizeConstraint.RelativeYY
		}, {
			aspectRatio = createElement("UIAspectRatioConstraint")
		}) or nil
	end

	v3.icon = icon
	return createElement("Frame", v2, v3)
end)

local v2 = memo(function(props)
	local v2 = {
		Size = props.wrapperSize or UDim2.fromScale(1, 1),
		LayoutOrder = props.layoutOrder,
		BackgroundTransparency = 1
	}
	local aspectRatio

	if props.wrapperAspectRatio then
		aspectRatio = createElement("UIAspectRatioConstraint", {
			AspectRatio = props.wrapperAspectRatio
		}) or nil
	end

	return createElement("Frame", v2, {
		aspectRatio = aspectRatio,
		btn = createElement(Button, Sift.Dictionary.join({}, props, {
			position = UDim2.fromScale(0.5, 0.5),
			anchorPoint = Vector2.new(0.5, 0.5),
			size = UDim2.fromScale(1, 1),
			textSize = props.textSize,
			transparency = props.transparency,
			layoutOrder = 1,
			dontScale = true,
			dontUseRatio = true,
			scaleMultiplier = 0.5
		}))
	})
end)

return (memo(function(props)
	local anchorPoint = props.anchorPoint or Vector2.new(0.5, 0.5)
	local position = props.position or UDim2.fromScale(0.5, 0.5)
	local visible = props.visible ~= false

	local textSize = useFontScale({ scale = 1.5, ref = useRef() })
	local v3, v4 = useGroupAnimation({
		enabled = useAnimation({
			transparency = Tween({ target = 0, info = TweenInfo.new(0.4) }),
			bgTransparency = Tween({ target = 0, info = TweenInfo.new(0.2) }),
			scale = Spring({ target = 1, speed = 20, damper = 0.5 }),
			position = Spring({ target = UDim2.fromScale(0, 0), speed = 18, damper = 0.8 }),
			anchorPoint = Spring({ target = anchorPoint, speed = 18, damper = 0.5 })
		}),
		disabled = useAnimation({
			transparency = Tween({ target = 1, info = TweenInfo.new(0.3) }),
			bgTransparency = Tween({ target = 1, info = TweenInfo.new(0.3) }),
			scale = Spring({ target = 0.1, speed = 30, damper = 1 }),
			position = Spring({ target = UDim2.fromScale(0, 0.6), speed = 25, damper = 1 }),
			anchorPoint = Spring({ target = anchorPoint, speed = 25, damper = 1 })
		})
	}, {
		scale = 0.1,
		transparency = 1,
		bgTransparency = 1,
		position = UDim2.fromScale(0, 1),
		anchorPoint = anchorPoint
	})

	local v5 = useTransparencyModifier(v3.transparency)
	local v6 = useTransparencyModifier(v3.bgTransparency)

	useEffect(function()
		v4(visible and "enabled" or "disabled")
	end, { visible })
	local children = {}
	local children2 = {}
	local children3 = {}

	for i, v7 in ipairs(props.items or {}) do
		children[i] = createElement(v, {
			icon = v7.icon,
			value = v7.value,
			transparency = v3.transparency,
			layoutOrder = i
		})
	end

	for k, v7 in props.actions or {} do
		children2[k] = createElement(v2, Sift.Dictionary.join({}, v7, {
			size = UDim2.fromScale(1, 1),
			textSize = textSize,
			aspectRatio = 6,
			transparency = v3.transparency,
			layoutOrder = 3 + v7.layoutOrder,
			wrapperAspectRatio = 6
		}))
	end

	for k, v7 in props.horizontalActions or {} do
		children3[k] = createElement(
			v2,
			Sift.Dictionary.join({}, v7, {
				size = UDim2.fromScale(1, 1),
				textSize = textSize,
				transparency = v3.transparency,
				wrapperSize = UDim2.new(0.5, -5, 1, 0)
			})
		)
	end

	local v7, v8 = React.useBinding(1)
	local v9 = useScreenSize()

	useEffect(function()
		local function aspectMultiplier(vector2: Vector2) -- 1 equivalent call inferred from this helper
			return (math.clamp(math.min(vector2.X, vector2.Y) / 720, 0.25, 1))
		end

		v8(aspectMultiplier(v9)) -- inferred equivalent call
	end, { v9 })

	local v10 = {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = v3.transparency:map(function(p): boolean
			return p < 1
		end),
		ZIndex = 999999
	}
	local modal

	if props.hideModal == false then
		modal = false
	else
		modal = createElement("TextButton", {
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.new(),
			BackgroundTransparency = v6(0.3),
			Size = UDim2.fromScale(1, 1),
			Modal = true,
			[React.Event.Activated] = props.onModalClicked,
			ZIndex = -1
		})
	end

	local v11 = { modal = modal, customContent = props.content, promptElement = 0 }
	local promptElement

	if not props.content then
		promptElement = createElement("Frame", {
			AnchorPoint = v3.anchorPoint,
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = v5(0),
			Size = UDim2.fromScale(0, 0),
			Position = v3.position:map(function(p)
				return position + p
			end)
		}, {
			scale = createElement("UIScale", {
				Scale = React.joinBindings({ v3.scale, v7 }):map(function(list)
					return list[1] * list[2]
				end)
			}),
			corner = createElement("UICorner", { CornerRadius = UDim.new(0.027972, 0) }),
			background = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.new()),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(35, 35, 35))
				}),
				Rotation = 90,
				Transparency = v5(NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.05),
					NumberSequenceKeypoint.new(1, 0.05)
				}))
			}),
			stroke = createElement("UIStroke", {
				Color = Color3.new(1, 1, 1),
				Thickness = 2,
				Transparency = v5(0.7)
			}),
			padding = createElement("UIPadding", {
				PaddingTop = UDim.new(0, 30),
				PaddingBottom = UDim.new(0, 30),
				PaddingLeft = UDim.new(0, 30),
				PaddingRight = UDim.new(0, 30)
			}),
			content = createElement(
				"Frame",
				{
					AutomaticSize = Enum.AutomaticSize.XY,
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(0, 0)
				},
				{
					listLayout = createElement("UIListLayout", {
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						Padding = UDim.new(0, 15),
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center
					}),
					icon = createElement(ImageLabel, {
						AnchorPoint = Vector2.new(0.5, 0),
						BackgroundTransparency = 1,
						Image = typeof(props.icon) == "number" and `rbxassetid://{props.icon}` or props.icon,
						ImageTransparency = v5(0),
						Position = UDim2.new(0.5, 0, -0.259002, 32),
						ScaleType = Enum.ScaleType.Fit,
						Size = UDim2.fromScale(0.4, 0.4),
						LayoutOrder = 0
					}, {
						aspectRatio = createElement("UIAspectRatioConstraint")
					}),
					text = createElement(
						"Frame",
						{
							AutomaticSize = Enum.AutomaticSize.XY,
							BackgroundTransparency = 1,
							Size = UDim2.fromScale(0, 0),
							LayoutOrder = 1
						},
						{
							listLayout = createElement("UIListLayout", {
								HorizontalAlignment = Enum.HorizontalAlignment.Center,
								ItemLineAlignment = Enum.ItemLineAlignment.Center,
								Padding = UDim.new(0, 8),
								SortOrder = Enum.SortOrder.LayoutOrder
							}),
							subject = createElement("TextLabel", {
								AnchorPoint = Vector2.new(0.5, 0.5),
								AutomaticSize = Enum.AutomaticSize.XY,
								BackgroundTransparency = 1,
								FontFace = Font.new(
									"rbxasset://fonts/families/SourceSansPro.json",
									Enum.FontWeight.Bold,
									Enum.FontStyle.Normal
								),
								LayoutOrder = 1,
								Position = UDim2.fromScale(0.5, 0.5),
								Size = UDim2.fromScale(0, 0),
								Text = props.title,
								TextColor3 = Color3.new(1, 1, 1),
								TextSize = 40,
								TextTransparency = v5(0)
							}, {
								sizeConstraint = createElement("UISizeConstraint", {
									MaxSize = Vector2.new(300, 1e999)
								}),
								stroke = createElement("UIStroke", {
									Thickness = 3,
									Transparency = v5(0.8)
								})
							}),
							description = createElement("TextLabel", {
								AutomaticSize = Enum.AutomaticSize.XY,
								BackgroundTransparency = 1,
								FontFace = Font.new(
									"rbxasset://fonts/families/SourceSansPro.json",
									Enum.FontWeight.Bold,
									Enum.FontStyle.Normal
								),
								LayoutOrder = 2,
								RichText = true,
								Size = UDim2.fromScale(0, 0),
								Text = props.description,
								TextColor3 = Color3.fromRGB(163, 163, 163),
								TextSize = 24,
								TextWrapped = true,
								TextYAlignment = Enum.TextYAlignment.Top,
								TextTransparency = v5(0)
							}, {
								sizeConstraint = createElement("UISizeConstraint", {
									MaxSize = Vector2.new(300, 1e999),
									MinSize = Vector2.new(220, 0)
								})
							})
						}
					),
					items = next(children) and createElement(
						"Frame",
						{
							AutomaticSize = Enum.AutomaticSize.XY,
							BackgroundTransparency = 1,
							LayoutOrder = 3,
							Size = UDim2.fromScale(0.8, 0)
						},
						{
							listLayout = createElement("UIListLayout", {
								FillDirection = Enum.FillDirection.Horizontal,
								HorizontalAlignment = Enum.HorizontalAlignment.Center,
								ItemLineAlignment = Enum.ItemLineAlignment.Start,
								Padding = UDim.new(0, 10),
								SortOrder = Enum.SortOrder.LayoutOrder,
								Wraps = true
							}),
							sizeConstraint = createElement("UISizeConstraint", {
								MaxSize = Vector2.new(300, 1e999)
							})
						},
						children
					),
					horizontalActions = next(children3) and createElement(
						"Frame",
						{
							BackgroundTransparency = 1,
							LayoutOrder = 4,
							Size = UDim2.fromOffset(300, 50)
						},
						{
							listLayout = createElement("UIListLayout", {
								FillDirection = Enum.FillDirection.Horizontal,
								HorizontalAlignment = Enum.HorizontalAlignment.Center,
								Padding = UDim.new(0, 10),
								SortOrder = Enum.SortOrder.LayoutOrder,
								VerticalAlignment = Enum.VerticalAlignment.Center
							})
						},
						children3
					) or nil,
					actions = next(children2) and createElement(React.Fragment, nil, children2)
				}
			)
		}) or nil
	end

	v11.promptElement = promptElement
	return createElement("Frame", v10, v11)
end))