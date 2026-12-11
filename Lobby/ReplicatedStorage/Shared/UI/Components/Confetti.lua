local RunService = game:GetService("RunService")

local v = {}
local random = Random.new()

local function createParticleFrame(parent, vector2: Vector2, vector2_2: Vector2, p: number, p2: number, p3: number)
	local v2 = p * 0.66
	local v3 = (vector2_2.Unit + Vector2.new(random:NextNumber(-p3, p3), random:NextNumber(-p3, p3))).Unit * (p + random:NextNumber(-v2, v2))

	local number = random:NextNumber(10, 20)
	local v4 = number * random:NextNumber(0.4, 0.6)

	local confetti = Instance.new("Frame")
	confetti.Name = "Confetti"
	confetti.Size = UDim2.fromOffset(number, v4)
	confetti.Position = UDim2.fromOffset(vector2.X, vector2.Y)
	confetti.Rotation = random:NextInteger(0, 360)
	confetti.BackgroundColor3 = Color3.fromHSV(random:NextNumber(), 0.5, 1)
	confetti.BorderSizePixel = 0
	confetti.Parent = parent

	return {
		frame = confetti,
		x = vector2.X,
		y = vector2.Y,
		rotation = confetti.Rotation,
		life = p2 + random:NextNumber(0, 1),
		velocityX = v3.X,
		velocityY = v3.Y
	}
end

local function createContainer(zIndex: number, p, screenGui)
	local confettiStage = Instance.new("Frame")
	confettiStage.Name = "ConfettiStage"
	confettiStage.Size = UDim2.fromScale(1, 1)
	confettiStage.BackgroundTransparency = 1
	confettiStage.ClipsDescendants = true
	confettiStage.ZIndex = zIndex
	confettiStage.Parent = screenGui

	v[confettiStage] = p

	confettiStage.Destroying:Connect(function()
		v[confettiStage] = nil
	end)

	return confettiStage
end

local function createConfetti(container, list, amount: number, vector2: Vector2, direction: Vector2, force: number, lifetime: number, radius: number?)
	local v2 = (radius or 0.4) / 2

	for _ = 1, amount do
		table.insert(list, createParticleFrame(container, vector2, direction, force, lifetime, v2))
	end
end

RunService:UnbindFromRenderStep("UPDATE_CONFETTI")
RunService:BindToRenderStep("UPDATE_CONFETTI", Enum.RenderPriority.First.Value, function(p)
	for k, list in pairs(v) do
		if k.Parent then
			for i = #list, 1, -1 do
				local item = list[i]
				local life = item.life - p

				if life <= 0 then
					item.frame:Destroy()
					table.remove(list, i)
				else
					item.life = life
					item.x += item.velocityX
					item.y += item.velocityY
					item.velocityX *= 0.95
					item.velocityY *= 0.95
					item.velocityY += 0.2
					item.rotation += 1

					item.frame.Position = UDim2.fromOffset(item.x, item.y)
					item.frame.Rotation = item.rotation
					item.frame.BackgroundTransparency = 1 - math.clamp(life, 0, 1)
				end
			end

			if #list < 1 then
				k:Destroy()
				v[k] = nil
			end
		else
			v[k] = nil
		end
	end
end)

local function getSignal(p)
	if typeof(p) == "RBXScriptSignal" then
		return p
	end

	return p and p.Event
end

return function(p)
	local frame = Instance.new("Frame")

	local zIndex = p.AlwaysOnTop and 1000 or -1000
	local emitters = p.Emitters or {
		{ Amount = 20, Direction = Vector2.new(1, -1) }
	}

	local event = p.Event

	for k, v2 in p do
		if k ~= "Event" and k ~= "AlwaysOnTop" and k ~= "Emitters" and k ~= "Radius" then
			frame[k] = v2
		end
	end

	frame.Size = p.Size or UDim2.fromScale(1, 1)
	frame.Position = p.Position or UDim2.fromScale(0, 0)
	frame.BackgroundTransparency = 1

	if typeof(event) ~= "RBXScriptSignal" and event then
		event = event.Event
	end

	if event then
		local connection = event:Connect(function()
			if not frame.Parent then
				return
			end

			local v2 = frame.AbsolutePosition + frame.AbsoluteSize / 2
			local screenGui = frame:FindFirstAncestorOfClass("ScreenGui") or frame.Parent

			if not screenGui then
				return
			end

			local container = createContainer(zIndex, {}, screenGui)
			local v3 = v[container]

			for _, emitter in emitters do
				createConfetti(
					container,
					v3,
					emitter.Amount,
					v2,
					emitter.Direction,
					emitter.Force or 30,
					emitter.Lifetime or 5,
					emitter.Radius
				)
			end
		end)

		frame.Destroying:Connect(function()
			connection:Disconnect()
		end)
	end

	return frame
end