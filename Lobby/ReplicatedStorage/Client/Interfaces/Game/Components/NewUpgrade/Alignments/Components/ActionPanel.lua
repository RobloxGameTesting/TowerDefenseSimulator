local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Shared = ReplicatedStorage.Shared
local Packages = ReplicatedStorage.Packages

local BaseComponents = script.Parent.Parent.BaseComponents
local Components = Interfaces.Components
local components = Interfaces.Game.Components

local Hooks = Interfaces.Hooks

local React = require(Shared.UI.React)
local ReactFlow = require(Packages.ReactFlow)

local useGameStateValue = require(Hooks.useGameStateValue)
local useReactBindings = require(Hooks.useReactBindings)
local useSound = require(Hooks.useSound)
local useTowerReplicatorField = require(Hooks.useTowerReplicatorField)
local useTransparencyModifier = require(Hooks.useTransparencyModifier)
local useUserSetting = require(Hooks.useUserSetting)
local useViewportSize = require(Hooks.useViewportSize)

local AbilityAmmo = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewUpgrade.Alignments.Components.AbilityAmmo)

local Button = require(BaseComponents.Button)
local Container = require(BaseComponents.Container)
local ImageLabel = require(BaseComponents.ImageLabel)
require(ReplicatedStorage.Shared.Modules.Network.Server)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
local Icons = require(ReplicatedStorage.Shared.Data.Icons)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local TowerAbilityIcons = require(ReplicatedStorage.Shared.Modules.TowerAbilityIcons)

local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local Tooltip = require(Components.Tooltip)
local Ability = require(components.Ability)

local createElement = React.createElement
local useEffect = React.useEffect
local useBinding = React.useBinding
local useMemo = React.useMemo
local useRef = React.useRef
local joinBindings = React.joinBindings

local useSpring = ReactFlow.useSpring
local useAnimation = ReactFlow.useAnimation
local useSequenceAnimation = ReactFlow.useSequenceAnimation
local useGroupAnimation = ReactFlow.useGroupAnimation

local Spring = ReactFlow.Spring
local Tween = ReactFlow.Tween

local v = { Mark1Rocket = "Mark1" }

local function updateBindingIfChanged(object, callback, p: number, value: number?) -- 4 equivalent calls inferred from this helper
	if (value or 0) < math.abs(object:getValue() - p) then
		callback(p)
	end
end

local function getString(value) -- 4 equivalent calls inferred from this helper
	if value == nil then
		return nil
	end

	if typeof(value) == "string" then
		return value
	end

	if typeof(value) == "number" or typeof(value) == "boolean" then
		return (tostring(value))
	end

	return nil
end

local function getTarmacUnitIcon(p)
	p = getString(p) -- inferred equivalent call

	if not p then
		return "rbxassetid://6877509129"
	end

	local v2 = v[p] or p
	return Icons.Units[v2] or Icons.Units[v2:gsub("_", " ")] or "rbxassetid://6877509129"
end

local function getSelectionContentWidth(options) -- 1 equivalent call inferred from this helper
	local v2 = options and #options or 0

	if v2 <= 0 then
		return 0
	end

	return v2 * 56 + math.max(v2 - 1, 0) * 8
end

local memo = React.memo(function(props)
	local interval = props.Interval
	local startTick = props.StartTick
	local str = getString(props.UnitName or props.Name) -- inferred equivalent call
	local v2 = getString(props.DisplayName) or str -- inferred equivalent call
	local header = v2 and v2:gsub("_", " ")
	str = getString(str) -- inferred equivalent call
	local image

	if str then
		local v3 = v[str] or str
		image = Icons.Units[v3] or Icons.Units[v3:gsub("_", " ")] or "rbxassetid://6877509129"
	else
		image = "rbxassetid://6877509129"
	end

	local v3 = useGameStateValue("TimeScale")

	local v4, v5 = useSpring({ start = 0, speed = 15, damper = 0.8 })

	local text, v6 = useBinding(-1)

	local v7, v8 = useSpring({ start = 0, speed = 20, damping = 0.6 })

	local v9, v10 = useSpring({ start = 0, speed = 25, damping = 0.7 })

	useEffect(function()
		if not interval then
			return
		end

		local v11 = startTick + interval
		local v12 = 0

		local renderSteppedConnection = RunService.RenderStepped:Connect(function(_: number)
			local v13 = (1 - (interval - (v11 - ServerTicks.getTime())) / interval % 1) * interval

			local v14 = math.floor(v13)
			local target = 1 - v14 / interval

			if text:getValue() ~= v14 then
				v10({ force = 8 })
				v5({ target = target })
				v6(v14)

				v12 = target
			end

			if v13 < 0.6 and v12 ~= 0 then
				v8({ force = 8 })
				v5({ target = 0 })

				v12 = 0
			end
		end)

		return function()
			renderSteppedConnection:Disconnect()
		end
	end, { startTick, v3, interval })

	local name = useMemo(function()
		return HttpService:GenerateGUID()
	end, {})

	return createElement(Container, {
		Size = v7:map(function(p)
			return UDim2.fromOffset(56, 56) + UDim2.fromScale(p, p)
		end),
		BackgroundTransparency = 0.4,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		CornerRadiusScale = 1,
		AspectRatio = 1,
		StrokeColor = Color3.new(),
		StrokeThickness = 3,
		StrokeTransparency = 0.2,
		Transparency = props.Transparency,
		Visible = props.Transparency:map(function(p): boolean
			return p < 0.99
		end)
	}, {
		iconImage = createElement(ImageLabel, {
			Size = UDim2.fromScale(1.3, 1.3),
			Image = image,
			ZIndex = 3,
			CornerRadius = 10,
			Transparency = props.Transparency
		}),
		durationText = createElement(TextLabel, {
			Size = UDim2.fromOffset(0, 32),
			Position = v9:map(function(p)
				return UDim2.new(1, -8, 1 + p, -8)
			end),
			ZIndex = 4,
			Text = text,
			FontWeight = "Black",
			TextScaled = false,
			TextSize = 24,
			StrokeThickness = 2,
			StrokeTransparency = 0.2,
			Transparency = props.Transparency
		}),
		circularProgressFrame = createElement(Container, { Size = UDim2.new(1, 8, 1, 8) }, {
			leftCircularProgressFrame = createElement(
				Container,
				{
					Size = UDim2.new(0.5, 1, 1, 0),
					Position = UDim2.fromScale(0, 0.5),
					AnchorPoint = Vector2.new(0, 0.5),
					ClipsDescendants = true
				},
				{
					leftGradient = createElement(ImageLabel, {
						Size = UDim2.fromScale(2, 1),
						Position = UDim2.fromScale(0, 0),
						AnchorPoint = Vector2.new(0, 0),
						Image = "rbxasset://textures/ui/Controls/RadialFill@3x.png",
						ImageColor3 = v7:map(function(p)
							return Color3.fromRGB(85, 255, 127):Lerp(Color3.fromRGB(255, 255, 255), p * 10)
						end),
						GradientTransparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.5, 1),
							NumberSequenceKeypoint.new(0.501, 0),
							NumberSequenceKeypoint.new(1, 0)
						}),
						GradientRotation = v4:map(function(value)
							return 360 * -math.clamp(value, 0, 0.499)
						end),
						Transparency = props.Transparency
					})
				}
			),
			rightCircularProgressFrame = createElement(
				Container,
				{
					Size = UDim2.fromScale(0.5, 1),
					Position = UDim2.fromScale(1, 0.5),
					AnchorPoint = Vector2.new(1, 0.5),
					ClipsDescendants = true
				},
				{
					rightGradient = createElement(ImageLabel, {
						Size = UDim2.fromScale(2, 1),
						Position = UDim2.fromScale(1, 0),
						AnchorPoint = Vector2.new(1, 0),
						Image = "rbxasset://textures/ui/Controls/RadialFill@3x.png",
						ImageColor3 = v7:map(function(p)
							return Color3.fromRGB(85, 255, 127):Lerp(Color3.fromRGB(255, 255, 255), p * 10)
						end),
						GradientTransparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.5, 1),
							NumberSequenceKeypoint.new(0.501, 0),
							NumberSequenceKeypoint.new(1, 0)
						}),
						GradientRotation = v4:map(function(value)
							return 360 * -(math.clamp(value, 0.5, 1) - 0.5) + 180
						end),
						Transparency = props.Transparency
					})
				}
			)
		}),
		tooltip = header and createElement(Tooltip, { Name = name, Header = header })
	})
end, function(data, data2): boolean
	return data.Name == data2.Name
		and data.UnitName == data2.UnitName
		and data.DisplayName == data2.DisplayName
		and data.Interval == data2.Interval
		and data.StartTick == data2.StartTick
end)

local memo2 = React.memo(function(data)
	local locked = data.Locked
	local selected = data.Selected

	local v2 = useRef(false)

	local v3, v4 = useSpring({ start = 0, speed = 20, damping = 0.7 })

	local imageTransparency, v5 = useSpring({
		start = locked and 0 or 1,
		speed = 30,
		damping = 0.6
	})

	local v6, v7 = useGroupAnimation({
		enabled = useSequenceAnimation({
			{
				timestamp = 0,
				selectedTransparency = Tween({ target = 0, info = TweenInfo.new(0.15), delay = 0.4 }),
				overlayTransparency = Tween({ target = 0, info = TweenInfo.new(0.1) }),
				overlayIconSize = Spring({
					start = UDim2.fromScale(0.3, 0.3),
					target = UDim2.fromScale(0.7, 0.7),
					speed = 18,
					damper = 0.6
				}),
				overlayIconPosition = Tween({
					start = UDim2.fromScale(0.5, 0.8),
					target = UDim2.fromScale(0.5, 0.5),
					info = TweenInfo.new(0.15)
				})
			},
			{
				timestamp = 0.35,
				overlayTransparency = Tween({ target = 1, info = TweenInfo.new(0.2) }),
				overlayIconPosition = Tween({
					target = UDim2.fromScale(0.5, 0.8),
					info = TweenInfo.new(0.3)
				})
			}
		}),
		disabled = useAnimation({
			selectedTransparency = Tween({ target = 1, info = TweenInfo.new(0.15) }),
			overlayTransparency = Tween({ target = 1, info = TweenInfo.new(0.15) })
		})
	}, {
		overlayTransparency = 1,
		overlayIconPosition = UDim2.fromScale(0.5, 0.5),
		overlayIconSize = UDim2.fromScale(0.65, 0.65),
		selectedTransparency = 1
	})

	useEffect(function()
		v7(selected and "enabled" or "disabled")
	end, { selected })

	useEffect(function()
		v5({
			target = locked and 0 or 1
		})
	end, { locked })

	useReactBindings(function(p)
		local transitionPosition = data.TransitionPosition

		if transitionPosition < p and not v2.current then
			v4({ force = 5 })
			v2.current = true
		elseif p < transitionPosition and v2.current then
			v2.current = false
		end
	end, { data.TransitionProgress })

	local name = useMemo(function()
		return HttpService:GenerateGUID()
	end, {})

	return createElement(Container, {
		Size = UDim2.fromOffset(56, 56),
		LayoutOrder = data.LayoutOrder
	}, {
		button = createElement(Button, {
			Position = v3:map(function(p)
				return UDim2.fromScale(0.5, 0.5) + UDim2.fromScale(0, p)
			end),
			BackgroundColor3 = Color3.fromRGB(29, 29, 29),
			BackgroundTransparency = 0.25,
			CornerRadius = 8,
			StrokeColor = selected and Color3.new(1, 1, 1) or Color3.fromRGB(180, 180, 180),
			StrokeThickness = selected and 2 or 1,
			AutoButtonAnimate = true,
			HoverSizeScale = 1.1,
			DepressSizeScale = 0.9,
			Transparency = data.Transparency,
			Visible = data.Transparency:map(function(p): boolean
				return p < 0.99
			end),
			PressSound = "New Click",
			HoverSound = "HoverHotbar",
			[React.Event.Activated] = function()
				if locked or selected then
					return
				end

				if data[React.Event.Activated] then
					data[React.Event.Activated]()
				end
			end
		}, {
			iconLabel = createElement(ImageLabel, {
				Size = UDim2.fromScale(0.95, 0.95),
				Position = imageTransparency:map(function(p)
					return UDim2.fromScale(0.5, 0.5 - (1 - p) * 0.2)
				end),
				CornerRadius = 8,
				Transparency = data.Transparency,
				Image = typeof(data.Icon) == "number" and `rbxassetid://{data.Icon}` or data.Icon,
				ImageTransparency = imageTransparency:map(function(p)
					return 1 - p
				end)
			}),
			selectedStatusLabel = createElement(ImageLabel, {
				Size = UDim2.fromOffset(24, 24),
				Position = v6.selectedTransparency:map(function(p)
					return UDim2.new(1, -12, p / 5 - 0.02, 0)
				end),
				AnchorPoint = Vector2.new(0.5, 0.5),
				ZIndex = 3,
				Image = "rbxassetid://15303988233",
				ImageTransparency = v6.selectedTransparency,
				Transparency = data.Transparency,
				Visible = v6.selectedTransparency:map(function(p): boolean
					return p < 0.99
				end)
			}),
			selectedOverlayFrame = createElement(Container, {
				BackgroundTransparency = v6.overlayTransparency:map(function(p)
					return 0.6 * p + 0.4
				end),
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				ZIndex = 2,
				CornerRadius = 8,
				ClipsDescendants = true,
				Transparency = data.Transparency,
				Visible = v6.overlayTransparency:map(function(p): boolean
					return p < 0.99
				end)
			}, {
				selectedIcon = createElement(ImageLabel, {
					Size = v6.overlayIconSize,
					Position = v6.overlayIconPosition,
					ZIndex = 3,
					Image = "rbxassetid://15303988233",
					ImageTransparency = v6.overlayTransparency
				})
			}),
			lockOverlayFrame = createElement(Container, {
				BackgroundTransparency = imageTransparency:map(function(p)
					return 0.4 * p + 0.6
				end),
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				ZIndex = 2,
				CornerRadius = 8,
				Transparency = data.Transparency,
				Visible = imageTransparency:map(function(p): boolean
					return p < 0.99
				end)
			}, {
				lockIcon = createElement(ImageLabel, {
					Size = imageTransparency:map(function(p)
						p /= 5
						return UDim2.fromScale(0.65 + p, 0.65 + p)
					end),
					ImageTransparency = imageTransparency,
					ZIndex = 3,
					Image = "rbxassetid://1197061307",
					Transparency = data.Transparency
				})
			}),
			titleLabel = createElement(TextLabel, {
				Size = UDim2.fromScale(1.2, 0.3),
				Position = UDim2.fromScale(0.5, 1),
				ZIndex = 3,
				Text = data.Title,
				FontWeight = "Bold",
				StrokeColor = Color3.fromRGB(0, 0, 0),
				StrokeThickness = 3,
				StrokeTransparency = 0.2,
				Transparency = data.Transparency
			}),
			tooltip = data.Tooltip and createElement(Tooltip, {
				Name = name,
				Header = data.Tooltip.Header,
				Subject = data.Tooltip.Subject,
				Content = data.Tooltip.Content
			})
		})
	})
end, function(data, data2): boolean
	return data.Icon == data2.Icon
		and data.Locked == data2.Locked
		and data.Selected == data2.Selected
		and data.LayoutOrder == data2.LayoutOrder
		and data.Tooltip == data2.Tooltip
		and data.TransitionProgress == data2.TransitionProgress
		and data.TransitionPosition == data2.TransitionPosition
end)

local memo3 = React.memo(function(props)
	local v2 = useUserSetting("Show Tower Options", false)

	local reference = useRef()
	local v3, v4 = useBinding(1)

	local v5, v6 = useBinding(0)
	local v7 = getSelectionContentWidth(props.Options) + 6 -- inferred equivalent call

	local ref = useRef()

	local v8, v9 = useBinding(false)
	local v10 = useRef(nil)
	local v11 = useRef(0)

	local v12 = useViewportSize()

	useEffect(function()
		v11.current += 1
		local current = v11.current

		task.defer(function()
			if v11.current ~= current then
				return
			end

			if reference.current then
				local v13 = v12.X - reference.current.AbsolutePosition.X
				local value = v5:getValue()
				local v14

				if value > 0 then
					v14 = reference.current.AbsoluteSize.X / value
				else
					v14 = v3:getValue()
				end

				local v15 = (v14 <= 0 or v14 ~= v14) and 1 or v14
				updateBindingIfChanged(v3, v4, v15, 0.001) -- inferred equivalent call
				local v16 = math.max(v13, 0) / v15 - 10

				updateBindingIfChanged(v5, v6, math.max(v16, 0), 0.5) -- inferred equivalent call
			else
				updateBindingIfChanged(v5, v6, 0) -- inferred equivalent call
			end
		end)
	end, { v12 })

	useEffect(function()
		local current = ref.current

		if not current then
			return
		end

		local v13 = props.Options and #props.Options or 0

		if v13 <= 0 then
			return
		end

		local v14 = v7
		local x = current.CanvasPosition.X
		local x2 = current.AbsoluteSize.X
		local v15 = math.max(v14 - x2, 0)

		if v15 <= 0 then
			return
		end

		local v16 = v14 / v13

		local v17 = math.clamp((props.Selected - 1.3) * v16, 0, v15)

		local v18 = x + x2

		local v19 = v17 + v16 * 1.3

		if x <= v17 and v19 <= v18 or math.abs(x - v17) <= 1 then
			return
		end

		if v10.current then
			v10.current:Cancel()
			v10.current = nil
		end

		local tween = TweenService:Create(current, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
			CanvasPosition = Vector2.new(v17, 0)
		})

		local completedConnection = nil
		completedConnection = tween.Completed:Connect(function()
			if completedConnection then
				completedConnection:Disconnect()
			end

			if v10.current == tween then
				v10.current = nil
			end
		end)

		v10.current = tween
		tween:Play()

		return function()
			if completedConnection then
				completedConnection:Disconnect()
			end

			if v10.current == tween then
				v10.current = nil
			end

			tween:Cancel()
		end
	end, { props.Selected, v7 })

	local v13 = useRef({ type = nil, time = -1 })

	local v14, v15 = useBinding(false)

	local transitionProgress, v16 = useSpring({ start = 0, speed = 22, damping = 0.6 })

	local v17 = useSound("Click", true)

	useEffect(function()
		if v2 and not v14:getValue() then
			v15(true)
		end
	end, { v2 })

	local function setShowOptions(flag: boolean) -- 2 equivalent calls inferred from this helper
		local v18 = v2 and true or flag

		if v14:getValue() ~= v18 then
			v15(v18)
		end
	end

	useReactBindings(function(p)
		v16({
			target = (v2 or p) and 1 or 0
		})
	end, { v14 }, { v2 })

	useReactBindings(function(p)
		local v18 = p - 30 < v7

		if v8:getValue() ~= v18 then
			v9(v18)
		end
	end, { v5 }, { v7 })

	local children = {}

	if props.Options then
		for k, option in pairs(props.Options) do
			local name = option.Name
			local v18 = {}
			v18.LayoutOrder = k
			local locked

			if option.Locked == nil then
				locked = option.Level > props.Level
			else
				locked = option.Locked
			end

			v18.Locked = locked
			v18.Selected = props.Selected == k

			v18.Icon = option.Icon
			v18.Title = not props.HideOptionNames and option.Name

			v18.Tooltip = option.Tooltip

			v18.TransitionProgress = transitionProgress
			v18.TransitionPosition = (k - 0.5) / #props.Options

			v18.Transparency = props.Transparency

			v18[React.Event.Activated] = function()
				if props.OnSelected then
					props.OnSelected(k, option)
				end
			end

			children[name] = createElement(memo2, v18)
		end
	end

	return createElement(Container, {}, {
		expandingFrameHitbox = createElement(Container, {
			Size = joinBindings({ v5, transitionProgress }):map(function(list)
				local v18 = math.max(list[1] - 30, 0)
				local item = list[2]
				local v19 = math.min(v18, v7 + 7) * item

				local v20 = 13 + (1 - item) * 6
				local v21 = 8 * item
				local v22 = v20 + v19 + v21
				local v23

				if item > 0.01 then
					v23 = v22 + 18
				else
					v23 = v22 - 8
				end

				return UDim2.new(1, v23, 1.25, 0)
			end),
			Position = UDim2.fromScale(-0.05, 0.5),
			AnchorPoint = Vector2.new(0, 0.5),
			Active = true,
			Selectable = false,
			[React.Event.MouseEnter] = function()
				local value = transitionProgress:getValue()

				if value > 0.01 and value < 0.99 or v13.current.type == "manual" then
					return
				end

				v13.current = { type = "auto", time = tick() }

				if not v2 then
					if v14:getValue() ~= true then
						v15(true)
					end

					v17()
				end
			end,
			[React.Event.MouseLeave] = function()
				local time = v13.current.time
				task.wait(2)

				if v13.current.type == "auto" and v13.current.time == time then
					setShowOptions(false) -- inferred equivalent call
				end
			end
		}),
		expandingFrame = createElement(Container, {
			Size = v5:map(function(p)
				return UDim2.new(0, p, 1, 0)
			end),
			Position = UDim2.fromScale(1, 0),
			AnchorPoint = Vector2.new(0, 0),
			BackgroundColor3 = Color3.new(1, 1, 1),
			reference = reference
		}, {
			uiPadding = createElement("UIPadding", { PaddingLeft = UDim.new(0, 10) }),
			uiListLayout = createElement("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = v8:map(function(p)
					return p and Enum.VerticalAlignment.Top or Enum.VerticalAlignment.Center
				end),
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = transitionProgress:map(function(p)
					return UDim.new(0, 8 * p)
				end)
			}),
			expandButton = createElement(Button, {
				Size = transitionProgress:map(function(p)
					return UDim2.new(0, 13 + (1 - p) * 6, 1, 0)
				end),
				Position = UDim2.fromScale(0, 0.5),
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 0.5,
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				LayoutOrder = transitionProgress:map(function(p): number
					return if p > 0.01 then 2 else 0
				end),
				Image = "rbxassetid://18961120434",
				ImageSize = UDim2.fromScale(0.5, 0.18),
				ImageScaleType = Enum.ScaleType.Fit,
				ImageRotation = transitionProgress:map(function(p)
					return 180 * p
				end),
				CornerRadius = transitionProgress:map(function(p): number
					return if p > 0.01 then 4 else 5
				end),
				Transparency = props.Transparency,
				AutoButtonAnimate = true,
				PressSound = "Click",
				HoverSound = "HoverHotbar",
				Visible = not v2,
				[React.Event.Activated] = function()
					if v2 or v14:getValue() then
						setShowOptions(false) -- inferred equivalent call
						v13.current = { type = nil, time = -1 }
					else
						if v14:getValue() ~= true then
							v15(true)
						end

						v13.current = { type = "manual", time = tick() }
					end
				end
			}),
			choicesFrame = createElement(Container, {
				Size = joinBindings({ v5, transitionProgress }):map(function(list)
					local item = list[2]

					local v18 = list[1] - 30
					local v19 = v7 + 7

					local v20 = math.min(math.max(v18, 0), v19) * item

					return UDim2.new(0, v20, 0.8, 0)
				end),
				Visible = transitionProgress:map(function(p): boolean
					return p > 0.01
				end),
				LayoutOrder = 1
			}, {
				scrollingFrame = createElement("ScrollingFrame", {
					Size = UDim2.fromScale(1, 1.8),
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					CanvasSize = UDim2.new(0, v7, 1, 0),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ScrollBarThickness = 6,
					ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
					ScrollBarImageTransparency = joinBindings({ props.Transparency, v8 }):map(function(list)
						local item = list[1]
						return (list[2] and 0 or 1) + (item or 0)
					end),
					ref = ref
				}, {
					uiPadding = createElement("UIPadding", {
						PaddingLeft = UDim.new(0, 3),
						PaddingRight = UDim.new(0, 3)
					}),
					uiListLayout = createElement("UIListLayout", {
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 8)
					}),
					selectionButtons = createElement(React.Fragment, {}, children)
				})
			})
		})
	})
end, function(data, data2)
	return data.Level == data2.Level
		and data.Selected == data2.Selected
		and data.HideOptionNames == data2.HideOptionNames
		and data.Transparency == data2.Transparency
		and tbl.deepCompare(data.Options or {}, data2.Options or {})
end)

local memo4 = React.memo(function(props)
	local v2 = props.Options and props.Options[props.Selected]

	local v3, v4 = useSpring({ start = 0, speed = 25, damping = 0.7 })

	useEffect(function()
		if v2 then
			v4({ force = 15 })
		end
	end, { props.Selected, v2 and v2.Name })

	local interval = props.Interval
	local startTick = props.StartTick or 0

	local v5 = useGameStateValue("TimeScale")

	local v6, v7 = useSpring({ start = 0, speed = 15, damper = 0.7 })

	local text, v8 = useBinding(-1)

	local v9, v10 = useSpring({ start = 0, speed = 20, damping = 0.6 })

	local v11, v12 = useSpring({ start = 0, speed = 25, damping = 0.7 })

	useEffect(function()
		if not interval then
			return
		end

		local v13 = startTick + interval
		local v14 = 0

		local renderSteppedConnection = RunService.RenderStepped:Connect(function(_: number)
			local v15 = (1 - (interval - (v13 - ServerTicks.getTime())) / interval % 1) * interval

			local v16 = math.floor(v15)
			local target = 1 - v16 / interval

			if text:getValue() ~= v16 then
				v12({ force = 8 })
				v7({ target = target })
				v8(v16)

				v14 = target
			end

			if v15 < 0.6 and v14 ~= 0 then
				v10({ force = 8 })
				v7({ target = 0 })

				v14 = 0
			end
		end)

		return function()
			v8(-1)
			v7({ target = 0 })
			renderSteppedConnection:Disconnect()
		end
	end, { startTick, v5, interval })

	local v13, v14 = useSpring({ start = 0, speed = 30, damping = 0.7 })

	useEffect(function()
		v14({ target = 1 })
	end, {})

	return createElement(Container, {
		Size = joinBindings({ v9, v13 }):map(function(list)
			local item = list[1]
			local item2 = list[2]
			return UDim2.fromOffset(64 * item2, 64 * item2) + UDim2.fromScale(item, item)
		end),
		BackgroundTransparency = 0.5,
		BackgroundColor3 = Color3.fromRGB(39, 39, 39),
		CornerRadius = 8,
		AspectRatio = 1,
		LayoutOrder = props.LayoutOrder,
		Transparency = props.Transparency,
		Visible = props.Transparency:map(function(p): boolean
			return p < 0.99
		end)
	}, {
		progressGradientFrame = createElement(Container, {
			Size = UDim2.new(1, -2, 1, -2),
			CornerRadius = 8,
			StrokeColor = v9:map(function(p)
				return Color3.fromRGB(85, 255, 127):Lerp(Color3.fromRGB(255, 255, 255), p * 10)
			end),
			StrokeThickness = 4,
			StrokeTransparency = 0,
			StrokeGradientOffset = v6:map(function(p)
				return Vector2.new(0, p - 0.5)
			end),
			StrokeGradientRotation = 90,
			StrokeGradientColor = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(0.505, Color3.fromRGB(0, 0, 0)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
			}),
			StrokeGradientTransparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(0.505, 0.4),
				NumberSequenceKeypoint.new(1, 0.4)
			}),
			Transparency = props.Transparency
		}),
		iconLabel = createElement(ImageLabel, {
			Size = joinBindings({ v3, v9 }):map(function(list)
				local v15 = (-list[1] + list[2]) * 1.2
				return UDim2.fromScale(0.95, 0.95) + UDim2.fromScale(v15, v15)
			end),
			Image = v2 and `rbxassetid://{v2.Icon}` or "",
			ImageTransparency = v3:map(function(p)
				return p * 3
			end),
			CornerRadius = 8,
			Transparency = props.Transparency
		}),
		titleText = not props.HideSelectedName and createElement(TextLabel, {
			Size = UDim2.fromScale(1.2, 0.3),
			Position = v3:map(function(p)
				return UDim2.fromScale(0.5, 1 + p / 1.3)
			end),
			ZIndex = 3,
			Text = v2 and v2.Name or props.Title,
			FontWeight = "Black",
			StrokeThickness = 3,
			StrokeTransparency = 0.2,
			Transparency = props.Transparency
		}),
		durationText = props.HideSelectedName and createElement(TextLabel, {
			Size = UDim2.fromScale(1, 0.3),
			Position = joinBindings({ v3, v11 }):map(function(list)
				local v15 = list[1] + list[2]
				return UDim2.fromScale(0.5, 0.98 + v15 / 1.3)
			end),
			ZIndex = 3,
			Text = text,
			FontWeight = "Black",
			TextScaled = false,
			TextSize = 24,
			StrokeThickness = 2,
			StrokeTransparency = 0.2,
			Transparency = props.Transparency
		}),
		selectionGroup = props.Options and createElement(memo3, {
			Level = props.Level,
			Selected = props.Selected,
			Options = props.Options,
			HideOptionNames = props.HideOptionNames,
			Transparency = props.Transparency,
			OnSelected = props.OnSelected
		})
	})
end, function(data, data2)
	local v2

	if
		data.Level == data2.Level
		and data.Name == data2.Name
		and data.LayoutOrder == data2.LayoutOrder
		and data.Selected == data2.Selected
		and data.Interval == data2.Interval
		and data.StartTick == data2.StartTick
	then
		v2 = data.Options == data2.Options or tbl.deepCompare(data.Options or {}, data2.Options or {})

		if v2 then
			if data.HideSelectedName == data2.HideSelectedName then
				return data.HideOptionNames == data2.HideOptionNames
			end

			return false
		end
	else
		return false
	end

	return v2
end)

local memo5 = React.memo(function(props)
	local v2 = props.Options and props.Options[props.Selected]

	local v3, v4 = useSpring({ start = 0, speed = 25, damping = 0.7 })

	useEffect(function()
		if v2 then
			v4({ force = 15 })
		end
	end, { props.Selected, v2 and v2.Name })

	local interval = props.Interval
	local startTick = props.StartTick or 0

	local v5 = useGameStateValue("TimeScale")

	local v6, v7 = useSpring({ start = 0, speed = 15, damper = 0.7 })

	local text, v8 = useBinding(-1)

	local v9, v10 = useSpring({ start = 0, speed = 20, damping = 0.6 })

	local v11, v12 = useSpring({ start = 0, speed = 25, damping = 0.7 })

	useEffect(function()
		if not interval then
			return
		end

		local v13 = startTick + interval
		local v14 = 0

		local renderSteppedConnection = RunService.RenderStepped:Connect(function(_: number)
			local v15 = (1 - (interval - (v13 - ServerTicks.getTime())) / interval % 1) * interval

			local v16 = math.floor(v15)
			local target = 1 - v16 / interval

			if text:getValue() ~= v16 then
				v12({ force = 8 })
				v7({ target = target })
				v8(v16)

				v14 = target
			end

			if v15 < 0.6 and v14 ~= 0 then
				v10({ force = 8 })
				v7({ target = 0 })

				v14 = 0
			end
		end)

		return function()
			v8(-1)
			v7({ target = 0 })
			renderSteppedConnection:Disconnect()
		end
	end, { startTick, v5, interval })

	local v13, v14 = useSpring({ start = 0, speed = 30, damping = 0.7 })

	useEffect(function()
		v14({ target = 1 })
	end, {})

	return createElement(Container, {
		Size = joinBindings({ v9, v13 }):map(function(list)
			local item = list[1]
			local item2 = list[2]
			return UDim2.fromOffset(64 * item2, 64 * item2) + UDim2.fromScale(item, item)
		end),
		BackgroundTransparency = 0.5,
		BackgroundColor3 = Color3.fromRGB(39, 39, 39),
		CornerRadius = 8,
		AspectRatio = 1,
		LayoutOrder = props.LayoutOrder,
		Transparency = props.Transparency,
		Visible = props.Transparency:map(function(p): boolean
			return p < 0.99
		end)
	}, {
		progressGradientFrame = createElement(Container, {
			Size = UDim2.new(1, -2, 1, -2),
			CornerRadius = 8,
			StrokeColor = v9:map(function(p)
				return Color3.fromRGB(85, 255, 127):Lerp(Color3.fromRGB(255, 255, 255), p * 10)
			end),
			StrokeThickness = 4,
			StrokeTransparency = 0,
			StrokeGradientOffset = v6:map(function(p)
				return Vector2.new(0, p - 0.5)
			end),
			StrokeGradientRotation = 90,
			StrokeGradientColor = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(0.505, Color3.fromRGB(0, 0, 0)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
			}),
			StrokeGradientTransparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(0.505, 0.4),
				NumberSequenceKeypoint.new(1, 0.4)
			}),
			Transparency = props.Transparency
		}),
		iconLabel = createElement(ImageLabel, {
			Size = v3:map(function(p)
				return UDim2.fromScale(0.95, 0.95) + UDim2.fromScale(p, p)
			end),
			Image = v2 and `rbxassetid://{v2.Icon}` or "",
			ImageTransparency = v3:map(function(p)
				return p * 3
			end),
			CornerRadius = 8,
			Transparency = props.Transparency
		}),
		titleText = createElement(TextLabel, {
			Size = UDim2.fromScale(1.2, 0.3),
			Position = v3:map(function(p)
				return UDim2.fromScale(0.5, 1 + p / 1.3)
			end),
			ZIndex = 3,
			Text = v2 and v2.Name or props.Title,
			FontWeight = "Black",
			StrokeThickness = 3,
			StrokeTransparency = 0.2,
			Transparency = props.Transparency,
			Visible = text:map(function(p): boolean
				return not props.HideSelectedName and p <= -1
			end)
		}),
		durationText = createElement(TextLabel, {
			Size = UDim2.fromScale(1, 0.3),
			Position = joinBindings({ v3, v11 }):map(function(list)
				local v15 = list[1] / 2 + list[2]
				return UDim2.fromScale(0.5, 0.98 + v15 / 1.3)
			end),
			ZIndex = 3,
			Text = text,
			FontWeight = "Black",
			TextScaled = false,
			TextSize = 24,
			StrokeThickness = 2,
			StrokeTransparency = 0.2,
			Transparency = props.Transparency,
			Visible = text:map(function(p)
				return props.HideSelectedName or p > -1
			end)
		}),
		selectionGroup = props.Options and createElement(memo3, {
			Level = props.Level,
			Selected = props.Selected,
			Options = props.Options,
			HideOptionNames = props.HideOptionNames,
			Transparency = props.Transparency,
			OnSelected = props.OnSelected
		})
	})
end, function(data, data2)
	local v2

	if
		data.Level == data2.Level
		and data.Name == data2.Name
		and data.LayoutOrder == data2.LayoutOrder
		and data.Selected == data2.Selected
		and data2.Interval == data.Interval
		and data2.StartTick == data.StartTick
	then
		v2 = data.Options == data2.Options or tbl.deepCompare(data.Options or {}, data2.Options or {})

		if v2 then
			if data.HideSelectedName == data2.HideSelectedName then
				return data.HideOptionNames == data2.HideOptionNames
			end

			return false
		end
	else
		return false
	end

	return v2
end)

local memo6 = React.memo(function(props)
	local v2 = props.Options and props.Options[props.Selected]
	local state = props.IconByState and props.IconByState.State
	local v3

	if state then
		v3 = props.Model
	end

	local v4 = useTowerReplicatorField(v3, state or "", nil)
	local icon = TowerAbilityIcons.resolveStateIcon(props.IconByState, v4, props.Icon)

	local v5, v6 = useSpring({ start = 0, speed = 25, damping = 0.7 })

	useEffect(function()
		if v2 then
			v6({ force = 15 })
		end
	end, { props.Selected, v2 and v2.Name })

	local scale, v7 = useSpring({ start = 0, speed = 30, damping = 0.7 })

	useEffect(function()
		v7({ target = 1 })
	end, {})

	local v8 = {
		Size = scale:map(function(p)
			return UDim2.fromOffset(64 * p, 92 * p)
		end),
		BackgroundTransparency = 1,
		BackgroundColor3 = Color3.fromRGB(39, 39, 39),
		CornerRadius = 8,
		LayoutOrder = props.LayoutOrder,
		Scale = scale,
		Visible = props.Transparency:map(function(p): boolean
			return p < 0.99
		end)
	}

	local v9 = {
		Size = UDim2.fromOffset(66, 66),
		Position = v5:map(function(p)
			return UDim2.new(0.5, 0, 0, 32) + UDim2.fromScale(0, p)
		end),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Name = props.Name,
		DisplayName = props.DisplayName,
		Description = props.Description,
		TowerName = props.TowerName,
		TowerDisplayName = props.TowerDisplayName,
		Model = props.Model,
		Icon = 0,
		Price = 0,
		ForcedLocked = 0,
		CoolDown = 0,
		Callback = 0,
		DisableOnGameState = true,
		TransparencyModifier = 0
	}

	icon = v2 and v2.Icon or icon
	v9.Icon = icon
	v9.Price = props.Price
	v9.ForcedLocked = props.ForcedLocked

	v9.CoolDown = props.CoolDown
	v9.Callback = props.OnActivated

	v9.TransparencyModifier = props.Transparency
	return createElement(Container, v8, {
		abilityButton = createElement(Ability, v9),
		selectionGroup = props.Options and createElement(memo3, {
			Level = props.Level,
			Selected = props.Selected,
			Options = props.Options,
			HideOptionNames = props.HideOptionNames,
			Transparency = props.Transparency,
			OnSelected = props.OnSelected
		})
	})
end, function(data, data2)
	if
		data.Level == data2.Level
		and data.Selected == data2.Selected
		and data.LayoutOrder == data2.LayoutOrder
		and data.Icon == data2.Icon
		and data.IconByState == data2.IconByState
		and data.CoolDown == data2.CoolDown
		and data.Price == data2.Price
		and data.Model == data2.Model
		and data.Name == data2.Name
		and data.DisplayName == data2.DisplayName
		and data.Description == data2.Description
		and data.TowerName == data2.TowerName
		and data.TowerDisplayName == data2.TowerDisplayName
		and data.ForcedLocked == data2.ForcedLocked
	then
		return (data.Options == data2.Options or tbl.deepCompare(data.Options or {}, data2.Options or {}))
			and data.HideOptionNames == data2.HideOptionNames
	end

	return false
end)

local function ActionRow(props)
	local v2 = math.max(64, props.itemCount * props.itemSize + math.max(props.itemCount - 1, 0) * 16)

	local ref = useRef(nil)
	local v3, v4 = useBinding(v2)
	local v5 = useViewportSize()

	useEffect(function()
		local current = ref.current

		if not current then
			return
		end

		local function updateWidth() -- 1 equivalent call inferred from this helper
			local v6 = current.AbsoluteSize.X / v3:getValue()

			if v6 <= 0 then
				return
			end

			local v7 = (v5.X - current.AbsolutePosition.X - 8) / v6

			updateBindingIfChanged(v3, v4, math.clamp(v7, 64, v2), 0.5) -- inferred equivalent call
		end

		local absolutePositionChangedConnection = current:GetPropertyChangedSignal("AbsolutePosition"):Connect(updateWidth)
		local absoluteSizeChangedConnection = current:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateWidth)
		updateWidth() -- inferred equivalent call
		return function()
			absolutePositionChangedConnection:Disconnect()
			absoluteSizeChangedConnection:Disconnect()
		end
	end, { v2, v3, v5 })

	return createElement("Frame", {
		Size = v3:map(function(p)
			return UDim2.fromOffset(p, props.height)
		end),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
		ref = ref
	}, {
		layout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 16),
			Wraps = true
		}),
		children = createElement(React.Fragment, {}, props.children)
	})
end

local memo7 = React.memo(function(p)
	if next(p.Units) == nil then
		return nil
	end

	local children = {}

	for k, unit in pairs(p.Units) do
		children[unit.Name or k] = createElement("Frame", {
			Size = UDim2.fromOffset(56, 56),
			BackgroundTransparency = 1,
			LayoutOrder = unit.LayoutOrder or k
		}, {
			indicator = createElement(memo, {
				Name = unit.Name,
				UnitName = unit.UnitName,
				DisplayName = unit.DisplayName,
				Interval = unit.Interval,
				StartTick = unit.StartTick,
				Transparency = p.Transparency
			})
		})
	end

	return createElement(ActionRow, {
		height = 56,
		itemSize = 56,
		itemCount = #p.Units,
		layoutOrder = 0
	}, children)
end)

local memo8 = React.memo(function(props)
	local v2 = useGameStateValue("TimeScale")

	local progressPercent, v3 = useSpring({ start = 0, speed = 15, damper = 0.7 })

	local timeLeft, v4 = useBinding(-1)

	local bounceSpring, v5 = useSpring({ start = 0, speed = 20, damping = 0.6 })

	local durationBounceSpring, v6 = useSpring({ start = 0, speed = 25, damping = 0.7 })

	local interval = props.Interval
	local startTick = props.StartTick or 0
	local ammo = props.Ammo or 0
	local maxAmmo = props.MaxAmmo or 0

	useEffect(function()
		if interval and not (maxAmmo <= ammo) then
			local v7 = startTick + interval
			local v8 = 0

			local renderSteppedConnection = nil
			renderSteppedConnection = RunService.RenderStepped:Connect(function(_: number)
				if maxAmmo <= ammo then
					renderSteppedConnection:Disconnect()
					return
				end

				local v9 = (1 - (interval - (v7 - ServerTicks.getTime())) / interval % 1) * interval

				local v10 = math.floor(v9)
				local target = 1 - v10 / interval

				if timeLeft:getValue() ~= v10 then
					v6({ force = 8 })
					v3({ target = target })
					v4(v10)

					v8 = target
				end

				if v9 < 0.6 and v8 ~= 0 then
					v5({ force = 15 })
					v3({ target = 0 })
					v8 = 0
				end
			end)

			return function()
				v5({ force = 15 })
				v3({ target = 0 })

				v4(-1)
				v3({ target = 0 })
				renderSteppedConnection:Disconnect()
			end
		end

		v4(-1)
		v3({ target = 0 })
	end, { ammo, maxAmmo, startTick, v2, interval })

	return createElement(AbilityAmmo, {
		LayoutOrder = props.LayoutOrder,
		Ammo = ammo,
		MaxAmmo = maxAmmo,
		ProgressPercent = progressPercent,
		TimeLeft = timeLeft,
		Icon = props.Icon,
		Name = props.Name,
		DisplayName = props.DisplayName,
		Description = props.Description,
		TowerName = props.TowerName,
		TowerDisplayName = props.TowerDisplayName,
		Model = props.Model,
		Transparency = props.Transparency,
		OnSelected = props.OnSelected,
		ForcedLocked = props.ForcedLocked,
		OnActivated = function(...)
			if ammo <= 0 then
				v5({ force = 15 })
				return false
			end

			return props.OnActivated(...)
		end,
		bounceSpring = bounceSpring,
		durationBounceSpring = durationBounceSpring
	})
end, function(data, data2): boolean
	if
		data.Ammo == data2.Ammo
		and data.MaxAmmo == data2.MaxAmmo
		and data.LayoutOrder == data2.LayoutOrder
		and data.Interval == data2.Interval
		and data.StartTick == data2.StartTick
		and data.DisplayName == data2.DisplayName
		and data.Description == data2.Description
		and data.TowerName == data2.TowerName
		and data.TowerDisplayName == data2.TowerDisplayName
	then
		return data.ForcedLocked == data2.ForcedLocked
	end

	return false
end)

local function fn(props)
	if next(props.Abilities) == nil then
		return nil
	end

	local children = {}

	for k, v2 in pairs(props.Abilities or {}) do
		if v2.Ammo then
			children[v2.Name or k] = createElement(memo8, {
				Level = v2.Level,
				Selected = v2.Selected,
				LayoutOrder = v2.LayoutOrder or k,
				Ammo = v2.Ammo,
				MaxAmmo = v2.MaxAmmo,
				Interval = v2.Interval,
				StartTick = v2.StartTick,
				Icon = v2.Icon,
				Name = v2.Name,
				DisplayName = v2.DisplayName,
				Description = v2.Description,
				TowerName = props.TowerName,
				TowerDisplayName = props.TowerDisplayName,
				Model = v2.Model,
				Price = v2.Price,
				CoolDown = v2.CoolDown,
				ForcedLocked = v2.ForcedLocked,
				Options = v2.Options,
				HideOptionNames = v2.HideOptionNames,
				OnSelected = v2.OnSelected,
				OnActivated = v2.OnActivated,
				Transparency = props.Transparency
			})
		else
			children[v2.Name or k] = createElement(memo6, {
				Level = v2.Level,
				Selected = v2.Selected,
				LayoutOrder = v2.LayoutOrder or k,
				Icon = v2.Icon,
				IconByState = v2.IconByState,
				Name = v2.Name,
				DisplayName = v2.DisplayName,
				Description = v2.Description,
				TowerName = props.TowerName,
				TowerDisplayName = props.TowerDisplayName,
				Model = v2.Model,
				Price = v2.Price,
				CoolDown = v2.CoolDown,
				ForcedLocked = v2.ForcedLocked,
				Options = v2.Options,
				HideOptionNames = v2.HideOptionNames,
				OnSelected = v2.OnSelected,
				OnActivated = v2.OnActivated,
				Transparency = props.Transparency
			})
		end
	end

	return createElement(ActionRow, {
		height = 92,
		itemSize = 64,
		itemCount = #props.Abilities,
		layoutOrder = 1
	}, children)
end

local function fn2(p)
	local children = {}

	for k, v2 in pairs(p.Powers or {}) do
		children[v2.Name or k] = createElement(memo5, {
			Level = v2.Level,
			Name = v2.Name,
			LayoutOrder = v2.LayoutOrder,
			Interval = v2.Interval,
			StartTick = v2.StartTick,
			Selected = v2.Selected,
			HideSelectedName = v2.HideSelectedName,
			Options = v2.Options,
			HideOptionNames = v2.HideOptionNames,
			Title = v2.Title,
			Tooltip = v2.Tooltip,
			OnSelected = v2.OnSelected,
			Transparency = p.Transparency
		})
	end

	return createElement(React.Fragment, {}, children)
end

local function fn3(p)
	local children = {}

	for k, v2 in pairs(p.UnitSelectors or {}) do
		children[v2.Name or k] = createElement(memo4, {
			Level = v2.Level,
			Name = v2.Name,
			LayoutOrder = v2.LayoutOrder,
			Interval = v2.Interval,
			StartTick = v2.StartTick,
			Selected = v2.Selected,
			HideSelectedName = v2.HideSelectedName,
			Options = v2.Options,
			HideOptionNames = v2.HideOptionNames,
			Title = v2.Title,
			Tooltip = v2.Tooltip,
			OnSelected = v2.OnSelected,
			Transparency = p.Transparency
		})
	end

	return createElement(React.Fragment, {}, children)
end

return React.memo(function(props)
	local towerActions = props.TowerActions or {}

	local v2, v3 = useSpring({
		start = props.Visible and 0 or 1,
		speed = 25,
		damping = 0.7
	})

	local transparency = useTransparencyModifier(props.Transparency)(v2)

	useReactBindings(function(flag: boolean)
		v3({
			target = flag and 0.8 or 0
		})
	end, { props.Faded })

	return createElement(Container, {
		Size = props.Size,
		AutomaticSize = Enum.AutomaticSize.X,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder
	}, {
		uiListLayout = createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 16)
		}),
		basicUnitIndicators = createElement(memo7, {
			Units = towerActions.UnitIndicators or {},
			Transparency = transparency
		}),
		abilityButtons = createElement(fn, {
			Abilities = towerActions.Abilities or {},
			TowerName = props.TowerName,
			TowerDisplayName = props.TowerDisplayName,
			Transparency = transparency
		}),
		powerSelectors = createElement(fn2, {
			Powers = towerActions.Powers or {},
			Transparency = transparency
		}),
		unitSelectors = createElement(fn3, {
			UnitSelectors = towerActions.UnitSelectors or {},
			Transparency = transparency
		})
	})
end, function(data, data2): boolean
	if
		data.Size == data2.Size
		and data.Position == data2.Position
		and data.AnchorPoint == data2.AnchorPoint
		and data.LayoutOrder == data2.LayoutOrder
		and data.Visible == data2.Visible
		and data.Faded == data2.Faded
		and data.Transparency == data2.Transparency
		and data.TowerName == data2.TowerName
		and data.TowerDisplayName == data2.TowerDisplayName
	then
		return data.TowerActions == data2.TowerActions
	end

	return false
end)