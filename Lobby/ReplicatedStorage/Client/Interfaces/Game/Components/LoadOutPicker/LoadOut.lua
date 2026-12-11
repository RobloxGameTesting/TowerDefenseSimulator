local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks
local Components = ReplicatedStorage.Client.Interfaces.Components

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local Troops = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Troops)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local useSound = require(Hooks.useSound)
local useTransparencyModifier = require(Hooks.useTransparencyModifier)

local ImageLabel = require(Components.ImageLabel)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local Tooltip = require(Components.Tooltip)

local Fragment = React.Fragment
local Event = React.Event
local Spring = ReactFlow.Spring
local Tween = ReactFlow.Tween
local useAnimation = ReactFlow.useAnimation
local useGroupAnimation = ReactFlow.useGroupAnimation
local useState = React.useState
local useEffect = React.useEffect
local useMemo = React.useMemo
local createElement = React.createElement
local memo = React.memo

local v = memo(function(props)
	local user = props.user
	local tower = props.tower
	local skin = props.skin or "Default"
	local transparency = props.Transparency

	local image = useMemo(function()
		local v = tower and Troops(tower)

		if not v then
			warn(`LoadOutIcon: Tower {tower} not found`)
			return
		end

		local skinData = v.Properties.SkinData
		local v2 = skinData and skinData[skin]

		return if v2 then v2.Icon else v.Properties.Preview.Icon
	end, { tower, skin })

	local v = useTransparencyModifier(transparency)

	local v2 = {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundColor3 = user and Color3.fromRGB(18, 30, 40) or Color3.fromRGB(22, 40, 18),
		BackgroundTransparency = transparency,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Position = props.Posiiton or UDim2.fromScale(0.0706, 0.239),
		Size = props.Size or UDim2.fromScale(0.177, 0.946),
		ZIndex = props.ZIndex or 3,
		LayoutOrder = props.LayoutOrder or 0,
		Selectable = true
	}

	local children = {
		Tooltip = createElement(Tooltip, {
			Name = `{props.name} {tower} Tower`,
			Header = `{tower} Tower`,
			Subject = "Loadout Tower"
		}),
		image = 0,
		light = 0,
		uICorner1 = 0,
		dropShadow = 0,
		uIStroke = 0,
		uIAspectRatioConstraint = 0
	}

	local v3 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Image = 0,
		ImageTransparency = 0,
		Position = 0,
		ScaleType = 0,
		Selectable = true,
		Size = 0,
		ZIndex = 2
	}
	image = typeof(image) == "number" and `rbxassetid://{image}` or image
	v3.Image = image
	v3.ImageTransparency = transparency
	v3.Position = UDim2.fromScale(0.5, 0.5)
	v3.ScaleType = Enum.ScaleType.Fit

	v3.Size = UDim2.fromScale(1.2, 1.2)
	children.image = createElement(ImageLabel, v3, {
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) })
	})

	children.light = createElement(ImageLabel, {
		Active = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Image = "rbxassetid://13772117423",
		ImageColor3 = user and Color3.fromRGB(79, 158, 255) or Color3.fromRGB(47, 255, 158),
		ImageTransparency = v(0.1),
		Position = UDim2.fromScale(0.5, 0.5),
		Selectable = false,
		Size = UDim2.fromScale(1, 1),
		ZIndex = -1
	}, {
		uIGradient = createElement("UIGradient", {
			Rotation = -90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.222, 0.412),
				NumberSequenceKeypoint.new(0.579, 0.85),
				NumberSequenceKeypoint.new(1, 1)
			})
		})
	})

	children.uICorner1 = createElement("UICorner", { CornerRadius = UDim.new(0, 4) })

	children.dropShadow = createElement(ImageLabel, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Image = "rbxassetid://18610113607",
		ImageColor3 = Color3.fromRGB(0, 0, 0),
		ImageTransparency = v(0.2),
		Position = UDim2.fromScale(0.5, 0.5),
		ScaleType = Enum.ScaleType.Slice,
		Size = UDim2.fromScale(1.2, 1.17),
		SliceCenter = Rect.new(8, 8, 54, 54),
		ZIndex = -1
	})

	children.uIStroke = createElement(
		"UIStroke",
		{ Transparency = transparency, Color = Color3.fromRGB(255, 255, 255) },
		{
			uIGradient1 = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
				}),
				Rotation = 90
			})
		}
	)

	children.uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
		AspectRatio = 0.8
	})
	return createElement("Frame", v2, children)
end)

local function LoadOut(props)
	local visible = props.Visible ~= false
	local layoutOrder = props.LayoutOrder or 0

	local name = props.name or "Offensive"
	local description = props.description or "Deal lots of damage!"
	local towers = props.towers or {}
	local clicked = props.clicked
	local user = props.user == true

	local state, setState = useState(false)
	local v2 = useSound("Click")

	local delay = (layoutOrder - 1) * 0.04
	local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Sine)

	local v3, v4 = useGroupAnimation({
		hover = useAnimation({
			scale = Spring({ target = 1.1, speed = 30, damper = 0.5 })
		}),
		press = useAnimation({
			scale = Spring({ target = 0.95, speed = 30, damper = 0.5 })
		}),
		default = useAnimation({
			transparency = Tween({ target = 0, info = tweenInfo, delay = delay }),
			position = Tween({ target = UDim2.fromScale(0.5, 0.5), info = tweenInfo, delay = delay }),
			scale = Tween({ target = 1, info = tweenInfo, delay = delay })
		}),
		disable = useAnimation({
			transparency = Tween({ target = 1, info = tweenInfo, delay = delay }),
			position = Tween({ target = UDim2.fromScale(0.5, 1), info = tweenInfo, delay = delay }),
			scale = Spring({ target = 1, speed = 30, damper = 0.5 })
		})
	}, { position = UDim2.fromScale(0.5, 1), transparency = 1, scale = 1 })

	local v5 = useTransparencyModifier(v3.transparency)

	useEffect(function()
		v4(visible and "default" or "disable")
	end, { visible })

	return createElement("Frame", {
		Size = props.Size or UDim2.fromScale(0.5, 0.3),
		Position = props.Position or UDim2.fromScale(0.472, -9.66e-8),
		LayoutOrder = layoutOrder,
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0),
		BackgroundTransparency = 1
	}, {
		uIAspectRatioConstraint1 = createElement("UIAspectRatioConstraint", { AspectRatio = 3 }),
		button = createElement("ImageButton", {
			Size = v3.scale:map(function(p)
				return UDim2.fromScale(p, p)
			end),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = v3.position,
			BackgroundColor3 = Color3.fromRGB(30, 30, 30),
			BackgroundTransparency = v5(0.2),
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			ImageColor3 = user and Color3.fromRGB(79, 158, 255) or Color3.fromRGB(89, 255, 186),
			ScaleType = Enum.ScaleType.Tile,
			Selectable = true,
			TileSize = UDim2.fromOffset(45, 45),
			AutoButtonColor = false,
			[Event.MouseEnter] = function()
				if not visible then
					return
				end

				setState(true)
				v4("hover")
			end,
			[Event.MouseLeave] = function()
				if not visible then
					return
				end

				setState(false)
				v4("default")
			end,
			[Event.MouseButton1Down] = function()
				if not visible then
					return
				end

				v4("press")
			end,
			[Event.MouseButton1Up] = function()
				if not visible then
					return
				end

				if state then
					v4("hover")
					v2()

					if clicked then
						clicked()
					end
				else
					v4("default")
				end
			end
		}, {
			towers = createElement("Frame", {
				Active = true,
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				LayoutOrder = 2,
				Position = UDim2.fromScale(0.5, 0.95),
				Selectable = true,
				Size = UDim2.fromScale(1, 0.7)
			}, {
				uIListLayout = createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					HorizontalFlex = Enum.UIFlexAlignment.SpaceEvenly,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Bottom
				}),
				content = createElement(Fragment, nil, useMemo(function()
					return tbl.reduce(towers, function(p, p2, layoutOrder2)
						if not p2.tower or layoutOrder2 > 5 then
							return p
						end

						p[p2.tower] = createElement(v, {
							Transparency = v3.transparency,
							clicked = function() end,
							tower = p2.tower,
							skin = p2.skin,
							LayoutOrder = layoutOrder2,
							name = props.name,
							user = user
						})

						return p
					end, { user })
				end, { towers }))
			}),
			uICorner2 = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
			uIGradient2 = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 130, 130))
				}),
				Rotation = 90
			}),
			uIStroke1 = createElement("UIStroke", {
				Color = user and Color3.fromRGB(79, 158, 255) or Color3.fromRGB(85, 255, 127),
				Transparency = v3.transparency,
				Thickness = 2
			}, {
				uIGradient3 = createElement("UIGradient", {
					Rotation = 75,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.5, 1),
						NumberSequenceKeypoint.new(1, 0)
					})
				})
			}),
			dropShadow1 = createElement(ImageLabel, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Image = "rbxassetid://18610113607",
				ImageTransparency = v3.transparency,
				ImageColor3 = Color3.fromRGB(0, 0, 0),
				Position = UDim2.fromScale(0.5, 0.5),
				ScaleType = Enum.ScaleType.Slice,
				Size = UDim2.fromScale(1.04, 1.11),
				SliceCenter = Rect.new(8, 8, 54, 54),
				Visible = false,
				ZIndex = -1
			}),
			description = createElement(TextLabel, {
				AnchorPoint = Vector2.new(0.5, 0),
				FontWeight = "SemiBold",
				Position = UDim2.fromScale(0.727, 0.035),
				Size = UDim2.fromScale(0.556, 0.2),
				Text = description,
				TextTransparency = v3.transparency,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				ZIndex = 2,
				StrokeColor = Color3.fromRGB(9, 9, 9),
				StrokeTransparency = v3.transparency,
				StrokeThickness = 3
			}, {
				corner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
				padding = createElement("UIPadding", {
					PaddingBottom = UDim.new(0.05, 0),
					PaddingLeft = UDim.new(0.1, 0),
					PaddingRight = UDim.new(0.1, 0),
					PaddingTop = UDim.new(0.05, 0)
				})
			}),
			title = createElement(ImageLabel, {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Image = "rbxassetid://102693079462159",
				ImageColor3 = user and Color3.fromRGB(79, 158, 255) or Color3.fromRGB(45, 226, 102),
				ImageTransparency = v3.transparency,
				Position = UDim2.fromScale(-0.039, 0.0585),
				ScaleType = Enum.ScaleType.Slice,
				Size = UDim2.fromScale(0.488, 0.234),
				SliceCenter = Rect.new(8, 8, 120, 24)
			}, {
				textLabel = createElement(TextLabel, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					FontWeight = "Bold",
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 0.8),
					Text = name,
					TextTransparency = v3.transparency,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextScaled = true,
					StrokeColor = Color3.fromRGB(9, 9, 9),
					StrokeTransparency = v3.transparency,
					StrokeThickness = 3
				}, {
					padding = createElement("UIPadding", {
						PaddingBottom = UDim.new(0.05, 0),
						PaddingLeft = UDim.new(0.1, 0),
						PaddingRight = UDim.new(0.1, 0),
						PaddingTop = UDim.new(0.05, 0)
					})
				})
			})
		})
	})
end

return memo(LoadOut)