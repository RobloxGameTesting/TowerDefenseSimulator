local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Packages = ReplicatedStorage.Packages

local Container = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewUpgrade.Alignments.BaseComponents.Container)

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewUpgrade.Alignments.BaseComponents.ImageLabel)

local React = require(Shared.UI.React)
local ReactFlow = require(Packages.ReactFlow)

local createElement = React.createElement
local useEffect = React.useEffect
local useSpring = ReactFlow.useSpring

local memo = React.memo(function(props)
	local v, v2 = useSpring({ start = 1, speed = 15, damper = 0.8 })

	local v3, v4 = useSpring({ start = 0, speed = 15, damper = 0.7 })

	useEffect(function()
		if props.IsUnlocked then
			v2({ start = 0, target = 1 })
			v4({ force = 5 })
		end
	end, { props.IsUnlocked })

	return createElement(Container, {
		Size = v3:map(function(p)
			return props.Size + UDim2.fromScale(p / 2, p * 2.5)
		end),
		BackgroundTransparency = props.IsUnlocked and 1 or 0.5,
		BackgroundColor3 = Color3.fromRGB(31, 31, 31),
		LayoutOrder = props.LayoutOrder,
		Transparency = props.Transparency
	}, {
		dropShadow = createElement(ImageLabel, {
			Size = UDim2.new(1, 16, 1, 16),
			ZIndex = -1,
			Image = "rbxassetid://18610319939",
			ImageColor3 = Color3.fromRGB(255, 68, 68),
			ImageTransparency = 0.5,
			Visible = props.IsUnlocked and props.CanAfford and props.IsHovering,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(7, 12, 54, 50),
			Transparency = props.Transparency
		}),
		fillFrame = createElement(Container, {
			BackgroundColor3 = props.BackgroundColor3,
			BackgroundTransparency = v:map(function(p)
				if props.IsUnlocked then
					return 1 - p
				end

				return 1
			end),
			ZIndex = 2,
			CornerRadius = props.CornerRadius,
			StrokeColor = not props.IsUnlocked and Color3.fromRGB(177, 177, 177),
			StrokeThickness = not props.IsUnlocked and 1,
			Transparency = props.Transparency
		}),
		outlineFrame = createElement(Container, {
			Size = v:map(function(p)
				return UDim2.fromScale(p * 1.5, p * 1.85)
			end),
			ZIndex = 1,
			CornerRadius = props.CornerRadius + 1,
			StrokeColor = Color3.fromRGB(255, 255, 255),
			StrokeThickness = 3,
			StrokeTransparency = v3:map(function(p)
				return 1 - p * 5
			end),
			Visible = v:map(function(p): boolean
				return p < 0.99
			end),
			Transparency = props.Transparency
		})
	})
end, function(data, data2): boolean
	return data.IsUnlocked == data2.IsUnlocked
		and data.CanAfford == data2.CanAfford
		and data.IsHovering == data2.IsHovering
		and data.Size == data2.Size
		and data.LayoutOrder == data2.LayoutOrder
		and data.BackgroundColor3 == data2.BackgroundColor3
end)

return React.memo(function(props)
	local children = {}

	for i = 1, props.amount do
		table.insert(children, createElement(memo, {
			Size = UDim2.new(1 / props.amount, -8, 1, props.IsVertical and -2 or 0),
			CornerRadius = props.IsVertical and 3 or 4,
			BackgroundColor3 = i <= props.selected and Color3.fromRGB(255, 101, 101) or Color3.fromRGB(31, 31, 31),
			LayoutOrder = i,
			IsUnlocked = i <= props.selected,
			IsHovering = true,
			CanAfford = true,
			Transparency = props.Transparency or React.useBinding(0)
		}))
	end

	return createElement("Frame", {
		Size = props.Size or UDim2.fromScale(0.4, 0.2),
		Position = props.Position or UDim2.fromScale(0.5, 0.5),
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1
	}, {
		UILayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 10)
		})
	}, children)
end)