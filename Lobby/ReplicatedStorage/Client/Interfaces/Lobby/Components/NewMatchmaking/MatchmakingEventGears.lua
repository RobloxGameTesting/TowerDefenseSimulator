local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local createElement = React.createElement
local joinBindings = React.joinBindings
local useBinding = React.useBinding
local useEffect = React.useEffect

local color = Color3.fromRGB(185, 151, 94)

local v = { start = 0, target = 0, damper = 1.5, speed = 18 }

local function MatchmakingEventGears(props)
	local v2, v3 = useBinding(0)
	local v4, v5 = ReactFlow.useSpring(v)
	local v6, v7 = ReactFlow.useSpring(v)

	useEffect(function()
		if not props.active then
			return nil
		end

		local total = 0
		local v8 = 0
		local v9 = 0

		local heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			total += dt
			v3(total * 5)

			local v10 = total // 1

			if v10 ~= v8 then
				v8 = v10
				v5({
					target = v8 * 20
				})
			end

			local v11 = math.max(0, (total - 0.5) // 1)

			if v11 ~= v9 then
				v9 = v11
				v7({
					target = v9 * 20
				})
			end
		end)

		return function()
			heartbeatConnection:Disconnect()
		end
	end, { props.active })

	local mapped = joinBindings({ v2, v4 }):map(function(list)
		return list[1] + list[2]
	end)

	local mapped2 = joinBindings({ v2, v6 }):map(function(list)
		return (list[1] + list[2]) * -1.5
	end)

	local v8 = props.height * 0.5
	local v9 = props.height * 0.36
	local v10 = v8 * 0.25

	return createElement("Frame", {
		Active = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = props.position,
		Size = UDim2.new(1, 0, 0, props.height),
		ZIndex = props.zIndex
	}, {
		TopLeftGear = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = "rbxassetid://93884106455236",
			ImageColor3 = color,
			Position = UDim2.fromScale(0, 0),
			Rotation = mapped2,
			Size = UDim2.fromOffset(v9, v9)
		}),
		BottomRightGear = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = "rbxassetid://111544058519525",
			ImageColor3 = color,
			Position = UDim2.new(1, -v10, 1, -v10),
			Rotation = mapped,
			Size = UDim2.fromOffset(v8, v8)
		})
	})
end

return MatchmakingEventGears