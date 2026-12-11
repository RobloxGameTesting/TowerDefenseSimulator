local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local useEffect = React.useEffect
local useBinding = React.useBinding
local createElement = React.createElement
local joinBindings = React.joinBindings

local random = Random.new()

local function star()
	local v = useBinding(random:NextNumber(0, 1))
	local v2 = useBinding(random:NextNumber(0, 1))

	local scale, v3 = ReactFlow.useTween({
		info = TweenInfo.new(0.3, Enum.EasingStyle.Linear),
		target = 0,
		start = 0
	})

	local rotation, v4 = useBinding(0)

	useEffect(function()
		local total = 0
		local heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
			total += dt * 90
			v4(total)
		end)

		local thread = task.spawn(function()
			while true do
				local v5 = math.random(3, 7) * 2

				v3({
					target = 1,
					info = TweenInfo.new(0.2, Enum.EasingStyle.Linear)
				})
				task.delay(0.3, function()
					v3({
						target = 0.3,
						info = TweenInfo.new(v5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
					})
				end)

				task.wait(v5)
			end
		end)

		return function()
			heartbeatConnection:Disconnect()
			task.cancel(thread)
		end
	end, {})

	return React.createElement("ImageLabel", {
		Image = "rbxassetid://10598374841",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = joinBindings({ v, v2 }):map(function(list)
			return UDim2.fromScale(list[1], list[2])
		end),
		Size = UDim2.fromOffset(50, 50),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ZIndex = 999,
		Rotation = rotation
	}, {
		uIScale = createElement("UIScale", { Scale = scale })
	})
end

return function(p)
	local children = {}

	for _ = 1, p.Amount or 8 do
		table.insert(children, (createElement(star)))
	end

	return createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		ZIndex = 999
	}, {
		stars = createElement(React.Fragment, nil, children)
	})
end