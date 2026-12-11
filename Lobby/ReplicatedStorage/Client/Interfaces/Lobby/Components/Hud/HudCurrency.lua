local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Components = ReplicatedStorage.Client.Interfaces.Components
local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local Comma = require(ReplicatedStorage.Shared.UI.Comma)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local useFontScale = require(Hooks.useFontScale)
local useScale = require(Hooks.useScale)
local useViewEnabled = require(Hooks.useViewEnabled)

local ImageLabel = require(Components.ImageLabel)
local ParticleEmitter = require(Components.ParticleEmitter)

local Tween = ReactFlow.Tween
local useRef = React.useRef
local useTween = ReactFlow.useTween
local useSpring = ReactFlow.useSpring
local useState = React.useState
local useAnimation = ReactFlow.useAnimation
local useGroupAnimation = ReactFlow.useGroupAnimation
local useEffect = React.useEffect
local useBinding = React.useBinding
local createElement = React.createElement

local function HudCurrency(props)
	local scale, v = ReactFlow.useSpring({ start = 1, target = 1, speed = 48, damper = 0.6 })

	local size = props.Size or UDim2.fromScale(0, 0.435)
	local automaticSize = props.AutomaticSize
	local position = props.Position
	local anchorPoint = props.AnchorPoint

	local phone = props.phone == true
	local visible = props.Visible ~= false
	local layoutOrder = props.LayoutOrder or 0

	local image = props.icon
	local name = props.name or ""
	local currency = props.currency or 0
	local view = props.view

	local ref = useRef()
	local textSize = useFontScale({ scale = 2 }) * (props.textScale or 1)
	local v2, v3 = useBinding(Vector2.zero)

	local v4, v5 = useTween({ start = currency, target = currency, info = TweenInfo.new(0.2) })

	local v6, v7 = useSpring({ damper = 0.5, speed = 15, start = 0, target = 0 })

	local v8 = math.min(1, useScale(1.5))

	local v9, v10 = useGroupAnimation({
		enable = useAnimation({
			transparency = Tween({ target = 0, info = TweenInfo.new(0.15) }),
			position = Tween({ target = UDim2.fromScale(0, 0.5), info = TweenInfo.new(0.15) })
		}),
		disable = useAnimation({
			transparency = Tween({ target = 1, info = TweenInfo.new(0.15) }),
			position = Tween({ target = UDim2.fromScale(0, 1), info = TweenInfo.new(0.15) })
		})
	}, { transparency = 1, position = UDim2.fromScale(0, 1) })

	local v11 = useRef(currency)
	local state, setState = useState(false)

	useEffect(function()
		if v11.current == currency then
			return
		end

		local v12 = math.abs(currency - v11.current)
		v11.current = currency

		setState(true)
		v7({
			force = math.clamp(math.min(3, v12 * 0.001), 0, 10)
		})

		v5({ target = currency })

		local thread = nil
		thread = task.spawn(function()
			task.wait(0.2)
			setState(false)
			thread = nil
		end)

		return function()
			if thread then
				task.cancel(thread)
			end
		end
	end, { currency })

	useEffect(function()
		v10(visible and "enable" or "disable")
	end, { visible })

	if view and not useViewEnabled(view) then
		return nil
	end

	local v12 = {
		AnchorPoint = anchorPoint or Vector2.new(0, 0.5),
		Position = position or UDim2.fromScale(0, 0.5),
		AutomaticSize = Enum.AutomaticSize.None,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		ref = ref,
		ZIndex = props.LayoutOrder,
		Size = 0
	}
	local size2

	if automaticSize == Enum.AutomaticSize.None then
		size2 = size
	else
		size2 = v2:map(function(p)
			return UDim2.new(UDim.new(size.X.Scale, p.X), size.Y)
		end)
	end

	v12.Size = size2

	local v13 = {
		Position = UDim2.fromScale(0, 0),
		BackgroundTransparency = 1,
		Visible = v2:map(function(p): boolean
			return p.X > 0 and p.Y > 0
		end),
		Size = v2:map(function(p)
			return UDim2.fromOffset(p.X, p.Y)
		end)
	}

	local v14 = {
		enabled = state and visible,
		lifeTime = NumberRange.new(0.5, 0.8),
		acceleration = Vector2.new(0, -50),
		drag = 5,
		rate = 40,
		speed = NumberRange.new(10, 20),
		spreadAngle = NumberRange.new(-45, 45),
		rotation = NumberRange.new(-180, 180),
		transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }),
		texture = 0
	}
	local texture

	if typeof(image) == "number" then
		texture = `rbxassetid://{image}` or image
	else
		texture = image
	end

	v14.texture = texture
	local children = {
		emitterContainer = createElement("Frame", v13, {
			emitter = createElement(ParticleEmitter, v14)
		}),
		content = 0
	}

	local v15 = {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = v9.position,
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1
	}

	local children2 = {
		scale = createElement("UIScale", {
			Scale = v6:map(function(p)
				return 1 + p * 0.9
			end)
		}),
		getExtra = 0,
		list = 0,
		icon = 0,
		currency = 0
	}

	local getExtra = props.getExtra

	if getExtra then
		getExtra = createElement("Frame", {
			Size = UDim2.fromScale(0.5, 0.5),
			Position = UDim2.fromScale(-0.1, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = 9999,
			BackgroundColor3 = Color3.fromRGB(0, 183, 255),
			LayoutOrder = -3
		}, {
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.25, 0) }),
			UIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(0, 57, 110),
				Transparency = 0.1,
				Thickness = 0.1,
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
			}),
			AspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1 }),
			UIScale = createElement("UIScale", { Scale = scale }),
			Button = createElement("TextButton", {
				Size = UDim2.fromScale(1, 1),
				Text = "",
				BackgroundTransparency = 1,
				[React.Event.MouseButton1Click] = function()
					props.onExtraClick()
				end,
				[React.Event.MouseEnter] = function()
					v({ target = 1.2 })
				end,
				[React.Event.MouseLeave] = function()
					v({ target = 1 })
				end,
				[React.Event.MouseButton1Down] = function()
					v({ target = 0.9 })
				end,
				[React.Event.MouseButton1Up] = function()
					v({ target = 1.2 })
				end
			}),
			textLabel = createElement("TextLabel", {
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Normal
				),
				Size = UDim2.fromScale(1.2, 1.2),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Text = "+",
				TextColor3 = Color3.fromRGB(0, 0, 0),
				TextScaled = true,
				TextWrapped = true,
				TextTransparency = 0.5
			})
		})
	end

	children2.getExtra = getExtra

	children2.list = createElement("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
		[React.Change.AbsoluteContentSize] = function(p)
			v3(p.AbsoluteContentSize)
		end
	})

	local v16 = {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Image = 0,
		ImageTransparency = 0,
		Position = 0,
		Size = 0,
		ZIndex = 4,
		LayoutOrder = -1
	}
	image = typeof(image) == "number" and `rbxassetid://{image}` or image
	v16.Image = image
	v16.ImageTransparency = v9.transparency
	v16.Position = UDim2.fromScale(0, 0.5)
	v16.Size = UDim2.fromScale(0.8, 0.8)
	children2.icon = createElement(ImageLabel, v16, {
		aspectRatio = createElement("UIAspectRatioConstraint")
	})

	children2.currency = createElement(
		"Frame",
		{
			Size = UDim2.fromScale(0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1
		},
		{
			list = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 0)
			}),
			name = not phone and createElement("TextLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Position = UDim2.fromScale(0.6, 0.312),
				Size = UDim2.fromScale(0, 0),
				Text = name,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextTransparency = v9.transparency,
				TextScaled = false,
				TextSize = math.round(textSize * 0.9),
				AutomaticSize = Enum.AutomaticSize.XY,
				TextWrapped = false,
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = -1
			}, {
				uIStroke1 = createElement("UIStroke", {
					Color = Color3.fromRGB(57, 57, 57),
					Transparency = v9.transparency,
					Thickness = v8 * 4
				})
			}),
			currencyValue = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Position = UDim2.fromScale(0.6, phone and 0.5 or 0.688),
				Size = UDim2.fromScale(0, 0),
				AutomaticSize = Enum.AutomaticSize.XY,
				Text = v4:map(function(p)
					return Comma((math.floor(p)))
				end),
				TextTransparency = v9.transparency,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = false,
				TextSize = textSize,
				TextWrapped = false,
				TextXAlignment = Enum.TextXAlignment.Left
			}, {
				uIGradient = createElement("UIGradient", {
					Color = props.textColor or ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(254, 243, 23)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(216, 101, 0))
					}),
					Rotation = 83
				}),
				uIStroke = createElement("UIStroke", {
					Color = Color3.fromRGB(255, 255, 255),
					Transparency = v9.transparency,
					Thickness = v8 * 4
				}, {
					uIGradient1 = createElement("UIGradient", {
						Color = props.textStokeColor or ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(45, 21, 0)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(83, 69, 18))
						}),
						Rotation = 83
					})
				})
			})
		}
	)
	children.content = createElement("Frame", v15, children2)
	return createElement("Frame", v12, children)
end

return React.memo(HudCurrency)