local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local Sift = require(ReplicatedStorage.Packages.Sift)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local ReadyUpButton = require(ReplicatedStorage.Client.Interfaces.Universal.Components.ReadyUpButton)

local useSpring = ReactFlow.useSpring
local useAnimation = ReactFlow.useAnimation
local useGroupAnimation = ReactFlow.useGroupAnimation
local Tween = ReactFlow.Tween
local Spring = ReactFlow.Spring

local memo = React.memo
local useMemo = React.useMemo
local useEffect = React.useEffect
local useRef = React.useRef
local createElement = React.createElement

return memo(function(props)
	local players = props.players or {}
	local votedPlayers = props.votedPlayers or {}
	local maxVotes = props.maxVotes or 3
	local title = props.title or "Start Game?"
	local visible = props.visible ~= false
	local hasVoted = props.hasVoted == true

	local v = useRef(true)
	local v2 = useMemo(function()
		return (math.clamp(Sift.Dictionary.count(votedPlayers), 0, maxVotes))
	end, { votedPlayers, maxVotes })

	local v3, v4 = useSpring({ start = 0, target = 0, speed = 10, damper = 0.7 })

	local v5, v6 = useGroupAnimation({
		enable = useAnimation({
			position = Spring({ target = 0, speed = 20, damper = 1 }),
			transparency = Tween({
				start = 1,
				target = 0,
				info = TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
			}),
			bgTransparency = Tween({
				start = 1,
				target = 0,
				info = TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			})
		}),
		disable = useAnimation({
			position = Spring({ target = 1, speed = 20, damper = 1 }),
			transparency = Tween({
				start = 0,
				target = 1,
				info = TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
			}),
			bgTransparency = Tween({
				start = 0,
				target = 1,
				info = TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			})
		})
	}, { position = 1, transparency = 1, bgTransparency = 1 })

	local v7 = useTransparencyModifier(v5.transparency)
	local v8 = useTransparencyModifier(v5.bgTransparency)

	useEffect(function()
		v6(visible and "enable" or "disable")
	end, { visible })

	useEffect(function()
		if not v.current then
			v4({ force = 200 })
		end

		v.current = false
	end, { v2, maxVotes })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.144),
		Size = props.size or UDim2.fromScale(0.173547, 0.120201),
		ClipsDescendants = true
	}, {
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 3 }),
		background = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.new(),
			BackgroundTransparency = v8(0.5),
			BorderColor3 = Color3.new(),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.38),
			Size = UDim2.fromScale(1.15, 0.7),
			ZIndex = -1
		}, {
			uIGradient = createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0.3),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			uIStroke = createElement("UIStroke", { Thickness = 2 }, {
				uIGradient = createElement("UIGradient", {
					Transparency = v8(NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.5, 0.3),
						NumberSequenceKeypoint.new(1, 1)
					}))
				})
			})
		}),
		container = createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Position = v5.position:map(function(p)
				return UDim2.fromScale(0, p)
			end)
		}, {
			prompt = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Position = UDim2.fromScale(0.0385554, 0.264902),
				Size = UDim2.fromScale(0.412987, 0.265327),
				Text = title,
				TextTransparency = v7(0),
				TextColor3 = Color3.new(1, 1, 1),
				TextScaled = true
			}, {
				uIStroke = createElement("UIStroke", { Thickness = 2, Transparency = v7(0) })
			}),
			count = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.SemiBold,
					Enum.FontStyle.Normal
				),
				Position = v3:map(function(p)
					return UDim2.new(0.0385554, 0, 0.530229, -p)
				end),
				Size = UDim2.fromScale(0.412987, 0.198995),
				Text = `{v2}/{maxVotes} Required`,
				TextColor3 = Color3.new(1, 1, 1),
				TextScaled = true,
				TextTransparency = v7(0)
			}, {
				uIStroke = createElement("UIStroke", { Thickness = 2, Transparency = v7(0) })
			}),
			ready = createElement(ReadyUpButton, {
				votedPlayers = votedPlayers,
				hasVoted = hasVoted,
				players = players,
				clicked = props.clicked,
				text = props.text,
				visible = visible,
				transparency = v5.transparency
			})
		})
	}, props.children)
end)