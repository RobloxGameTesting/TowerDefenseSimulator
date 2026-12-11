local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local v = { "smoke", "fog", "cloud", "mist" }

local color = Color3.fromRGB(8, 4, 14)
local color2 = Color3.fromRGB(160, 70, 255)
local color3 = Color3.fromRGB(200, 140, 255)
local color4 = Color3.fromRGB(235, 220, 255)
local color5 = Color3.fromRGB(255, 255, 255)

local function vector(center) -- 1 equivalent call inferred from this helper
	return (Vector3.new(center.x, center.y, center.z))
end

local function lerp(p: number, p2: number, p3: number)
	return p + (p2 - p) * p3
end

local function easeOutBack(p: number) -- 2 equivalent calls inferred from this helper
	local v2 = p - 1
	return v2 * 2.70158 * v2 * v2 + 1 + v2 * 1.70158 * v2
end

local function spinAngle(p: number, duration: number) -- 1 equivalent call inferred from this helper
	local v2 = math.min(p, duration)
	local v3 = v2 * 0.9599310885968813 + v2 * v2 * 3.0543261909900767 / (duration * 2)

	if duration < p then
		return v3 + (p - duration) * 4.014257279586958
	end

	return v3
end

local function findAsset(...)
	local child = ReplicatedStorage

	for _, childName in { ... } do
		if child then
			child = child:FindFirstChild(childName)
		else
			child = nil
		end
	end

	return child
end

local function findTexture(folder)
	if not folder then
		return nil
	end

	for _, emitter in folder:GetDescendants() do
		if emitter:IsA("ParticleEmitter") then
			return emitter.Texture
		end
	end

	return nil
end

local function findBeamTemplate()
	local asset = findAsset("Assets", "Effects", "Particles", "Beam")

	if not asset then
		return nil
	end

	if asset:IsA("Beam") then
		return asset
	end

	for _, beam in asset:GetDescendants() do
		if beam:IsA("Beam") then
			return beam
		end
	end

	return nil
end

local function fadeSequence(p: number, p2: number, p3: number)
	local v2 = math.clamp(1 - p3 * (1 - p), 0, 1)
	local v3 = math.clamp(1 - p3 * (1 - p2), 0, 1)
	return NumberSequence.new({ NumberSequenceKeypoint.new(0, v2), NumberSequenceKeypoint.new(1, v3) })
end

local function ball(name: string, material, color6: Color3, parent) -- 7 equivalent calls inferred from this helper
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = Enum.PartType.Ball
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = material
	part.Color = color6
	part.Size = Vector3.new(1, 1, 1)
	part.Transparency = 1
	part.Parent = parent
	return part
end

local function createTorus(name: string, color6: Color3, parent)
	local asset = findAsset("Assets", "Effects", "Mob", "SonicBoom")

	if asset and asset:IsA("BasePart") then
		local clone = asset:Clone()
		clone.Name = name
		clone.Anchored = true
		clone.CanCollide = false
		clone.CanTouch = false
		clone.CanQuery = false
		clone.CastShadow = false
		clone.Material = Enum.Material.Neon
		clone.Color = color6
		clone.Transparency = 1
		clone.Parent = parent
		return {
			instance = clone,
			offset = CFrame.Angles(1.5707963267948966, 0, 0),
			fromMesh = true
		}
	else
		local part = Instance.new("Part")
		part.Name = name
		part.Shape = Enum.PartType.Cylinder
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Material = Enum.Material.Neon
		part.Color = color6
		part.Transparency = 1
		part.Parent = parent
		return {
			instance = part,
			offset = CFrame.Angles(0, 0, 1.5707963267948966),
			fromMesh = false
		}
	end
end

local function updateTorus(torus, cframe: CFrame, p: number, p2: number, transparency: number) -- 1 equivalent call inferred from this helper
	local instance = torus.instance
	local size

	if torus.fromMesh then
		size = Vector3.new(p, p, p2)
	else
		size = Vector3.new(p2, p, p)
	end

	instance.Size = size

	torus.instance.CFrame = cframe * torus.offset
	torus.instance.Transparency = transparency
end

local function prepareCarrier(clone) -- 1 equivalent call inferred from this helper
	clone.Anchored = true
	clone.CanCollide = false
	clone.CanTouch = false
	clone.CanQuery = false
	clone.CastShadow = false
	clone.Transparency = 1
end

local function setEmittersEnabled(folder, enabled: boolean)
	for _, emitter in folder:GetDescendants() do
		if emitter:IsA("ParticleEmitter") then
			emitter.Enabled = enabled
		end
	end
end

local function pruneHazyEmitters(folder)
	for _, emitter in folder:GetDescendants() do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		local name = string.lower(emitter.Name)
		local flag = false

		for _, v2 in v do
			if string.find(name, v2, 1, true) then
				flag = true
				break
			end
		end

		if flag then
			emitter:Destroy()
		else
			emitter.Rate *= 0.6
		end
	end
end

local function tameDiskEmitters(folder)
	for _, emitter in folder:GetDescendants() do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		emitter.LockedToPart = true

		if emitter.Orientation ~= Enum.ParticleOrientation.VelocityParallel then
			continue
		end

		local numberSequenceKeypoints = {}
		local flag = false

		for _, keypoint in emitter.Squash.Keypoints do
			local v2 = keypoint.Value

			if v2 > 1.5 then
				v2 = 1.5
				flag = true
			end

			table.insert(numberSequenceKeypoints, NumberSequenceKeypoint.new(keypoint.Time, v2, keypoint.Envelope))
		end

		if flag then
			emitter.Squash = NumberSequence.new(numberSequenceKeypoints)
		end
	end
end

local function collectEntityModels()
	local entityModels = {}
	pcall(function()
		local TowerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.TowerReplicator)

		for k in TowerReplicator.getTowers() do
			table.insert(entityModels, k)
		end
	end)
	pcall(function()
		local npcs = workspace:FindFirstChild("NPCs")

		if not npcs then
			return
		end

		for _, model in npcs:GetChildren() do
			if model:IsA("Model") and model.PrimaryPart then
				table.insert(entityModels, model)
			end
		end
	end)
	return entityModels
end

return function(p, callback, parent)
	local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
	local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)

	local position = vector(p.data.center) -- inferred equivalent call
	local duration = p.data.duration or 4
	local v2 = duration + 0.15

	local v3 = ball("BlackHoleCore", Enum.Material.SmoothPlastic, color, parent) -- inferred equivalent call
	v3.Transparency = 0

	local blackHoleRim = Instance.new("Highlight")
	blackHoleRim.Name = "BlackHoleRim"
	blackHoleRim.Adornee = v3
	blackHoleRim.FillTransparency = 1
	blackHoleRim.OutlineColor = color3
	blackHoleRim.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	blackHoleRim.Parent = parent

	local part2 = ball("BlackHoleShimmer", Enum.Material.ForceField, color2, parent) -- inferred equivalent call

	local part3 = ball("BlackHoleLens", Enum.Material.Glass, color2, parent) -- inferred equivalent call

	local parent2 = ball("BlackHoleLight", Enum.Material.Neon, color2, parent) -- inferred equivalent call
	parent2.Size = Vector3.new(0.2, 0.2, 0.2)
	local pointLight = Instance.new("PointLight")
	pointLight.Color = color3
	pointLight.Range = 40
	pointLight.Brightness = 0
	pointLight.Parent = parent2

	local torus = createTorus("BlackHoleInnerRing", color5, parent)
	local torus2 = createTorus("BlackHoleOuterRing", color2, parent)
	local torus3 = createTorus("BlackHoleFaintRing", color2, parent)

	local asset = findAsset("Assets", "Effects", "Particles", "VoidStorm")
	local asset2 = findAsset("Assets", "Effects", "Mob", "Portal")
	local clones = {}

	for _, part in { asset, asset2 } do
		if not (part and part:IsA("BasePart")) then
			continue
		end

		local clone = part:Clone()
		prepareCarrier(clone) -- inferred equivalent call
		pruneHazyEmitters(clone)
		tameDiskEmitters(clone)
		clone.Parent = parent
		setEmittersEnabled(clone, true)
		table.insert(clones, clone)
	end

	local parent3 = ball("BlackHoleInflowAnchor", Enum.Material.Neon, color2, parent) -- inferred equivalent call
	parent3.Size = Vector3.new(60, 60, 60)
	parent3.Position = position
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Shape = Enum.ParticleEmitterShape.Sphere
	particleEmitter.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
	particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	particleEmitter.Orientation = Enum.ParticleOrientation.VelocityParallel
	particleEmitter.Squash = NumberSequence.new(2.5)
	particleEmitter.Speed = NumberRange.new(28, 34)
	particleEmitter.Lifetime = NumberRange.new(1.1, 1.4)
	particleEmitter.LightEmission = 1
	particleEmitter.Rate = 0
	particleEmitter.Color = ColorSequence.new(color3, Color3.new(1, 1, 1))
	particleEmitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(1, 1)
	})

	particleEmitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.4), NumberSequenceKeypoint.new(1, 0.2) })

	local texture = findTexture(asset2) or findTexture(asset)

	if texture then
		particleEmitter.Texture = texture
	end

	particleEmitter.Parent = parent3

	local attachment = Instance.new("Attachment")
	attachment.Parent = v3
	local beamTemplate = findBeamTemplate()

	local v4 = {}

	for _, model in collectEntityModels() do
		local success, result = pcall(function()
			return model:GetPivot()
		end)

		if success then
			table.insert(v4, {
				model = model,
				distance = (result.Position - position).Magnitude
			})
		end
	end

	table.sort(v4, function(a, b): boolean
		return a.distance < b.distance
	end)

	local v5 = {}

	for i = 1, math.min(10, #v4) do
		local model = v4[i].model

		local v6 = ball(`BlackHoleTether{i}`, Enum.Material.Neon, color2, parent) -- inferred equivalent call
		v6.Size = Vector3.new(0.2, 0.2, 0.2)
		local attachment2 = Instance.new("Attachment")
		attachment2.Parent = v6

		local blackHoleTetherBeam = Instance.new("Beam")
		blackHoleTetherBeam.Name = "BlackHoleTetherBeam"
		blackHoleTetherBeam.Attachment0 = attachment2
		blackHoleTetherBeam.Attachment1 = attachment
		blackHoleTetherBeam.Width0 = 0.12
		blackHoleTetherBeam.Width1 = 0.6
		blackHoleTetherBeam.CurveSize0 = 0
		blackHoleTetherBeam.CurveSize1 = 6
		blackHoleTetherBeam.LightEmission = 1
		blackHoleTetherBeam.FaceCamera = true
		blackHoleTetherBeam.Segments = 16
		blackHoleTetherBeam.Color = ColorSequence.new(color2, Color3.new(1, 1, 1))
		blackHoleTetherBeam.Transparency = NumberSequence.new(1)
		blackHoleTetherBeam.Enabled = false

		if beamTemplate then
			blackHoleTetherBeam.Texture = beamTemplate.Texture
			blackHoleTetherBeam.TextureMode = beamTemplate.TextureMode
			blackHoleTetherBeam.TextureSpeed = beamTemplate.TextureSpeed
		end

		blackHoleTetherBeam.Parent = parent

		local attachment3 = Instance.new("Attachment")
		attachment3.Position = Vector3.new(0, 0, -0.3)
		attachment3.Parent = v6
		local attachment4 = Instance.new("Attachment")
		attachment4.Position = Vector3.new(0, 0, 0.3)
		attachment4.Parent = v6

		local blackHoleTetherTrail = Instance.new("Trail")
		blackHoleTetherTrail.Name = "BlackHoleTetherTrail"
		blackHoleTetherTrail.Attachment0 = attachment3
		blackHoleTetherTrail.Attachment1 = attachment4
		blackHoleTetherTrail.Color = ColorSequence.new(color2)
		blackHoleTetherTrail.Lifetime = 0.25
		blackHoleTetherTrail.FaceCamera = true
		blackHoleTetherTrail.LightEmission = 1
		blackHoleTetherTrail.Transparency = NumberSequence.new(1)
		blackHoleTetherTrail.Enabled = false
		blackHoleTetherTrail.Parent = v6

		table.insert(v5, {
			model = model,
			follower = v6,
			beam = blackHoleTetherBeam,
			trail = blackHoleTetherTrail
		})
	end

	local part = ball("BlackHoleFlash", Enum.Material.Neon, color4, parent) -- inferred equivalent call
	part.Position = position
	local torus4 = createTorus("BlackHoleShockwave", color4, parent)

	local blackHoleColorCorrection = Instance.new("ColorCorrectionEffect")
	blackHoleColorCorrection.Name = "BlackHoleColorCorrection"
	blackHoleColorCorrection.Saturation = 0
	blackHoleColorCorrection.Brightness = 0
	blackHoleColorCorrection.TintColor = Color3.new(1, 1, 1)
	blackHoleColorCorrection.Parent = Lighting
	callback(function()
		blackHoleColorCorrection:Destroy()
	end)

	local v6 = false
	local v7 = false
	local v8 = true

	return function(p2)
		local v9 = math.clamp(p2 / duration, 0, 1)
		local v10 = easeOutBack(math.clamp(p2 / 0.45, 0, 1)) -- inferred equivalent call

		local v11 = math.clamp(v10, 0, 1)

		local v12 = math.clamp(easeOutBack(math.clamp((p2 - 0.1) / 0.45, 0, 1)), 0, 1) -- inferred equivalent call
		local v13 = 1 - math.clamp((p2 - duration) / 0.15, 0, 1)
		local v14 = math.sin(p2 * 2.2) * 0.04 + 1

		if not v6 and p2 < duration then
			v6 = true
			local shakePreset = Shaker:ShakePreset("Earthquake", duration - p2, 0.6, {
				position = position,
				radius = 120
			})

			callback(function()
				if shakePreset then
					shakePreset:Stop(0.2)
				end
			end)
		end

		local v15 = math.max(0.02, (v10 * 0.6 + 0.4) * v13 * v14)
		v3.Size = Vector3.new(9.4, 9.4, 9.4) * v15
		v3.Position = position
		v3.Transparency = v13 > 0 and 0.05 or 1

		blackHoleRim.OutlineTransparency = 1 - v11 * v13 * 0.85

		part2.Size = Vector3.new(10.528, 10.528, 10.528) * v15
		part2.Position = position
		part2.Transparency = 1 - v11 * v13 * (math.sin(p2 * 5) * 0.1 + 0.35)

		part3.Size = Vector3.new(12.69, 12.69, 12.69) * v15
		part3.Position = position
		part3.Transparency = 1 - v11 * v13 * 0.25
		pointLight.Range = v9 * 18 + 40
		pointLight.Brightness = v11 * v13 * (v9 * 4 + 1)
		local v16 = spinAngle(p2, duration) -- inferred equivalent call
		local cframe2 = CFrame.new(position) * CFrame.Angles(0, v16, 0) * CFrame.Angles(0.4537856055185257, 0, 0)
		local v17 = CFrame.new(position) * CFrame.Angles(0, v16 * 0.82, 0) * CFrame.Angles(0.5235987755982988, 0, 0)
		local v18 = 1 - v12 * v13

		local v19 = torus

		local transparency = 1 - (1 - v18) * 0.97
		v19.instance.Size = v19.fromMesh and Vector3.new(14.476, 14.476, 1.5) or Vector3.new(1.5, 14.476, 14.476)

		v19.instance.CFrame = cframe2 * v19.offset
		v19.instance.Transparency = transparency

		local v20 = torus2

		local transparency2 = 1 - (1 - v18) * 0.35
		v20.instance.Size = v20.fromMesh and Vector3.new(26.32, 26.32, 1.3) or Vector3.new(1.3, 26.32, 26.32)

		v20.instance.CFrame = v17 * v20.offset
		v20.instance.Transparency = transparency2

		local v21 = torus3

		local transparency3 = 1 - (1 - v18) * 0.16
		v21.instance.Size = v21.fromMesh and Vector3.new(35.532, 35.532, 1.2) or Vector3.new(1.2, 35.532, 35.532)

		v21.instance.CFrame = v17 * v21.offset
		v21.instance.Transparency = transparency3

		local v22 = p2 < duration

		if v22 ~= v8 then
			v8 = v22

			for _, v23 in clones do
				setEmittersEnabled(v23, v8)
			end
		end

		for _, v23 in clones do
			v23.CFrame = cframe2
		end

		parent3.Position = position
		particleEmitter.Rate = (v9 * 31 + 14) * v11 * v13

		local v23 = v11 * v13

		for _, v24 in v5 do
			local success, result = pcall(function()
				return v24.model:GetPivot()
			end)

			if success then
				if v24.model.Parent == nil then
					success = false
				else
					success = v23 > 0.01
				end
			end

			v24.beam.Enabled = success
			v24.trail.Enabled = success

			if not success then
				continue
			end

			v24.follower.CFrame = result
			v24.beam.Transparency = fadeSequence(0.35, 0.85, v23)

			v24.trail.Transparency = fadeSequence(0.3, 1, v23)
		end

		blackHoleColorCorrection.Saturation = v9 * -0.08 * v13
		blackHoleColorCorrection.Brightness = v9 * -0.02 * v13
		blackHoleColorCorrection.TintColor = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(235, 225, 255), v9 * 0.15)

		if not v7 and v2 <= p2 then
			v7 = true

			if p2 - v2 <= 0.25 then
				EmitterManager.Emit("VoidExplosion", CFrame.new(position), 14, nil, nil, nil, {
					priority = "GameplayCritical"
				})

				Shaker:ShakePreset("Explosion", 0.4, 0.3, { position = position, radius = 120 })
			end
		end

		if v2 <= p2 then
			local transparency4 = math.clamp((p2 - v2) / 0.35, 0, 1)
			part.Size = Vector3.new(1, 1, 1) * (transparency4 * 26.32 + 3.7600000000000002)
			part.Transparency = transparency4
			local v24 = transparency4 * 30.268 + 3.948

			updateTorus(torus4, CFrame.new(position), v24 * 2, 0.4, transparency4) -- inferred equivalent call

			blackHoleColorCorrection.Brightness = (1 - transparency4) * 0.4 * (1 - transparency4)
		else
			part.Transparency = 1

			local v24 = torus4
			local cframe = CFrame.new(position)
			v24.instance.Size = v24.fromMesh and Vector3.new(7.896, 7.896, 0.4) or Vector3.new(0.4, 7.896, 7.896)

			v24.instance.CFrame = cframe * v24.offset
			v24.instance.Transparency = 1
		end
	end
end