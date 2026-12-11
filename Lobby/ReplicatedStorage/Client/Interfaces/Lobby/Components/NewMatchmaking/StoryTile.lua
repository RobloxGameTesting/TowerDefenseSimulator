local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local MatchmakingStyle = require(script.Parent.MatchmakingStyle)
local StoryMissionCountdown = require(script.Parent.StoryMissionCountdown)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local TextMarquee = require(ReplicatedStorage.Client.Interfaces.Universal.Components.TextMarquee)
local useCountdown = require(ReplicatedStorage.Client.Interfaces.Hooks.useCountdown)
local useFontScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)
local useOnScreen = require(ReplicatedStorage.Client.Interfaces.Hooks.useOnScreen)

local createElement = React.createElement
local memo = React.memo
local useEffect = React.useEffect
local useRef = React.useRef

local colorSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(178, 178, 172)),
	ColorSequenceKeypoint.new(0.48, Color3.fromRGB(92, 92, 87)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(31, 31, 28))
})

local restingScale = MatchmakingStyle.motion.restingScale
local tileHoverScale = MatchmakingStyle.motion.tileHoverScale
local tilePressedScale = MatchmakingStyle.motion.tilePressedScale

local tileRevealStagger = MatchmakingStyle.motion.tileRevealStagger
local font = Font.fromName("Montserrat", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local font2 = Font.fromName("Montserrat", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
local font3 = Font.fromName("Montserrat", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
local tweenInfo = TweenInfo.new(
	MatchmakingStyle.motion.tileRevealDuration,
	Enum.EasingStyle.Exponential,
	Enum.EasingDirection.Out
)

local function isPressInput(p): boolean
	local userInputType = p.UserInputType

	return userInputType == Enum.UserInputType.MouseButton1
		or userInputType == Enum.UserInputType.Touch
		or string.find(userInputType.Name, "Gamepad", 1, true) ~= nil and p.KeyCode == Enum.KeyCode.ButtonA
		or (p.KeyCode == Enum.KeyCode.Return or p.KeyCode == Enum.KeyCode.Space)
end

local function StoryTile(props)
	local locked = props.locked == true
	local selected = props.selected == true
	local compact = props.compact == true
	local condensed = props.condensed == true
	local textSize = useFontScale(MatchmakingStyle.getFontSize("header2", compact))
	local textSize2 = useFontScale(MatchmakingStyle.getFontSize("caption", compact))
	local textSize3 = useFontScale(MatchmakingStyle.getFontSize("micro", compact))
	local textSize4 = useFontScale(MatchmakingStyle.getFontSize("bodySmall", compact))
	local v

	if locked then
		v = props.unlocksAt
	end

	local mapped = useCountdown(v):map(function(p)
		return `Mission Unlocks in {StoryMissionCountdown.formatSecondsLeft(p)}`
	end)

	local v2 = useRef(false)
	local v3 = useRef(false)
	local v4 = useRef(nil)
	local railOnScreen = props.railOnScreen ~= false
	local v5 = useOnScreen({
		enabled = railOnScreen,
		targetRef = v4,
		viewportRef = props.viewportRef
	})

	local v6 = railOnScreen and v5
	local formatted = `{props.revealCycle or 0}:{props.revealKey or props.title}`
	local v7 = math.max(props.revealOrder or props.layoutOrder or 1, 1)
	local v8 = useRef(formatted)
	local v9 = useRef(nil)

	local selected2, v10 = ReactFlow.useSpring({
		damper = 1,
		speed = 24,
		start = selected and 1 or 0
	})

	local hover, v11 = ReactFlow.useSpring({ damper = 1, speed = 28, start = 0 })

	local scale, v12 = ReactFlow.useSpring({ damper = 0.72, speed = 28, start = restingScale })

	local v13, v14, v15 = ReactFlow.useTween({ info = tweenInfo, start = 0, target = 0 })

	local function setScale(target: number) -- 7 equivalent calls inferred from this helper
		v12({ target = target })
	end

	local function setHovered(current: boolean)
		if locked then
			return
		end

		v2.current = current

		if not current then
			v3.current = false
		end

		local v16 = if current then tileHoverScale else restingScale
		setScale(v16) -- inferred equivalent call
		v11({
			target = current and 1 or 0
		})
	end

	useEffect(function()
		if locked then
			v2.current = false
			v3.current = false
		end

		local target

		if locked then
			target = restingScale
		elseif v3.current then
			target = tilePressedScale
		elseif v2.current then
			target = tileHoverScale
		else
			target = restingScale
		end

		v12({ target = target })

		v11({
			target = v2.current and 1 or 0
		})
	end, { locked })

	useEffect(function()
		v10({
			target = selected and 1 or 0
		})
	end, { selected })

	useEffect(function()
		if v8.current ~= formatted then
			v8.current = formatted
			v9.current = nil
			v15()
			v14({ start = 1, target = 0 }, true)
		end

		if not v6 or v9.current == formatted then
			return
		end

		local v16 = false
		local thread = task.delay(tileRevealStagger * (v7 - 1), function()
			v16 = true
			v9.current = formatted
			v14({ start = 0, target = 1 })
		end)

		return function()
			if not v16 then
				task.cancel(thread)
			end
		end
	end, { formatted, v7, v6 })

	local joinBindings = React.joinBindings({ hover = hover, selected = selected2 })

	local v16 = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		LayoutOrder = props.layoutOrder,
		Size = props.size or UDim2.fromOffset(360, 92),
		ref = v4
	}

	local v17 = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Position = UDim2.fromOffset(0, -8),
		Size = UDim2.new(1, 0, 1, 16)
	}

	local v18 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = v13:map(function(value)
			return UDim2.fromScale(0.5, 1.5 - math.clamp(value, 0, 1))
		end),
		Size = UDim2.new(1, 0, 1, -16)
	}

	local v19 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = MatchmakingStyle.colors.text,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		Position = selected2:map(function(value)
			return UDim2.new(0.5, 0, 0.5, (math.round(math.clamp(value, 0, 1) * -6)))
		end),
		Size = UDim2.fromScale(1, 1)
	}
	local children = {
		Corner = createElement("UICorner", { CornerRadius = MatchmakingStyle.cornerRadius.panel }),
		BevelGradient = createElement("UIGradient", { Color = colorSequence, Rotation = 90 }),
		Surface = 0,
		InnerGlow = 0,
		BevelOverlay = 0,
		SelectedOutline = 0,
		Hitbox = 0
	}

	local v20 = {
		Active = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(36, 35, 32),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		GroupTransparency = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -4, 1, -4),
		ZIndex = 1
	}

	local v21 = {
		Corner = createElement("UICorner", { CornerRadius = MatchmakingStyle.cornerRadius.small }),
		Image = createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(80, 80, 80),
			BackgroundTransparency = 0,
			Image = props.image or 138924286251630,
			Position = UDim2.fromScale(0.648808, 0.5),
			ScaleType = Enum.ScaleType.Crop,
			Size = UDim2.fromScale(0.7, 1),
			ZIndex = 1,
			disableSpinner = true
		}, {
			Gradient = createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.35, 0.395),
					NumberSequenceKeypoint.new(0.6, 0),
					NumberSequenceKeypoint.new(1, 0)
				})
			}),
			Scale = createElement("UIScale", { Scale = scale })
		}),
		Shade = createElement("Frame", {
			BackgroundColor3 = Color3.new(),
			BackgroundTransparency = 0.74,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2
		}),
		Content = 0,
		CutsceneDim = 0,
		Locked = 0
	}

	local v22 = {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(compact and 12 or 16, condensed and 2 or compact and 8 or 11),
		Size = UDim2.new(1, compact and -24 or -32, 1, condensed and -4 or compact and -16 or -22),
		ZIndex = 4
	}

	local v23 = {
		Layout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, MatchmakingStyle.spacing.micro),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		Title = createElement(TextMarquee, {
			AnchorPoint = Vector2.zero,
			alwaysMarquee = true,
			BackgroundTransparency = 1,
			FontFace = font,
			LayoutOrder = 1,
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.new(1, 0, 0, 22),
			Text = props.title,
			TextColor3 = MatchmakingStyle.colors.text,
			TextScaled = false,
			TextSize = textSize,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4
		}),
		Subtitle = 0,
		Progress = 0
	}
	local subtitle

	if props.subtitle then
		subtitle = createElement(TextMarquee, {
			AnchorPoint = Vector2.zero,
			alwaysMarquee = true,
			BackgroundTransparency = 1,
			FontFace = font2,
			LayoutOrder = 2,
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.new(1, 0, 0, 16),
			Text = props.subtitle,
			TextColor3 = Color3.fromRGB(202, 202, 198),
			TextScaled = false,
			TextSize = textSize2,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4
		})
	end

	v23.Subtitle = subtitle
	local progress

	if props.progressText then
		progress = createElement(TextLabel, {
			AnchorPoint = Vector2.zero,
			BackgroundTransparency = 1,
			FontWeight = "Bold",
			LayoutOrder = 3,
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.new(1, 0, 0, 14),
			Text = props.progressText,
			TextColor3 = Color3.fromRGB(137, 210, 255),
			TextScaled = false,
			TextSize = textSize3,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4
		})
	end

	v23.Progress = progress
	v21.Content = createElement("Frame", v22, v23)
	local cutsceneDim

	if condensed and locked then
		cutsceneDim = createElement("Frame", {
			Active = false,
			BackgroundColor3 = Color3.new(),
			BackgroundTransparency = 0.42,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 5
		})
	end

	v21.CutsceneDim = cutsceneDim
	local locked2

	if locked and not condensed then
		locked2 = createElement("Frame", {
			BackgroundColor3 = Color3.new(),
			BackgroundTransparency = 0.28,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 10
		}, {
			LockPill = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(18, 18, 17),
				BackgroundTransparency = 0.08,
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, -20, 0, 42),
				ZIndex = 11
			}, {
				Corner = createElement("UICorner", {
					CornerRadius = MatchmakingStyle.cornerRadius.small
				}),
				Stroke = createElement("UIStroke", {
					Color = Color3.fromRGB(121, 121, 118),
					Transparency = 0.38,
					Thickness = MatchmakingStyle.strokeThickness.thin
				}),
				Lock = createElement(ImageLabel, {
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundTransparency = 1,
					Image = 137052204118126,
					Position = UDim2.fromOffset(10, 21),
					ScaleType = Enum.ScaleType.Fit,
					Size = UDim2.fromOffset(22, 22),
					ZIndex = 12,
					disableSpinner = true
				}),
				Reason = createElement(TextMarquee, {
					AnchorPoint = Vector2.new(0, 0.5),
					alwaysMarquee = true,
					BackgroundTransparency = 1,
					FontFace = font3,
					Position = UDim2.fromOffset(40, 21),
					Size = UDim2.new(1, -50, 0, 30),
					Text = props.unlocksAt and mapped or props.lockReason or "Locked",
					TextColor3 = Color3.fromRGB(244, 244, 241),
					TextScaled = false,
					TextSize = textSize4,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 12
				})
			})
		})
	end

	v21.Locked = locked2
	children.Surface = createElement("CanvasGroup", v20, v21)

	children.InnerGlow = createElement("ImageLabel", {
		Active = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = "rbxassetid://88103380194506",
		ImageColor3 = Color3.fromRGB(255, 255, 255),
		ImageTransparency = joinBindings:map(function(p)
			return 1 - math.max(math.clamp(p.hover, 0, 1), (math.clamp(p.selected, 0, 1))) * 0.3
		end),
		Position = UDim2.fromScale(0.5, 0.5),
		ScaleType = Enum.ScaleType.Stretch,
		Size = UDim2.fromScale(1, 1.01),
		ZIndex = 28
	}, {
		Corner = createElement("UICorner", { CornerRadius = MatchmakingStyle.cornerRadius.panel })
	})

	children.BevelOverlay = createElement("Frame", {
		Active = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 29
	}, {
		Corner = createElement("UICorner", { CornerRadius = MatchmakingStyle.cornerRadius.panel }),
		Stroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			BorderStrokePosition = Enum.BorderStrokePosition.Inner,
			Color = MatchmakingStyle.colors.text,
			LineJoinMode = Enum.LineJoinMode.Round,
			Thickness = 2,
			Transparency = 0.12
		}, {
			Gradient = createElement("UIGradient", { Color = colorSequence, Rotation = 90 })
		})
	})

	children.SelectedOutline = createElement("Frame", {
		Active = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 30
	}, {
		Corner = createElement("UICorner", { CornerRadius = MatchmakingStyle.cornerRadius.panel }),
		Stroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			BorderStrokePosition = Enum.BorderStrokePosition.Inner,
			Color = MatchmakingStyle.colors.text,
			LineJoinMode = Enum.LineJoinMode.Round,
			Transparency = selected2:map(function(value)
				return 1 - math.clamp(value, 0, 1)
			end),
			Thickness = selected2:map(function(value)
				return math.clamp(value, 0, 1) * 2 + 1
			end)
		})
	})

	local v24 = {
		["Active"] = nil,
		Active = true,
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Selectable = not locked,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		ZIndex = 40
	}

	local activated = React.Event.Activated
	local v25

	if not locked then
		v25 = props.onActivated or nil
	end

	v24[activated] = v25
	v24[React.Event.InputBegan] = not locked and (function(_, p)
		if not isPressInput(p) then
			return
		end

		v3.current = true
		setScale(tilePressedScale) -- inferred equivalent call
	end or nil) or nil
	v24[React.Event.InputEnded] = not locked and (function(_, p)
		if not isPressInput(p) then
			return
		end

		v3.current = false
		local v26

		if v2.current then
			v26 = tileHoverScale
		else
			v26 = restingScale
		end

		setScale(v26) -- inferred equivalent call
	end or nil) or nil
	v24[React.Event.MouseEnter] = function()
		if locked then
			return
		end

		v2.current = true
		setScale(tileHoverScale) -- inferred equivalent call
		v11({ target = 1 })
	end
	v24[React.Event.MouseLeave] = function()
		if locked then
			return
		end

		v2.current = false

		v3.current = false
		setScale(restingScale) -- inferred equivalent call
		v11({ target = 0 })
	end
	v24[React.Event.SelectionGained] = not locked and (function()
		if locked then
			return
		end

		v2.current = true
		setScale(tileHoverScale) -- inferred equivalent call
		v11({ target = 1 })
	end or nil) or nil
	v24[React.Event.SelectionLost] = not locked and (function()
		if locked then
			return
		end

		v2.current = false

		v3.current = false
		setScale(restingScale) -- inferred equivalent call
		v11({ target = 0 })
	end or nil) or nil
	children.Hitbox = createElement("TextButton", v24)
	return createElement("Frame", v16, {
		RevealClip = createElement("CanvasGroup", v17, {
			TileVisual = createElement("Frame", v18, {
				Lift = createElement("Frame", v19, children)
			})
		})
	})
end

return memo(StoryTile)