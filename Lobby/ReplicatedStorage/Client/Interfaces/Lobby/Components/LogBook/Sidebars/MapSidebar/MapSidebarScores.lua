local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local useSpring = ReactFlow.useSpring
local memo = React.memo
local useEffect = React.useEffect
local createElement = React.createElement

local v = memo(function(props)
	local layoutOrder = props.layoutOrder or 0
	local text = props.text
	local map = props.map

	local v, v2 = useSpring({ start = 0, target = 0, damper = 1, speed = 20 })

	local mapped = v:map(function(p)
		return 1 - p
	end)

	useEffect(function()
		v2({
			start = 0,
			target = 1,
			force = -math.floor((layoutOrder + 1) / 2) * 20
		})
	end, { map })

	return createElement(
		"Frame",
		{
			Size = UDim2.fromScale(0.45, 0.353),
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder
		},
		{
			content = createElement("TextLabel", {
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = v:map(function(p)
					return 1 - p * 0.1
				end),
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.SemiBold,
					Enum.FontStyle.Normal
				),
				Size = UDim2.fromScale(1, 1),
				Position = v:map(function(p)
					return UDim2.fromScale(0, 1 - p)
				end),
				Text = text,
				TextTransparency = mapped,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true
			}, {
				uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
				uIStroke = createElement("UIStroke", {
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = Color3.fromRGB(145, 145, 145),
					Transparency = mapped
				}),
				uIPadding = createElement("UIPadding", {
					PaddingBottom = UDim.new(0.2, 0),
					PaddingLeft = UDim.new(0.1, 0),
					PaddingRight = UDim.new(0.1, 0),
					PaddingTop = UDim.new(0.2, 0)
				})
			})
		}
	)
end)

return (memo(function(p)
	local children = {}

	for i, score in ipairs(p.scores) do
		children[score.name] = createElement(v, {
			layoutOrder = i,
			map = p.map,
			text = `{score.name}: {score.value}`
		})
	end

	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0, 0.49),
		Size = UDim2.fromScale(1, 0.152)
	}, {
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
			AspectRatio = 3.8,
			AspectType = Enum.AspectType.ScaleWithParentSize
		}),
		uIGridLayout = createElement("UIGridLayout", {
			CellPadding = UDim2.fromScale(0.02, 0.07),
			CellSize = UDim2.fromScale(0.49, 0.4),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		content = createElement(React.Fragment, {}, children)
	})
end))