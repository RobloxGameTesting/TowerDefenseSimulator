local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Shared = ReplicatedStorage.Shared
local Packages = ReplicatedStorage.Packages

local BaseComponents = script.Parent.Parent.BaseComponents
local Components = Interfaces.Components

local Hooks = Interfaces.Hooks

local React = require(Shared.UI.React)
local ReactFlow = require(Packages.ReactFlow)

local Enum2 = require(Shared.Modules.Enum)
local Troops = require(Shared.Modules.Asset.Handlers.Troops)

local useReactBindings = require(Hooks.useReactBindings)
local useTransparencyModifier = require(Hooks.useTransparencyModifier)

local Button = require(BaseComponents.Button)
local Container = require(BaseComponents.Container)
local ImageLabel = require(BaseComponents.ImageLabel)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local TowerPreview = require(Components.Previews.TowerPreview)

local createElement = React.createElement
local joinBindings = React.joinBindings
local useEffect = React.useEffect
local useMemo = React.useMemo

local useSpring = ReactFlow.useSpring

local frozen = table.freeze({
	Enum2.TargetingMode.First,
	Enum2.TargetingMode.Last,
	Enum2.TargetingMode.Strongest,
	Enum2.TargetingMode.Weakest,
	Enum2.TargetingMode.Closest,
	Enum2.TargetingMode.Farthest,
	Enum2.TargetingMode.Random
})

local v = {
	[Enum2.TargetingMode.First] = "First Enemy",
	[Enum2.TargetingMode.Last] = "Last Enemy",
	[Enum2.TargetingMode.Strongest] = "Strongest",
	[Enum2.TargetingMode.Weakest] = "Weakest",
	[Enum2.TargetingMode.Closest] = "Closest",
	[Enum2.TargetingMode.Farthest] = "Farthest",
	[Enum2.TargetingMode.Random] = "Random"
}

local color = Color3.fromRGB(162, 162, 162)
local colors = {
	[Enum2.SkinRarity.Common] = color,
	[Enum2.SkinRarity.Uncommon] = Color3.fromRGB(85, 255, 127),
	[Enum2.SkinRarity.Rare] = Color3.fromRGB(0, 170, 255),
	[Enum2.SkinRarity.Legendary] = Color3.fromRGB(170, 85, 255),
	[Enum2.SkinRarity.Golden] = Color3.fromRGB(255, 223, 0),
	[Enum2.SkinRarity.Exclusive] = Color3.fromRGB(255, 0, 0),
	[Enum2.SkinRarity.Event] = Color3.fromRGB(255, 0, 0),
	[Enum2.SkinRarity.Ultimate] = Color3.fromRGB(255, 67, 174)
}

local memo = React.memo(function(props)
	local v2, v3 = useSpring({ start = 1, speed = 30, damper = 1 })

	local v4, v5 = useSpring({ start = -10, speed = 30, damper = 0.9 })

	useEffect(function()
		v5({ start = -10, target = 0 })
	end, { props.Name, props.Icon })

	return createElement(ImageLabel, {
		Size = v4:map(function(p)
			return UDim2.fromOffset(24 + p, 24 + p)
		end),
		LayoutOrder = props.LayoutOrder or 1,
		Selectable = false,
		Image = typeof(props.Icon) == "number" and `rbxassetid://{props.Icon}` or props.Icon,
		ImageTransparency = v2:map(function(p)
			return 0.4 * p
		end),
		Transparency = props.Transparency,
		[React.Event.MouseEnter] = function()
			v5({ target = 5 })
			v3({ target = 0 })
		end,
		[React.Event.MouseLeave] = function()
			v5({ target = 0 })
			v3({ target = 1 })
		end
	}, {
		toolTipContainer = createElement(Container, {
			Size = UDim2.fromScale(0, 0.7),
			Position = v2:map(function(p)
				return UDim2.fromScale(1.25 - p / 1.5, 0.5)
			end),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = v2:map(function(p)
				return 1 - 0.5 * (1 - p)
			end),
			AutomaticSize = Enum.AutomaticSize.X,
			CornerRadius = 3,
			StrokeColor = Color3.fromRGB(255, 255, 255),
			StrokeThickness = 1,
			StrokeTransparency = v2,
			Transparency = props.Transparency
		}, {
			uiPadding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 5),
				PaddingRight = UDim.new(0, 5)
			}),
			nameText = createElement(TextLabel, {
				Size = UDim2.fromScale(0, 1),
				Position = UDim2.fromScale(0, 0),
				AnchorPoint = Vector2.new(0, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				TextTransparency = v2,
				TextSize = 15,
				TextScaled = false,
				Text = props.Name:upper(),
				FontWeight = "SemiBold",
				Transparency = props.Transparency
			})
		})
	})
end, function(data, data2): boolean
	return data.Name == data2.Name and data.Icon == data2.Icon and data.LayoutOrder == data2.LayoutOrder
end)

local function fn(props)
	local children = {}

	for k, detection in pairs(props.Detections) do
		children[detection.Name] = createElement(memo, {
			Name = detection.Name,
			Icon = detection.Icon,
			LayoutOrder = k,
			Transparency = props.Transparency
		})
	end

	return createElement(
		Container,
		{
			Size = props.Size,
			Position = props.Position,
			AnchorPoint = props.AnchorPoint,
			ZIndex = props.ZIndex
		},
		{
			uiListLayout = createElement("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 5)
			}),
			detectionIcons = createElement(React.Fragment, {}, children)
		}
	)
end

local memo2 = React.memo(function(props)
	local target = props.Target
	local v2 = frozen[1]

	for k, v3 in pairs(v) do
		if v3 == target then
			v2 = k
			break
		end
	end

	local index = table.find(frozen, v2)

	local v3, v4 = useSpring({ start = 0, speed = 22, damper = 0.7 })

	local v5, v6 = useSpring({ start = 0, speed = 25, damper = 0.7 })

	local v7, v8 = useSpring({ start = 0, speed = 25, damper = 0.7 })

	local v9, v10 = useSpring({ start = 1, speed = 35, damper = 0.6 })
	local children = {}

	for k, v11 in pairs(frozen) do
		local v12 = v11 == v2
		table.insert(children, (createElement(Container, {
			Size = UDim2.fromOffset(10, 4),
			CornerRadiusScale = 1,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = v9:map(function(p)
				return 1 - (v12 and 0.9 or 0.2) * (1 - p)
			end),
			Visible = props.OwnsTowner,
			Transparency = props.Transparency,
			LayoutOrder = k
		})))
	end

	useEffect(function()
		if props.CanEdit then
			v6({ force = 9 })
			v8({ force = 9 })
		end
	end, { props.CanEdit })

	return createElement(
		Container,
		{
			Size = props.Size,
			Position = props.Position,
			AnchorPoint = props.AnchorPoint,
			ZIndex = props.ZIndex
		},
		{
			titleText = createElement(TextLabel, {
				Size = UDim2.new(1, -64, 0.5, 0),
				Position = UDim2.fromScale(0.5, 0),
				Text = "Targets:",
				FontWeight = "Bold",
				StrokeThickness = 3,
				Transparency = props.Transparency
			}),
			selectedTargetText = createElement(TextLabel, {
				Size = UDim2.fromScale(0, 0.65),
				Position = joinBindings({ v3, v9 }):map(function(list)
					local item = list[1]
					local item2 = list[2]
					return UDim2.fromScale(0.5 - item, 0.53 + item2 / 20)
				end),
				Text = target,
				TextScaled = false,
				TextSize = 20,
				FontWeight = "Black",
				StrokeThickness = 3,
				Transparency = props.Transparency
			}),
			selectionPillsContainer = createElement(Container, {
				Size = UDim2.fromScale(1, 0.2),
				Position = v3:map(function(p)
					return UDim2.fromScale(0.5 - p / 2, 0.95)
				end)
			}, {
				uiListLayout = createElement("UIListLayout", {
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 7)
				}),
				selectionPills = createElement(React.Fragment, {}, children)
			}),
			nextButton = createElement(Button, {
				Size = UDim2.fromOffset(28, 28),
				Position = v5:map(function(p)
					return UDim2.fromScale(0.96, 0.5 + p)
				end),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(52, 52, 52),
				Image = "rbxassetid://6764432408",
				ImageColor3 = Color3.fromRGB(156, 156, 156),
				ImageRectSize = Vector2.new(50, 50),
				ImageRectOffset = Vector2.new(0, 500),
				CornerRadius = 8,
				StrokeColor = Color3.fromRGB(116, 116, 116),
				StrokeThickness = 2,
				AutoButtonAnimate = true,
				PressSound = "New Click",
				HoverSound = "New Hover",
				HoverSizeScale = 1.2,
				DepressSizeScale = 0.85,
				Visible = props.CanEdit,
				Transparency = props.Transparency,
				[React.Event.MouseEnter] = function()
					v10({ target = 0 })
				end,
				[React.Event.MouseLeave] = function()
					v10({ target = 1 })
				end,
				[React.Event.Activated] = function()
					local v11 = index % #frozen + 1
					v4({ force = 3 })
					v6({ force = 9 })

					if props.OnTargetChanged then
						props.OnTargetChanged(frozen[v11])
					end
				end
			}),
			previousButton = createElement(Button, {
				Size = UDim2.fromOffset(28, 28),
				Position = v7:map(function(p)
					return UDim2.fromScale(0.04, 0.5 + p)
				end),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(52, 52, 52),
				Image = "rbxassetid://6764432408",
				ImageColor3 = Color3.fromRGB(156, 156, 156),
				ImageRectSize = Vector2.new(50, 50),
				ImageRectOffset = Vector2.new(0, 550),
				CornerRadius = 8,
				StrokeColor = Color3.fromRGB(116, 116, 116),
				StrokeThickness = 2,
				AutoButtonAnimate = true,
				PressSound = "New Click",
				HoverSound = "New Hover",
				HoverSizeScale = 1.2,
				DepressSizeScale = 0.85,
				Visible = props.CanEdit,
				Transparency = props.Transparency,
				[React.Event.MouseEnter] = function()
					v10({ target = 0 })
				end,
				[React.Event.MouseLeave] = function()
					v10({ target = 1 })
				end,
				[React.Event.Activated] = function()
					local v11 = (index - 2) % #frozen + 1
					v4({ force = -3 })
					v8({ force = 9 })

					if props.OnTargetChanged then
						props.OnTargetChanged(frozen[v11])
					end
				end
			})
		}
	)
end, function(p, p2): boolean
	return p.Target == p2.Target and p.CanEdit == p2.CanEdit
end)

local memo3 = React.memo(function(props)
	local v2, v3 = useSpring({ start = 0, speed = 12, damper = 0.8 })

	local v4, v5 = useSpring({ start = 0, speed = 10, damper = 1 })

	local imageTransparency = useTransparencyModifier(props.Transparency)(v4)

	useReactBindings(function(p)
		if p < 0.99 and p > 0.9 then
			v3({ start = 4.71238898038469, target = 0 })
			v5({ start = 1, target = 0 })
		end
	end, { props.Transparency })

	useEffect(function()
		v3({ start = 4.71238898038469, target = 0 })
		v5({ start = 1, target = 0 })
	end, { props.Name, props.Level, props.Skin, props.Path })

	return createElement(TowerPreview, {
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		ImageTransparency = imageTransparency,
		ClipsDescendants = true,
		shadow = false,
		icon = false,
		cameraOffset = CFrame.new(0, 0.2, -1.75),
		modelTransformBinding = v2:map(function(p)
			return CFrame.Angles(0, -p, 0) + Vector3.new(0, -p / 4, 0)
		end),
		tower = props.Name,
		skin = props.Skin,
		level = props.Level,
		path = props.Path
	})
end, function(data, data2): boolean
	if not data2.Skin then
		return true
	end

	return data.Name == data2.Name and data.Skin == data2.Skin and data.Level == data2.Level and data.Path == data2.Path
end)

return function(props)
	local towerName = props.TowerName
	local towerDisplayName = props.TowerDisplayName or towerName
	local name = props.TowerModel and props.TowerModel.Name

	local imageColor = useMemo(function()
		if not (towerName and name) then
			return color
		end

		local troops = Troops(towerName)
		local v2 = troops and troops.Properties.SkinData[name]

		if v2 then
			return colors[v2.Rarity] or color
		end

		return color
	end, { towerName, name })

	return createElement(Container, {
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		Active = true,
		Selectable = false
	}, {
		backDrop = createElement(Container, {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(54, 70, 86),
			BackgroundTransparency = 0.5,
			ZIndex = -1,
			CornerRadius = props.CornerRadius,
			GradientRotation = 90,
			GradientColor = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(0.32, Color3.fromRGB(62, 62, 62)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(33, 33, 33))
			}),
			StrokeColor = Color3.fromRGB(158, 158, 158),
			StrokeThickness = 1,
			StrokeGradientRotation = 90,
			StrokeGradientColor = ColorSequence.new(Color3.new(1, 1, 1)),
			StrokeGradientTransparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.4, 0.8),
				NumberSequenceKeypoint.new(0.7, 1),
				NumberSequenceKeypoint.new(1, 1)
			}),
			Transparency = props.Transparency
		}, {
			imageGlow = createElement(ImageLabel, {
				Size = props.Transparency:map(function(p)
					return UDim2.fromScale(2, 1 - p)
				end),
				Image = "rbxassetid://5948620849",
				ImageColor3 = imageColor,
				AspectRatio = 1,
				Transparency = props.Transparency
			})
		}),
		towerIcon = createElement(memo3, {
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Transparency = props.Transparency,
			Name = towerName,
			Skin = name,
			Level = props.TowerLevel,
			Path = props.TowerPath
		}),
		titleText = createElement(TextLabel, {
			Size = UDim2.fromOffset(200, 32),
			Position = UDim2.fromScale(0.5, -0.08),
			AnchorPoint = Vector2.new(0.5, 0),
			Transparency = props.Transparency,
			ZIndex = 2,
			Text = towerDisplayName or "",
			FontWeight = "Black",
			StrokeThickness = 4
		}),
		detectionList = createElement(fn, {
			Size = UDim2.fromOffset(24, 24),
			Position = UDim2.fromOffset(8, 26),
			AnchorPoint = Vector2.new(0, 0),
			ZIndex = 3,
			Detections = props.TowerDetections,
			Transparency = props.Transparency
		}),
		targetControl = not props.hideTargetingMode and createElement(memo2, {
			Size = UDim2.fromOffset(180, 32),
			Position = UDim2.new(0.5, 0, 1, -3),
			AnchorPoint = Vector2.new(0.5, 1),
			Transparency = props.Transparency,
			ZIndex = 2,
			CanEdit = props.CanEditTower,
			Target = props.TowerTarget,
			OnTargetChanged = function(p: number)
				if props.OnTarget then
					local v2 = v[p]
					props.OnTarget(v2)
				end
			end
		})
	})
end