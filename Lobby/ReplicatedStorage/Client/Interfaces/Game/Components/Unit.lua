local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
local usePooledEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.usePooledEvent)
local useReactBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBinding)
local useEffect = React.useEffect
local useState = React.useState
local useRef = React.useRef
local createElement = React.createElement

return function(props)
	local interval = props.Interval or 10
	local startTick = props.StartTick or useState(ServerTicks.getTime())

	local v, v2 = useReactBinding(0)
	local v3, v4 = useReactBinding(nil)
	local v5, v6 = useReactBinding(true)
	local v7 = useRef(0)
	local mapped = React.joinBindings({ v }):map(function(list)
		return 1 - list[1] / interval
	end):map(function(p)
		return p % 1
	end)

	local mapped2 = mapped:map(function(p)
		return (math.max(p * 360, 179))
	end)

	local mapped3 = mapped:map(function(p)
		return (math.min(p * 360, 180))
	end)

	usePooledEvent(RunService.Heartbeat, function(p)
		v7.current += p

		if v7.current < 0.05 then
			return
		end

		v7.current = 0

		v2((math.clamp(ServerTicks.getTime() + interval - startTick, 0, interval)))
	end)

	useEffect(function()
		local v8 = v5:getValue()

		if props.Model ~= v3:getValue() then
			v4(props.Model)
			v8 = true
		end

		if v8 then
			v6(false)
		else
			v2(startTick)
		end
	end, { interval, startTick, props.Model })

	return createElement("Frame", {
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		Size = props.Size or UDim2.fromOffset(56, 56),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.4
	}, {
		seconds = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = mapped:map(function(p)
				return (tostring((math.ceil(p * interval))))
			end),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 24,
			AnchorPoint = Vector2.new(0.5, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(1, -8, 1, -8),
			Size = UDim2.fromOffset(0, 32),
			ZIndex = 3
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 2, Transparency = 0.5 })
		}),
		icon = createElement("ImageLabel", {
			Image = "rbxassetid://" .. (props.Icon or 6877509129),
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(36, 36)
		}),
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
		circularProgressBar = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 8, 1, 8),
			ZIndex = 2
		}, {
			gradient2 = createElement(
				"Frame",
				{
					BackgroundTransparency = 1,
					ClipsDescendants = true,
					Position = UDim2.fromScale(0.5, 0),
					Size = UDim2.fromScale(0.5, 1)
				},
				{
					imageLabel = createElement("ImageLabel", {
						Image = "rbxasset://textures/ui/Controls/RadialFill@3x.png",
						ImageColor3 = Color3.fromRGB(85, 255, 127),
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(-1, 0),
						Size = UDim2.fromScale(2, 1)
					}, {
						uIGradient = createElement("UIGradient", {
							Offset = Vector2.zero,
							Rotation = mapped3,
							Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 0),
								NumberSequenceKeypoint.new(0.5, 0),
								NumberSequenceKeypoint.new(0.501, 1),
								NumberSequenceKeypoint.new(1, 1)
							})
						})
					})
				}
			),
			progress = createElement("NumberValue"),
			gradient1 = createElement(
				"Frame",
				{
					BackgroundTransparency = 1,
					ClipsDescendants = true,
					Size = UDim2.fromScale(0.5, 1)
				},
				{
					imageLabel1 = createElement(
						"ImageLabel",
						{
							Image = "rbxasset://textures/ui/Controls/RadialFill@3x.png",
							ImageColor3 = Color3.fromRGB(85, 255, 127),
							BackgroundTransparency = 1,
							Size = UDim2.fromScale(2, 1)
						},
						{
							uIGradient1 = createElement("UIGradient", {
								Rotation = mapped2,
								Offset = Vector2.zero,
								Transparency = NumberSequence.new({
									NumberSequenceKeypoint.new(0, 0),
									NumberSequenceKeypoint.new(0.5, 0),
									NumberSequenceKeypoint.new(0.501, 1),
									NumberSequenceKeypoint.new(1, 1)
								})
							})
						}
					)
				}
			)
		}),
		uIStroke1 = createElement("UIStroke", { Thickness = 3, Transparency = 0.2 })
	})
end