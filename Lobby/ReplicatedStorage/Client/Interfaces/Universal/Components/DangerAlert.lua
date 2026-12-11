local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local Components = ReplicatedStorage.Client.Interfaces.Components
local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local ImageLabel = require(Components.ImageLabel)
local TextLabel = require(Components.TextLabel)

local useTransparencyModifier = require(Hooks.useTransparencyModifier)

local useTween = ReactFlow.useTween
local useEffect = React.useEffect
local useBinding = React.useBinding
local joinBindings = React.joinBindings
local createElement = React.createElement
local useRef = React.useRef

local function DangerAlert(props)
	local visible = props.visible ~= false
	local position = props.position or UDim2.new(0.5, 0, 0, 200)

	local v = useRef(0)

	local v2, v3 = useBinding(0)
	local rotation, v4 = useBinding(0)

	local thickness, v5 = useBinding(2)
	local v6, v7 = useTween({
		info = TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.InOut),
		start = 0,
		target = 1
	})

	local v8, v9 = useTween({
		info = TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		start = 1,
		target = 0
	})

	local v10, v11 = useTween({
		info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		start = 1,
		target = 0
	})

	local mapped = v8:map(function(p)
		return p * 120
	end)

	local v12 = useTransparencyModifier(v10)
	local imageTransparency = v12(v6)

	useEffect(function()
		v11({
			start = visible and 1 or 0,
			target = visible and 0 or 1
		})

		v9({
			start = visible and 1 or 0,
			target = visible and 0 or 1
		})

		if not visible then
			return
		end

		local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			local current = v.current
			v.current += dt

			v5(math.sin(current * 4) * 2 + 5)
			v4(math.sin(current * 4) * 2)
			v3(math.cos(current * 4) * 10)
		end)

		return function()
			renderSteppedConnection:Disconnect()
		end
	end, { visible })

	useEffect(function()
		if not visible then
			return
		end

		local flag = true
		local thread = task.spawn(function()
			while flag do
				v7({ start = 0, target = 1 })

				task.wait(1)

				if not flag then
					break
				end

				v7({ start = 1, target = 0 })

				task.wait(1)
			end
		end)

		return function()
			flag = false
			task.cancel(thread)
		end
	end, { visible })

	return createElement("Frame", {
		AnchorPoint = props.anchorPoint or Vector2.new(0.5, 0),
		Size = props.size or UDim2.fromScale(0.2, 0.2),
		Rotation = rotation,
		Position = joinBindings({ v2, mapped }):map(function(list)
			return position + UDim2.fromOffset(0, list[1] - list[2])
		end),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0
	}, {
		aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 8 }),
		content = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = v12(0),
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0
		}, {
			corner = createElement("UICorner", { CornerRadius = UDim.new(0.05, 0) }),
			gradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 130, 130)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 89, 89))
				}),
				Rotation = 90
			}),
			stroke = createElement(
				"UIStroke",
				{
					Color = Color3.fromRGB(209, 209, 209),
					Thickness = thickness,
					Transparency = v12(0)
				},
				{
					uIGradient = createElement("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 130, 130)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 89, 89))
						}),
						Rotation = 90
					})
				}
			),
			leftIcon = createElement(ImageLabel, {
				Rotation = -10,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 15, 0.5, 0),
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(0.8, 0.8),
				SizeConstraint = Enum.SizeConstraint.RelativeYY,
				Image = "rbxassetid://126633634893521",
				ImageTransparency = imageTransparency,
				ScaleType = Enum.ScaleType.Fit
			}),
			rightIcon = createElement(ImageLabel, {
				Rotation = 10,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -15, 0.5, 0),
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(0.8, 0.8),
				SizeConstraint = Enum.SizeConstraint.RelativeYY,
				Image = "rbxassetid://126633634893521",
				ImageTransparency = imageTransparency,
				ScaleType = Enum.ScaleType.Fit
			}),
			alert = createElement(TextLabel, {
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 0.5),
				Text = props.text,
				TextTransparency = v12(0),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				FontWeight = "Black",
				StrokeLineJoinMode = Enum.LineJoinMode.Bevel,
				StrokeThickness = 2,
				StrokeTransparency = v12(0.7)
			})
		}),
		glow = createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
			Size = thickness:map(function(p)
				local v13 = math.max(1, p / 5)
				return UDim2.new(1, v13 * 22, 1, v13 * 22)
			end),
			Image = "rbxassetid://18536350728",
			ImageTransparency = v12(0.43),
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(512, 512, 512, 512),
			ZIndex = 0
		}, {
			uIGradient1 = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 61, 106)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 108, 110))
				}),
				Rotation = 90
			})
		}),
		sizeConstraint = createElement("UISizeConstraint", { MinSize = Vector2.new(300, 0) })
	})
end

return React.memo(DangerAlert)