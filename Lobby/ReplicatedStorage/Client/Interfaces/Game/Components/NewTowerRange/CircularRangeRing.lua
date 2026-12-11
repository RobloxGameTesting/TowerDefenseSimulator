local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local createElement = React.createElement
local memo = React.memo
local useEffect = React.useEffect
local useRef = React.useRef
local joinBindings = React.joinBindings

local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)

local v = {}
local fn = nil

local function map(object, fn2) -- 1 equivalent call inferred from this helper
	if typeof(object) == "table" and object.map then
		return object:map(fn2)
	end

	return fn2(object)
end

local function ensureUpdater()
	if fn then
		return
	end

	local heartbeatConnection = RunService.Heartbeat:Connect(function(_)
		local v2 = {}
		local currents = {}
		local flag = false

		for k, attachment in v do
			local current = k.current

			if not current then
				continue
			end

			local cframe = CFrame.new()
			local v3

			if attachment:IsA("Attachment") then
				v3 = attachment.WorldPosition
			else
				v3 = attachment.Position + Vector3.new(0, 0.2, 0)

				if current:IsA("BasePart") and current.Shape == Enum.PartType.Cylinder then
					cframe = CFrame.Angles(-1.5707963267948966, 1.5707963267948966, 0)
				end
			end

			table.insert(v2, CFrame.new(v3) * cframe)
			table.insert(currents, current)
			flag = true
		end

		if flag then
			workspace:BulkMoveTo(currents, v2, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)

	fn = function()
		if heartbeatConnection.Connected then
			heartbeatConnection:Disconnect()
		end

		fn = nil
	end
end

local function stopUpdaterIfIdle()
	if not fn or next(v) ~= nil then
		return
	end

	fn()
end

local memo2 = React.memo(function(props)
	local color = props.color
	local radius = props.radius

	local mapped = radius:map(function(p)
		return UDim2.fromOffset(p * 32 * 2, p * 32 * 2)
	end)
	local size

	if props.towerCircleRange then
		size = props.towerCircleRange:map(function(value)
			value = value or 0
			return UDim2.fromOffset(value * 32 * 2, value * 32 * 2)
		end) or mapped
	else
		size = mapped
	end

	local enabled = radius:map(function(p): boolean
		return p > 0
	end)

	if props.towerCircle and props.towerCircleRange then
		if typeof(props.towerCircleRange) == "table" and props.towerCircleRange.map then
			enabled = joinBindings({ radius, props.towerCircleRange }):map(function(list): boolean
				return list[1] > 0 or (list[2] or 0) > 0
			end)
		elseif typeof(props.towerCircleRange) == "number" and props.towerCircleRange > 0 then
			enabled = radius:map(function(): boolean
				return true
			end)
		end
	end

	return createElement("SurfaceGui", {
		Brightness = 2,
		PixelsPerStud = 32,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
		Face = Enum.NormalId.Top,
		AlwaysOnTop = props.alwaysOnTop,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = enabled
	}, {
		towerBoundary = props.towerCircle and createElement("CanvasGroup", {
			GroupTransparency = 0.1,
			BackgroundColor3 = color,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 10
		}, {
			bounding = createElement("ImageLabel", {
				Image = "rbxassetid://300134974",
				ImageTransparency = 0.3,
				ImageColor3 = color,
				ScaleType = Enum.ScaleType.Tile,
				SliceCenter = Rect.new(0, 256, 0, 256),
				TileSize = UDim2.fromOffset(30, 30),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = color,
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = size,
				ZIndex = 5
			}, {
				uICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				uiStroke = createElement("UIStroke", {
					Thickness = 3,
					Color = color,
					Enabled = true
				})
			})
		}),
		bounding = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = color,
			BackgroundTransparency = 0.8,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = mapped,
			ZIndex = 5
		}, {
			uIStroke = createElement("UIStroke", { Color = color, Thickness = 5 }),
			uICorner3 = createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
		})
	})
end, function(data, data2): boolean
	return data.radius == data2.radius
		and data.color == data2.color
		and data2.towerCircle == data.towerCircle
		and data2.alwaysOnTop == data.alwaysOnTop
end)

return memo(function(props)
	local target = props.target
	local color = props.color
	local radius = props.radius
	local alwaysOnTop = props.alwaysOnTop or false

	local towerCircle = props.towerCircle or false
	local towerCircleRange = props.towerCircleRange

	local ref = useRef(nil)

	local v2, v3 = ReactFlow.useTween({ start = 0, target = 1, info = TweenInfo.new(0.2) })
	local mapped = joinBindings({ radius, v2 }):map(function(list)
		return list[1] * list[2]
	end)
	local v4

	if towerCircle and towerCircleRange then
		if typeof(towerCircleRange) == "table" and towerCircleRange.map then
			v4 = joinBindings({ mapped, towerCircleRange }):map(function(list)
				return (math.max(list[1], list[2] or 0))
			end)
		elseif typeof(towerCircleRange) == "number" then
			v4 = mapped:map(function(p)
				return (math.max(p, towerCircleRange))
			end)
		else
			v4 = mapped
		end
	else
		v4 = mapped
	end

	useEffect(function()
		if target then
			if not fn then
				local heartbeatConnection = RunService.Heartbeat:Connect(function(_)
					local v5 = {}
					local currents = {}
					local flag = false

					for k, attachment in v do
						local current = k.current

						if not current then
							continue
						end

						local cframe = CFrame.new()
						local v6

						if attachment:IsA("Attachment") then
							v6 = attachment.WorldPosition
						else
							v6 = attachment.Position + Vector3.new(0, 0.2, 0)

							if current:IsA("BasePart") and current.Shape == Enum.PartType.Cylinder then
								cframe = CFrame.Angles(-1.5707963267948966, 1.5707963267948966, 0)
							end
						end

						table.insert(v5, CFrame.new(v6) * cframe)
						table.insert(currents, current)
						flag = true
					end

					if flag then
						workspace:BulkMoveTo(currents, v5, Enum.BulkMoveMode.FireCFrameChanged)
					end
				end)

				fn = function()
					if heartbeatConnection.Connected then
						heartbeatConnection:Disconnect()
					end

					fn = nil
				end
			end

			v[ref] = target and target:FindFirstChild("HeightOffset") or target

			v3({ start = 0, target = 1 })

			return function()
				v[ref] = nil

				if fn then
					if next(v) ~= nil then
						return
					end

					fn()
				end
			end
		end

		v[ref] = nil

		if fn then
			if next(v) ~= nil then
				return
			end

			fn()
		end
	end, { target })

	useReactBindings(function()
		v3({ start = 0, target = 1 })
	end, { radius })

	if not target then
		return
	end

	local v5 = typeof(target) == "Instance" and (target:IsA("BasePart") or target:IsA("Attachment"))
	assert(v5, "Target part must be a BasePart")

	local function fn2(p)
		return (Vector3.new(p * 2, 0, p * 2))
	end

	return createElement("Part", {
		Size = map(v4, fn2), -- inferred equivalent call
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Transparency = 1,
		ref = ref
	}, {
		boundary = createElement(memo2, {
			radius = mapped,
			color = color,
			alwaysOnTop = alwaysOnTop,
			towerCircle = towerCircle,
			towerCircleRange = towerCircleRange
		})
	})
end)