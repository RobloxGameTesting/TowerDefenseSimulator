local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local useState = React.useState
local memo = React.memo

local useSpring = ReactFlow.useSpring

return (memo(function(props)
	local v, v2 = useBinding(props.timeLeft)
	local state, setState = useState(props.timeLeft)

	local v3, v4 = useSpring({ damper = 1, speed = 15, start = 0, target = 0 })

	useEffect(function()
		if props.timeLeft == -1 or props.timeLeft > 5940 then
			v2(-1)
			return
		end

		v2(props.timeLeft)

		if math.floor(props.timeLeft) ~= state then
			setState((math.floor(props.timeLeft)))
		end
	end, { props.timeLeft })

	useEffect(function()
		if state <= 5 and state ~= -1 then
			v4({ force = 8 })
		end
	end, { state })

	return createElement(
		"Frame",
		{
			Size = props.size,
			Position = props.position,
			AnchorPoint = props.anchorPoint,
			BackgroundTransparency = 1
		},
		{
			listLayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 0)
			}),
			bin = createElement(
				"Frame",
				{ BackgroundTransparency = 1, Size = UDim2.fromScale(1, 0.3), LayoutOrder = 1 },
				{
					listLayout = createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 0)
					}),
					title = createElement(TextLabel, {
						Size = UDim2.fromScale(0.7, 1),
						Position = UDim2.fromScale(0, 0),
						StrokeTransparency = 0.35,
						StrokeThickness = 3,
						StrokeColor = Color3.new(0, 0, 0),
						ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
						Text = "Time Left:",
						TextScaled = true,
						FontWeight = "SemiBold",
						LayoutOrder = 2
					}),
					icon = createElement(ImageLabel, {
						Size = UDim2.fromScale(1.2, 1.2),
						SizeConstraint = Enum.SizeConstraint.RelativeYY,
						BackgroundTransparency = 1,
						Image = "rbxassetid://5577896365",
						LayoutOrder = 1
					})
				}
			),
			container = createElement(
				"Frame",
				{ Size = UDim2.fromScale(1, 0.65), BackgroundTransparency = 1, LayoutOrder = 2 },
				{
					value = createElement(TextLabel, {
						Size = UDim2.fromScale(1, 1),
						Position = v3:map(function(p)
							return UDim2.fromScale(0, -p)
						end),
						AnchorPoint = Vector2.zero,
						FontWeight = "ExtraBold",
						TextScaled = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						Text = v:map(function(p)
							if p == -1 or p > 5940 then
								return utf8.char(8734)
							end

							if p <= 0 then
								return "00:00"
							end

							return string.format("%02d:%02d", math.floor(p / 60), (math.floor(p % 60)))
						end),
						TextColor3 = React.joinBindings({ v3, v }):map(function(list)
							if list[2] <= 5 then
								return Color3.fromRGB(255, 255, 255):Lerp(Color3.fromRGB(255, 64, 64), list[1] * 4)
							end

							return Color3.fromRGB(255, 255, 255)
						end),
						StrokeTransparency = 0.35,
						StrokeThickness = 3,
						StrokeColor = Color3.new(0, 0, 0)
					}, {
						gradient = createElement("UIGradient", {
							Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
								ColorSequenceKeypoint.new(0.6, Color3.fromRGB(255, 255, 255)),
								ColorSequenceKeypoint.new(0.601, Color3.fromRGB(235, 235, 235)),
								ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 235, 235))
							}),
							Rotation = 90
						}),
						padding = createElement("UIPadding", { PaddingLeft = UDim.new(0.05, 0) })
					})
				}
			)
		}
	)
end))