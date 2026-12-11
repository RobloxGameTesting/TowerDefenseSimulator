local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)
local SpriteSheet = require(ReplicatedStorage.Client.Interfaces.Components.SpriteSheet)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local createElement = React.createElement
local useBinding = React.useBinding
local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState
local memo = React.memo

local sheets = {
	{ id = 138458741927761, grid = Vector2.new(4, 4), size = Vector2.new(145, 145), max = 15 }
}

local colorSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(240, 205, 255))
})

local colorSequence2 = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(214, 70, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(110, 26, 230))
})

local v = {
	{ angle = 15, distance = 0.5, size = 0.16, spin = 160 },
	{ angle = 62, distance = 0.42, size = 0.12, spin = -120 },
	{ angle = 108, distance = 0.54, size = 0.18, spin = 200 },
	{ angle = 152, distance = 0.44, size = 0.13, spin = -180 },
	{ angle = 198, distance = 0.52, size = 0.17, spin = 140 },
	{ angle = 244, distance = 0.4, size = 0.12, spin = -160 },
	{ angle = 288, distance = 0.55, size = 0.16, spin = 220 },
	{ angle = 334, distance = 0.45, size = 0.13, spin = -140 }
}

local v2 = {
	{
		angle = -160,
		distance = 0.4,
		size = 0.13,
		period = 1.3,
		phase = 0
	},
	{
		angle = -25,
		distance = 0.42,
		size = 0.11,
		period = 1.6,
		phase = 2.1
	},
	{
		angle = 150,
		distance = 0.38,
		size = 0.1,
		period = 1.1,
		phase = 4
	},
	{
		angle = 32,
		distance = 0.37,
		size = 0.14,
		period = 1.45,
		phase = 1.2
	},
	{
		angle = -105,
		distance = 0.34,
		size = 0.08,
		period = 0.9,
		phase = 3.3
	},
	{
		angle = 75,
		distance = 0.36,
		size = 0.09,
		period = 1.25,
		phase = 5.2
	}
}

local v3 = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(240, 196, 255) }

local v4 = {
	moonScale = 0,
	moonRotation = -200,
	glowTransparency = 1,
	glowScale = 1,
	topOffset = -0.3,
	topTransparency = 1,
	bottomScale = 0.4,
	bottomTransparency = 1,
	clock = 0,
	burstScale = 0,
	burstRotation = 0,
	burstTransparency = 1,
	sparkleBurst = 0,
	ambient = 0,
	ting = 0
}

local function clamp01(value: number) -- 13 equivalent calls inferred from this helper
	return (math.clamp(value, 0, 1))
end

local function spring(p: number, p2: number, p3: number)
	if p <= 0 then
		return 0
	end

	local v5 = p3 * p2
	local v6 = p2 * math.sqrt(1 - p3 * p3)

	return 1 - math.exp(-v5 * p) * (math.cos(v6 * p) + v5 / v6 * math.sin(v6 * p))
end

local function easeOutQuad(value: number) -- 5 equivalent calls inferred from this helper
	local v5 = clamp01(value) -- inferred equivalent call
	return 1 - (1 - v5) * (1 - v5)
end

local function easeInBack(value: number) -- 3 equivalent calls inferred from this helper
	local v5 = clamp01(value) -- inferred equivalent call
	return v5 * 2.70158 * v5 * v5 - v5 * 1.70158 * v5
end

local function lerp(burstTransparency: number, p: number, p2: number) -- 1 equivalent call inferred from this helper
	return burstTransparency + (p - burstTransparency) * p2
end

local function introPose(clock: number)
	local v5 = clock <= 0 and 0
		or 1 - math.exp(clock * -6.72) * (math.cos(clock * 14.520385669809187) + math.sin(clock * 14.520385669809187) * 0.46279762485732295)

	local v6 = clamp01((clock - 0.8) / 0.6) -- inferred equivalent call
	local v7 = clamp01((clock - 0.45) / 0.35) -- inferred equivalent call
	local v8 = clock - 0.45

	local v9 = clock - 0.12
	local v10 = clock - 0.24
	local v11 = {
		moonScale = v5 * (math.sin(clock * 3) * 0.03 * v6 + 1),
		moonRotation = (1 - (clock <= 0 and 0 or 1 - math.exp(clock * -6.82) * (math.cos(clock * 8.630619908210534) + math.sin(clock * 8.630619908210534) * 0.7902097499986017))) * -200 + math.sin(clock * 2) * 4 * v6,
		glowTransparency = v7 * v7,
		glowScale = easeOutQuad(v7) * 0.55 + 1 + math.sin(v7 * 3.141592653589793) * 0.12, -- inferred equivalent call
		topOffset = (1 - (v9 <= 0 and 0 or 1 - math.exp(v9 * -7.5) * (math.cos(v9 * 12.990381056766578) + math.sin(v9 * 12.990381056766578) * 0.5773502691896258))) * -0.3,
		topTransparency = 1 - easeOutQuad(v9 / 0.2), -- inferred equivalent call
		bottomScale = (v10 <= 0 and 0 or 1 - math.exp(v10 * -5.3999999999999995) * (math.cos(v10 * 13.994284547628721) + math.sin(v10 * 13.994284547628721) * 0.38587181657064484)) * 0.6 + 0.4,
		bottomTransparency = 1 - easeOutQuad(v10 / 0.2), -- inferred equivalent call
		clock = clock,
		burstScale = (v8 <= 0 and 0 or 1 - math.exp(v8 * -4) * (math.cos(v8 * 9.16515138991168) + math.sin(v8 * 9.16515138991168) * 0.4364357804719848)) * 1.75 * (math.sin(clock * 2.5) * 0.04 * v6 + 1),
		burstRotation = clock * 20,
		burstTransparency = 0,
		sparkleBurst = 0,
		ambient = 0,
		ting = 0
	}
	local burstTransparency

	if v8 <= 0 then
		burstTransparency = 1
	else
		burstTransparency = easeOutQuad(v8 / 0.7) * 0.5 + 0 -- inferred equivalent call
	end

	v11.burstTransparency = burstTransparency

	v11.sparkleBurst = clamp01(v8 / 0.7) -- inferred equivalent call
	v11.ambient = clamp01((clock - 0.8) / 0.4) -- inferred equivalent call
	return v11
end

local function outroPose(total: number, current)
	local v5 = math.sin(clamp01(total / 0.14) * 3.141592653589793 / 2) -- inferred equivalent call
	local v6 = easeInBack((total - 0.14) / 0.36) -- inferred equivalent call
	local v7 = clamp01(total / 0.12) -- inferred equivalent call
	local v8 = clamp01(total / 0.3) -- inferred equivalent call

	local v9 = {
		moonScale = current.moonScale * (v5 * 0.18 + 1) * (1 - v6),
		moonRotation = current.moonRotation + v6 * 360,
		glowTransparency = 0,
		glowScale = 0,
		topOffset = 0,
		topTransparency = 0,
		bottomScale = 0,
		bottomTransparency = 0,
		clock = 0,
		burstScale = 0,
		burstRotation = 0,
		burstTransparency = 0,
		sparkleBurst = 0,
		ambient = 0,
		ting = 0
	}
	local glowTransparency = current.glowTransparency
	local v10 = glowTransparency + (0 - glowTransparency) * v7

	local glowTransparency2 = current.glowTransparency
	v9.glowTransparency = v10 + (1 - (glowTransparency2 + (0 - glowTransparency2) * v7)) * clamp01((total - 0.3) / 0.25) -- inferred equivalent call
	local glowScale = current.glowScale
	v9.glowScale = (glowScale + (1.15 - glowScale) * v7) * (clamp01((total - 0.3) / 0.25) * 0.6 + 1) -- inferred equivalent call
	v9.topOffset = current.topOffset - easeInBack(v8) * 0.3 -- inferred equivalent call
	local topTransparency = current.topTransparency
	v9.topTransparency = topTransparency + (1 - topTransparency) * v8
	v9.bottomScale = current.bottomScale * (easeInBack(math.clamp((total - 0.05) / 0.3, 0, 1)) * -0.5 + 1) -- inferred equivalent call
	local bottomTransparency = current.bottomTransparency
	local v11 = clamp01((total - 0.05) / 0.3) -- inferred equivalent call
	v9.bottomTransparency = bottomTransparency + (1 - bottomTransparency) * v11
	v9.clock = current.clock + total
	v9.burstScale = current.burstScale * (v5 * 0.25 + 1) * (1 - v6)
	v9.burstRotation = current.burstRotation + total * 20 + v6 * 220
	local burstTransparency = current.burstTransparency
	v9.burstTransparency = burstTransparency + (0.15 - burstTransparency) * v5
	local sparkleBurst

	if current.sparkleBurst > 0 and current.sparkleBurst < 1 then
		sparkleBurst = math.min(current.sparkleBurst + total / 0.7, 1)
	else
		sparkleBurst = current.sparkleBurst
	end

	v9.sparkleBurst = sparkleBurst

	v9.ambient = current.ambient * (1 - v8)
	v9.ting = clamp01((total - 0.4) / 0.32) -- inferred equivalent call
	return v9
end

local function polar(angle: number, p: number) -- 1 equivalent call inferred from this helper
	local v5 = math.rad(angle)
	return UDim2.fromScale(math.cos(v5) * p + 0.5, math.sin(v5) * p + 0.5)
end

local function MoonPuzzleAlert(props)
	local visible = props.visible ~= false
	local passes = props.passes or 2

	local v5, v6 = useBinding(v4)
	local v7 = useRef(v4)
	local v8 = useRef(props.onHidden)
	local state, setState = useState(false)
	local v9 = useRef(false)

	useEffect(function()
		v8.current = props.onHidden
	end, { props.onHidden })

	local onFinished = useCallback(function()
		v9.current = true
	end, {})

	useEffect(function()
		local current = v7.current

		if not visible and current.moonScale == 0 and current.topTransparency == 1 then
			return
		end

		if visible then
			v9.current = false
			setState(false)
		end

		local total = 0

		if visible then
			current = nil
		end

		local v10 = nil
		local v11 = false
		local renderSteppedConnection = nil

		local function apply(current2) -- 3 equivalent calls inferred from this helper
			v7.current = current2
			v6(current2)
		end

		renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			total += dt

			if not current then
				if not v11 and total >= 23 / 60 then
					v11 = true
					setState(true)
				end

				if not v10 and (v9.current or total >= 10) then
					v10 = total
				end

				if v10 and not (total < v10 + 0.3) then
					current = v7.current
					total = 0
				else
					apply(introPose(total)) -- inferred equivalent call
					return
				end
			end

			if total >= 0.75 then
				renderSteppedConnection:Disconnect()
				apply(v4) -- inferred equivalent call

				if v8.current then
					v8.current()
				end
			else
				apply(outroPose(total, current)) -- inferred equivalent call
			end
		end)

		return function()
			renderSteppedConnection:Disconnect()
		end
	end, { visible, passes })

	local mapped = v5:map(function(p)
		return UDim2.fromScale(p.moonScale * 0.56, p.moonScale * 0.56)
	end)

	local mapped2 = v5:map(function(p)
		return p.moonRotation
	end)

	local children = {}

	for k, v10 in v do
		children[`burstSparkle{k}`] = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = v5:map(function(p)
				local angle = v10.angle
				local distance = v10.distance
				local v11 = easeOutQuad(p.sparkleBurst) -- inferred equivalent call
				return polar(angle, (distance - 0.08) * v11 + 0.08)
			end),
			Size = v5:map(function(p)
				local v11 = v10.size * math.sin(p.sparkleBurst * 3.141592653589793) ^ 0.6
				return UDim2.fromScale(v11, v11)
			end),
			Rotation = v5:map(function(p)
				return v10.spin * p.sparkleBurst
			end),
			BackgroundTransparency = 1,
			Image = "rbxassetid://115411021659526",
			ImageColor3 = v3[k % 2 + 1],
			ImageTransparency = v5:map(function(p)
				local sparkleBurst = p.sparkleBurst

				if sparkleBurst <= 0 or sparkleBurst >= 1 then
					return 1
				end

				return sparkleBurst * 0.4
			end),
			ZIndex = 3
		})
	end

	for k, v10 in v2 do
		local function twinkle(p) -- 2 equivalent calls inferred from this helper
			local v11 = math.max(math.sin(p.clock * 3.141592653589793 * 2 / v10.period + v10.phase), 0)
			return v11 * v11 * p.ambient
		end

		local formatted = `ambientSparkle{k}`
		children[formatted] = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = polar(v10.angle, v10.distance), -- inferred equivalent call
			Size = v5:map(function(p)
				local v11 = v10.size * twinkle(p) -- inferred equivalent call
				return UDim2.fromScale(v11, v11)
			end),
			Rotation = v5:map(function(p)
				return p.clock * 70 + v10.phase * 40
			end),
			BackgroundTransparency = 1,
			Image = "rbxassetid://115411021659526",
			ImageColor3 = v3[k % 2 + 1],
			ImageTransparency = v5:map(function(p): number
				if twinkle(p) <= 0.01 then -- inferred equivalent call
					return 1
				end

				return 0
			end),
			ZIndex = 5
		})
	end

	return createElement("Frame", {
		AnchorPoint = props.anchorPoint or Vector2.new(0.5, 0),
		Position = props.position or UDim2.new(0.5, 0, 0, 24),
		Size = props.size or UDim2.fromScale(0.26, 0.26),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundTransparency = 1
	}, {
		aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1 }),
		sizeConstraint = createElement("UISizeConstraint", {
			MinSize = Vector2.new(150, 150),
			MaxSize = Vector2.new(300, 300)
		}),
		sparkles = createElement(React.Fragment, nil, children),
		sunburst = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = v5:map(function(p)
				local v10 = p.burstScale * 0.56
				return UDim2.fromScale(v10, v10)
			end),
			Rotation = v5:map(function(p)
				return p.burstRotation
			end),
			BackgroundTransparency = 1,
			Image = "rbxassetid://106234180108460",
			ImageColor3 = Color3.fromRGB(214, 140, 255),
			ImageTransparency = v5:map(function(p)
				return p.burstTransparency
			end),
			ZIndex = 1
		}),
		sunburstBack = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = v5:map(function(p)
				local v10 = p.burstScale * 0.56 * 1.3
				return UDim2.fromScale(v10, v10)
			end),
			Rotation = v5:map(function(p)
				return 22.5 - p.burstRotation * 0.7
			end),
			BackgroundTransparency = 1,
			Image = "rbxassetid://106234180108460",
			ImageColor3 = Color3.fromRGB(255, 170, 240),
			ImageTransparency = v5:map(function(p)
				return lerp(p.burstTransparency, 1, 0.45) -- inferred equivalent call
			end),
			ZIndex = 0
		}),
		ting = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = v5:map(function(p)
				local v10 = math.sin(p.ting * 3.141592653589793) * 0.9
				return UDim2.fromScale(v10, v10)
			end),
			Rotation = v5:map(function(p)
				return p.ting * 120
			end),
			BackgroundTransparency = 1,
			Image = "rbxassetid://115411021659526",
			ImageTransparency = v5:map(function(p)
				if p.ting <= 0 or p.ting >= 1 then
					return 1
				end

				return p.ting * 0.3
			end),
			ZIndex = 6
		}),
		moon = createElement(SpriteSheet, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = mapped,
			Rotation = mapped2,
			BackgroundTransparency = 1,
			sheets = sheets,
			frameRate = 15,
			loops = passes,
			playing = state,
			onFinished = onFinished,
			ImageTransparency = v5:map(function(p): number
				return if p.moonScale <= 0 then 1 else 0
			end),
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 2
		}),
		glow = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = v5:map(function(p)
				local v10 = p.moonScale * 0.56 * p.glowScale
				return UDim2.fromScale(v10, v10)
			end),
			Rotation = mapped2,
			BackgroundTransparency = 1,
			Image = "rbxassetid://100527775569539",
			ImageTransparency = v5:map(function(p)
				return p.glowTransparency
			end),
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 3
		}),
		top = createElement(TextLabel, {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = v5:map(function(p)
				return UDim2.fromScale(0.5, p.topOffset)
			end),
			Size = UDim2.fromScale(1.6, 0.18),
			ZIndex = 4,
			Text = "COMPLETE THE",
			TextTransparency = v5:map(function(p)
				return p.topTransparency
			end),
			FontWeight = "Black",
			StrokeThickness = 3,
			StrokeTransparency = v5:map(function(p)
				return p.topTransparency
			end),
			StrokeColor = Color3.fromRGB(255, 255, 255),
			StrokeGradientColor = colorSequence2,
			StrokeGradientRotation = 90,
			StrokeLineJoinMode = Enum.LineJoinMode.Round
		}, {
			gradient = createElement("UIGradient", { Color = colorSequence, Rotation = 90 })
		}),
		bottom = createElement(TextLabel, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 1),
			Size = UDim2.fromScale(1.6, 0.26),
			ZIndex = 4,
			Text = "PUZZLE",
			TextTransparency = v5:map(function(p)
				return p.bottomTransparency
			end),
			FontWeight = "Black",
			StrokeThickness = 4,
			StrokeTransparency = v5:map(function(p)
				return p.bottomTransparency
			end),
			StrokeColor = Color3.fromRGB(255, 255, 255),
			StrokeGradientColor = colorSequence2,
			StrokeGradientRotation = 90,
			StrokeLineJoinMode = Enum.LineJoinMode.Round
		}, {
			gradient = createElement("UIGradient", { Color = colorSequence, Rotation = 90 }),
			scale = createElement("UIScale", {
				Scale = v5:map(function(p)
					return p.bottomScale
				end)
			})
		})
	})
end

return memo(MoonPuzzleAlert)