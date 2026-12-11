local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FakeWaveText = require(ReplicatedStorage.Client.Interfaces.Game.Components.FakeWaveText)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local memo = React.memo

local useSpring = ReactFlow.useSpring

return (memo(function(props)
	local totalWaves = props.totalWaves or 0
	local v, v2 = useBinding(props.wave)
	local v3, v4 = useBinding(props.isFinalWave)

	local v5, v6 = useSpring({ damper = 1, speed = 15, start = 0, target = 0 })

	useEffect(function()
		v2(props.wave)
		v4(props.isFinalWave)
		v6({ force = 8 })
	end, { props.wave, props.isFinalWave })

	local v7 = {
		Size = props.size,
		Position = props.position,
		AnchorPoint = props.anchorPoint,
		BackgroundTransparency = 1
	}

	local v8 = {
		listLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 0)
		}),
		title = createElement(TextLabel, {
			Size = UDim2.fromScale(1, 0.3),
			Position = UDim2.fromScale(0, 0),
			StrokeTransparency = 0.35,
			StrokeThickness = 3,
			StrokeColor = Color3.new(0, 0, 0),
			ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
			Text = "Wave:",
			TextScaled = true,
			FontWeight = "SemiBold",
			TextXAalignment = Enum.TextXAlignment.Left,
			LayoutOrder = 2
		}),
		container = 0
	}

	local v9 = { Size = UDim2.fromScale(1, 0.65), BackgroundTransparency = 1, LayoutOrder = 2 }
	local v10

	if props.hiddenWave then
		v10 = createElement("Frame", {
			Size = UDim2.fromScale(0.75, 1),
			Position = v5:map(function(p)
				return UDim2.fromScale(0.5, -p)
			end),
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1
		}, {
			UIListLayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			Text = createElement(FakeWaveText, { text = "???", scale = 1.5 })
		})
	else
		v10 = createElement(TextLabel, {
			Size = UDim2.fromScale(0.75, 1),
			Position = v5:map(function(p)
				return UDim2.fromScale(0.5, -p)
			end),
			AnchorPoint = Vector2.new(0.5, 0),
			FontWeight = "ExtraBold",
			TextScaled = true,
			Text = v:map(function(p)
				if p == -1 or p >= 90000 then
					return "∞"
				end

				if p == 0 and totalWaves == 0 then
					return "--"
				end

				return `{p} / {math.max(totalWaves, p)}`
			end),
			TextColor3 = React.joinBindings({ v5, v, v3 }):map(function(list)
				local v11

				if list[3] then
					v11 = props.finalWaveColor or Color3.fromRGB(255, 64, 64)
				else
					v11 = Color3.new(1, 1, 1)
				end

				return v11:Lerp(Color3.fromRGB(255, 255, 255), list[1] * 4)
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
	end

	v8.container = createElement("Frame", v9, { value = v10 })
	return createElement("Frame", v7, v8)
end))