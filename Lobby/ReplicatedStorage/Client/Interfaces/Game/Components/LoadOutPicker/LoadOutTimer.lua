local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local useCountdown = require(Hooks.useCountdown)
local useReactBindings = require(Hooks.useReactBindings)
local useTransparencyModifier = require(Hooks.useTransparencyModifier)

local Tween = ReactFlow.Tween
local useAnimation = ReactFlow.useAnimation
local useGroupAnimation = ReactFlow.useGroupAnimation
local useRef = React.useRef
local useEffect = React.useEffect
local useTween = ReactFlow.useTween
local useSpring = ReactFlow.useSpring
local createElement = React.createElement

local function LoadOutTimer(props)
	local visible = props.Visible ~= false
	local title = props.title or "Battle begins in..."

	local endsAt = props.endsAt
	local startsAt = props.startsAt or endsAt
	local timerFinished = props.timerFinished

	local v = useRef(0)
	local v2, v3 = useSpring({ damper = 0.5, speed = 15, start = 0, target = 0 })

	local v4 = useCountdown(endsAt)
	local v5, v6 = useTween({ start = 1, target = 1, info = TweenInfo.new(1) })

	local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Sine)
	local v7, v8 = useGroupAnimation({
		default = useAnimation({
			transparency = Tween({ target = 0, info = tweenInfo }),
			position = Tween({ target = UDim2.fromScale(0.5, 0.5), info = tweenInfo })
		}),
		disable = useAnimation({
			transparency = Tween({ target = 1, info = tweenInfo }),
			position = Tween({ target = UDim2.fromScale(0.5, 2), info = tweenInfo })
		})
	}, { position = UDim2.fromScale(0.5, 2), transparency = 1 })

	local v9 = useTransparencyModifier(v7.transparency)

	useEffect(function()
		v8(visible and "default" or "disable")
	end, { visible })

	useEffect(function()
		if not (endsAt and startsAt) then
			return
		end

		local v10 = endsAt - startsAt

		if v10 <= 0 then
			return
		end

		v6({
			start = 1,
			target = 0,
			info = TweenInfo.new(v10, Enum.EasingStyle.Linear)
		})
	end, { endsAt, startsAt })

	useReactBindings(function(p)
		local current = v.current
		local current2 = math.ceil(math.max(0, endsAt - startsAt) * p)

		v.current = current2

		if current <= current2 then
			return
		end

		v3({ force = 200 })

		if current2 == 0 and timerFinished then
			timerFinished()
		end
	end, { v5 }, { endsAt, startsAt })

	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 1),
		Position = props.Position or UDim2.fromScale(0.5, 0.98),
		Size = props.Size or UDim2.fromScale(0.4, 0.064),
		BackgroundTransparency = 1
	}, {
		uIAspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 10 }),
		content = createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			Position = v7.position,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = v9(0.2),
			BorderColor3 = Color3.fromRGB(27, 42, 53)
		}, {
			amount = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
				Position = v2:map(function(p)
					return UDim2.new(0.5, 0, 0.5, -p)
				end),
				Size = UDim2.fromScale(0.9, 0.6),
				Text = v4:map(function(p)
					return `{math.ceil(p)}s`
				end),
				TextTransparency = v7.transparency,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				ZIndex = 3
			}, {
				uIStroke = createElement("UIStroke", { Thickness = 2, Transparency = v9(0.5) })
			}),
			teamName = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal),
				Position = UDim2.fromScale(0.5, -0.25),
				Size = UDim2.fromScale(0.9, 0.6),
				Text = title,
				TextTransparency = v7.transparency,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				ZIndex = 3
			}, {
				uIStroke1 = createElement("UIStroke", { Thickness = 2, Transparency = v9(0.25) })
			}),
			uICorner = createElement("UICorner"),
			bar = createElement("ImageLabel", {
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				BackgroundTransparency = v7.transparency,
				Image = "rbxassetid://76856872302406",
				ImageTransparency = v7.transparency,
				ImageColor3 = v5:map(function(p)
					local v10 = 1 - p

					local color = Color3.fromRGB(98, 255, 0)
					local color2 = Color3.fromRGB(255, 162, 0)
					local color3 = Color3.fromRGB(255, 72, 0)

					if v10 < 0.5 then
						return color:Lerp(color2, v10 * 2)
					end

					return color2:Lerp(color3, (v10 - 0.5) * 2)
				end),
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2
			}, {
				uICorner1 = createElement("UICorner"),
				uIGradient = createElement("UIGradient", {
					Offset = v5:map(function(p)
						return Vector2.new(p - 0.5 - 0.001, 0)
					end),
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.5, 0),
						NumberSequenceKeypoint.new(0.501, 1),
						NumberSequenceKeypoint.new(1, 1)
					})
				})
			}),
			uIStroke2 = createElement("UIStroke", {
				Color = Color3.fromRGB(39, 39, 39),
				Transparency = v7.transparency,
				Thickness = 2
			}),
			dropShadow = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Image = "rbxassetid:///9239716855",
				ImageTransparency = v9(0.2),
				Position = UDim2.fromScale(0.5, 0.5),
				ScaleType = Enum.ScaleType.Slice,
				Size = UDim2.new(1, 16, 1, 16),
				SliceCenter = Rect.new(14, 14, 64, 24),
				ZIndex = -1
			})
		})
	})
end

return React.memo(LoadOutTimer)