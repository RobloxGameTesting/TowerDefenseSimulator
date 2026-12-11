local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)

local useSpring = ReactFlow.useSpring
local useTween = ReactFlow.useTween
local createElement = React.createElement
local memo = React.memo
local useRef = React.useRef
local useEffect = React.useEffect

return memo(function(props)
	local timer = props.timer
	local title = props.title
	local color = props.color
	local visible = props.Visible ~= false

	local v = useSound("Timer")

	local v2 = useRef(title)
	local v3 = useRef(0)
	local v4, v5 = useSpring({ start = 0, target = 0, damper = 1, speed = 8 })

	local v6, v7 = useSpring({ start = 0, target = 0, damper = 0.6, speed = 10 })

	local v8, v9 = useSpring({ start = 0, target = 0, damper = 0.6, speed = 10 })

	local rotation, v10 = useTween({
		start = 0,
		target = 0,
		info = TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	})

	useEffect(function()
		if not visible then
			return
		end

		local flag = true
		local thread = task.spawn(function()
			local total = 0

			while flag do
				task.wait(1)

				v10({ target = total })

				total += 180
			end
		end)

		return function()
			flag = false
			task.cancel(thread)
		end
	end, { visible })

	useEffect(function()
		local current = v2.current
		v2.current = title

		if current == title then
			return
		end

		v9({ force = 200 })
	end, { title })

	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 1),
		Position = props.Position or UDim2.fromScale(0, -0.01),
		Size = props.Size or UDim2.fromScale(1, 0.1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ZIndex = 2
	}, {
		title = createElement("TextLabel", {
			Size = UDim2.fromScale(1, 0.5),
			Position = v8:map(function(p)
				return UDim2.new(1, 0, 0.5, -p)
			end),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundTransparency = 1,
			Text = title,
			TextColor3 = color,
			TextScaled = true,
			TextXAlignment = timer and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Bottom,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.ExtraBold,
				Enum.FontStyle.Normal
			)
		}, {
			stroke = createElement("UIStroke", {
				Thickness = 2,
				Transparency = 0.5,
				Color = Color3.new(0, 0, 0)
			}),
			gradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(0.6, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(0.601, Color3.fromRGB(235, 235, 235)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 235, 235))
				}),
				Rotation = 90
			})
		}),
		timer = timer and createElement("TextLabel", {
			Size = UDim2.new(0, 100, 0.5, 0),
			Position = v6:map(function(p)
				return UDim2.new(0.97, 0, 0.5, -p)
			end),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundTransparency = 1,
			Text = timer:map(function(p)
				local current2 = math.floor(p)
				local current = v3.current
				v3.current = current2

				if current ~= current2 and p <= 6 then
					v()
					v5({ force = 18 })

					v7({ force = 200 })
				end

				return string.format("%02d:%02d", p / 60, p % 60)
			end),
			TextColor3 = v4:map(function(p)
				return Color3.new(1, 1, 1):Lerp(Color3.new(1, 0, 0), (math.min(1, p)))
			end),
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextYAlignment = Enum.TextYAlignment.Center,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.ExtraBold,
				Enum.FontStyle.Normal
			)
		}, {
			stroke = createElement("UIStroke", {
				Thickness = 2,
				Transparency = 0.5,
				Color = Color3.new(0, 0, 0)
			})
		}),
		icon = timer and createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.8, 0.5),
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromScale(0.5, 0.5),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Image = "rbxassetid://5577896365",
			ScaleType = Enum.ScaleType.Fit,
			Rotation = rotation
		})
	}, props.children)
end)