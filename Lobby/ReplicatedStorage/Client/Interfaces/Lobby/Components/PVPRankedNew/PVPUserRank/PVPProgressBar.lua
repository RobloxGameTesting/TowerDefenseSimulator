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
	local level = props.level or 0
	local emitter = props.emitter == true

	local progress = props.progress or useBinding(0)
	local maxProgress = props.maxProgress or 0

	local transparency = props.Transparency or useBinding(0)
	local v = useTransparencyModifier(transparency)

	local _, v2 = useSpring({ damper = 1, speed = 15, start = 0, target = 0 })

	local _, v3 = useSpring({ damper = 1, speed = 15, start = 0, target = 0 })

	useEffect(function()
		v2({ force = -800 })
	end, { progress })

	useEffect(function()
		v3({ force = -800 })
	end, { level })

	return createElement("Frame", {
		BackgroundTransparency = v(0),
		BackgroundColor3 = Color3.fromRGB(15, 15, 15),
		BorderSizePixel = 0,
		AnchorPoint = props.AnchorPoint,
		Position = props.Position or UDim2.fromScale(0.0157, 0.317),
		Size = props.Size or UDim2.fromScale(0.793, 0.0929),
		ZIndex = props.ZIndex or 2,
		LayoutOrder = props.LayoutOrder or 1
	}, {
		UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.4, 0) }),
		UIStroke = React.createElement("UIStroke", {
			Color = Color3.fromRGB(30, 30, 30),
			Transparency = 0,
			Thickness = 2
		}),
		progressBar = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = v(0.9),
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1)
		}, {
			UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.4, 0) }),
			bar = createElement("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				BackgroundTransparency = transparency,
				Position = UDim2.fromScale(0, 0.5),
				Size = progress:map(function(p)
					local v4 = math.clamp(maxProgress == 0 and 0 or maxProgress == 1e999 and 1 or p / maxProgress, 0, 1)

					return UDim2.fromScale(v4, 1)
				end)
			}, {
				UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.4, 0) }),
				UIGradient = React.createElement("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 150, 0)),
						ColorSequenceKeypoint.new(0.92, Color3.fromRGB(254, 220, 106)),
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
		})
	})
end))