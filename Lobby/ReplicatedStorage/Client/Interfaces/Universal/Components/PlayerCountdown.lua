local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Components = ReplicatedStorage.Client.Interfaces.Components

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local isRunning = RunService:IsRunning()

local useEffect = React.useEffect
local useBinding = React.useBinding
local joinBindings = React.joinBindings
local createElement = React.createElement
local memo = React.memo

local useSpring = ReactFlow.useSpring
local useGroupAnimation = ReactFlow.useGroupAnimation
local useAnimation = ReactFlow.useAnimation
local Tween = ReactFlow.Tween

local function now() -- 3 equivalent calls inferred from this helper
	if isRunning then
		return workspace:GetServerTimeNow()
	end

	return tick()
end

local function PlayerCountdown(p)
	local visible = p.Visible ~= false
	local endTime = p.endTime

	local v = useSound("Timer")

	local text, v2 = useBinding(endTime)
	local rotation, v3 = useBinding(0)
	local imageTransparency, v4 = useBinding(0)

	local thickness, v5 = useSpring({ start = 10, target = 10, speed = 10, damper = 1 })

	local v6, v7 = useSpring({ start = 0, target = 1, speed = 15, damper = 0.8 })

	local v8, v9 = useGroupAnimation({
		enabled = useAnimation({
			fade = Tween({
				target = 0,
				info = TweenInfo.new(1, Enum.EasingStyle.Exponential)
			}),
			loaderCircleScale = Tween({
				target = 1,
				info = TweenInfo.new(1, Enum.EasingStyle.Exponential)
			}),
			vignetteScale = Tween({
				target = 1,
				info = TweenInfo.new(1, Enum.EasingStyle.Exponential)
			}),
			titlePositiion = Tween({
				target = UDim2.fromScale(0.5, 0.2),
				info = TweenInfo.new(1, Enum.EasingStyle.Exponential)
			}),
			counterPosition = Tween({
				target = UDim2.fromScale(0.5, 0.5),
				info = TweenInfo.new(1, Enum.EasingStyle.Exponential)
			}),
			loaderPosition = Tween({
				target = UDim2.fromScale(0.5, 0.5),
				info = TweenInfo.new(1, Enum.EasingStyle.Exponential)
			})
		}),
		disabled = useAnimation({
			fade = Tween({
				target = 1,
				info = TweenInfo.new(1, Enum.EasingStyle.Exponential)
			}),
			loaderCircleScale = Tween({
				target = 1.2,
				info = TweenInfo.new(1, Enum.EasingStyle.Exponential)
			}),
			vignetteScale = Tween({
				target = 1.2,
				info = TweenInfo.new(1, Enum.EasingStyle.Exponential)
			}),
			titlePositiion = Tween({
				target = UDim2.new(0.5, 0, 0.2, 100),
				info = TweenInfo.new(1, Enum.EasingStyle.Exponential)
			}),
			counterPosition = Tween({
				target = UDim2.new(0.5, 0, 0.5, 100),
				info = TweenInfo.new(1, Enum.EasingStyle.Exponential)
			}),
			loaderPosition = Tween({
				target = UDim2.new(0.5, 0, 0.5, 100),
				info = TweenInfo.new(1, Enum.EasingStyle.Exponential)
			})
		})
	}, {
		fade = 1,
		vignetteScale = 1.2,
		loaderCircleScale = 1.2,
		titlePositiion = UDim2.new(0.5, 0, 0.2, 100),
		counterPosition = UDim2.new(0.5, 0, 0.5, 100),
		loaderPosition = UDim2.new(0.5, 0, 0.5, 100)
	})

	local v10 = useTransparencyModifier(v8.fade)
	local mapped = v8.fade:map(function(p2): boolean
		return p2 < 1
	end)

	useEffect(function()
		v9(visible and "enabled" or "disabled")
		local renderSteppedConnection

		if visible then
			renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
				v4(math.abs((math.sin(tick() / 2))) * 0.4 - 0.2)
				v3(rotation:getValue() + dt * 180)
			end)
		else
			renderSteppedConnection = nil
		end

		return function()
			if renderSteppedConnection and renderSteppedConnection.Connected then
				renderSteppedConnection:Disconnect()
			end
		end
	end, { visible })

	useEffect(function()
		if not endTime then
			return
		end

		local thread = task.spawn(function()
			v2((math.round(endTime - now()))) -- inferred equivalent call

			while now() < endTime do -- inferred equivalent call
				local v11 = math.round(endTime - now()) -- inferred equivalent call
				local v12 = v11 > 99999
				local v13 = v12 and "∞" or v11

				if text:getValue() ~= v13 then
					v7({ force = 1 })

					v5({ force = 400 })

					if not v12 and v13 <= 10 then
						v()
					end

					v2(v13)
				end

				task.wait(0.5)
			end

			v2(0)
		end)

		return function()
			task.cancel(thread)
		end
	end, { endTime })

	return createElement("Frame", {
		Active = mapped,
		Visible = mapped,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1)
	}, {
		contentContainer = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1)
		}, {
			loader = createElement("Frame", {
				Size = UDim2.fromScale(0.3, 0.3),
				SizeConstraint = Enum.SizeConstraint.RelativeYY,
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Rotation = rotation,
				LayoutOrder = 1,
				Visible = true
			}, {
				scale = createElement("UIScale", { Scale = v8.loaderCircleScale }),
				corner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				stroke = createElement(
					"UIStroke",
					{
						Thickness = thickness,
						Color = Color3.fromRGB(255, 255, 255),
						Transparency = v10(0)
					},
					{
						gradient = createElement("UIGradient", {
							Rotation = 0,
							Transparency = NumberSequence.new(0),
							Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0, Color3.fromRGB(236, 36, 83)),
								ColorSequenceKeypoint.new(0.499, Color3.fromRGB(236, 36, 83)),
								ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 149, 248)),
								ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 149, 248))
							})
						})
					}
				)
			}),
			counter = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Normal
				),
				LayoutOrder = 1,
				Size = UDim2.fromScale(2, 0.6),
				Text = text,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextColor3 = Color3.fromRGB(229, 229, 229),
				TextTransparency = v10(0),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				Position = joinBindings({ v8.counterPosition, v6 }):map(function(list)
					return list[1] + UDim2.fromScale(0, -list[2])
				end)
			}, {
				stroke = createElement("UIStroke", { Thickness = 3, Transparency = v10(0.8) })
			}),
			title = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				FontFace = Font.new(
					"rbxasset://fonts/families/SourceSansPro.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Normal
				),
				LayoutOrder = 1,
				Position = v8.titlePositiion,
				Size = UDim2.fromScale(1, 0.05),
				Text = "WAITING FOR PLAYERS...",
				TextColor3 = Color3.fromRGB(229, 229, 229),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				TextTransparency = v10(0)
			}, {
				stroke = createElement("UIStroke", { Thickness = 3, Transparency = v10(0.8) })
			}),
			vignette = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = "rbxassetid://18720210000",
				ImageTransparency = imageTransparency,
				Position = UDim2.fromScale(0.5, 0.5),
				ScaleType = Enum.ScaleType.Slice,
				Size = UDim2.fromScale(1.03, 1.08),
				SliceCenter = Rect.new(384, 384, 384, 384)
			}, {
				scale = createElement("UIScale", { Scale = v8.vignetteScale }),
				gradient = createElement("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(236, 36, 83)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 149, 248))
					}),
					Rotation = 62.5
				})
			})
		})
	})
end

return memo(PlayerCountdown)