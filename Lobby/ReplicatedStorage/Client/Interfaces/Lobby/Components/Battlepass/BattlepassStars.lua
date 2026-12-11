local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local useEffect = React.useEffect
local useBinding = React.useBinding
local useMemo = React.useMemo
local useRef = React.useRef
local useState = React.useState
local createElement = React.createElement
local memo = React.memo

local random = Random.new()

local function id() -- 1 equivalent call inferred from this helper
	return HttpService:GenerateGUID(false)
end

local v = memo(function(props)
	local duration = props.duration
	local speed = props.speed
	local remove = props.remove

	local position = useMemo(function()
		return UDim2.fromScale(random:NextNumber(0, 1), random:NextNumber(0, 1))
	end, {})

	local v = useMemo(function()
		return random:NextNumber(duration.Min, duration.Max)
	end, {})

	local rotation, v2 = useBinding(0)

	local v3, v4 = ReactFlow.useTween({
		info = TweenInfo.new(v / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		target = 0,
		start = 0
	})

	useEffect(function()
		local total = 0
		local v5 = random:NextNumber() * 360

		local heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
			total += dt * speed
			v2(v5 + total)
		end)

		local thread = task.spawn(function()
			task.delay(v, function()
				remove()
			end)
		end)

		local thread2 = task.spawn(function()
			v4({ start = 0, target = 1 })

			task.wait(v / 2)
			v4({ start = 1, target = 0 })
		end)

		return function()
			task.cancel(thread)
			task.cancel(thread2)

			heartbeatConnection:Disconnect()
		end
	end, {})

	return createElement("ImageLabel", {
		Image = "rbxassetid://9808478554",
		ImageTransparency = props.Transparency,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = position,
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		Size = v3:map(function(p)
			local v5 = p * props.scale
			return UDim2.fromScale(0.2 * v5, 0.2 * v5)
		end),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ZIndex = 999,
		Rotation = rotation
	})
end)

local function BattlepassStars(props)
	local transparency = props.Transparency or useBinding(0)
	local duration = props.duration or NumberRange.new(1)
	local speed = props.speed or 90
	local scale = props.scale or 1
	local rate = props.rate or 1

	local v2 = useRef({})
	local _, setState = useState()

	local reduced = tbl.reduce(v2.current, function(p, _, p2)
		p[p2] = createElement(v, {
			Transparency = transparency,
			rate = rate,
			speed = speed,
			scale = scale,
			duration = duration,
			remove = function()
				local v3 = v2.current[p2] ~= nil
				v2.current[p2] = nil

				if v3 then
					setState({})
				end
			end
		})

		return p
	end, {})

	useEffect(function()
		local flag = true
		local thread = task.spawn(function()
			while flag do
				task.wait(1 / rate)

				if not (transparency:getValue() < 1) then
					continue
				end

				v2.current[id()] = true -- inferred equivalent call
				setState({})
			end
		end)

		return function()
			flag = false
			task.cancel(thread)
		end
	end, { rate })

	return createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		ZIndex = 999
	}, {
		stars = createElement(React.Fragment, nil, reduced)
	})
end

return memo(BattlepassStars)