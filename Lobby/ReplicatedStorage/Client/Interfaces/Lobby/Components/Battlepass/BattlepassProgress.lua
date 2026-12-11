local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks
local Components = ReplicatedStorage.Client.Interfaces.Components

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local ParticleEmitter = require(Components.ParticleEmitter)

require(Hooks.useReactBindings)
local useTransparencyModifier = require(Hooks.useTransparencyModifier)

local useTween = ReactFlow.useTween
local useSpring = ReactFlow.useSpring

local useEffect = React.useEffect
local useBinding = React.useBinding
local createElement = React.createElement
local joinBindings = React.joinBindings
return (React.memo(function(props)
	local text = props.level or 0
	local emitter = props.emitter == true

	local progress = props.progress or useBinding(0)
	local maxProgress = props.maxProgress or 0

	local transparency = props.Transparency or useBinding(0)
	local v = useTransparencyModifier(transparency)

	local v2, v3 = useSpring({ damper = 1, speed = 15, start = 0, target = 0 })

	local v4, v5 = useSpring({ damper = 1, speed = 15, start = 0, target = 0 })

	useEffect(function()
		v3({ force = -800 })
	end, { progress })

	useEffect(function()
		v5({ force = -800 })
	end, { text })

	local v6 = {
		BackgroundColor3 = Color3.fromRGB(73, 33, 0),
		BackgroundTransparency = v(0.6),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		AnchorPoint = props.AnchorPoint,
		Position = props.Position or UDim2.fromScale(0.0157, 0.317),
		Size = props.Size or UDim2.fromScale(0.793, 0.0929),
		ZIndex = props.ZIndex or 2,
		LayoutOrder = props.LayoutOrder or 1
	}

	local v7 = {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		FontFace = Font.new(
			"rbxasset://fonts/families/GothamSSm.json",
			Enum.FontWeight.ExtraBold,
			Enum.FontStyle.Normal
		),
		Position = v4:map(function(p)
			return UDim2.fromScale(0.0739, 0.523 + p * 0.01)
		end),
		Size = UDim2.fromScale(0.168, 0.512),
		Text = 0,
		TextColor3 = 0,
		TextTransparency = 0,
		TextScaled = true,
		TextSize = 14,
		TextWrapped = true,
		TextXAlignment = 0
	}
	text = typeof(text) == "number" and `Level : {math.max(0, text)}` or text
	v7.Text = text
	v7.TextColor3 = Color3.fromRGB(255, 255, 255)
	v7.TextTransparency = transparency

	v7.TextXAlignment = Enum.TextXAlignment.Left
	return createElement("Frame", v6, {
		level = createElement("TextLabel", v7),
		xP = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.ExtraBold,
				Enum.FontStyle.Normal
			),
			Position = v2:map(function(p)
				return UDim2.fromScale(0.827, 0.523 + p * 0.01)
			end),
			Size = UDim2.fromScale(0.153, 0.512),
			Text = progress:map(function(p)
				local v8 = math.floor(p)
				return `{v8}/{math.max(v8, (math.floor(maxProgress)))}`
			end),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			TextTransparency = transparency,
			TextXAlignment = Enum.TextXAlignment.Right
		}),
		progressBar = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = v(0.9),
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = props.progressBarPosition or UDim2.fromScale(0.534, 0.523),
			Size = props.progressBarSize or UDim2.fromScale(0.584, 0.14)
		}, {
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			bar = createElement("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				BackgroundTransparency = transparency,
				Position = UDim2.fromScale(0, 0.5),
				Size = progress:map(function(p)
					local v8 = math.clamp(maxProgress == 0 and 0 or p / maxProgress, 0, 1)
					return UDim2.fromScale(v8, 1)
				end)
			}, {
				uICorner1 = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				uIGradient = createElement("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 122, 0)),
						ColorSequenceKeypoint.new(0.827, Color3.fromRGB(255, 208, 22)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
					})
				}),
				emitterFrame = RunService:IsRunning() and createElement(
					"Frame",
					{
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.fromScale(1, 0.5),
						Size = UDim2.new(0, 1, 1, 0),
						BackgroundTransparency = 1
					},
					{
						emitter = createElement(ParticleEmitter, {
							enabled = emitter,
							lifeTime = NumberRange.new(0.5, 0.8),
							acceleration = Vector2.new(0, -50),
							drag = 5,
							rate = 40,
							speed = NumberRange.new(10, 20),
							spreadAngle = NumberRange.new(-45, 45),
							rotation = NumberRange.new(-180, 180),
							transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 0),
								NumberSequenceKeypoint.new(1, 1)
							}),
							texture = "rbxassetid://9808478554",
							unitMultiplier = 1
						})
					}
				)
			})
		}),
		uICorner2 = createElement("UICorner", { CornerRadius = UDim.new(0.163, 0) }),
		icon = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://88640728317774",
			ImageTransparency = transparency,
			Position = UDim2.fromScale(0.0116, 0.5),
			Size = UDim2.fromScale(0.048, 0.656),
			ScaleType = Enum.ScaleType.Fit
		})
	})
end))