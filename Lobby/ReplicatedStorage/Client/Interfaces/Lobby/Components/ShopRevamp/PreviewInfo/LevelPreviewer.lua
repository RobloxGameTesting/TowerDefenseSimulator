local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Packages = ReplicatedStorage.Packages
local Components = Interfaces.Components

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(Packages.ReactFlow)
local Sift = require(Packages.Sift)

local LevelPreviewNavigation = require(script.Parent.LevelPreviewNavigation)
local TextLabel = require(Components.TextLabel)

local createBinding = React.createBinding
local createElement = React.createElement
local memo = React.memo
local useBindings = ReactFlow.useBindings
local useSpring = ReactFlow.useSpring
local useRef = React.useRef
local useEffect = React.useEffect

local function ArrowButton(props)
	local disabled = props.disabled == true
	local binding, v = createBinding(false)
	local binding2, v2 = createBinding(false)

	local scale, v3 = useSpring({ start = 1, target = 1, speed = 45, damper = 0.5 })

	useBindings(function(p, p2)
		if p2 and not disabled then
			v3({ target = 0.85 })
		elseif p and not disabled then
			v3({ target = 1.15 })
		else
			v3({ target = 1 })
		end
	end, { binding, binding2 }, { disabled })

	local v4 = {
		["Active"] = nil,
		["Active"] = nil,
		["Active"] = nil,
		Active = not disabled,
		AnchorPoint = Vector2.new(props.direction == "Left" and 1 or 0, 0.5),
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(244, 244, 244),
		BackgroundTransparency = disabled and 0.45 or 0,
		Image = "rbxassetid://6764432408",
		ImageColor3 = Color3.fromRGB(156, 156, 156),
		ImageRectOffset = Vector2.new(0, props.direction == "Left" and 550 or 500),
		ImageRectSize = Vector2.new(50, 50),
		ImageTransparency = disabled and 0.45 or 0,
		Position = UDim2.fromScale(props.direction == "Left" and -0.05 or 1.05, 0.5),
		ScaleType = Enum.ScaleType.Stretch,
		Selectable = not disabled,
		Size = UDim2.fromScale(0.15, 0.5)
	}

	local activated = React.Event.Activated
	local v5

	if not disabled then
		v5 = props.onActivated
	end

	v4[activated] = v5
	v4[React.Event.MouseEnter] = not disabled and function()
		v(true)
	end or nil
	v4[React.Event.MouseLeave] = function()
		v(false)
		v2(false)
	end
	v4[React.Event.MouseButton1Down] = not disabled and function()
		v2(true)
	end or nil
	v4[React.Event.MouseButton1Up] = function()
		v2(false)
	end

	return createElement("ImageButton", v4, {
		UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 1.2 }),
		UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.25, 0) }),
		UIScale = createElement("UIScale", { Scale = scale }),
		UIStroke = createElement("UIStroke", {
			Color = Color3.fromRGB(159, 159, 159),
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			Thickness = 0.07,
			Transparency = disabled and 0.6 or 0
		})
	})
end

local function LevelIndicator(p)
	local color = Color3.fromRGB(221, 221, 221)
	local color2 = Color3.fromRGB(44, 44, 44)

	local v = useRef(p.active)

	local v2, v3 = useSpring({
		start = p.active and 1 or 0,
		speed = 25,
		damper = 0.8
	})

	local v4, v5 = useSpring({ start = 0, speed = 15, damper = 1 })

	local v6, v7 = useSpring({ start = 0, speed = 14, damper = 0.5 })

	useEffect(function()
		local v8 = p.active and not v.current
		v.current = p.active

		v3({
			target = p.active and 1 or 0
		})

		if v8 then
			v5({ start = 1, target = 0 })

			v7({ force = 5 })
		end
	end, { p.active })

	return createElement(
		"Frame",
		{ BackgroundTransparency = 1, LayoutOrder = p.layoutOrder, Size = UDim2.fromScale(0.25, 1) },
		{
			Indicator = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = v2:map(function(p2)
					return color2:Lerp(color, p2)
				end),
				BorderSizePixel = 0,
				Position = v6:map(function(p2)
					return UDim2.fromScale(0.5, 0.5 - p2)
				end),
				Size = UDim2.fromScale(1, 1)
			}, {
				UICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				UIStroke = createElement("UIStroke", {
					Color = Color3.fromRGB(0, 0, 0),
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					Thickness = 0.1,
					Transparency = 0.5
				}),
				UIGradient = createElement("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(122, 122, 122))
					}),
					Rotation = 90
				}),
				UIScale = createElement("UIScale", {
					Scale = v6:map(function(p2)
						return 1 + p2
					end)
				}),
				Pulse = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(212, 255, 156),
					BackgroundTransparency = v4:map(function(value)
						return 1 - math.clamp(value, 0, 1) * 0.75
					end),
					BorderSizePixel = 0,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1.1, 1.2),
					ZIndex = 0
				}, {
					UICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
					UIScale = createElement("UIScale", {
						Scale = v4:map(function(value)
							return 1 + (1 - math.clamp(value, 0, 1)) * 0.4
						end)
					})
				})
			})
		}
	)
end

local function PathButton(props)
	local binding, v = createBinding(false)
	local binding2, v2 = createBinding(false)

	local scale, v3 = useSpring({ start = 1, target = 1, speed = 40, damper = 0.75 })

	useBindings(function(p, p2)
		if p2 then
			v3({ target = 0.85 })
		elseif p then
			v3({ target = 1.15 })
		else
			v3({ target = 1 })
		end
	end, { binding, binding2 }, {})

	return createElement("ImageButton", {
		Active = true,
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(221, 221, 221),
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder,
		Selectable = true,
		Size = UDim2.fromScale(0.5, 1),
		[React.Event.Activated] = props.onActivated,
		[React.Event.MouseEnter] = function()
			v(true)
		end,
		[React.Event.MouseLeave] = function()
			v(false)
			v2(false)
		end,
		[React.Event.MouseButton1Down] = function()
			v2(true)
		end,
		[React.Event.MouseButton1Up] = function()
			v2(false)
		end
	}, {
		PathLabel = createElement(TextLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			FontFace = Font.fromName("Montserrat", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.8, 0.55),
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			StrokeThickness = 0.1,
			Text = props.title,
			TextColor3 = Color3.fromRGB(255, 255, 255)
		}),
		UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.25, 0) }),
		UIScale = createElement("UIScale", { Scale = scale }),
		UIStroke = createElement("UIStroke", {
			Color = Color3.fromRGB(159, 159, 159),
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			Thickness = 0.07
		})
	})
end

local function DualPathContainer(p)
	local children = {}

	for _, pathOption in p.pathOptions do
		children[`Path_{pathOption.path}`] = createElement(PathButton, {
			layoutOrder = pathOption.path,
			onActivated = function()
				p.onPathSelected(pathOption.path)
			end,
			title = pathOption.title
		})
	end

	children.UIListLayout = createElement("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0.1, 0),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center
	})

	return createElement(
		"Frame",
		{
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.7, 0.5)
		},
		children
	)
end

local function LevelPreviewer(props)
	local joined = Sift.Dictionary.join(
		{
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0.5, 0.35)
		},
		props.native or {}
	)

	local indicatorCount = LevelPreviewNavigation.getIndicatorCount(props.config)
	local indicatorIndex = LevelPreviewNavigation.getIndicatorIndex(props.state, props.config)
	local children = {
		UIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			HorizontalFlex = Enum.UIFlexAlignment.Fill,
			Padding = UDim.new(0.025, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		})
	}

	for i = 1, indicatorCount do
		children[`Level_{i}`] = createElement(LevelIndicator, {
			active = i <= indicatorIndex,
			layoutOrder = i
		})
	end

	local dualPathContainer

	if props.state.choosingPath and #props.pathOptions > 1 then
		dualPathContainer = createElement(DualPathContainer, {
			onPathSelected = props.onPathSelected,
			pathOptions = props.pathOptions
		})
	end

	local indicatorContainer

	if not props.state.choosingPath then
		indicatorContainer = createElement(
			"Frame",
			{
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 0.2)
			},
			children
		)
	end

	return createElement("Frame", joined, {
		DualPathContainer = dualPathContainer,
		IndicatorContainer = indicatorContainer,
		LeftArrowButton = createElement(ArrowButton, {
			direction = "Left",
			onActivated = props.onPrevious
		}),
		LevelLabel = createElement(TextLabel, {
			AnchorPoint = Vector2.new(0.5, 0),
			FontFace = Font.fromName("Montserrat", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromScale(1, 0.35),
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			StrokeThickness = 0.1,
			Text = props.levelName,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			Visible = not props.state.choosingPath
		}),
		RightArrowButton = createElement(ArrowButton, {
			direction = "Right",
			disabled = props.state.choosingPath,
			onActivated = props.onNext
		})
	})
end

return memo(LevelPreviewer)