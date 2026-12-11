local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local UmbraEffects = require(script.Parent.UmbraEffects)

local Phase2Effects = {}

local function findBone(folder, p: string)
	for _, bone in folder:GetDescendants() do
		if bone:IsA("Bone") and bone.Name == p then
			return bone
		end
	end

	return nil
end

local function getRest(instance, primaryPart)
	local cframe = instance.CFrame
	local parent = instance.Parent

	while parent and parent ~= primaryPart and parent:IsA("Bone") do
		cframe = parent.CFrame * cframe
		parent = parent.Parent
	end

	return cframe
end

local function setEmissive(part, emissiveStrength: number) -- 2 equivalent calls inferred from this helper
	local surfaceAppearance = part:FindFirstChildOfClass("SurfaceAppearance")

	if surfaceAppearance then
		pcall(function()
			surfaceAppearance.EmissiveStrength = emissiveStrength
		end)
	end
end

local function lerp(p: number, p2: number, p3: number)
	return p + (p2 - p) * p3
end

function Phase2Effects.transform(parent, p: number)
	local primaryPart = parent.PrimaryPart
	local template = UmbraEffects.getTemplate("Phase2", "Model")
	local v = primaryPart and findBone(primaryPart, "Torso")

	if not (primaryPart and v and template and template:IsA("Model")) then
		return
	end

	local clone = template:Clone()
	clone:ScaleTo(parent:GetScale())
	local primaryPart2 = clone.PrimaryPart
	local bone = findBone(primaryPart2, "Torso")

	if not bone then
		clone:Destroy()
		return
	end

	local v2 = getRest(v, primaryPart) * getRest(bone, primaryPart2):Inverse()

	for _, bone2 in primaryPart2:GetDescendants() do
		local parent2 = bone2.Parent

		if not bone2:IsA("Bone") or not parent2 or findBone(primaryPart, bone2.Name) then
			continue
		end

		local bone3 = findBone(primaryPart, parent2.Name)

		if not bone3 then
			continue
		end

		local clone2 = bone2:Clone()
		clone2:ClearAllChildren()
		clone2.Parent = bone3
	end

	local character = parent:FindFirstChild("Character")
	local partsByName = {}

	for _, part in parent:GetChildren() do
		if part:IsA("MeshPart") and part:FindFirstChildWhichIsA("Motor6D") then
			partsByName[part.Name] = part
		end
	end

	for k, v3 in partsByName do
		v3.Name = k .. "Phase1"
	end

	local v3 = {}

	for _, part in clone:GetChildren() do
		local motor6D = part:FindFirstChildWhichIsA("Motor6D")

		if not (part:IsA("MeshPart") and motor6D) then
			continue
		end

		local v4 = partsByName[part.Name]
		local target = not v4 and 0 or v4.Transparency
		motor6D.Part0 = primaryPart
		motor6D.C0 = v2 * motor6D.C0
		part.Anchored = false
		part.Massless = true

		if character and character:IsA("BasePart") then
			part.CanCollide = character.CanCollide
			part.CanQuery = character.CanQuery
			part.CanTouch = character.CanTouch
			part.CollisionGroup = character.CollisionGroup
		end

		part.Transparency = p > 0 and 1 or target
		setEmissive(part, p > 0 and 14 or 7) -- inferred equivalent call
		part.Parent = parent
		table.insert(v3, { part = part, target = target })
	end

	clone:Destroy()

	if p <= 0 then
		for _, v4 in partsByName do
			v4:Destroy()
		end
	else
		local transparencies = {}

		for _, v4 in partsByName do
			transparencies[v4] = v4.Transparency
		end

		local total = 0
		local heartbeatConnection = nil
		heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			total += dt * GameState.TimeScale
			local v4 = math.clamp(total / p, 0, 1)
			local v5 = v4 * v4 * (3 - v4 * 2)

			for k, v6 in transparencies do
				k.Transparency = v6 + (1 - v6) * v5
			end

			for _, v6 in v3 do
				if not v6.part.Parent then
					continue
				end

				v6.part.Transparency = (v6.target - 1) * v5 + 1
				setEmissive(v6.part, v4 ^ 0.5 * -7 + 14) -- inferred equivalent call
			end

			if v4 >= 1 or not parent.Parent then
				heartbeatConnection:Disconnect()

				for k in transparencies do
					k:Destroy()
				end
			end
		end)
	end
end

local function addAura(p)
	local clone = UmbraEffects.clone("ShotOfTheCentury", "SpaceAura")

	if not (clone and clone:IsA("BasePart")) then
		return
	end

	local v = {}

	for _, emitter in clone:GetDescendants() do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		emitter.RotSpeed = NumberRange.new(emitter.RotSpeed.Min * 2.5, emitter.RotSpeed.Max * 2.5)

		emitter.LockedToPart = emitter.Name == "Swirls" or emitter.Name == "StarCluster"
		table.insert(v, {
			emitter = emitter,
			rate = emitter.Rate,
			transparency = emitter.Transparency
		})

		emitter.Rate = 0
		emitter.Enabled = true
	end

	local v2 = clone.Size.Y / 2
	clone.CFrame = CFrame.new(UmbraEffects.getGroundPosition(p) + Vector3.new(0, 1, 0) * v2)
	clone.Parent = workspace.Trash

	local total = 0
	local total2 = 0
	local v3 = nil
	local heartbeatConnection = nil
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		local v4 = dt * GameState.TimeScale
		total += v4
		total2 += -95 * v4
		local v5

		if p.Model.Parent then
			v5 = UmbraEffects.getGroundPosition(p)
		else
			v5 = clone.Position - Vector3.new(0, 1, 0) * v2
		end

		clone.CFrame = CFrame.new(v5 + Vector3.new(0, 1, 0) * v2) * CFrame.Angles(0, math.rad(total2), 0)

		local v6 = math.clamp(total / 2.4, 0, 1) * 1.6

		if v3 then
			local v7 = math.clamp((total - v3) / 1.2, 0, 1)

			UmbraEffects.fadeEmitters(v, v7)

			if v7 >= 1 then
				heartbeatConnection:Disconnect()
				clone:Destroy()
				return
			end

			v6 = 0
		end

		for _, v7 in v do
			v7.emitter.Rate = v7.rate * v6
		end
	end)

	p.OnDestroy:Connect(function()
		v3 = total
	end)
end

local function addChestFlare(data)
	local primaryPart = data.Model.PrimaryPart
	local parent = primaryPart and findBone(primaryPart, "Torso")
	local template = UmbraEffects.getTemplate("Phase2", "ChestFlare")

	if not (parent and template) then
		return
	end

	local scale = data.Model:GetScale()
	local rest = getRest(parent, primaryPart)
	local v = rest.Position + Vector3.new(0, -0.1, -0.33) * scale

	local phase2Chest = template:Clone()
	phase2Chest.Name = "Phase2Chest"
	phase2Chest.CFrame = rest:Inverse() * CFrame.new(v)

	local v2 = scale / data.Stats.Scale * 0.8
	local color = Color3.new(1, 1, 1)

	for _, emitter in phase2Chest:GetChildren() do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		local numberSequenceKeypoints = {}

		for k, keypoint in emitter.Size.Keypoints do
			numberSequenceKeypoints[k] = NumberSequenceKeypoint.new(
				keypoint.Time,
				keypoint.Value * v2,
				keypoint.Envelope * v2
			)
		end

		emitter.Size = NumberSequence.new(numberSequenceKeypoints)
		color = emitter.Color.Keypoints[1].Value
	end

	phase2Chest.Parent = parent

	local pointLight = Instance.new("PointLight")
	pointLight.Color = color
	pointLight.Brightness = 0
	pointLight.Range = 4 * scale
	pointLight.Shadows = false
	pointLight.Parent = phase2Chest

	local total = 0
	local heartbeatConnection = nil
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		total += dt * GameState.TimeScale
		local v3 = math.clamp(total / 2.4, 0, 1)
		local v4 = math.sin(total * 4) * 0.12 + 1
		pointLight.Brightness = v3 * 2.5 * v4

		if not phase2Chest.Parent then
			heartbeatConnection:Disconnect()
		end
	end)
	data.OnDestroy:Connect(function()
		heartbeatConnection:Disconnect()

		for _, emitter in phase2Chest:GetChildren() do
			if emitter:IsA("ParticleEmitter") then
				emitter.Enabled = false
			end
		end
	end)
end

function Phase2Effects.play(p, flag: boolean)
	Phase2Effects.transform(p.Model, flag and 0 or 2.4)
	addAura(p)
	addChestFlare(p)
end

return Phase2Effects