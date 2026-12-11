local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Shared = ReplicatedStorage.Shared
local Packages = ReplicatedStorage.Packages

local Components = Interfaces.Game.Components
local BaseComponents = script.Parent.Parent.BaseComponents

local Hooks = Interfaces.Hooks

local React = require(Shared.UI.React)
local ReactFlow = require(Packages.ReactFlow)

local Comma = require(Shared.UI.Comma)
require(Shared.Modules.Utils.table)

local useReactBindings = require(Hooks.useReactBindings)

local Binding = require(Components.Binding)

local Button = require(BaseComponents.Button)
local Container = require(BaseComponents.Container)
local ImageLabel = require(BaseComponents.ImageLabel)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local createElement = React.createElement
local useEffect = React.useEffect
local useRef = React.useRef

local useBinding = React.useBinding
local joinBindings = React.joinBindings

local useSpring = ReactFlow.useSpring

local function isBinding(canAfford): boolean -- 3 equivalent calls inferred from this helper
	return typeof(canAfford) == "table" and canAfford["$$typeof"] == 60132
end

local memo = React.memo(function(props)
	local v, v2 = useSpring({ start = 1, speed = 15, damper = 0.8 })

	local v3, v4 = useSpring({ start = 0, speed = 15, damper = 0.7 })

	useEffect(function()
		if props.IsUnlocked then
			v2({ start = 0, target = 1 })
			v4({ force = 5 })
		end
	end, { props.IsUnlocked })

	local v5 = {
		Size = v3:map(function(p)
			return props.Size + UDim2.fromScale(p / 2, p * 2.5)
		end),
		BackgroundTransparency = props.IsUnlocked and 1 or 0.5,
		BackgroundColor3 = Color3.fromRGB(31, 31, 31),
		LayoutOrder = props.LayoutOrder,
		Transparency = props.Transparency
	}

	local v6 = {
		Size = UDim2.new(1, 16, 1, 16),
		ZIndex = -1,
		Image = "rbxassetid://18610319939",
		ImageColor3 = Color3.fromRGB(62, 255, 78),
		ImageTransparency = 0.5,
		Visible = 0,
		ScaleType = 0,
		SliceCenter = 0,
		Transparency = 0
	}

	local binding = isBinding(props.CanAfford) -- inferred equivalent call
	local visible

	if binding then
		visible = joinBindings({ props.CanAfford, props.IsHovering }):map(function(list)
			return props.IsUnlocked and list[1] and list[2]
		end)
	else
		visible = props.IsHovering:map(function(p)
			return props.IsUnlocked and props.CanAfford and p
		end)
	end

	v6.Visible = visible

	v6.ScaleType = Enum.ScaleType.Slice
	v6.SliceCenter = Rect.new(7, 12, 54, 50)

	v6.Transparency = props.Transparency
	return createElement(Container, v5, {
		dropShadow = createElement(ImageLabel, v6),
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
	local maxLevel = props.MaxLevel or 2
	local level = props.Level or 1

	local v, v2 = useBinding(props.CanAfford == true)

	if isBinding(props.CanAfford) then -- inferred equivalent call
		v = props.CanAfford
	end

	local mapped = v:map(function(p)
		return p or level == maxLevel
	end)

	local mapped2 = mapped:map(function(p)
		return p and not props.IsLocked
	end)

	local function getCanAfford(): boolean -- 2 equivalent calls inferred from this helper
		return level == maxLevel or v:getValue() == true
	end

	useEffect(function()
		if not isBinding(props.CanAfford) then -- inferred equivalent call
			v2(props.CanAfford == true)
		end
	end, { props.CanAfford })

	local v3 = maxLevel <= level

	local v4, v5 = useSpring({
		start = v3 and 1 or 0,
		speed = 25,
		damper = 0.7
	})

	useEffect(function()
		if v3 then
			v5({ target = 1 })
		else
			v5({ start = 0, target = 0 })
		end
	end, { v3 })

	local isHovering, v6 = useBinding(false)
	local v7, v8 = useSpring({ start = 0, speed = 25, damper = 0.7 })

	local v9, v10 = useSpring({ start = 0, speed = 20, damper = 0.7 })

	local v11, v12 = useSpring({ start = 0, speed = 20, damper = 0.7 })

	useEffect(function()
		v10({ start = 0, target = 1 })
		v12({ force = 5 })
	end, { level, props.Name })

	useReactBindings(function(p)
		local v13 = p > 0.01
		local value = isHovering:getValue()

		if v13 and not value then
			v8({ target = 1 })
		elseif not (v13 or value) then
			v8({ target = 0 })
		end
	end, { v11 })

	local v13 = useRef(mapped:getValue())
	useReactBindings(function(current)
		if v13.current == current then
			return
		end

		v13.current = current
		v12({ force = 2 })
	end, { mapped })

	local v14, v15 = useSpring({ start = 0, speed = 25, damper = 0.7 })

	local v16, v17 = useSpring({ start = 0, speed = 25, damper = 0.4 })

	useEffect(function()
		v15({
			target = props.IsLocked and 1 or 0
		})
	end, { props.IsLocked })

	local children = table.create(maxLevel)

	for i = 1, maxLevel do
		table.insert(children, createElement(memo, {
			Size = UDim2.new(1 / maxLevel, -8, 1, props.IsVertical and -2 or 0),
			CornerRadius = props.IsVertical and 3 or 4,
			BackgroundColor3 = mapped2:map(function(p)
				if props.IsLocked then
					return Color3.fromRGB(144, 144, 144)
				end

				return p and Color3.fromRGB(57, 255, 87) or Color3.fromRGB(40, 40, 40)
			end),
			LayoutOrder = i,
			IsUnlocked = i <= level,
			IsHovering = isHovering,
			CanAfford = mapped2,
			Transparency = props.Transparency
		}))
	end

	local udim = UDim2.fromOffset(0, v3 and 14 or 0)
	local position = type(props.Position) == "table" and props.Position or useBinding(props.Position)

	return createElement(Button, {
		Size = props.Size + udim,
		Position = position:map(function(p)
			return p - udim
		end),
		AnchorPoint = props.AnchorPoint,
		ZIndex = props.ZIndex,
		BackgroundTransparency = 0,
		BackgroundColor3 = mapped2:map(function(p)
			return p and Color3.fromRGB(43, 132, 71)
				or not props.IsLocked and Color3.fromRGB(172, 172, 172)
				or Color3.fromRGB(90, 90, 90)
		end),
		StrokeColor = Color3.fromRGB(255, 255, 255),
		StrokeThickness = 1,
		StrokeTransparency = v7:map(function(p)
			return 0.3 - p / 5
		end),
		GradientRotation = 90,
		GradientColor = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 130, 130))
		}),
		CornerRadius = 4,
		Transparency = props.Transparency,
		Visible = props.Transparency:map(function(p): boolean
			return p < 0.99
		end),
		AutoButtonAnimate = true,
		HoverSound = "New Upgrade Hover",
		HoverSizeScale = 1.065,
		DepressSizeScale = 0.9,
		SpotlightRefName = props.SpotlightRefName,
		[React.Event.MouseEnter] = function()
			v6(true)
			v8({ target = 1 })

			if props.OnHover then
				props.OnHover(true)
			end
		end,
		[React.Event.MouseLeave] = function()
			v6(false)
			v8({ target = 0 })

			if props.OnHover then
				props.OnHover(false)
			end
		end,
		[React.Event.Activated] = function()
			if props.IsLocked then
				v17({ force = 10 })
			elseif props.OnUpgrade then
				props.OnUpgrade(getCanAfford()) -- inferred equivalent call
			end
		end
	}, {
		dropShadow = createElement(ImageLabel, {
			Size = UDim2.new(1, 16, 1, 16),
			ZIndex = -1,
			Image = "rbxassetid://18610113607",
			ImageColor3 = mapped2:map(function(p)
				return p and Color3.fromRGB(85, 255, 82)
					or not props.IsLocked and Color3.fromRGB(255, 99, 99)
					or Color3.fromRGB(177, 177, 177)
			end),
			ImageTransparency = v7:map(function(p)
				return 1 - p
			end),
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(8, 8, 54, 54),
			Transparency = props.Transparency
		}),
		upgradeIconFrame = createElement(Container, {
			Size = not props.IsVertical and UDim2.fromOffset(80, 80) or UDim2.fromOffset(75, 75),
			Position = UDim2.fromOffset(32, 24),
			ZIndex = 2,
			BackgroundTransparency = 0,
			BackgroundColor3 = mapped2:map(function(p)
				return p and Color3.fromRGB(22, 40, 18) or Color3.fromRGB(43, 43, 43)
			end),
			CornerRadius = 4,
			StrokeColor = Color3.new(1, 1, 1),
			StrokeThickness = 1,
			StrokeGradientRotation = 90,
			StrokeGradientColor = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, Color3.new(0, 0, 0))
			}),
			Scale = v11:map(function(p)
				return 1 + p * 2
			end),
			Visible = v4:map(function(p): boolean
				return p < 0.01
			end),
			Transparency = props.Transparency
		}, {
			dropShadow = createElement(ImageLabel, {
				Size = UDim2.new(1, 16, 1, 16),
				ZIndex = -2,
				Image = "rbxassetid://18610113607",
				ImageColor3 = Color3.fromRGB(0, 0, 0),
				ImageTransparency = 0.2,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(8, 8, 54, 54),
				Transparency = props.Transparency
			}),
			iconLight = createElement(ImageLabel, {
				ZIndex = -1,
				CornerRadius = 6,
				Image = "rbxassetid://13772117423",
				ImageColor3 = mapped2:map(function(p)
					return p and Color3.fromRGB(47, 255, 158) or Color3.fromRGB(199, 199, 199)
				end),
				GradientRotation = -90,
				GradientTransparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.2, 0.4),
					NumberSequenceKeypoint.new(0.6, 0.85),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Transparency = props.Transparency
			}),
			iconImage = createElement(ImageLabel, {
				Size = UDim2.new(1, -2, 1, -2),
				CornerRadius = 6,
				Image = typeof(props.Icon) == "number" and `rbxassetid://{props.Icon}` or props.Icon,
				Transparency = props.Transparency
			}),
			keybindFrame = createElement(Binding, {
				Size = UDim2.fromOffset(24, 24),
				Position = UDim2.new(1, -8, 1, -8),
				Transparency = props.Transparency,
				Visible = props.IsPreview ~= true and not props.IsLocked,
				DefaultText = props.IsBottomPath and "T" or "E",
				Binding = props.IsBottomPath and "Upgrade Bottom Path" or "Upgrade Tower",
				DisableOnGameState = true,
				Callback = function()
					if props.IsActive and not props.IsLocked and props.OnUpgrade then
						props.OnUpgrade(getCanAfford()) -- inferred equivalent call
					end
				end
			}),
			lockedFrame = createElement(Container, {
				BackgroundTransparency = 0.4,
				BackgroundColor3 = Color3.fromRGB(45, 45, 45),
				CornerRadius = 6,
				ZIndex = 2,
				Visible = props.IsLocked,
				Transparency = props.Transparency
			}, {
				lockIcon = createElement(ImageLabel, {
					Size = v14:map(function(p)
						return UDim2.fromScale(0.7 * p, 0.7 * p)
					end),
					Position = v16:map(function(p)
						return UDim2.fromScale(0.5 + p, 0.5)
					end),
					Image = "rbxassetid://1197061307",
					Rotation = 10,
					ScaleType = Enum.ScaleType.Fit,
					Transparency = props.Transparency,
					ImageTransparency = v14:map(function(p)
						return 1 - p
					end)
				})
			})
		}),
		upgradeNameText = createElement(TextLabel, {
			Size = not props.IsVertical and UDim2.new(1, -90, 0, 28) or UDim2.new(1, -85, 0, 26),
			Position = v11:map(function(p)
				return (not props.IsVertical and UDim2.fromOffset(82, 11) or UDim2.fromOffset(77, 11)) + UDim2.fromScale(p * 0.8, 0)
			end),
			AnchorPoint = Vector2.new(0, 0),
			Text = props.Name or "N/A",
			FontWeight = "ExtraBold",
			TextXAlignment = Enum.TextXAlignment.Left,
			StrokeColor = Color3.fromRGB(0, 0, 0),
			StrokeThickness = 3,
			Visible = not v3,
			Transparency = props.Transparency
		}, {
			uiPadding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8)
			})
		}),
		upgradeCostText = createElement(TextLabel, {
			Size = UDim2.new(1, -106, 0, 32),
			Position = v11:map(function(p)
				return (not props.IsVertical and UDim2.fromOffset(90, 37) or UDim2.fromOffset(85, 34)) + UDim2.fromScale(p, 0)
			end),
			AnchorPoint = Vector2.new(0, 0),
			Text = props.Cost and `${Comma((math.floor(props.Cost)))}{props.CostModifierText or ""}` or ". . .",
			TextColor3 = mapped2:map(function(p)
				return p and Color3.fromRGB(71, 255, 15)
					or not props.IsLocked and Color3.fromRGB(255, 96, 96)
					or Color3.fromRGB(204, 204, 204)
			end),
			RichText = props.CostModifierText ~= nil,
			TextScaled = false,
			TextSize = 24,
			FontWeight = "Bold",
			TextXAlignment = Enum.TextXAlignment.Left,
			StrokeColor = Color3.fromRGB(0, 0, 0),
			StrokeThickness = 2,
			Visible = not v3,
			Transparency = props.Transparency
		}),
		upgradeProgressFrame = createElement(
			Container,
			{
				Size = UDim2.new(1, -16, 0, 12),
				Position = UDim2.new(0.5, 0, 1, -8),
				AnchorPoint = Vector2.new(0.5, 1)
			},
			{
				uiListLayout = createElement("UIListLayout", {
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 8)
				}),
				progressPills = createElement(React.Fragment, {}, children)
			}
		),
		maxedUpgradeText = createElement(TextLabel, {
			Size = v4:map(function(p)
				local v18 = (1 - p) / 3
				return UDim2.new(1 + v18, 0, v18, props.Horizontal and 32 or 28)
			end),
			Position = UDim2.fromScale(0.5, 0.4),
			Text = "Fully Upgraded!",
			FontWeight = "ExtraBold",
			StrokeColor = Color3.fromRGB(0, 0, 0),
			StrokeThickness = 3,
			TextTransparency = v4:map(function(p)
				return 1 - p
			end),
			StrokeTransparency = v4:map(function(p)
				return 1 - p
			end),
			Transparency = props.Transparency,
			Visible = v4:map(function(p): boolean
				return p > 0.01
			end)
		}, {}),
		overlayFrame = createElement(Container, {
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0, 0.5),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = mapped2:map(function(p)
				return p and Color3.fromRGB(132, 248, 96) or Color3.fromRGB(255, 99, 99)
			end),
			BackgroundTransparency = v11:map(function(p)
				return 1 - p * 8
			end),
			ZIndex = -1,
			CornerRadius = 5,
			GradientTransparency = v9:map(function(p)
				return NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(math.clamp(p * 1.1, 0.01, 0.99), 0, 1),
					NumberSequenceKeypoint.new(1, 1)
				})
			end),
			Transparency = props.Transparency,
			Visible = v9:map(function(p): boolean
				return p < 0.99
			end)
		}),
		children = createElement(React.Fragment, {}, props.children)
	})
end, function(data, data2): boolean
	if
		data.CanAfford == data2.CanAfford
		and data.Level == data2.Level
		and data.MaxLevel == data2.MaxLevel
		and data.Cost == data2.Cost
		and data.CostModifierText == data2.CostModifierText
		and data.Name == data2.Name
		and data.Icon == data2.Icon
		and data.IsLocked == data2.IsLocked
		and data.IsActive == data2.IsActive
	then
		return data.OnUpgrade == data2.OnUpgrade
	end

	return false
end)