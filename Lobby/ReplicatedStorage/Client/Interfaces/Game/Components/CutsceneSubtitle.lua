local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local createElement = React.createElement
local useEffect = React.useEffect

local Tween = ReactFlow.Tween
local useGroupAnimation = ReactFlow.useGroupAnimation
local useAnimation = ReactFlow.useAnimation

local tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Sine)

local function CutsceneSubtitle(props)
	local v, v2 = useGroupAnimation({
		default = useAnimation({
			transparency = Tween({ target = 0, info = tweenInfo })
		}),
		disable = useAnimation({
			transparency = Tween({ target = 1, info = tweenInfo })
		})
	}, { transparency = 1 })

	local size, v3 = React.useBinding(UDim2.fromOffset(0, 0))
	local ref = React.useRef(nil)

	local v4 = useTransparencyModifier(v.transparency)

	useEffect(function()
		v2(props.visible and "default" or "disable")
	end, { v2, props.visible, props.text })

	useEffect(function()
		local current = ref.current

		if not current then
			return nil
		end

		local function updateBounds() -- 1 equivalent call inferred from this helper
			local textBounds = current.TextBounds
			v3(UDim2.fromOffset(textBounds.X + 30, textBounds.Y + 10))
		end

		updateBounds() -- inferred equivalent call
		local textBoundsChangedConnection = current:GetPropertyChangedSignal("TextBounds"):Connect(updateBounds)
		return function()
			textBoundsChangedConnection:Disconnect()
		end
	end, { ref, v3 })

	return createElement(React.Fragment, nil, {
		label = createElement(TextLabel, {
			Size = props.size,
			Position = props.position,
			Text = `<font color="#{(props.speakerColor or Color3.fromRGB(255, 255, 255)):ToHex()}">{props.speaker}</font>: {props.text}`,
			AnchorPoint = props.anchorPoint,
			TextTransparency = v.transparency,
			TextYAlignment = Enum.TextYAlignment.Bottom,
			TextScaled = false,
			TextWrapped = true,
			RichText = true,
			FontFace = "Montserrat",
			FontWeight = "Bold",
			StrokeTransparency = 0.98,
			TextSize = 20,
			Visible = v.transparency:map(function(p): boolean
				return p < 1
			end),
			Ref = ref
		}, {
			textSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 22 })
		}),
		fadeImage = createElement("ImageLabel", {
			Size = size,
			Position = props.position,
			AnchorPoint = Vector2.new(0.5, 0.8),
			BackgroundTransparency = 1,
			Image = "rbxassetid://18536350728",
			ImageTransparency = v4(0.7),
			ImageColor3 = Color3.new(),
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(512, 512, 512, 512),
			Visible = v.transparency:map(function(p): boolean
				return p < 1
			end),
			ZIndex = -1
		})
	})
end

return CutsceneSubtitle