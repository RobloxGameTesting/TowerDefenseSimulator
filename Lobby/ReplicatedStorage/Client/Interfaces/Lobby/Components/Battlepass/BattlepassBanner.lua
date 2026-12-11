local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local Seasons = require(ReplicatedStorage.Shared.Data.Seasons)

local BattlepassButton = require(script.Parent.BattlepassButton)

local useCountdown = require(Hooks.useCountdown)
local useScale = require(Hooks.useScale)
local useSound = require(Hooks.useSound)

local Tween = ReactFlow.Tween
local useGroupAnimation = ReactFlow.useGroupAnimation
local useAnimation = ReactFlow.useAnimation

local memo = React.memo
local Event = React.Event
local useMemo = React.useMemo
local useCallback = React.useCallback
local joinBindings = React.joinBindings
local createElement = React.createElement

local function formatTimer(item: number)
	local v = math.floor(item / 86400)
	local v2 = math.floor(item % 86400 / 3600)
	local v3 = math.floor(item % 3600 / 60)
	local v4 = math.floor(item % 60)

	if v > 0 then
		return string.format("%d days", v)
	end

	if v2 > 0 then
		return string.format("%02d:%02d:%02d", v2, v3, v4)
	end

	return string.format("%02d:%02d", v3, v4)
end

local function BattlepassBanner(props)
	local visible = props.Visible ~= false
	local name = props.name or ""
	local clicked = props.clicked
	local showEnded = props.showEnded ~= false

	local v = useSound("Click")

	local v2 = math.max(0.4, (math.min(1, useScale(1))))
	local v3 = useMemo(function()
		return Seasons.Seasons[name]
	end, { name })

	local unixTimestamp = v3 and v3.startsAt and v3.startsAt.UnixTimestamp or 0
	local unixTimestamp2 = v3 and v3.endsAt and v3.endsAt.UnixTimestamp or 0

	local mapped = joinBindings({ useCountdown(unixTimestamp), (useCountdown(unixTimestamp2)) }):map(function(list)
		local item = list[1]
		local item2 = list[2]

		if not showEnded then
			return name
		end

		if item > 0 then
			return `{formatTimer(item)} left until the {name} battle pass starts!`
		end

		if item2 > 0 then
			return `{formatTimer(item2)} left until the {name} battle pass ends!`
		end

		return `{name} battle pass has ended!`
	end)

	local v4, v5 = useGroupAnimation({
		enabled = useAnimation({
			position = Tween({ target = UDim2.fromScale(0, 0), info = TweenInfo.new(0.2) }),
			shadowPosition = Tween({ target = UDim2.fromScale(0.5, 0.5), info = TweenInfo.new(0.2) }),
			shadowTransparency = Tween({ target = 0.2, info = TweenInfo.new(0.2) }),
			frameTransparency = Tween({ target = 0.2, info = TweenInfo.new(0.2) }),
			transparency = Tween({ target = 0, info = TweenInfo.new(0.2) })
		}),
		disabled = useAnimation({
			position = Tween({ target = UDim2.fromScale(0, -1), info = TweenInfo.new(0.2) }),
			shadowPosition = Tween({
				target = UDim2.fromScale(0.5, -0.5),
				info = TweenInfo.new(0.2)
			}),
			shadowTransparency = Tween({ target = 1, info = TweenInfo.new(0.2) }),
			frameTransparency = Tween({ target = 1, info = TweenInfo.new(0.2) }),
			transparency = Tween({ target = 1, info = TweenInfo.new(0.2) })
		})
	}, {
		transparency = 1,
		shadowTransparency = 0.2,
		frameTransparency = 0.2,
		shadowPosition = UDim2.fromScale(0.5, -0.5),
		position = UDim2.fromScale(0, -1)
	})

	local clicked2 = useCallback(function()
		v()

		if clicked then
			clicked()
		end
	end, { clicked })

	v5(visible and "enabled" or "disabled")

	return createElement("TextButton", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0),
		Position = props.Position or UDim2.new(0.5, 0, 0, RunService:IsRunning() and -40 or 50),
		Size = props.Size or UDim2.fromOffset(0, v2 * 60),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Text = "",
		Visible = v4.transparency:map(function(p): boolean
			return p < 0.99
		end),
		[Event.MouseButton1Down] = clicked2
	}, {
		frame = createElement("Frame", {
			BackgroundColor3 = Color3.fromRGB(48, 48, 48),
			BackgroundTransparency = v4.frameTransparency,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			Position = v4.position
		}, {
			buttonFrame = createElement("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Size = UDim2.fromOffset(v2 * 100, v2 * 35),
				Position = UDim2.fromScale(0.985, 0.5),
				BackgroundTransparency = 1
			}, {
				button = createElement(BattlepassButton, {
					Size = UDim2.fromScale(1, 1),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					transparency = v4.transparency,
					text = "View",
					clicked = clicked2
				})
			}),
			imageLabel = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Image = "rbxassetid://82991540492128",
				ImageTransparency = v4.shadowTransparency,
				LayoutOrder = -1,
				Position = UDim2.fromScale(0.5, 0.5),
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromOffset(v2 * 30, v2 * 30)
			}),
			textLabel = createElement("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Position = UDim2.fromScale(0.439, 0.292),
				Size = UDim2.fromOffset(0, v2 * 30),
				Text = mapped,
				TextTransparency = v4.transparency,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = math.round(v2 * 24)
			}),
			uIPadding = createElement("UIPadding", {
				PaddingBottom = UDim.new(0, v2 * 10),
				PaddingLeft = UDim.new(0, v2 * 10),
				PaddingRight = UDim.new(0, v2 * 10),
				PaddingTop = UDim.new(0, v2 * 10)
			}),
			uIListLayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, v2 * 15),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			uICorner = createElement("UICorner", {
				CornerRadius = UDim.new(0, v2 * 5)
			}),
			uIGradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(38, 38, 38))
				}),
				Rotation = 90
			})
		}),
		dropShadow = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Image = "http://www.roblox.com/asset/?id=9239716855",
			ImageTransparency = v4.shadowTransparency,
			Position = v4.shadowPosition,
			ScaleType = Enum.ScaleType.Slice,
			Size = UDim2.new(1, 14, 1, 14),
			SliceCenter = Rect.new(14, 14, 64, 24),
			ZIndex = -1
		})
	})
end

return memo(BattlepassBanner)