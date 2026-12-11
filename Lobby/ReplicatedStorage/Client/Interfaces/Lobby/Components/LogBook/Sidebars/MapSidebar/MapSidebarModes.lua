local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local useTransparencyModifier = require(Hooks.useTransparencyModifier)

local useSpring = ReactFlow.useSpring
local useTween = ReactFlow.useTween
local memo = React.memo
local useEffect = React.useEffect
local createElement = React.createElement

local v = memo(function(props)
	local layoutOrder = props.layoutOrder or 1

	local map = props.map
	local name = props.name or "Fallen"
	local image = props.icon
	local color = props.color

	local wave = props.wave or 0
	local maxWave = props.maxWave
	local target = math.round(math.clamp(wave / maxWave, 0, 1) * 1000) / 1000

	local v, v2 = useTween({
		start = 0,
		target = target,
		info = TweenInfo.new(1, Enum.EasingStyle.Exponential)
	})

	local v3, v4 = useTween({
		start = 1,
		target = 0,
		info = TweenInfo.new(0.4, Enum.EasingStyle.Exponential)
	})

	local position, v5 = useTween({
		start = UDim2.fromScale(-0.4, 0),
		target = UDim2.fromScale(0, 0),
		info = TweenInfo.new(0.4, Enum.EasingStyle.Exponential)
	})

	local v6 = useTransparencyModifier(v3)

	useEffect(function()
		v2({
			start = 0,
			target = 0,
			info = TweenInfo.new(1 / 60, Enum.EasingStyle.Linear)
		})

		v4({
			start = 1,
			target = 1,
			info = TweenInfo.new(1 / 60, Enum.EasingStyle.Linear)
		})

		v5({
			start = UDim2.fromScale(0, 0),
			target = UDim2.fromScale(0, 0),
			info = TweenInfo.new(1 / 60, Enum.EasingStyle.Linear)
		})

		task.delay((layoutOrder - 1) * 0.05, function()
			v2({
				start = target > 0 and 0 or v:getValue(),
				target = target,
				info = TweenInfo.new(1, Enum.EasingStyle.Exponential)
			})

			v4({
				start = 1,
				target = 0,
				info = TweenInfo.new(0.4, Enum.EasingStyle.Exponential)
			})

			v5({
				start = UDim2.fromScale(-1, 0),
				target = UDim2.fromScale(0, 0),
				info = TweenInfo.new(0.4, Enum.EasingStyle.Exponential)
			})
		end)
	end, { map })

	local v7 = {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 0.2),
		LayoutOrder = layoutOrder
	}

	local v8 = {
		aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 4 }),
		outterContent = 0
	}

	local v9 = { Size = UDim2.fromScale(1, 1), Position = position, BackgroundTransparency = 1 }

	local v10 = {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(43, 43, 43),
		BackgroundTransparency = v6(0),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Image = 0,
		ImageTransparency = 0,
		Position = 0,
		Size = 0
	}

	image = typeof(image) == "number" and `rbxassetid://{image}` or image
	v10.Image = image
	v10.ImageTransparency = v6(0)
	v10.Position = UDim2.fromScale(0, 0.5)
	v10.Size = UDim2.fromScale(0.223, 1)
	v8.outterContent = createElement("Frame", v9, {
		icon = createElement("ImageLabel", v10, {
			aspectRatio = createElement("UIAspectRatioConstraint"),
			stroke = createElement("UIStroke", {
				Color = color,
				Thickness = 2,
				Transparency = v6(0)
			})
		}),
		content = createElement("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromScale(0.733, 1)
		}, {
			frame = createElement("Frame", {
				AnchorPoint = Vector2.new(0, 1),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.fromScale(1, 0.7)
			}, {
				progress = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),
					BackgroundTransparency = v6(0.2),
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 0.595)
				}, {
					corner = createElement("UICorner"),
					stroke = createElement("UIStroke", {
						Color = Color3.fromRGB(39, 39, 39),
						Thickness = 2,
						Transparency = v6(0)
					}),
					amount = createElement("TextLabel", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						BorderColor3 = Color3.fromRGB(27, 42, 53),
						FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromScale(0.9, 0.6),
						Text = `{math.round(target * 100)}%`,
						TextTransparency = v6(0),
						TextColor3 = Color3.fromRGB(255, 255, 255),
						TextScaled = true,
						TextSize = 14,
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						ZIndex = 3
					}, {
						uIStroke1 = createElement("UIStroke", {
							Thickness = 2,
							Transparency = v6(0.5)
						})
					}),
					dropShadow = createElement("ImageLabel", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						BorderColor3 = Color3.fromRGB(27, 42, 53),
						Image = "rbxassetid://9239716855",
						ImageTransparency = v6(0.2),
						Position = UDim2.fromScale(0.5, 0.5),
						ScaleType = Enum.ScaleType.Slice,
						Size = UDim2.fromScale(1.06, 1.11),
						SliceCenter = Rect.new(14, 14, 64, 24),
						ZIndex = -1
					}),
					bar = createElement("ImageLabel", {
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BorderColor3 = Color3.fromRGB(0, 0, 0),
						BorderSizePixel = 0,
						BackgroundTransparency = 1,
						Image = "rbxassetid://76856872302406",
						ImageTransparency = v6(0),
						ImageColor3 = color,
						Size = UDim2.fromScale(1, 1),
						ZIndex = 2
					}, {
						gradient = createElement("UIGradient", {
							Offset = v:map(function(p)
								return Vector2.new(p - 0.5, 0)
							end),
							Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 0),
								NumberSequenceKeypoint.new(0.5, 0),
								NumberSequenceKeypoint.new(0.501, 1),
								NumberSequenceKeypoint.new(1, 1)
							})
						}),
						corner = createElement("UICorner")
					})
				}),
				difficultyName = createElement("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 1),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
					Position = UDim2.fromScale(0.5, 0),
					Size = UDim2.fromScale(0.9, 0.3),
					Text = `{name} ({wave}/{maxWave})`,
					TextTransparency = v6(0),
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true,
					ZIndex = 3
				}, {
					uIStroke3 = createElement("UIStroke", { Thickness = 2, Transparency = v6(0.25) })
				})
			})
		})
	})
	return createElement("Frame", v7, v8)
end)

return (memo(function(p)
	local children = {}

	for k, mode in p.modes do
		children[mode.name] = createElement(v, {
			map = p.map,
			name = mode.name,
			icon = mode.icon,
			color = mode.color,
			wave = mode.wave,
			maxWave = mode.maxWave,
			layoutOrder = k
		})
	end

	return createElement(React.Fragment, {}, children)
end))