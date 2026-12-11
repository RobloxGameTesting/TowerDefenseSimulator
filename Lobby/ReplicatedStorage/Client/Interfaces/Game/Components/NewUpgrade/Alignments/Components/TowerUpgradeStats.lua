local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Shared = ReplicatedStorage.Shared
local Packages = ReplicatedStorage.Packages

local BaseComponents = script.Parent.Parent.BaseComponents
local Hooks = Interfaces.Hooks

local React = require(Shared.UI.React)
local ReactFlow = require(Packages.ReactFlow)

local tbl = require(Shared.Modules.Utils.table)

local useReactBindings = require(Hooks.useReactBindings)
local useTransparencyModifier = require(Hooks.useTransparencyModifier)
local useViewportSize = require(Hooks.useViewportSize)

local Button = require(BaseComponents.Button)
local Container = require(BaseComponents.Container)
local ImageLabel = require(BaseComponents.ImageLabel)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local createElement = React.createElement
local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState
local useBinding = React.useBinding
local joinBindings = React.joinBindings

local useSpring = ReactFlow.useSpring

local function updateBindingIfChanged(object, callback, p: number, value: number?) -- 6 equivalent calls inferred from this helper
	if (value or 0) < math.abs(object:getValue() - p) then
		callback(p)
	end
end

local function useStatsUpdateToken(upgradeStats)
	local v = upgradeStats or {}
	local current = useRef({ stats = nil, token = 0 }).current

	if current.stats == nil or not tbl.deepCompare(current.stats, v) then
		current.stats = tbl.deepClone(v)
		current.token += 1
	end

	return current.token
end

local function getWrappedLineCount(value)
	local v = tostring(value or ""):gsub("<[^>]+>", "")
	local total = 0

	for k in string.gmatch(v .. "\n", "([^\n]*)\n") do
		total += math.max(1, (math.ceil(#k / 32)))
	end

	return (math.max(total, 1))
end

local function getExpandEntryHeight(p) -- 1 equivalent call inferred from this helper
	return getWrappedLineCount(p) * 20
end

local function getStatRowHeight(p, flag: boolean, flag2: boolean)
	if p.Expand then
		if not flag2 then
			return 28
		end

		local total = 46

		for i, v in ipairs(p.Expand) do
			total += getExpandEntryHeight(v) -- inferred equivalent call

			if i > 1 then
				total += 8
			end
		end

		return (math.max(28, total))
	else
		return if flag then 18 else 24
	end
end

local function getStatsCanvasHeight(upgradeStats, isVertical: boolean, keepStatsExpanded: boolean?, state)
	local v = upgradeStats or {}

	if #v == 0 then
		return 0
	end

	local total = 20

	for i, v2 in ipairs(v) do
		total += getStatRowHeight(v2, isVertical, keepStatsExpanded == true or state and state[i] == true)

		if i > 1 then
			total += 10
		end
	end

	return total
end

local memo = React.memo(function(props)
	local v = props.IsVertical and 3 or 0
	local v2, v3 = useSpring({ start = 0, speed = 18, damper = 0.8 })

	local v4 = useRef(0)

	useEffect(function()
		v4.current += 1
		local current = v4.current

		v3({ start = 1.5, target = 1.5 })
		local thread = task.delay(0.15 * props.TransitionPosition, function()
			if v4.current ~= current then
				return
			end

			v3({ target = 0 })
		end)

		return function()
			v4.current += 1

			if coroutine.status(thread) ~= "dead" then
				task.cancel(thread)
			end
		end
	end, { props.StateUpdate })

	return createElement(Container, {
		Size = UDim2.new(1, 0, 0, 24 - v * 2),
		LayoutOrder = props.LayoutOrder
	}, {
		upgradeIcon = createElement(ImageLabel, {
			Size = UDim2.fromOffset(24, 24),
			Position = v2:map(function(p)
				return UDim2.fromScale(-p, 0.5)
			end),
			AnchorPoint = Vector2.new(0, 0.5),
			Image = typeof(props.Icon) == "number" and `rbxassetid://{props.Icon}` or props.Icon,
			ScaleType = Enum.ScaleType.Fit,
			Transparency = props.Transparency
		}),
		upgradeText = createElement(TextLabel, {
			Size = props.Icon and UDim2.new(1, -36, 0, 20 - v) or UDim2.new(0.99, 0, 0, 20 - v),
			Position = v2:map(function(p)
				local v5 = props.Icon and 0 or 0.01
				local v6 = props.Icon and 36 or 0
				return UDim2.new(v5 - p, v6, 0.5, 0)
			end),
			AnchorPoint = Vector2.new(0, 0.5),
			Text = props.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			FontWeight = "SemiBold",
			StrokeThickness = 2,
			Transparency = props.Transparency
		})
	})
end, function(data, data2): boolean
	return data.StateUpdate == data2.StateUpdate
		and data.Icon == data2.Icon
		and data.Text == data2.Text
		and data.TransitionPosition == data2.TransitionPosition
		and data.IsVertical == data2.IsVertical
		and data.Transparency == data2.Transparency
end)

local memo2 = React.memo(function(props)
	local _isVertical = props.IsVertical

	local v, v2 = useSpring({ start = 0, speed = 22, damper = 0.8 })

	useReactBindings(function(p)
		v2({
			target = props.TransitionPosition < p and 1 or 0
		})
	end, { props.TransitionProgress })

	return createElement(TextLabel, {
		Size = UDim2.fromScale(0.94, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Visible = v:map(function(p): boolean
			return p > 0.7
		end),
		LayoutOrder = props.LayoutOrder,
		Text = `• {props.Text}`,
		TextScaled = false,
		TextWrapped = true,
		TextSize = 16,
		RichText = true,
		TextTransparency = v:map(function(p)
			return 1 - p
		end),
		TextColor3 = Color3.fromRGB(247, 250, 252),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		FontWeight = "SemiBold",
		Transparency = props.Transparency
	})
end, function(data, data2): boolean
	return data.Text == data2.Text
		and data.LayoutOrder == data2.LayoutOrder
		and data.TransitionPosition == data2.TransitionPosition
		and data.TransitionProgress == data2.TransitionProgress
end)

local memo3 = React.memo(function(props)
	local keepStatsExpanded = props.KeepStatsExpanded or props.EntryExpanded == true

	local transitionProgress, v = useSpring({
		start = keepStatsExpanded and 1 or 0,
		speed = 25,
		damper = 0.7
	})

	local v2, v3 = useSpring({ start = 0, speed = 25, damper = 0.7 })

	useEffect(function()
		v({
			target = keepStatsExpanded and 1 or 0
		})
	end, { keepStatsExpanded })

	local children = {}

	for k, text in pairs(props.Expand) do
		table.insert(children, createElement(memo2, {
			Text = text,
			LayoutOrder = k,
			TransitionPosition = k / (#props.Expand + 1),
			TransitionProgress = transitionProgress,
			IsVertical = props.IsVertical,
			Transparency = props.Transparency
		}))
	end

	local v4, v5 = useSpring({ start = 0, speed = 18, damper = 0.8 })

	local v6 = useRef(0)

	useEffect(function()
		v6.current += 1
		local current = v6.current

		v5({ start = 1.5, target = 1.5 })
		local thread = task.delay(0.15 * props.TransitionPosition, function()
			if v6.current ~= current then
				return
			end

			v5({ target = 0 })
		end)

		if not (props.KeepStatsExpanded or keepStatsExpanded) then
			v({ start = 0, target = 0 })
		end

		return function()
			v6.current += 1

			if coroutine.status(thread) ~= "dead" then
				task.cancel(thread)
			end
		end
	end, { props.StateUpdate })

	return createElement(
		Container,
		{
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = props.LayoutOrder
		},
		{
			expandButton = createElement(Button, {
				Size = UDim2.new(1, 0, 0, 28),
				Position = joinBindings({ v2, v4 }):map(function(list)
					local item = list[1]
					local item2 = list[2]
					return UDim2.fromScale(0.5 - item2, 0 + item)
				end),
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 0,
				ZIndex = 0,
				GradientRotation = 90,
				GradientColor = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 170, 0)),
					ColorSequenceKeypoint.new(0.3, Color3.fromRGB(255, 170, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(186, 124, 0))
				}),
				Transparency = props.Transparency,
				CornerRadius = props.KeepStatsExpanded and 4 or 5,
				Active = not props.KeepStatsExpanded,
				Selectable = not props.KeepStatsExpanded,
				[React.Event.Activated] = function()
					if props.KeepStatsExpanded then
						return
					end

					if props.OnExpandedChanged then
						props.OnExpandedChanged(props.LayoutOrder, not keepStatsExpanded)
					end

					v3({
						force = keepStatsExpanded and 6 or 8
					})
				end
			}, {
				titleLabel = createElement(TextLabel, {
					Size = UDim2.fromScale(0.94, props.IsVertical and 0.65 or 0.75),
					Position = props.KeepStatsExpanded and UDim2.fromScale(0.51, 0.5) or UDim2.fromScale(0.5, 0.5),
					Text = props.Text,
					TextXAlignment = Enum.TextXAlignment.Left,
					FontWeight = "SemiBold",
					StrokeThickness = 2,
					Transparency = props.Transparency
				}),
				expandIcon = not props.KeepStatsExpanded and createElement(ImageLabel, {
					Size = UDim2.fromOffset(15, 8),
					Position = UDim2.fromScale(0.96, 0.52),
					AnchorPoint = Vector2.new(1, 0.5),
					Image = transitionProgress:map(function(p): string
						if p < 0.99 then
							return "rbxassetid://136808285389414"
						end

						return "rbxassetid://89267092672390"
					end),
					Rotation = transitionProgress:map(function(p)
						if p > 0.01 and p < 0.99 then
							return p * -180
						end

						return 0
					end),
					Transparency = props.Transparency
				})
			}),
			expandContainer = createElement(Container, {
				Size = UDim2.new(1, 0, 0, 0),
				Position = v4:map(function(p)
					return UDim2.new(0.5 - p, 0, 0, 10)
				end),
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundColor3 = Color3.fromRGB(52, 52, 52),
				BackgroundTransparency = 0,
				Transparency = props.Transparency,
				ZIndex = -1,
				AutomaticSize = Enum.AutomaticSize.Y,
				ClipsDescendants = true,
				CornerRadius = 5
			}, {
				uiPadding = createElement("UIPadding", {
					PaddingTop = transitionProgress:map(function(p)
						return UDim.new(0, 28 * p)
					end),
					PaddingBottom = transitionProgress:map(function(p)
						return UDim.new(0, 8 * p)
					end)
				}),
				uiListLayout = createElement("UIListLayout", {
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Top,
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 8)
				}),
				expandList = createElement(React.Fragment, {}, children)
			})
		}
	)
end, function(data, data2): boolean
	return data.StateUpdate == data2.StateUpdate
		and data.Text == data2.Text
		and data.TransitionPosition == data2.TransitionPosition
		and data.IsVertical == data2.IsVertical
		and data.EntryExpanded == data2.EntryExpanded
		and data.KeepStatsExpanded == data2.KeepStatsExpanded
		and data.Transparency == data2.Transparency
end)

local memo4 = React.memo(function(props)
	local children = {}

	for k, v in pairs(props.UpgradeStats or {}) do
		if v.Expand then
			table.insert(children, createElement(memo3, {
				LayoutOrder = k,
				Icon = v.Icon,
				Text = v.Text,
				Expand = v.Expand,
				TransitionPosition = (k - 1) / #props.UpgradeStats,
				StateUpdate = props.StateUpdate,
				Transparency = props.Transparency,
				IsVertical = props.IsVertical,
				EntryExpanded = props.ExpandedStats and props.ExpandedStats[k] == true,
				KeepStatsExpanded = props.KeepStatsExpanded,
				OnExpandedChanged = props.OnExpandedStatChanged
			}))
		else
			table.insert(children, createElement(memo, {
				LayoutOrder = k,
				Icon = v.Icon,
				Text = v.Text,
				TransitionPosition = (k - 1) / #props.UpgradeStats,
				StateUpdate = props.StateUpdate,
				IsVertical = props.IsVertical,
				Transparency = props.Transparency
			}))
		end
	end

	return createElement(React.Fragment, {}, {
		uiListLayout = createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 10)
		}),
		statEntries = createElement(React.Fragment, {}, children)
	})
end, function(data, data2)
	local v = tbl.deepCompare(data.UpgradeStats, data2.UpgradeStats)

	if v then
		if
			data.IsVertical == data2.IsVertical
			and data.KeepStatsExpanded == data2.KeepStatsExpanded
			and data.Transparency == data2.Transparency
			and data.ExpandedStats == data2.ExpandedStats
		then
			return data.OnExpandedStatChanged == data2.OnExpandedStatChanged
		end

		return false
	end

	return v
end)

local memo5 = React.memo(function(props)
	local stateUpdate = useStatsUpdateToken(props.UpgradeStats)
	local state, setState = useState({})
	local v = useRef(state)
	v.current = state
	local statsCanvasHeight = getStatsCanvasHeight(props.UpgradeStats, props.IsVertical, props.KeepStatsExpanded, state)

	local onExpandedStatChanged = useCallback(function(p: number, flag: boolean)
		local current = v.current

		if (current[p] == true) == flag then
			return
		end

		local clone = table.clone(current)

		if flag then
			clone[p] = true
		else
			clone[p] = nil
		end

		setState(clone)
	end, {})

	local v2, v3 = useSpring({ start = 0, speed = 20, damper = 1 })
	useEffect(function()
		v3({ force = 15 })
	end, { stateUpdate })

	local ref = useRef(nil)

	local v4, v5 = useSpring({ start = 0, speed = 20, damper = 0.8 })
	local v6, v7 = useBinding(false)

	useEffect(function()
		local inputChangedConnection = UserInputService.InputChanged:Connect(function(input)
			if ref.current and v6:getValue() and input.UserInputType == Enum.UserInputType.MouseWheel then
				v5({
					force = -(input.Position.Z * 150)
				})
			end
		end)

		ContextActionService:UnbindAction("CustomMouseScrolling")
		return function()
			inputChangedConnection:Disconnect()
			ContextActionService:UnbindAction("CustomMouseScrolling")
		end
	end, {})

	useReactBindings(function(p)
		if ref.current and math.abs(p) > 0.01 then
			ref.current.CanvasPosition += Vector2.new(0, p)
		end
	end, { v4 })

	useEffect(function()
		local current = ref.current

		if current then
			local canvasPosition = current.CanvasPosition

			if math.abs(canvasPosition.X) > 1 or math.abs(canvasPosition.Y) > 1 then
				current.CanvasPosition = Vector2.zero
			end
		end

		if not props.KeepStatsExpanded and next(v.current) then
			setState({})
		end
	end, { stateUpdate })

	local v8, v9 = useSpring({ start = 0, speed = 20, damper = 0.7 })

	useEffect(function()
		v9({
			target = props.IsLocked and 1 or 0
		})
	end, { props.IsLocked })

	local v10, v11 = useSpring({
		start = props.Visible and props.Visible:getValue() and 0 or 1,
		speed = 20,
		damper = 0.7
	})

	local v12 = useTransparencyModifier(props.Transparency)(v10)

	local backgroundTransparency, v13 = useSpring({ start = 1, speed = 12, damper = 0.9 })

	useReactBindings(function(p)
		v11({
			target = p and 0 or 1
		})
	end, { props.Visible })

	useEffect(function()
		if v12:getValue() < 0.99 then
			v13({ start = 0, target = 1 })
		end
	end, { stateUpdate })

	return createElement(Container, {
		Size = props.Size,
		Position = v2:map(function(p)
			return (props.Position or UDim2.fromScale(0.5, 0.5)) + UDim2.fromScale(0, p / 10)
		end),
		AnchorPoint = props.AnchorPoint,
		ZIndex = props.ZIndex,
		BackgroundTransparency = 0.5,
		BackgroundColor3 = Color3.fromRGB(22, 22, 22),
		Active = true,
		Selectable = false,
		CornerRadius = props.CornerRadius,
		GradientRotation = 90,
		GradientColor = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.3, Color3.fromRGB(62, 62, 62)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(33, 33, 33))
		}),
		StrokeColor = Color3.fromRGB(158, 158, 158),
		StrokeThickness = 1,
		StrokeGradientRotation = 90,
		StrokeGradientTransparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.15, 0.5),
			NumberSequenceKeypoint.new(0.4, 0.8),
			NumberSequenceKeypoint.new(1, 0.8)
		}),
		Transparency = v12,
		Visible = v12:map(function(p): boolean
			return p < 0.99
		end)
	}, {
		scrollingFrame = createElement("ScrollingFrame", {
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			CanvasSize = UDim2.new(1, 0, 0, statsCanvasHeight),
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollBarThickness = 6,
			ScrollBarImageColor3 = Color3.fromRGB(201, 201, 201),
			ScrollBarImageTransparency = v12,
			ClipsDescendants = true,
			TopImage = "",
			BottomImage = "",
			[React.Event.MouseEnter] = function()
				if UserInputService.MouseEnabled then
					v7(true)
					ContextActionService:BindAction("CustomMouseScrolling", function(_, _, _)
						return Enum.ContextActionResult.Sink
					end, false, Enum.UserInputType.MouseWheel)

					if ref.current then
						ref.current.ScrollingEnabled = false
					end
				end
			end,
			[React.Event.MouseLeave] = function()
				v7(false)
				ContextActionService:UnbindAction("CustomMouseScrolling")

				if ref.current then
					ref.current.ScrollingEnabled = true
				end
			end,
			ref = ref
		}, {
			uiPadding = createElement("UIPadding", {
				PaddingTop = UDim.new(0, 10),
				PaddingBottom = UDim.new(0, 10),
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 15)
			}),
			statsPanel = createElement(memo4, {
				UpgradeStats = props.UpgradeStats,
				IsVertical = props.IsVertical,
				Transparency = v12,
				StateUpdate = stateUpdate,
				KeepStatsExpanded = props.KeepStatsExpanded,
				ExpandedStats = state,
				OnExpandedStatChanged = onExpandedStatChanged
			})
		}),
		overlayFrame = createElement(Container, {
			BackgroundTransparency = backgroundTransparency,
			BackgroundColor3 = Color3.fromRGB(175, 175, 175),
			ZIndex = 2,
			CornerRadius = props.CornerRadius,
			GradientTransparency = backgroundTransparency:map(function(p)
				return NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(math.clamp(p * 1.1, 0.01, 0.99), 0, 1),
					NumberSequenceKeypoint.new(1, 1)
				})
			end)
		}),
		lockedFrame = createElement(Container, {
			BackgroundTransparency = v8:map(function(p)
				return 1 - p * 0.9
			end),
			BackgroundColor3 = Color3.fromRGB(92, 22, 22),
			Transparency = v12,
			ZIndex = 3,
			CornerRadius = props.CornerRadius + 1,
			Visible = v8:map(function(p): boolean
				return p > 0.01
			end)
		}, {
			stripeBackground = createElement(ImageLabel, {
				ZIndex = -1,
				CornerRadius = props.CornerRadius,
				Image = "rbxassetid://109365308136576",
				ScaleType = Enum.ScaleType.Slice,
				Transparency = v12,
				ImageTransparency = v8:map(function(p)
					return 1 - p * 0.3
				end)
			}),
			lockIcon = createElement(ImageLabel, {
				Size = UDim2.fromScale(0.45, 0.45),
				Position = UDim2.fromScale(0.23, 0.48),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Image = "rbxassetid://1197061307",
				Rotation = 10,
				ScaleType = Enum.ScaleType.Fit,
				Transparency = v12,
				ImageTransparency = v8:map(function(p)
					return 1 - p
				end)
			}, {
				uiScale = createElement("UIScale", {
					Scale = v8:map(function(p)
						return p
					end)
				})
			}),
			lockText = createElement(TextLabel, {
				Size = not props.IsVertical and UDim2.fromScale(0.8, 0.5) or UDim2.fromScale(0.7, 0.6),
				Position = not props.IsVertical and UDim2.fromScale(0.64, 0.5) or UDim2.fromScale(0.62, 0.5),
				Text = "Upgrade Locked",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				FontWeight = "Bold",
				StrokeThickness = 4,
				Transparency = v12,
				TextTransparency = v8:map(function(p)
					return 1 - p
				end),
				StrokeTransparency = v8:map(function(p)
					return 1 - p
				end)
			}, {
				uiScale = createElement("UIScale", {
					Scale = v8:map(function(p)
						return p
					end)
				})
			})
		})
	})
end, function(data, data2)
	local v = tbl.deepCompare(data.UpgradeStats, data2.UpgradeStats)

	if v then
		if data.IsLocked == data2.IsLocked then
			return data.KeepStatsExpanded == data2.KeepStatsExpanded
		end

		return false
	end

	return v
end)

local memo6 = React.memo(function(props)
	local stateUpdate = useStatsUpdateToken(props.UpgradeStats)

	local reference = useRef()
	local v, v2 = useBinding(props.Size.X.Offset)
	local v3 = useRef(0)

	local v4 = useViewportSize()

	local visible = #props.UpgradeStats > 0

	local function queueWidthMeasure(flag: boolean)
		v3.current += 1
		local current = v3.current

		if flag and visible then
			task.defer(function()
				if v3.current ~= current then
					return
				end

				if reference.current then
					local v5 = v4.X - reference.current.AbsolutePosition.X
					local value = v:getValue()

					local v6 = not (value > 0) and 1 or reference.current.AbsoluteSize.X / value

					local v7 = (v6 <= 0 or v6 ~= v6) and 1 or v6

					local v8 = math.max(v5, 0) / v7 - 10

					updateBindingIfChanged(v, v2, math.max(v8, 0), 0.5) -- inferred equivalent call
				else
					updateBindingIfChanged(v, v2, 0) -- inferred equivalent call
				end
			end)
		end
	end

	useEffect(function()
		local v5 = props.Visible and props.Visible:getValue()
		v3.current += 1
		local current = v3.current

		if v5 then
			if not visible then
				return
			end

			task.defer(function()
				if v3.current ~= current then
					return
				end

				if reference.current then
					local v6 = v4.X - reference.current.AbsolutePosition.X
					local value = v:getValue()

					local v7 = not (value > 0) and 1 or reference.current.AbsoluteSize.X / value

					local v8 = (v7 <= 0 or v7 ~= v7) and 1 or v7

					local v9 = math.max(v6, 0) / v8 - 10

					updateBindingIfChanged(v, v2, math.max(v9, 0), 0.5) -- inferred equivalent call
				else
					updateBindingIfChanged(v, v2, 0) -- inferred equivalent call
				end
			end)
		end
	end, { v4, visible, props.Visible })

	useReactBindings(function(flag: boolean)
		v3.current += 1
		local current = v3.current

		if flag then
			if not visible then
				return
			end

			task.defer(function()
				if v3.current ~= current then
					return
				end

				if reference.current then
					local v5 = v4.X - reference.current.AbsolutePosition.X
					local value = v:getValue()

					local v6 = not (value > 0) and 1 or reference.current.AbsoluteSize.X / value

					local v7 = (v6 <= 0 or v6 ~= v6) and 1 or v6

					local v8 = math.max(v5, 0) / v7 - 10

					updateBindingIfChanged(v, v2, math.max(v8, 0), 0.5) -- inferred equivalent call
				else
					updateBindingIfChanged(v, v2, 0) -- inferred equivalent call
				end
			end)
		end
	end, { props.Visible }, { visible, v4 })

	local v5, v6 = useSpring({
		start = props.Visible and props.Visible:getValue() and 0 or 1,
		speed = 20,
		damper = 0.7
	})

	local transparency = useTransparencyModifier(props.Transparency)(v5)

	useReactBindings(function(p)
		v6({
			target = p and 0 or 1
		})
	end, { props.Visible })

	local backgroundTransparency, v7 = useSpring({ start = 1, speed = 10, damper = 0.9 })
	local v8, v9 = useSpring({ start = 0, speed = 20, damper = 0.7 })

	useEffect(function()
		v9({
			target = props.IsLocked and 1 or 0
		})
	end, { props.IsLocked })

	useEffect(function()
		if transparency:getValue() < 0.99 then
			v7({ start = 0, target = 1 })
			v6({ start = 2 })
		end
	end, { stateUpdate })

	return createElement(Container, {
		Size = v:map(function(p)
			return UDim2.new(0, p, 1, 0)
		end),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = props.ZIndex,
		reference = reference
	}, {
		contentContainer = createElement(Container, {
			Size = UDim2.fromScale(1, 0),
			Position = transparency:map(function(p)
				return props.Flipped and UDim2.fromScale(p / 10, 0.5) or UDim2.fromScale(-p / 10, 0.5)
			end),
			AnchorPoint = props.Flipped and Vector2.new(1, 0.5) or Vector2.new(0, 0.5),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.2,
			CornerRadius = props.CornerRadius,
			GradientRotation = 90,
			GradientColor = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(0.3, Color3.fromRGB(62, 62, 62)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(33, 33, 33))
			}),
			StrokeColor = Color3.fromRGB(90, 90, 90),
			StrokeThickness = 2,
			Transparency = transparency,
			Visible = transparency:map(function(p): boolean
				if visible then
					return p < 0.99
				end

				return false
			end),
			Scale = transparency:map(function(p)
				return 1 - p / 3
			end),
			reference = reference
		}, {
			uiSizeConstraint = createElement("UISizeConstraint", {
				MaxSize = Vector2.new(props.Size.X.Offset, 1e999)
			}),
			tipImage = createElement(ImageLabel, {
				Size = UDim2.fromOffset(26, 28),
				Position = props.Flipped and UDim2.new(1, 0, 0.5, 0) or UDim2.new(0, -1, 0.5, 0),
				AnchorPoint = props.Flipped and Vector2.new(0, 0.5) or Vector2.new(1, 0.5),
				ZIndex = -1,
				Image = "rbxassetid://18821643786",
				ImageColor3 = Color3.fromRGB(90, 90, 90),
				Rotation = props.Flipped and 180 or 0,
				Visible = visible,
				Transparency = transparency
			}),
			overlayFrame = createElement(Container, {
				BackgroundTransparency = backgroundTransparency,
				BackgroundColor3 = Color3.fromRGB(175, 175, 175),
				ZIndex = 2,
				CornerRadius = props.CornerRadius,
				Visible = transparency:map(function(p)
					return p < 0.99 and visible
				end),
				GradientTransparency = backgroundTransparency:map(function(p)
					return NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(math.clamp(p * 1.1, 0.01, 0.99), 0, 1),
						NumberSequenceKeypoint.new(1, 1)
					})
				end)
			}),
			lockedFrame = createElement(Container, {
				BackgroundTransparency = v8:map(function(p)
					return 1 - p * 0.9
				end),
				BackgroundColor3 = Color3.fromRGB(92, 22, 22),
				Transparency = transparency,
				ZIndex = 3,
				CornerRadius = props.CornerRadius + 1,
				Visible = v8:map(function(p): boolean
					return p > 0.01
				end)
			}, {
				stripeBackground = createElement(ImageLabel, {
					ZIndex = -1,
					CornerRadius = props.CornerRadius,
					Image = "rbxassetid://109365308136576",
					ScaleType = Enum.ScaleType.Slice,
					Transparency = transparency,
					ImageTransparency = v8:map(function(p)
						return 1 - p * 0.3
					end)
				}),
				lockIcon = createElement(ImageLabel, {
					Size = UDim2.fromScale(0.22, 0.3),
					Position = UDim2.fromScale(0.16, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Image = "rbxassetid://1197061307",
					Rotation = 10,
					ScaleType = Enum.ScaleType.Fit,
					Transparency = transparency,
					ImageTransparency = v8:map(function(p)
						return 1 - p
					end)
				}, {
					uiScale = createElement("UIScale", {
						Scale = v8:map(function(p)
							return p
						end)
					})
				}),
				lockText = createElement(TextLabel, {
					Size = UDim2.fromScale(0.58, 0.42),
					Position = UDim2.fromScale(0.34, 0.5),
					AnchorPoint = Vector2.new(0, 0.5),
					Text = "Upgrade Locked",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextXAlignment = Enum.TextXAlignment.Left,
					FontWeight = "Bold",
					StrokeThickness = 4,
					Transparency = transparency,
					TextTransparency = v8:map(function(p)
						return 1 - p
					end),
					StrokeTransparency = v8:map(function(p)
						return 1 - p
					end)
				}, {
					uiScale = createElement("UIScale", {
						Scale = v8:map(function(p)
							return p
						end)
					})
				})
			}),
			statsContainer = createElement(Container, {
				Size = UDim2.fromScale(1, 0),
				Position = UDim2.fromScale(0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				ClipsDescendants = true
			}, {
				uiPadding = visible and createElement("UIPadding", {
					PaddingTop = UDim.new(0, 10),
					PaddingBottom = UDim.new(0, 10),
					PaddingLeft = UDim.new(0, 10),
					PaddingRight = UDim.new(0, 10)
				}),
				statsPanel = createElement(memo4, {
					UpgradeStats = props.UpgradeStats,
					IsVertical = props.IsVertical,
					Transparency = transparency,
					KeepStatsExpanded = true,
					StateUpdate = stateUpdate
				})
			})
		})
	})
end, function(data, data2)
	return data.Visible == data2.Visible
		and data.IsLocked == data2.IsLocked
		and tbl.deepCompare(data.UpgradeStats, data2.UpgradeStats)
end)

return function(props)
	return createElement(props.FloatingPanel and memo6 or memo5, {
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		CornerRadius = props.CornerRadius,
		ZIndex = props.ZIndex,
		Visible = props.Visible,
		Transparency = props.Transparency,
		IsLocked = props.IsLocked,
		IsVertical = props.IsVertical,
		UpgradeStats = props.UpgradeStats,
		KeepStatsExpanded = props.KeepStatsExpanded,
		Flipped = props.Flipped
	})
end