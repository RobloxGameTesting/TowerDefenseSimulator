local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Components = Interfaces.Components
local Hooks = Interfaces.Hooks

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local ImageLabel = require(Components.ImageLabel)
local Tooltip = require(Components.Tooltip)

local useScale = require(Hooks.useScale)

local Event = React.Event
local createElement = React.createElement
local useEffect = React.useEffect
local useBinding = React.useBinding
local useRef = React.useRef
local joinBindings = React.joinBindings
local useCallback = React.useCallback
local memo = React.memo

local useMemo = React.useMemo
local useTween = ReactFlow.useTween
local useSpring = ReactFlow.useSpring
local useGroupAnimation = ReactFlow.useGroupAnimation
local useAnimation = ReactFlow.useAnimation
local Tween = ReactFlow.Tween
local Spring = ReactFlow.Spring

local color = Color3.new(1, 1, 1)

local function isGamepadInput(userInputType): boolean -- 2 equivalent calls inferred from this helper
	return string.find(userInputType.Name, "Gamepad", 1, true) == 1
end

local function lightenBorder(color2: Color3) -- 2 equivalent calls inferred from this helper
	return color2:Lerp(color, 0.4)
end

local function wrapUpdateState(flag: boolean, callback)
	local v = useRef(flag and "enabled" or "disabled")

	return useCallback(function(flag2: boolean)
		local current = flag2 and "enabled" or "disabled"

		if v.current == current then
			return
		end

		v.current = current
		callback(current)
	end, {})
end

return (memo(function(props)
	local banned = props.banned == true
	local banning = props.banning == true
	local locallyBanning = props.locallyBanning == true

	local v = banned or props.locked == true
	local v2 = not banned and props.selected == true
	local equipped = props.equipped == true
	local name = props.name or ""
	local image = props.icon
	local clicked = props.clicked
	local tooltip = props.tooltip

	local flag = true
	local v3, v4 = useBinding(false)
	local v5 = useScale(1)
	local scale, v6 = useSpring({ start = 1, target = 1, speed = 25, damper = 0.6 })

	local name2 = useMemo(function()
		return HttpService:GenerateGUID(false)
	end, {})

	local color2 = v2 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(154, 127, 127)
	local color3

	if v2 then
		color3 = Color3.fromRGB(255, 255, 255)
	else
		color3 = Color3.fromRGB(58, 58, 58)
	end

	local color4

	if v then
		color4 = Color3.fromRGB(58, 58, 58)
	else
		color4 = Color3.fromRGB(255, 255, 255)
	end

	local target

	if banned then
		target = Color3.fromRGB(255, 81, 127)
	else
		target = color3
	end

	if banning and not banned then
		if locallyBanning then
			color3 = Color3.fromRGB(129, 59, 38)

			color2 = Color3.new(1, 1, 1)
			color4 = Color3.new(1, 1, 1)
			target = color3
		else
			v4(false)
			v6({ target = 1 })
			target = Color3.new(0.1, 0.1, 0.1)
			color3 = Color3.new(0.1, 0.1, 0.1)
			color2 = Color3.new(0.6, 0.6, 0.6)
			color4 = Color3.new(0.5, 0.5, 0.5)
			flag = false
		end
	end

	local v7, v8 = useGroupAnimation({
		enabled = useAnimation({
			bump = Spring({ target = 0, speed = 10, damper = 0.6, force = 200 }),
			position = Tween({
				target = 0,
				info = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			}),
			transparency = Tween({
				target = 0,
				info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			})
		}),
		disabled = useAnimation({
			position = Tween({
				target = 10,
				info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			}),
			transparency = Tween({
				target = 1,
				info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			})
		})
	}, {
		position = equipped and 0 or 10,
		transparency = equipped and 0 or 1,
		bump = 0
	})

	local v9, v10 = useGroupAnimation({
		enabled = useAnimation({
			bump = Spring({ target = 0, speed = 10, damper = 0.6, force = 200 }),
			position = Tween({
				target = 0,
				info = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			}),
			transparency = Tween({
				target = 0,
				info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			})
		}),
		disabled = useAnimation({
			position = Tween({
				target = 10,
				info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			}),
			transparency = Tween({
				target = 1,
				info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			})
		})
	}, {
		position = v and 0 or 10,
		transparency = v and 0 or 1,
		bump = 0
	})

	local v11, v12 = useGroupAnimation({
		enabled = useAnimation({
			bump = Spring({ target = 0, speed = 10, damper = 0.6, force = 200 }),
			rotation = Spring({ target = 0, speed = 20, damper = 0.5, force = 400 }),
			scale = Spring({ target = 1, speed = 10, damper = 0.6 }),
			position = Tween({
				target = 0,
				info = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			}),
			transparency = Tween({
				target = 0,
				info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			})
		}),
		disabled = useAnimation({
			scale = Spring({ target = 0, speed = 10, damper = 1 }),
			position = Tween({
				target = 10,
				info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			}),
			transparency = Tween({
				target = 1,
				info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			})
		})
	}, {
		position = banned and 0 or 10,
		transparency = 0,
		scale = banned and 1 or 0,
		rotation = 0,
		bump = 0
	})

	local v13 = wrapUpdateState(not banned and equipped, v8)
	local v14 = wrapUpdateState(v, v10)
	local v15 = wrapUpdateState(banned, v12)

	local imageColor, v16 = useTween({
		info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		start = color4,
		target = color4
	})

	local imageColor2, v17 = useTween({
		info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		start = color3,
		target = color3
	})

	local textColor, v18 = useTween({
		info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		start = color2,
		target = color2
	})

	if not flag then
		v16({ target = color4 })
		v17({ target = color3 })
		v18({ target = color2 })
	end

	useEffect(function()
		local target2

		if v3:getValue() then
			target2 = lightenBorder(target) -- inferred equivalent call
		else
			target2 = target
		end

		v17({ target = target2 })

		v18({ target = color2 })

		v16({ target = color4 })
	end, { banning, banned, locallyBanning, v, equipped, v2 })

	useEffect(function()
		v13(not banned and equipped)
	end, { banned, equipped })

	useEffect(function()
		v14(not banned and v)
	end, { banned, v })

	useEffect(function()
		v15(banned)
	end, { banned })

	local function onHoverStart()
		if flag then
			v6({
				target = 1 + 0.05 * v5
			})
			v4(true)
			v17({ target = lightenBorder(target) }) -- inferred equivalent call
		end
	end

	local function onHoverEnd()
		if flag then
			v6({
				target = 1 - 0.05 * v5
			})
			v4(false)
			v17({ target = target })
		end
	end

	local v19 = {
		BackgroundTransparency = 1,
		Size = props.Size or UDim2.fromOffset(100, 100),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		Visible = props.Visible
	}
	local tooltip2

	if tooltip then
		tooltip2 = createElement(Tooltip, {
			Name = name2,
			Header = tooltip.header,
			Subject = tooltip.subject,
			Content = tooltip.content
		})
	end

	local v20 = {
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		BorderSizePixel = 0,
		Selectable = true,
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		[Event.MouseButton1Up] = function()
			local value = v3:getValue()

			if flag then
				v6({
					target = not value and 1 or 1 + 0.05 * v5
				})
			end

			if value and clicked and not isGamepadInput(UserInputService:GetLastInputType()) then -- inferred equivalent call
				clicked()
			end
		end,
		[Event.MouseButton1Down] = function()
			if flag then
				v6({
					target = 1 - 0.05 * v5
				})
			end
		end,
		[Event.MouseEnter] = onHoverStart,
		[Event.MouseLeave] = onHoverEnd,
		[Event.SelectionGained] = onHoverStart,
		[Event.SelectionLost] = onHoverEnd,
		[Event.Activated] = function(_, p)
			if flag and clicked and p and isGamepadInput(p.UserInputType) then -- inferred equivalent call
				clicked()
			end
		end
	}
	local children = {
		scale = createElement("UIScale", { Scale = scale }),
		corner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
		states = createElement("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromScale(0.175, 0.175),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			ZIndex = 2
		}, {
			equipped = createElement(ImageLabel, {
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Size = UDim2.fromScale(1, 1),
				Image = "rbxassetid://8418292821",
				ImageTransparency = v7.transparency,
				Visible = v7.transparency:map(function(p): boolean
					return p < 1
				end),
				Position = joinBindings({ v7.position, v7.bump }):map(function(list)
					return UDim2.fromOffset(0, list[1] - list[2])
				end)
			}),
			locked = createElement(ImageLabel, {
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Size = UDim2.fromScale(1, 1),
				Image = "rbxassetid://8418293221",
				ImageTransparency = v9.transparency,
				Visible = v9.transparency:map(function(p): boolean
					return p < 1
				end),
				Position = joinBindings({ v9.position, v9.bump }):map(function(list)
					return UDim2.fromOffset(0, list[1] - list[2])
				end)
			})
		}),
		banned = createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Size = UDim2.fromScale(0.9, 0.9),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			ZIndex = 3,
			Image = "rbxassetid://91688211474848",
			ImageTransparency = v11.transparency,
			Rotation = v11.rotation,
			Visible = v11.transparency:map(function(p): boolean
				return p < 1
			end),
			Position = joinBindings({ v11.position, v11.bump }):map(function(list)
				return UDim2.fromScale(0.5, 0.5) + UDim2.fromOffset(0, list[1] - list[2])
			end)
		}, {
			scale = createElement("UIScale", { Scale = v11.scale })
		}),
		icon = 0,
		background = 0,
		title = 0
	}

	local v21 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Image = 0,
		ImageColor3 = 0,
		ScaleType = 0,
		Position = 0,
		Size = 0,
		SizeConstraint = 0,
		ZIndex = 2
	}
	image = typeof(image) == "number" and `rbxassetid://{image}` or image
	v21.Image = image
	v21.ImageColor3 = imageColor
	v21.ScaleType = Enum.ScaleType.Fit
	v21.Position = UDim2.fromScale(0.5, 0.5)
	v21.Size = UDim2.fromScale(1.16, 1.16)
	v21.SizeConstraint = Enum.SizeConstraint.RelativeYY
	children.icon = createElement(ImageLabel, v21)

	children.background = createElement(ImageLabel, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Image = "rbxassetid://8418173081",
		ImageColor3 = imageColor2,
		Position = UDim2.fromScale(0.5, 0.5),
		ScaleType = Enum.ScaleType.Slice,
		Size = UDim2.new(1, -10, 1, -10),
		SliceCenter = Rect.new(10, 10, 90, 90),
		ZIndex = 0
	})

	children.title = createElement("TextLabel", {
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0.175, 0),
		Text = name,
		TextColor3 = textColor,
		TextSize = 22,
		ZIndex = 3
	}, {
		uIStroke = createElement("UIStroke", { Thickness = 2, Transparency = 0.5 })
	})
	return createElement("Frame", v19, {
		tooltip = tooltip2,
		content = createElement("ImageButton", v20, children)
	})
end))