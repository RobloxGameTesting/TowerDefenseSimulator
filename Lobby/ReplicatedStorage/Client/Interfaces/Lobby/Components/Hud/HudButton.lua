local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Components = ReplicatedStorage.Client.Interfaces.Components
local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local UltimateEffect = require(ReplicatedStorage.Client.Interfaces.Game.Components.UltimateEffect)

local useScale = require(Hooks.useScale)
local useSound = require(Hooks.useSound)
local useTransparencyModifier = require(Hooks.useTransparencyModifier)

local ImageLabel = require(Components.ImageLabel)
local Spotlight = require(Components.Spotlight)
local Tooltip = require(Components.Tooltip)

local Spring = ReactFlow.Spring
local Tween = ReactFlow.Tween
local Event = React.Event
local useSpring = ReactFlow.useSpring
local useState = React.useState
local useAnimation = ReactFlow.useAnimation
local useGroupAnimation = ReactFlow.useGroupAnimation
local useEffect = React.useEffect
local createElement = React.createElement
local memo = React.memo

local v = memo(function(props)
	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = props.textPosition or UDim2.fromScale(0.5, 0.907),
		Size = UDim2.fromScale(1.2, 0.279),
		ZIndex = 3
	}, {
		label = createElement("TextLabel", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.ExtraBold,
				Enum.FontStyle.Normal
			),
			Size = UDim2.fromScale(1, 1),
			Text = props.text,
			TextTransparency = props.transparency,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			ZIndex = 2
		}, {
			uIStroke1 = createElement(
				"UIStroke",
				{
					Color = Color3.fromRGB(255, 255, 255),
					Transparency = props.transparency,
					Thickness = props.strokeThickness
				},
				{
					uIGradient1 = createElement("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(80, 80, 80)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 20, 20))
						}),
						Rotation = 90
					})
				}
			),
			uITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 24 })
		}),
		imageLabel = createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://72870681931101",
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			ImageTransparency = props.imageTransparency,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 2),
			disableSpinner = true
		})
	})
end)

local v2 = memo(function(props)
	return createElement("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = props.textPosition or UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.2, 0.35),
		ZIndex = 3
	}, {
		label = createElement("TextLabel", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.ExtraBold,
				Enum.FontStyle.Normal
			),
			Size = UDim2.fromScale(1, 1),
			Text = props.text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTransparency = props.transparency,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			ZIndex = 2
		}, {
			uIStroke1 = createElement(
				"UIStroke",
				{
					Color = Color3.fromRGB(255, 255, 255),
					Transparency = props.transparency,
					Thickness = props.strokeThickness
				},
				{
					uIGradient1 = createElement("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(80, 80, 80)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 20, 20))
						}),
						Rotation = 90
					})
				}
			),
			uITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 24 })
		})
	})
end)

local function HudButton(props)
	local displayName = props.displayName or props.name
	local visible = props.Visible ~= false
	local large = props.large == true
	local shine = props.shine == true
	local v3 = math.min(1, useScale(1.5))

	local level = props.level or 0
	local levelLock = props.levelLock
	local v4 = levelLock and level < levelLock

	local gradient = props.gradient
	local color

	if gradient then
		color = Color3.new(1, 1, 1)
	else
		color = props.strokeColor or Color3.fromRGB(85, 255, 127)
	end

	local imageColor

	if gradient then
		imageColor = color
	else
		imageColor = props.color or Color3.fromRGB(0, 255, 0)
	end

	local image = props.icon

	local text = props.text
	local notifications = props.notifications

	local clicked = props.clicked
	local tooltip = props.tooltip

	local state, setState = useState(false)

	local v5, v6 = useSpring({ start = 0, target = 0, speed = 20, damper = 0.5 })
	local v7, v8 = useGroupAnimation({
		hover = useAnimation({
			scale = Spring({ target = 1.1, speed = 20, damper = 0.5 }),
			glow = Tween({ target = 0, info = TweenInfo.new(0.15) })
		}),
		press = useAnimation({
			scale = Spring({ target = 0.88, speed = 20, damper = 0.5 }),
			glow = Tween({ target = 0, info = TweenInfo.new(0.15) })
		}),
		default = useAnimation({
			transparency = Tween({ target = 0, info = TweenInfo.new(0.15) }),
			position = Tween({ target = UDim2.fromScale(0.5, 0.5), info = TweenInfo.new(0.15) }),
			scale = Tween({ target = 1, info = TweenInfo.new(0.15) }),
			glow = Tween({ target = 1, info = TweenInfo.new(0.15) })
		}),
		disable = useAnimation({
			transparency = Tween({ target = 1, info = TweenInfo.new(0.15) }),
			glow = Tween({ target = 1, info = TweenInfo.new(0.15) }),
			position = Tween({ target = UDim2.fromScale(0.5, 1), info = TweenInfo.new(0.15) }),
			scale = Spring({ target = 1, speed = 20, damper = 0.5 })
		})
	}, {
		position = visible and UDim2.fromScale(0.5, 0.5) or UDim2.fromScale(0.5, 1),
		transparency = visible and 0 or 1,
		glow = 1,
		scale = 1
	})

	local v9 = useTransparencyModifier(v7.transparency)
	local v10 = useSound("Click")
	local text2 = notifications and notifications > 99 and 99 or notifications
	useEffect(function()
		v8(visible and "default" or "disable")
	end, { visible })

	useEffect(function()
		v6({ force = 8 })
	end, { text2 })

	local v11 = {}
	v11.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	v11.BackgroundTransparency = 1
	v11.BorderColor3 = Color3.fromRGB(0, 0, 0)
	v11.BorderSizePixel = 0
	local size = props.Size

	if not size then
		if large then
			size = UDim2.fromScale(1, 0.15)
		else
			size = UDim2.fromScale(0.47, 0.47)
		end
	end

	v11.Size = size

	v11.Position = props.Position
	v11.AnchorPoint = props.AnchorPoint
	v11.ZIndex = (props.ZIndex or props.LayoutOrder or 0) + (state and 99 or 0)
	v11.LayoutOrder = props.LayoutOrder
	v11.Text = ""
	v11.Visible = v7.transparency:map(function(p): boolean
		return p < 0.99
	end)

	v11[Event.MouseEnter] = function()
		if visible and not v4 then
			setState(true)
			v8("hover")
		end
	end

	v11[Event.MouseLeave] = function()
		if visible and not v4 then
			setState(false)
			v8("default")
		end
	end

	v11[Event.MouseButton1Down] = function()
		if not visible or v4 then
			return
		end

		v8("press")
	end

	v11[Event.MouseButton1Up] = function()
		if not visible then
			return
		end

		if v4 then
			Notification.Create({
				Text = `You need to be level {levelLock} to view {displayName}!`,
				Sound = "Error",
				Color = Color3.fromRGB(255, 0, 0)
			})
		elseif state then
			v8("hover")
			v10()

			if clicked then
				clicked()
			end
		else
			v8("default")
		end
	end
	local v12 = {
		uIAspectRatioConstraint1 = createElement("UIAspectRatioConstraint", {
			AspectRatio = large and 2.5 or 1,
			AspectType = Enum.AspectType.ScaleWithParentSize,
			DominantAxis = Enum.DominantAxis.Width
		}),
		spotLight = props.name and createElement(Spotlight, { name = props.name }),
		sizeContainer = 0
	}

	local v13 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = v7.position,
		BackgroundTransparency = 1,
		Size = v7.scale:map(function(p)
			return UDim2.fromScale(p, p)
		end)
	}

	local children = {
		toolTip = tooltip and createElement(Tooltip, tooltip),
		content = 0,
		text = 0,
		glow = 0,
		notification = 0
	}

	local v14 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = v9(0.1),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2
	}

	local children2 = {
		uICorner = createElement("UICorner", {
			CornerRadius = props.corner or UDim.new(0.25, 0)
		}),
		uIGradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, color:Lerp(Color3.new(), 0.4)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
			}),
			Rotation = 90
		}),
		uIStroke = 0,
		images = 0
	}

	local v15 = { Color = color, Transparency = v7.transparency, Thickness = 2 }
	local gradient2

	if gradient then
		gradient2 = createElement("UIGradient", {
			Color = gradient,
			Rotation = props.gradientRotation
		})
	end

	children2.uIStroke = createElement("UIStroke", v15, { gradient = gradient2 })
	local size2

	if large then
		size2 = UDim2.fromScale(2, 2)
	else
		size2 = UDim2.fromScale(1, 1)
	end

	local position

	if large then
		position = UDim2.fromScale(0.5, 1)
	else
		position = UDim2.fromScale(0.5, 0.5)
	end

	local anchorPoint

	if large then
		anchorPoint = Vector2.new(0.5, 1)
	else
		anchorPoint = Vector2.new(0.5, 0.5)
	end

	local v16 = {
		Size = size2,
		Position = position,
		AnchorPoint = anchorPoint,
		BackgroundTransparency = 1,
		ClipsDescendants = large == true
	}

	local v17 = {
		shine = shine and visible and createElement("Frame", {
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.new(1, -15, 1, -15),
			BackgroundTransparency = 1,
			ZIndex = 0
		}, {
			inner = createElement(UltimateEffect, {
				Color = Color3.fromRGB(255, 255, 255),
				SweepColor = imageColor:Lerp(Color3.new(1, 1, 1), 0.5),
				Rotation = true,
				NoBorder = true
			})
		}),
		icon = 0
	}

	local v18 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Image = 0,
		ImageTransparency = 0,
		ImageColor3 = 0,
		ScaleType = 0,
		Position = 0,
		Size = 0,
		ZIndex = 2
	}

	image = typeof(image) == "number" and `rbxassetid://{image}` or image
	v18.Image = image
	v18.ImageTransparency = v7.transparency
	local imageColor2

	if v4 then
		imageColor2 = Color3.fromRGB(100, 100, 100)
	else
		imageColor2 = Color3.new(1, 1, 1)
	end

	v18.ImageColor3 = imageColor2

	v18.ScaleType = Enum.ScaleType.Fit
	v18.Position = props.iconPosition or UDim2.fromScale(0.5, 0.45)
	v18.Size = props.iconSize or UDim2.fromScale(1, 1)

	local v19 = {
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint"),
		lock = 0
	}
	local lock

	if v4 then
		lock = createElement("Frame", {
			Size = UDim2.fromScale(0.8, 0.8),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 1,
			ZIndex = 9999
		}, {
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.25, 0) }),
			list = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 4)
			}),
			icon = createElement(ImageLabel, {
				Image = Icons.Locked,
				Size = UDim2.fromScale(0.5, 0.5),
				SizeConstraint = Enum.SizeConstraint.RelativeYY,
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1
			}),
			text = createElement("TextLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Normal
				),
				Text = `Lvl. {levelLock}`,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				ZIndex = 9999,
				LayoutOrder = 2,
				Size = UDim2.fromScale(0, 0.2),
				AutomaticSize = Enum.AutomaticSize.X
			}, {
				uIStroke = createElement("UIStroke", {
					Color = Color3.fromRGB(0, 0, 0),
					Transparency = 0.5,
					Thickness = 2
				})
			})
		})
	end

	v19.lock = lock
	v17.icon = createElement(ImageLabel, v18, v19)
	children2.images = createElement("Frame", v16, v17)
	children.content = createElement("Frame", v14, children2)
	local v20 = if large then v2 else v
	children.text = createElement(v20, {
		text = text,
		transparency = v7.transparency,
		strokeThickness = (props.labelStrokeThickness or 4) * v3,
		imageTransparency = v9(0.85),
		textPosition = props.textPosition
	})

	local glow = not props.corner

	if glow then
		local v21 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://70977168125466",
			ImageTransparency = v7.glow,
			ImageColor3 = imageColor,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(62, 62, 62, 62),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = v7.glow:map(function(p)
				local v21 = math.min(1, 1 - p + 0.5)
				return UDim2.fromScale((large and 1.2 or 1.4) * v21, v21 * 1.4)
			end),
			disableSpinner = true
		}
		local gradient3

		if gradient then
			gradient3 = createElement("UIGradient", {
				Color = gradient,
				Rotation = props.gradientRotation
			})
		end

		glow = createElement(ImageLabel, v21, { gradient = gradient3 })
	end

	children.glow = glow

	children.notification = not v4 and text2 and createElement("Frame", {
		Size = UDim2.fromScale(0.4, 0.4),
		Position = UDim2.fromScale(0.9, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(238, 24, 24),
		BackgroundTransparency = v7.transparency,
		BorderSizePixel = 0,
		ZIndex = 4
	}, {
		uICorner1 = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
		uIPadding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0.1, 0),
			PaddingLeft = UDim.new(0.15, 0),
			PaddingRight = UDim.new(0.15, 0),
			PaddingTop = UDim.new(0.1, 0)
		}),
		text = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Position = v5:map(function(p)
				return UDim2.fromScale(0.5, 0.5 - p)
			end),
			Text = text2,
			TextTransparency = v7.transparency,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 18,
			TextWrapped = true,
			ZIndex = 5
		}, {
			uIAspectRatioConstraint2 = createElement("UIAspectRatioConstraint")
		})
	})
	v12.sizeContainer = createElement("Frame", v13, children)
	return createElement("TextButton", v11, v12)
end

return memo(HudButton)