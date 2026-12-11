local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Components = ReplicatedStorage.Client.Interfaces.Components
local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local ImageLabel = require(Components.ImageLabel)
local Tooltip = require(Components.Tooltip)

local useSound = require(Hooks.useSound)

local Spring = ReactFlow.Spring
local Tween = ReactFlow.Tween
local Event = React.Event
local useTween = ReactFlow.useTween
local useState = React.useState
local useAnimation = ReactFlow.useAnimation
local useGroupAnimation = ReactFlow.useGroupAnimation
local useEffect = React.useEffect
local joinBindings = React.joinBindings
local createElement = React.createElement

local function HudPartyMember(props)
	local visible = props.Visible ~= false
	local interactive = props.interactive ~= false

	local glow = props.glow == true
	local image = props.icon
	local clicked = props.clicked
	local name = props.name

	local glowColor = props.glowColor or Color3.fromRGB(62, 255, 85)
	local strokeColor = props.strokeColor or Color3.fromRGB(85, 255, 127)

	local v = useSound("Click")

	local state, setState = useState(false)
	local v2, v3 = useGroupAnimation({
		hover = useAnimation({
			scale = Spring({ target = 1.2, speed = 20, damper = 0.5 })
		}),
		press = useAnimation({
			scale = Spring({ target = 0.9, speed = 20, damper = 0.5 })
		}),
		default = useAnimation({
			transparency = Tween({ target = 0, info = TweenInfo.new(0.15) }),
			position = Tween({ target = UDim2.fromScale(0.5, 0.5), info = TweenInfo.new(0.15) }),
			scale = Tween({ target = 1, info = TweenInfo.new(0.15) })
		}),
		disable = useAnimation({
			transparency = Tween({ target = 1, info = TweenInfo.new(0.15) }),
			glow = Tween({ target = 1, info = TweenInfo.new(0.15) }),
			position = Tween({ target = UDim2.fromScale(0.5, 1), info = TweenInfo.new(0.15) }),
			scale = Spring({ target = 1, speed = 20, damper = 0.5 })
		})
	}, { position = UDim2.fromScale(0.5, 1), transparency = 1, glow = 1, scale = 1 })

	local v4, v5 = useTween({ start = 1, target = 1, info = TweenInfo.new(0.15) })

	local imageColor, v6 = useTween({
		start = glowColor,
		target = glowColor,
		info = TweenInfo.new(0.15)
	})

	useEffect(function()
		v5({
			target = glow and 0 or 1
		})
		v6({ target = glowColor })
	end, { glow, glowColor })

	useEffect(function()
		v3(visible and "default" or "disable")
	end, { visible })

	local v7 = {
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = props.Size or UDim2.fromScale(1, 1),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder or 0,
		ZIndex = props.ZIndex,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Active = visible and interactive,
		Selectable = visible and interactive,
		Text = "",
		Visible = v2.transparency:map(function(p): boolean
			return p < 0.99
		end),
		[Event.MouseEnter] = interactive and function()
			if not visible then
				return
			end

			setState(true)
			v3("hover")
		end or nil,
		[Event.MouseLeave] = interactive and function()
			if not visible then
				return
			end

			setState(false)
			v3("default")
		end or nil,
		[Event.MouseButton1Down] = interactive and function()
			if not visible then
				return
			end

			v3("press")
		end or nil,
		[Event.MouseButton1Up] = interactive and function()
			if not visible then
				return
			end

			if state then
				v3("hover")

				if clicked then
					v()
					clicked()
				end
			else
				v3("default")
			end
		end or nil
	}
	local v8 = {
		tooltip = name and createElement(Tooltip, {
			Name = `{name}PartyTooltip`,
			Header = name,
			Subject = props.glow and "Party Leader" or "Party Member"
		}),
		content = 0
	}

	local v9 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = v2.position,
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = v2.transparency:map(function(p)
			return 1 - (1 - p) * 0.5
		end),
		Size = v2.scale:map(function(p)
			return UDim2.fromScale(p, p)
		end),
		ZIndex = props.ZIndex
	}
	local children = {
		glow = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://79222767571461",
			ImageColor3 = imageColor,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1.57, 1.57),
			ZIndex = props.ZIndex,
			ImageTransparency = joinBindings({ v4, v2.transparency }):map(function(list)
				return list[1] + list[2]
			end)
		}),
		imageLabel = 0,
		uICorner = 0,
		uIStroke = 0,
		uIAspectRatioConstraint = 0
	}

	local v10 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Image = 0,
		ImageTransparency = 0,
		Position = 0,
		Size = 0,
		ZIndex = 0
	}

	image = typeof(image) == "number" and `rbxassetid://{image}` or image
	v10.Image = image
	v10.ImageTransparency = v2.transparency
	v10.Position = UDim2.fromScale(0.5, 0.5)
	v10.Size = props.iconSize or UDim2.fromScale(1, 1)
	v10.ZIndex = not props.ZIndex and 2 or props.ZIndex + 1
	children.imageLabel = createElement(ImageLabel, v10, {
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
	})

	children.uICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) })

	children.uIStroke = createElement("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = strokeColor,
		Transparency = v2.transparency,
		Thickness = v2.scale:map(function(p)
			return p * 2
		end)
	})

	children.uIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
	v8.content = createElement("Frame", v9, children)
	return createElement("TextButton", v7, v8)
end

return React.memo(HudPartyMember)