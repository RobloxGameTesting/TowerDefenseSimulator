local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local color = Color3.fromRGB(249, 0, 149)

local Animator = {}
Animator.__index = Animator

local function backIn(value: number) -- 1 equivalent call inferred from this helper
	local v = math.clamp(value, 0, 1)
	return v ^ 3 * 2.70158 - v ^ 2 * 1.70158
end

local function getEmitters(folder)
	local emitters = {}

	for _, emitter in folder:GetDescendants() do
		if emitter:IsA("ParticleEmitter") then
			table.insert(emitters, {
				emitter = emitter,
				rate = emitter:GetAttribute("BaseRate") or emitter.Rate
			})
		end
	end

	return emitters
end

local function setRates(items, p: number) -- 4 equivalent calls inferred from this helper
	for _, item in items do
		item.emitter.Rate = item.rate * p
	end
end

local function hideModel(folder)
	for _, descendant in folder:GetDescendants() do
		if not (descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") or descendant:IsA("Trail") or descendant:IsA("Light")) then
			continue
		end

		descendant:Destroy()
	end
end

local function findLandedOrb(vector3: Vector3)
	for _, model in workspace.Trash:GetChildren() do
		local wormholeTarget = model:GetAttribute("WormholeTarget")

		if
			model:IsA("Model")
			and typeof(wormholeTarget) == "Vector3"
			and not model:GetAttribute("Claimed")
			and (wormholeTarget - vector3).Magnitude <= 6
		then
			return model, model:GetAttribute("SpringTime") ~= nil
		end
	end

	return nil, false
end

local function createPortal(position: Vector3)
	local umbra = ReplicatedStorage.Assets.Effects.Mob:FindFirstChild("Umbra")
	local wormhole = umbra and umbra:FindFirstChild("Wormhole")
	local portal = wormhole and wormhole:FindFirstChild("Portal")

	if not (portal and portal:IsA("Model")) then
		return nil
	end

	local clone = portal:Clone()

	for _, part in clone:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
	end

	local hole = clone:FindFirstChild("Hole", true)
	local pointLight = Instance.new("PointLight")
	pointLight.Color = color
	pointLight.Brightness = 2
	pointLight.Range = 12
	pointLight.Shadows = false
	pointLight.Parent = hole and hole:FindFirstChildWhichIsA("BasePart") or clone.PrimaryPart

	clone:ScaleTo(0.35)
	clone:PivotTo(CFrame.new(position))
	clone.Parent = workspace.Trash
	EmitterManager.manualEmit(clone)
	return clone
end

function Animator:Initialize()
	local primaryPart = self.Model.PrimaryPart
	local scalar = self.Path:GetScalar(self.PathDistance + 1)
	primaryPart.CFrame = CFrame.new(
		primaryPart.Position,
		scalar * Vector3.new(1, 0, 1) + Vector3.new(0, 1, 0) * primaryPart.Position.Y
	)

	hideModel(self.Model)

	local v = (self.Position or primaryPart.Position) + Vector3.new(0, 4.8, 0)

	local selection = Instance.new("Part")
	selection.Name = "Selection"
	selection.Shape = Enum.PartType.Ball
	selection.Size = Vector3.new(7, 7, 7)
	selection.CFrame = CFrame.new(v)
	selection.Transparency = 0.999
	selection.Anchored = true
	selection.CanCollide = false
	selection.CanTouch = false
	selection.CastShadow = false
	selection.Parent = self.Model

	local v2 = nil
	local v3 = {}
	local v4 = {}
	local pointLight = nil
	local v5 = 0
	local v6 = 0
	local total = 0
	local v7 = nil
	local v8 = 1
	local v9 = 0.35
	local flag = false

	local function adopt(instance)
		v2 = instance
		local wormholeTarget = instance:GetAttribute("WormholeTarget")

		if typeof(wormholeTarget) == "Vector3" then
			v = wormholeTarget
		end

		v5 = instance:GetAttribute("SpringTime") or 0
		v6 = instance:GetAttribute("Spin") or 0
		instance:SetAttribute("Claimed", true)

		local hole = instance:FindFirstChild("Hole", true)
		local aura = instance:FindFirstChild("Aura", true)
		v3 = not hole and {} or getEmitters(hole)
		v4 = not aura and {} or getEmitters(aura)
		pointLight = instance:FindFirstChildWhichIsA("PointLight", true)
	end

	local heartbeatConnection = nil
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		local v10 = dt * GameState.TimeScale

		if not v2 then
			if flag then
				heartbeatConnection:Disconnect()
				return
			end

			total += v10
			local landedOrb, v11 = findLandedOrb(v)

			if landedOrb and v11 then
				adopt(landedOrb)
			else
				if landedOrb and total < 1.5 then
					return
				end

				local portal = createPortal(v)

				if portal then
					adopt(portal)
				else
					heartbeatConnection:Disconnect()
					return
				end
			end
		end

		local v11 = v2
		v6 += v10 * 0.6

		if v7 then
			v7 += v10
			local v12 = math.clamp(v7 / 0.45, 0, 1)
			local v13 = v8
			v11:ScaleTo((math.max(v13 * (1 - backIn(v12)), 0.01))) -- inferred equivalent call

			if pointLight then
				pointLight.Brightness = (1 - v12) * 3
			end
		else
			v5 += v10
			local v12 = v5
			v9 = 1 - math.exp(v12 * -4) * 0.65 * math.cos(v12 * 10)
			local v13 = math.exp(v12 * -5) * 2.5 * math.sin(v12 * 16)
			local v14 = math.sin(v12 * 3) * 0.04 + 1

			v11:ScaleTo((math.max(v9 * v14, 0.01)))
			v11:PivotTo(CFrame.new(v - Vector3.new(0, 1, 0) * v13) * CFrame.Angles(0, v6, 0))
			setRates(v3, 1) -- inferred equivalent call
			setRates(v4, math.clamp(v12 / 0.5, 0, 1)) -- inferred equivalent call

			if pointLight then
				pointLight.Brightness = math.exp(v12 * -5) * 4 + 2 + math.sin(v12 * 3) * 0.5
			end
		end
	end)

	self.OnDestroy:Connect(function()
		flag = true
		local v10 = v2

		if not v10 then
			return
		end

		v7 = 0
		v8 = v9
		setRates(v3, 0) -- inferred equivalent call
		setRates(v4, 0) -- inferred equivalent call
		EmitterManager.manualEmit(v10)
		task.delay(3, function()
			heartbeatConnection:Disconnect()
			v10:Destroy()
		end)
	end)

	self.Executables = {}
end

return Animator