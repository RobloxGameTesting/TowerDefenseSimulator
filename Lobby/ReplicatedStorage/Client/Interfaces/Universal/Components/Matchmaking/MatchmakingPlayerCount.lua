local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local useAttribute = require(ReplicatedStorage.Client.Interfaces.Hooks.useAttribute)

local useGamepass = require(ReplicatedStorage.Client.Interfaces.Hooks.useGamepass)
local usePooledEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.usePooledEvent)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local useRef = React.useRef
local LocalPlayer = Players.LocalPlayer
local mouse = LocalPlayer:GetMouse()

local v = { "Solo", "Duo", "Trio", "Quad", "Squad", "Mega" }
local v2 = {
	139606842766700,
	132540015709205,
	82763221350924,
	91192473479229,
	91192473479229,
	91192473479229
}

local function MatchmakingPlayerCount(props)
	local visible = props.Visible ~= false
	local background = props.background or 97114317696329
	local clicked = props.clicked
	local count = props.count or props.LayoutOrder or 1
	local v3 = v2[count] or v2[1]
	local text = (props.playerCounts or v)[count] or "Solo"
	local v4 = props.max == 6 and 0.33 or 0.45

	local level = props.level
	local currentLevel = props.currentLevel

	local v5 = false
	local gamepass = props.gamepass
	local attribute = props.attribute
	local isGamepass = props.isGamepass == true

	local v6 = nil
	local v7 = nil

	local ref = useRef()
	local v8 = useSound("Click")
	local v9

	if attribute then
		v9 = useAttribute(LocalPlayer, attribute) == true
	end

	if gamepass and isGamepass then
		v6, v7 = useGamepass(gamepass)

		if v9 then
			v5 = false
		else
			v5 = not v6
		end
	end

	if not isGamepass and level and level <= currentLevel then
		v5 = false
	end

	local v10, v11 = useBinding(false)

	local v12, v13 = useBinding(Vector2.zero)
	local v14, v15 = useBinding(Vector2.zero)

	local v16, v17 = useTween(0, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), true, true)
	local mapped = v16:map(function(p)
		return 1 - p
	end)

	local v18, v19 = ReactFlow.useSpring({ start = 0, speed = 25, damper = 0.8 })

	local scale, v20 = useSpring(1, 0.5, 20, true)
	local thickness, v21 = useSpring(2, 0.5, 20, true)
	local color, v22 = useTween(Color3.fromRGB(145, 145, 145), TweenInfo.new(0.2, Enum.EasingStyle.Quad), true, true)

	local imageColor, v23 = useTween(Color3.fromRGB(88, 88, 88), TweenInfo.new(1, Enum.EasingStyle.Sine), true, true)

	local v24, v25 = useTween(v5 and 0 or 1, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), true, true)
	local v26 = useTransparencyModifier(v24)

	useEffect(function()
		local thread = task.delay(0.05 * (count - 1), function()
			v17(visible and 1 or 0)
		end)

		return function()
			if thread then
				task.cancel(thread)
			end
		end
	end, { count, visible })

	useEffect(function()
		v25(v5 and 0 or 1)
	end, { v5 })

	usePooledEvent(RunService.Heartbeat, function(p)
		v15(v14:getValue():Lerp(v12:getValue(), p * 10))
	end, {})

	usePooledEvent(mouse.Move, function()
		local current = ref.current

		if not current or not v10:getValue() or v5 then
			return
		end

		local absolutePosition = current.AbsolutePosition
		local absoluteSize = current.AbsoluteSize

		local v27 = (mouse.X - absolutePosition.X) / absoluteSize.X
		local v28 = (mouse.Y - absolutePosition.Y) / absoluteSize.Y

		v13(Vector2.new(math.round((v27 - 0.5) * 30 / 2) * 2 / 2, math.round((v28 - 0.5) * 30 / 2) * 2))
	end, { v5 })

	return createElement("Frame", {
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		Size = props.Size or UDim2.fromScale(v4, v4),
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder or props.count or 1,
		ZIndex = v10:map(function(p): number
			return if p then 2 else 1
		end)
	}, {
		content = createElement("TextButton", {
			Size = UDim2.fromScale(1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Selectable = true,
			Text = "",
			ref = ref,
			Position = mapped:map(function(p)
				return UDim2.fromScale(0.5, 0.5) + UDim2.fromOffset(0, 100 * p)
			end),
			[React.Event.MouseButton1Down] = function()
				v20(0.99)
				v21(4)
			end,
			[React.Event.MouseButton1Up] = function()
				v20(v10:getValue() and 1.05 or 1)
				v21(2)
				v8()

				if isGamepass and not v6 then
					v7()
					return
				end

				if v5 then
					return
				end

				if clicked then
					clicked()
				end
			end,
			[React.Event.MouseEnter] = function()
				if not v5 then
					v22(Color3.fromRGB(255, 255, 255))
					v23(Color3.fromRGB(255, 255, 255))
				end

				v20(1.05)

				v19({ target = 1 })
				v11(true)
			end,
			[React.Event.MouseLeave] = function()
				if not v5 then
					v22(Color3.fromRGB(145, 145, 145))
					v23(Color3.fromRGB(88, 88, 88))
				end

				v20(1)

				v19({ target = 0 })
				v13(Vector2.zero)
				v11(false)
			end
		}, {
			scale = createElement("UIScale", { Scale = scale }),
			innerContent = createElement("CanvasGroup", {
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				ClipsDescendants = true,
				BackgroundTransparency = 1,
				GroupTransparency = mapped
			}, {
				uIStroke = createElement("UIStroke", {
					Color = color,
					Thickness = thickness,
					Transparency = mapped
				}),
				uICorner = createElement("UICorner"),
				locked = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),
					BackgroundTransparency = v26(0.4),
					BorderSizePixel = 0,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 1),
					Visible = v24:map(function(p): boolean
						return p < 1
					end),
					Active = false,
					ZIndex = 5
				}, {
					list = createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 10)
					}),
					lock = createElement("ImageLabel", {
						Image = "rbxassetid://1197061307",
						ImageTransparency = v26(0),
						ScaleType = Enum.ScaleType.Fit,
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						BorderColor3 = Color3.fromRGB(27, 42, 53),
						Position = UDim2.fromScale(0.5, 0.35),
						Size = UDim2.fromScale(0.4, 0.4),
						LayoutOrder = 1,
						ZIndex = 10
					}, {
						uIAspectRatioConstraint1 = createElement("UIAspectRatioConstraint")
					}),
					textLabel = createElement("TextLabel", {
						FontFace = Font.new(
							"rbxasset://fonts/families/GothamSSm.json",
							Enum.FontWeight.Bold,
							Enum.FontStyle.Normal
						),
						Text = "Purchase \"Admin Gamepass\" to unlock!",
						TextColor3 = Color3.fromRGB(153, 153, 153),
						TextScaled = true,
						TextSize = 14,
						TextTransparency = v26(0.4),
						TextWrapped = true,
						AnchorPoint = Vector2.new(0.5, 1),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						BorderColor3 = Color3.fromRGB(0, 0, 0),
						BorderSizePixel = 0,
						Position = UDim2.fromScale(0.5, 1),
						Size = UDim2.fromScale(1, 0.3),
						LayoutOrder = 2
					}, {
						uIStroke = createElement("UIStroke", {
							Thickness = 4,
							Transparency = v26(0.8)
						})
					})
				}),
				background = createElement("ImageLabel", {
					Size = v18:map(function(p)
						return UDim2.fromScale(1.2 + p * 0.15, 1.2 + p * 0.15)
					end),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Image = typeof(background) == "string" and background or `rbxassetid://{background}`,
					ImageColor3 = imageColor,
					ScaleType = Enum.ScaleType.Crop,
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Selectable = false,
					ZIndex = 1,
					Position = v14:map(function(p)
						return UDim2.new(0.5, p.X * 0.6, 0.5, p.Y * 0.6)
					end)
				}),
				icon = createElement("ImageLabel", {
					Image = typeof(v3) == "string" and v3 or `rbxassetid://{v3}`,
					ScaleType = Enum.ScaleType.Fit,
					AnchorPoint = Vector2.new(0.5, 0.4),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Size = v18:map(function(p)
						return UDim2.fromScale(2 + p * 0.15, 2 + p * 0.15)
					end),
					ZIndex = 2,
					Position = v14:map(function(p)
						return UDim2.new(0.5, p.X, 0.5, p.Y)
					end)
				}),
				title = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 1),
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),
					BackgroundTransparency = 1,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Position = UDim2.fromScale(0.5, 1),
					Size = UDim2.fromScale(1, 0.25),
					ZIndex = 5
				}, {
					background = createElement("ImageLabel", {
						Image = "rbxassetid://18850792444",
						ImageColor3 = Color3.fromRGB(15, 17, 20),
						ImageTransparency = v18:map(function(p)
							return 1 - 0.7 * p
						end),
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(8, 0, 56, 56),
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = Color3.fromRGB(0, 0, 0),
						BackgroundTransparency = 1,
						BorderColor3 = Color3.fromRGB(0, 0, 0),
						BorderSizePixel = 0,
						Position = v18:map(function(p)
							return UDim2.fromScale(0.5, 0.5 + (1 - p))
						end),
						Size = UDim2.fromScale(1, 1),
						ZIndex = 5
					}),
					textLabel = createElement("TextLabel", {
						FontFace = Font.new(
							"rbxasset://fonts/families/GothamSSm.json",
							Enum.FontWeight.ExtraBold,
							Enum.FontStyle.Normal
						),
						Text = text,
						TextColor3 = Color3.fromRGB(255, 255, 255),
						TextScaled = true,
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = Color3.fromRGB(0, 0, 0),
						BackgroundTransparency = 1,
						BorderColor3 = Color3.fromRGB(0, 0, 0),
						BorderSizePixel = 0,
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromScale(1, 1),
						ZIndex = 6
					}, {
						uIStroke1 = createElement(
							"UIStroke",
							{ Color = Color3.fromRGB(102, 102, 102), Thickness = 4 },
							{
								uIGradient = createElement("UIGradient", {
									Color = ColorSequence.new({
										ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
										ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 40, 40))
									}),
									Rotation = 90
								})
							}
						),
						uIPadding = createElement("UIPadding", {
							PaddingBottom = UDim.new(0.1, 0),
							PaddingLeft = UDim.new(0, 25),
							PaddingRight = UDim.new(0, 25),
							PaddingTop = UDim.new(0.1, 0)
						})
					})
				})
			}),
			dropShadow = createElement("ImageLabel", {
				Image = "rbxassetid://9239716855",
				ImageTransparency = v16:map(function(p)
					return 1 - 0.8 * p
				end),
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(14, 14, 64, 24),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, 14, 1, 14),
				ZIndex = -1
			})
		})
	})
end

return MatchmakingPlayerCount