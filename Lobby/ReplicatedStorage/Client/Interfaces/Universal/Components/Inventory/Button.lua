local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local CircularProgressBar = require(ReplicatedStorage.Client.Interfaces.Universal.Components.CircularProgressBar)
local Loader = require(ReplicatedStorage.Client.Interfaces.Components.Loader)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local Spotlight = require(ReplicatedStorage.Client.Interfaces.Components.Spotlight)
local SpotlightStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SpotlightStore)
local useAspectRatio = require(ReplicatedStorage.Client.Interfaces.Hooks.useAspectRatio)
local useMediaQuery = require(ReplicatedStorage.Client.Interfaces.Hooks.useMediaQuery)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local createElement = React.createElement
local memo = React.memo
local useMemo = React.useMemo
local useBinding = React.useBinding
local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef

local function shiftHSV(color: Color3, p: number) -- 2 equivalent calls inferred from this helper
	return useMemo(function()
		local hsv, v, v2 = Color3.toHSV(color)
		return Color3.fromHSV(hsv, v, v2 + p)
	end, { color })
end

local function Button(props)
	local disabled = props.disabled == true
	local v = props.dontUseRatio and 1 or useAspectRatio() or 1

	local padding = props.padding
	local holdTime = props.holdTime
	local btnHoverScale = props.btnHoverScale or 5
	local color = props.color or Color3.fromRGB(80, 255, 86)
	local imageColor = shiftHSV(color, 0.1) -- inferred equivalent call
	local color2 = shiftHSV(color, 0.2) -- inferred equivalent call
	local transparency = props.transparency or useBinding(0)
	local v2 = useTransparencyModifier(transparency)
	local v3 = useRef(nil)

	local v4, v5 = ReactFlow.useSpring({ target = 0, start = 0, speed = 45, damper = 0.7 })

	local v6 = not useMediaQuery("large")
	local v7 = props.dontScale and React.useBinding(1) or useScale(v6 and 2.2 or 1.5, nil, true, nil, true)

	local v8 = useScale(1.3, nil, true, nil)

	local v9 = props.dontScale and 1 or v8
	local v10 = v6 and 1 or v9
	local ref = React.useRef(nil)
	local v11, v12, v13 = ReactFlow.useTween({
		start = 0,
		target = 1,
		info = TweenInfo.new(holdTime or 0, Enum.EasingStyle.Linear)
	})

	local v14 = useCallback(function()
		if not ref.current then
			return
		end

		ref.current()
		ref.current = nil

		v12({
			start = v11:getValue(),
			target = 0,
			info = TweenInfo.new(0.2, Enum.EasingStyle.Quad)
		})
	end, { v12 })

	local v15 = useCallback(function()
		if ref.current then
			ref.current()
		end

		v13()

		local thread = nil
		local function fn()
			if thread then
				task.cancel(thread)
				thread = nil
			end

			if ref.current == fn then
				ref.current = nil
			end
		end

		thread = task.delay(holdTime, function()
			if ref.current ~= fn then
				return
			end

			ref.current = nil
			v12({
				start = v11:getValue(),
				target = 0,
				info = TweenInfo.new(0.2, Enum.EasingStyle.Quad)
			})

			if props.onClick then
				props.onClick()
			end
		end)

		ref.current = fn

		v12({
			start = 0,
			target = 1,
			info = TweenInfo.new(holdTime, Enum.EasingStyle.Linear)
		})
	end, { holdTime, v12 })

	local v16, v17 = useSound("PurchaseHold")
	local v18 = useSound("CancelPurchase")
	local v19 = useSound("Click")

	local mapped = v2(0):map(function(p): boolean
		return p < 1
	end)

	local mapped2 = mapped:map(function(p)
		return p and not disabled
	end)

	useEffect(function()
		local function cancel() -- 2 equivalent calls inferred from this helper
			if not ref.current then
				return
			end

			v17()
			v18()
			v14()
		end

		local windowFocusReleasedConnection = UserInputService.WindowFocusReleased:Connect(function()
			cancel() -- inferred equivalent call
		end)

		return function()
			windowFocusReleasedConnection:Disconnect()
			cancel() -- inferred equivalent call
		end
	end, {})

	local v20 = {
		AnchorPoint = props.anchorPoint or Vector2.new(0, 0),
		AutomaticSize = props.automaticSize or Enum.AutomaticSize.X,
		BackgroundColor3 = color,
		ImageColor3 = imageColor,
		ImageTransparency = v2(0),
		BackgroundTransparency = v2(0),
		Position = props.position or UDim2.fromScale(0.25, 0.94),
		ScaleType = Enum.ScaleType.Tile,
		Selectable = mapped2,
		Size = props.size or UDim2.fromScale(0, 1),
		TileSize = UDim2.fromOffset(45, 45),
		LayoutOrder = props.layoutOrder,
		ZIndex = props.zIndex or 1,
		Visible = mapped,
		Active = mapped2,
		ref = v3,
		[React.Event.MouseButton1Down] = function()
			if disabled then
				return
			end

			if holdTime then
				v5({ target = 0.5 })
				v15()
				v16()
			else
				v5({
					target = -0.3 * (props.scaleMultiplier or 1)
				})

				if props.onClick then
					v19()
					props.onClick()
				end

				if props.spotLight then
					SpotlightStore.fire(props.spotLight)
				end
			end
		end,
		[React.Event.MouseButton1Up] = function()
			if disabled then
				return
			end

			if holdTime then
				v17()
				v18()
				v14()
			end

			v5({
				target = 1 * (props.scaleMultiplier or 1)
			})
		end,
		[React.Event.MouseEnter] = function()
			if disabled then
				return
			end

			v5({
				target = 1 * (props.scaleMultiplier or 1)
			})
		end,
		[React.Event.MouseLeave] = function()
			if ref.current then
				v17()
				v18()
				v14()
			end

			v5({ target = 0 })
		end
	}
	local v21 = {
		uIScale = createElement("UIScale", {
			Scale = React.joinBindings({ v7, v4 }):map(function(list)
				return (list[1] + list[2] / btnHoverScale) / v
			end)
		}),
		uiAspectRatio = props.aspectRatio and createElement("UIAspectRatioConstraint", {
			AspectRatio = props.aspectRatio
		}),
		spotlight = props.spotLight and createElement(Spotlight, {
			name = props.spotLight,
			btnRef = v3
		}),
		loadingCircle = props.loading and createElement(Loader, {
			Size = UDim2.fromScale(0.7, 0.7),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			ImageTransparency = v2(0),
			Visible = true,
			ZIndex = 100
		}),
		corner = createElement("UICorner", { CornerRadius = UDim.new(0.0615385, 0) }),
		gradient = createElement("UIGradient", {
			Transparency = v2(NumberSequence.new(0)),
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 130, 130))
			}),
			Rotation = 90
		}),
		stroke = createElement("UIStroke", { Color = color2, Transparency = v2(0), Thickness = 2 }),
		UIShadow = createElement("UIShadow", {
			BlurRadius = UDim.new(0.1, 0),
			Offset = UDim2.fromOffset(0, 3),
			Spread = UDim2.fromOffset(4, 4),
			Transparency = 0.5
		}),
		listLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0.05, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		padding = createElement("UIPadding", {
			PaddingLeft = padding and padding.left or UDim.new(0, 25 * v10 * (holdTime and 0 or 1)),
			PaddingRight = padding and padding.right or UDim.new(0, 25 * v10),
			PaddingTop = padding and padding.top,
			PaddingBottom = padding and padding.bottom
		}),
		text = props.text and createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0.5, 0.5),
			TextSize = (props.textSize or 14) * v10,
			Text = props.text,
			TextColor3 = props.textColor or Color3.new(1, 1, 1),
			TextScaled = false,
			TextTransparency = v2(0)
		}, {
			uIStroke = createElement("UIStroke", {
				LineJoinMode = Enum.LineJoinMode.Bevel,
				Thickness = 2,
				Transparency = v2(0.5)
			})
		}),
		holdIcon = holdTime and createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			LayoutOrder = -1,
			Size = props.iconSize or UDim2.fromScale(0.4, 0.4)
		}, {
			uIAspectRatioConstraint = createElement("UIAspectRatioConstraint"),
			bg = createElement("Frame", {
				Size = UDim2.fromScale(0.95, 0.95),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				BackgroundColor3 = Color3.new(0, 0, 0)
			}, {
				corner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				stroke = createElement("UIStroke", {
					Color = Color3.new(1, 1, 1),
					Transparency = v2(0.8),
					Thickness = 2
				})
			}),
			timer = createElement(CircularProgressBar, {
				Reverse = true,
				Alpha = v11:map(function(p)
					return p
				end),
				Transparency = 0.2,
				Thickness = 5,
				Color = Color3.new(1, 1, 1),
				Size = UDim2.fromScale(1.25, 1.25),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5)
			})
		}),
		icon = 0
	}

	local icon = not holdTime and props.icon

	if icon then
		local v22 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			ImageTransparency = v2(0),
			Image = 0,
			LayoutOrder = -1,
			Size = 0
		}
		local image

		if typeof(props.icon) == "number" then
			image = `rbxassetid://{props.icon}`
		else
			image = props.icon
		end

		v22.Image = image

		v22.Size = props.iconSize or UDim2.fromScale(0.8, 0.8)
		icon = createElement("ImageLabel", v22, {
			uIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
		})
	end

	v21.icon = icon
	return createElement("ImageButton", v20, v21, props.children)
end

return memo(Button)