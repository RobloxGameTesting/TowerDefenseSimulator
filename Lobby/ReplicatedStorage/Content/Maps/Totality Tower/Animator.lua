local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ExoViewport = require(ReplicatedStorage.Client.Modules.VisualEffects.ExoViewport)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TagObserver = require(ReplicatedStorage.Shared.Modules.TagObserver)

local color = Color3.fromRGB(10, 8, 18)
local color2 = Color3.fromRGB(255, 196, 110)
local colorSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 244, 220)),
	ColorSequenceKeypoint.new(0.45, color2),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(170, 90, 255))
})

local numberRange = NumberRange.new(0.9, 1.1)

local function smootherstep(value: number) -- 4 equivalent calls inferred from this helper
	local v = math.clamp(value, 0, 1)
	return v * v * v * (v * (v * 6 - 15) + 10)
end

local function snap(p: number) -- 1 equivalent call inferred from this helper
	local v = p - 1
	return v * 3 * v * v + 1 + v * 2 * v
end

local function turn(p: number, p2: number, p3: number, p4: number)
	local v = math.min(p3, 1) * p4
	local v2 = math.min(math.floor(v), p4 - 1)
	local v3 = math.clamp((v - v2) / 0.4, 0, 1)
	return p + (p2 - p) * (v2 + snap(v3)) / p4 -- inferred equivalent call
end

local function createSound(id: number, moon, object, p: number?)
	local sound = EasySound.Create({
		id = id,
		audioGroup = "Ambience",
		parent = moon,
		timeScaled = false,
		volume = p or nil,
		emitter = { RollOffMaxDistance = 300, RollOffMinDistance = 20 }
	})

	object:Mark(function()
		EasySound.Destroy(sound)
	end)
	return sound
end

local function playSound(instance, value: number?)
	local clone = instance:Clone()
	clone.PlaybackSpeed = (value or 1) * GameState.TimeScale
	clone.Parent = instance.Parent
	clone.Ended:Once(function()
		clone:Destroy()
	end)
	clone:Play()
end

local function bezier(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, vector3_4: Vector3, p: number) -- 1 equivalent call inferred from this helper
	local v = 1 - p
	return vector3 * (v * v * v) + vector3_2 * (v * 3 * v * p) + vector3_3 * (v * 3 * p * p) + vector3_4 * (p * p * p)
end

local function rotate(vector3: Vector3, p: number) -- 2 equivalent calls inferred from this helper
	local v = math.cos(p)
	local v2 = math.sin(p)
	return (Vector3.new(vector3.X * v - vector3.Y * v2, vector3.X * v2 + vector3.Y * v, 0))
end

local function findPortal(instance) -- 1 equivalent call inferred from this helper
	local environment = instance:FindFirstChild("Environment")
	local tower = environment and environment:FindFirstChild("Tower")
	return tower and tower:FindFirstChild("Portal")
end

local function createCorona(sun)
	local eclipseCorona = Instance.new("Attachment")
	eclipseCorona.Name = "EclipseCorona"
	eclipseCorona.Position = Vector3.new(0, 0, -sun.Size.Z)

	local glow = Instance.new("ParticleEmitter")
	glow.Name = "Glow"
	glow.Texture = "rbxassetid://16788448905"
	glow.Color = ColorSequence.new(color2)
	glow.LightEmission = 1
	glow.LightInfluence = 0
	glow.LockedToPart = true
	glow.Lifetime = NumberRange.new(2.5)
	glow.Speed = NumberRange.new(0)
	glow.Rotation = NumberRange.new(0, 360)
	glow.RotSpeed = NumberRange.new(-12, 12)
	glow.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, sun.Size.X * 1.3),
		NumberSequenceKeypoint.new(1, sun.Size.X * 1.8)
	})

	glow.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 0.35),
		NumberSequenceKeypoint.new(1, 1)
	})

	glow.ZOffset = -1
	glow.Rate = 0
	glow.Parent = eclipseCorona

	local flare = Instance.new("ParticleEmitter")
	flare.Name = "Flare"
	flare.Texture = "rbxassetid://16796626256"
	flare.Color = ColorSequence.new(color2)
	flare.LightEmission = 1
	flare.LightInfluence = 0
	flare.LockedToPart = true
	flare.Lifetime = NumberRange.new(3)
	flare.Speed = NumberRange.new(0)
	flare.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, sun.Size.X * 2.2),
		NumberSequenceKeypoint.new(1, sun.Size.X * 2.8)
	})

	flare.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.4, 0.5),
		NumberSequenceKeypoint.new(1, 1)
	})

	flare.ZOffset = -0.5
	flare.Rate = 0
	flare.Parent = eclipseCorona

	local sparks = Instance.new("ParticleEmitter")
	sparks.Name = "Sparks"
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = colorSequence
	sparks.LightEmission = 1
	sparks.LightInfluence = 0
	sparks.Lifetime = NumberRange.new(0.5, 1.1)
	sparks.Speed = NumberRange.new(12, 30)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Drag = 3
	sparks.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 0) })

	sparks.ZOffset = 3
	sparks.Rate = 0
	sparks.Parent = eclipseCorona

	local pointLight = Instance.new("PointLight")
	pointLight.Color = color2
	pointLight.Brightness = 0
	pointLight.Range = sun.Size.X * 5
	pointLight.Shadows = false
	pointLight.Parent = eclipseCorona

	eclipseCorona.Parent = sun
	return eclipseCorona, glow, flare, sparks, pointLight
end

local function createBeam(parent, attachment, attachment2) -- 3 equivalent calls inferred from this helper
	local beam = Instance.new("Beam")
	beam.Attachment0 = attachment
	beam.Attachment1 = attachment2
	beam.FaceCamera = true
	beam.Segments = 24
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Color = colorSequence
	beam.Transparency = NumberSequence.new(1)
	beam.Parent = parent
	return beam
end

local function createTrail(moon)
	local attachment = Instance.new("Attachment")
	attachment.Position = Vector3.new(0, moon.Size.Y * 0.4, 0)
	attachment.Parent = moon
	local attachment2 = Instance.new("Attachment")
	attachment2.Position = Vector3.new(0, -moon.Size.Y * 0.4, 0)
	attachment2.Parent = moon

	local trail = Instance.new("Trail")
	trail.Attachment0 = attachment
	trail.Attachment1 = attachment2
	trail.FaceCamera = true
	trail.Lifetime = 0.35
	trail.LightEmission = 0.6
	trail.LightInfluence = 0
	trail.Color = ColorSequence.new(Color3.fromRGB(190, 120, 255), Color3.fromRGB(60, 20, 120))
	trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1) })

	trail.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })

	trail.Enabled = false
	trail.Parent = moon
	return trail
end

local function setupEclipse(instance, object)
	local portal = findPortal(instance) -- inferred equivalent call
	local cogGear = portal and portal:FindFirstChild("CogGear", true)
	local moon = portal and portal:FindFirstChild("Moon")
	local sun = portal and portal:FindFirstChild("Sun")

	if not (cogGear and moon and sun and moon:IsA("BasePart") and sun:IsA("BasePart")) then
		return
	end

	local pivot = cogGear:GetPivot()
	local lookVector = pivot.LookVector
	local v = {}

	for _, part in { cogGear, unpack(cogGear:GetDescendants()) } do
		if part:IsA("BasePart") then
			table.insert(v, {
				part = part,
				offset = pivot:ToObjectSpace(part.CFrame)
			})
		end
	end

	local cframe = moon.CFrame
	local rotation = cframe.Rotation
	local size = moon.Size
	local color3 = moon.Color
	local material = moon.Material
	local materialVariant = moon.MaterialVariant
	local cframe2 = sun.CFrame
	local color4 = sun.Color
	local pointToObjectSpace = pivot:PointToObjectSpace(moon.Position)
	local magnitude = Vector2.new(pointToObjectSpace.X, pointToObjectSpace.Y).Magnitude
	local pointToObjectSpace2 = pivot:PointToObjectSpace(sun.Position)
	local v2 = pointToObjectSpace2 + Vector3.new(0, 0, -0.35)
	local v3 = pointToObjectSpace2 + Vector3.new(0, 0, -0.75)
	local v4 = size.X * 0.5
	local corona, v5, v6, v7, v8 = createCorona(sun)
	local trail = createTrail(moon)

	local v9 = if v[1] then v[1].part else sun
	local v10 = createSound(90411962898610, v9, object, 0.3)
	local sound = createSound(88666800902591, moon, object)

	local v11 = { corona, trail, trail.Attachment0, trail.Attachment1 }
	local function attach() -- 4 equivalent calls inferred from this helper
		local attachment = Instance.new("Attachment")
		attachment.Parent = sun
		table.insert(v11, attachment)
		return attachment
	end

	local function createArc()
		local attachment = attach() -- inferred equivalent call
		local attachment2 = attach() -- inferred equivalent call
		return {
			attachment0 = attachment,
			attachment1 = attachment2,
			beam = createBeam(attachment, attachment, attachment2), -- inferred equivalent call
			seed = math.random() * 100,
			angle = 0,
			bend = 0,
			length = 0,
			age = 1
		}
	end

	local v12 = {}
	local v13 = {}

	for i = 1, 9 do
		v12[i] = createArc()
	end

	for i = 1, 5 do
		v13[i] = createArc()
		v13[i].angle = i / 5 * 3.141592653589793 * 2
		v13[i].bend = math.rad(35 + math.random() * 25) * (i % 2 == 0 and 1 or -1)
	end

	local v14 = {}

	for i = 1, 2 do
		local left = attach() -- inferred equivalent call
		local right = attach() -- inferred equivalent call
		v14[i] = {
			left = left,
			right = right,
			upper = createBeam(left, left, right), -- inferred equivalent call
			lower = createBeam(right, right, left), -- inferred equivalent call
			age = 1,
			duration = i * 0.25 + 0.5,
			size = i * 5 + 9
		}
	end

	object:Mark(function()
		for _, v15 in v do
			v15.part.CFrame = pivot * v15.offset
		end

		moon.CFrame = cframe
		moon.Size = size
		moon.Color = color3
		moon.Material = material
		moon.MaterialVariant = materialVariant
		sun.CFrame = cframe2
		sun.Color = color4

		for _, v15 in v11 do
			v15:Destroy()
		end
	end)

	local function place(p, vector3: Vector3, vector3_2: Vector3) -- 4 equivalent calls inferred from this helper
		p.WorldCFrame = CFrame.fromMatrix(
			pivot:PointToWorldSpace(vector3),
			pivot:VectorToWorldSpace(vector3_2),
			lookVector
		)
	end

	local function setArc(data, p: number, p2: number, p3: number, width: number, total: number)
		local beam = data.beam

		if p3 <= 0.01 or p2 <= 0.05 then
			beam.Enabled = false
			return
		end

		local vector3 = Vector3.new(math.cos(data.angle), math.sin(data.angle), 0)
		local v15 = v3 + vector3 * p
		local v16 = data.bend + math.noise(data.seed, total * 9) * 0.9
		place(data.attachment0, v15, rotate(vector3, v16)) -- inferred equivalent call
		place(data.attachment1, v15 + vector3 * p2, rotate(vector3, -v16)) -- inferred equivalent call

		local curveSize = p2 * (0.45 + 0.35 * math.noise(data.seed + 7, total * 13))
		beam.Enabled = true
		beam.CurveSize0 = curveSize
		beam.CurveSize1 = curveSize
		beam.Width0 = width
		beam.Width1 = width * 0.15
		beam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1 - p3),
			NumberSequenceKeypoint.new(0.7, 1 - p3 * 0.8),
			NumberSequenceKeypoint.new(1, 1)
		})
	end

	local function setRing(data)
		if data.age >= 1 then
			data.upper.Enabled = false
			data.lower.Enabled = false
		else
			local v15 = 1 - (1 - data.age) ^ 3
			local v16 = v4 + data.size * v15
			local width = 1.4 * (1 - data.age) + 0.1
			local numberSequence = NumberSequence.new(data.age ^ 0.7)
			place(data.left, v3 + Vector3.new(-v16, 0, 0), Vector3.new(0, 1, 0)) -- inferred equivalent call
			place(data.right, v3 + Vector3.new(v16, 0, 0), Vector3.new(0, -1, 0)) -- inferred equivalent call

			for _, v17 in { data.upper, data.lower } do
				v17.Enabled = true
				v17.CurveSize0 = v16 * 4 / 3
				v17.CurveSize1 = v16 * 4 / 3
				v17.Width0 = width
				v17.Width1 = width
				v17.Transparency = numberSequence
			end
		end
	end

	local function getTotal() -- 14 equivalent calls inferred from this helper
		return GameState.Replicator:Get("TotalWaves") or 0
	end

	local v15

	if Players.LocalPlayer == nil then
		v15 = false
	else
		v15 = GameState.Replicator:Get("Difficulty") == "Act4"
	end

	local v16 = v15

	if v15 then
		local CutSceneController = require(ReplicatedStorage.Client.Controllers.Shared.CutSceneController)
		local v17 = CutSceneController.WaitForCutScene("Halloween2026Night4Cutscene2"):andThen(function()
			task.delay(1.1, function()
				v16 = false
			end)
		end)
		object:Mark(function()
			v17:cancel()
		end)
	end

	local function wantsEclipse() -- 3 equivalent calls inferred from this helper
		local total = getTotal() -- inferred equivalent call
		local v17 = not v16

		if v17 then
			if total > 0 then
				return total <= (GameState.Replicator:Get("Wave") or 0)
			end

			return false
		end

		return v17
	end

	local function getTargetStep() -- 2 equivalent calls inferred from this helper
		local wave = GameState.Replicator:Get("Wave") or 0
		local total = getTotal() -- inferred equivalent call

		if total <= 0 or wave <= 0 then
			return 0
		end

		if v15 and wantsEclipse() then -- inferred equivalent call
			return total
		end

		return (math.clamp(wave - 1, 0, total - 1))
	end

	local function stepAngle(p: number) -- 2 equivalent calls inferred from this helper
		local v17

		if v15 then
			v17 = getTotal() -- inferred equivalent call
		else
			v17 = getTotal() - 1 -- inferred equivalent call
		end

		return p * 330 / math.max(v17, 1) + 30
	end

	local targetStep = getTargetStep() -- inferred equivalent call
	local from2 = stepAngle(targetStep) -- inferred equivalent call
	local v17 = wantsEclipse() and 2.6 or 0 -- inferred equivalent call
	local v18 = 0
	local v19 = 0
	local v20 = 0
	local total = 0
	local v21 = nil

	local function impact()
		v19 = 1
		v20 = 1
		v7:Emit(45)
		v6:Emit(3)
		v5:Emit(2)

		for k, v22 in v12 do
			v22.age = 0
			v22.angle = (k + math.random() * 0.6) / 9 * 3.141592653589793 * 2
			v22.bend = math.rad(30 + math.random() * 40) * (math.random() < 0.5 and 1 or -1)
			v22.length = v4 * (1.6 + math.random() * 1.6)
		end

		for _, v22 in v14 do
			v22.age = 0
		end
	end

	local function render()
		local v22 = v20 * v20
		local v23 = (from2 - 30) * 4 + v22 * 3 * math.noise(total * 30, 1)
		local cframe3 = CFrame.Angles(0, 0, (math.rad(v23)))

		for _, v24 in v do
			v24.part.CFrame = pivot * cframe3 * v24.offset
		end

		local v24 = math.clamp(v17 / 2, 0, 1)
		local v25 = math.clamp((v17 - 2) / 0.6, 0, 1)
		local v26 = v24 ^ 2.2
		local v27 = smootherstep((v26 - 0.55) / 0.45) -- inferred equivalent call
		local v28 = smootherstep(v25) -- inferred equivalent call
		local vector3 = Vector3.new(
			math.noise(total * 25, 2) * 0.35 * v22,
			math.noise(total * 25, 3) * 0.35 * v22,
			v22 * 0.8
		)

		sun.CFrame = cframe2 + pivot:VectorToWorldSpace(vector3)

		local v29 = math.rad(from2)
		local v30 = Vector3.new(-magnitude * math.sin(v29), magnitude * math.cos(v29), pointToObjectSpace.Z)

		if v24 > 0 then
			v30 = bezier(v30, v30 + Vector3.new(5, -1, -6), v2 + Vector3.new(4, 5, -5), v2, v26) -- inferred equivalent call
		end

		if v25 > 0 then
			v30 = v2 + vector3
		end

		local v31 = -6.283185307179586 * smootherstep(v24) -- inferred equivalent call

		local v32 = math.exp(v25 * -6) * 0.18 * math.sin(v25 * 3.141592653589793 * 2.5)
		local v37 = v26 * 0.05 + 1 + math.sin(3.141592653589793 * v24) * 0.2 + v32
		moon.CFrame = CFrame.new(pivot:PointToWorldSpace(v30)) * rotation * CFrame.Angles(0, 0, v31)
		moon.Size = size * v37
		moon.Color = color3:Lerp(color, v27)
		local v38 = v17 >= 2
		local parent = moon
		local material2 = if v38 then Enum.Material.Neon else material
		parent.Material = material2
		moon.MaterialVariant = v38 and "" or materialVariant
		sun.Color = color4:Lerp(color2, v28)
		trail.Enabled = v24 > 0.02 and v24 < 1

		local v43 = math.sin(total * 1.6) * 0.15 + 1
		v5.Rate = v28 * 1.2
		v6.Rate = v28 * 0.5
		v8.Brightness = v28 * 3 * v43 + v19 * 8

		for _, v44 in v12 do
			local v45 = 1 - v44.age
			setArc(v44, v4 * 0.9, v44.length * (1 - v45 ^ 3), v45 ^ 1.2, 0.6, total)
		end

		local v44 = math.max(v28, smootherstep((v26 - 0.8) / 0.2) * 0.5) -- inferred equivalent call

		for _, v45 in v13 do
			local v46 = math.clamp(math.noise(v45.seed, total * 3) * 2 + 0.8, 0, 1)
			local v47 = v4 * (0.55 + 0.45 * math.noise(v45.seed + 3, total * 1.5) + 0.3)
			setArc(v45, v4 * 0.95, v47, v44 * v46 * 0.9, 0.32, total)
		end

		for _, v45 in v14 do
			setRing(v45)
		end
	end

	local function startTurn(step: number)
		local clicks = math.min(math.max(math.abs(step - targetStep), 1) * 5, 40)
		v21 = {
			from = from2,
			to = stepAngle(step), -- inferred equivalent call
			step = step,
			time = 0,
			clicks = clicks,
			duration = math.clamp(clicks * 1.5 / 5, 1.5, 4),
			click = -1
		}
	end

	object:Mark(GameState.Replicator:GetStateChangedSignal("TotalWaves"):Connect(function()
		startTurn(getTargetStep()) -- inferred equivalent call
	end))
	object:Mark(RunService.Heartbeat:Connect(function(dt)
		local v22 = dt * GameState.TimeScale
		total += v22
		v19 = math.max(v19 - v22 * 2.5, 0)
		v20 = math.max(v20 - v22 * 2.2, 0)

		for _, v23 in v12 do
			v23.age = math.min(v23.age + v22 / 0.7, 1)
		end

		for _, v23 in v14 do
			v23.age = math.min(v23.age + v22 / v23.duration, 1)
		end

		for _, v23 in v13 do
			v23.angle += v22 * 0.25 * math.sign(v23.bend)
		end

		local v23, v24, click, v25, from, to, clicks, v26, v27, v28, v29, v30, v31, wave, v32, v38, v39, v40, v41, v42, v43, clone, v44, wave2, v45, v46, v47

		if v17 > 0 then
			if wantsEclipse() then -- inferred equivalent call
				if v21 then
					v23 = v21
					v23.time += v22
					v24 = math.min(v21.time / v21.duration, 1)
					click = math.min(math.floor(v24 * v21.clicks), v21.clicks - 1)

					if v21.click < click then
						v21.click = click
						v25 = numberRange.Min + math.random() * (numberRange.Max - numberRange.Min)
						playSound(v10, v25)
					end

					from = v21.from
					to = v21.to
					clicks = v21.clicks
					v26 = math.min(v24, 1) * clicks
					v27 = math.min(math.floor(v26), clicks - 1)
					v28 = math.clamp((v26 - v27) / 0.4, 0, 1)
					v29 = to - from
					v30 = v28 - 1
					from2 = from + v29 * (v27 + (v30 * 3 * v30 * v30 + 1 + v30 * 2 * v30)) / clicks

					if v24 >= 1 then
						targetStep = v21.step
						from2 = v21.to
						v21 = nil
						v18 = 0.3
					end
				else
					v31 = targetStep
					wave = GameState.Replicator:Get("Wave") or 0
					v32 = getTotal() -- inferred equivalent call

					if v32 <= 0 or wave <= 0 then
						v32 = 0
					elseif v15 then
						v38 = getTotal() -- inferred equivalent call
						v39 = not v16

						if v39 then
							if v38 > 0 then
								v39 = v38 <= (GameState.Replicator:Get("Wave") or 0)
							else
								v39 = false
							end
						end

						if not v39 then
							v32 = math.clamp(wave - 1, 0, v32 - 1)
						end
					else
						v32 = math.clamp(wave - 1, 0, v32 - 1)
					end

					if v31 == v32 then
						if v18 > 0 then
							v18 -= v22
						elseif v17 < 2.6 then
							v40 = getTotal() -- inferred equivalent call
							v41 = not v16

							if v41 then
								if v40 > 0 then
									v41 = v40 <= (GameState.Replicator:Get("Wave") or 0)
								else
									v41 = false
								end
							end

							if v41 then
								v42 = v17

								if v42 == 0 then
									v43 = sound
									clone = v43:Clone()
									clone.PlaybackSpeed = 1 * GameState.TimeScale
									clone.Parent = v43.Parent
									clone.Ended:Once(function()
										clone:Destroy()
									end)
									clone:Play()
								end

								v17 = math.min(v17 + v22, 2.6)

								if v42 < 2 and v17 >= 2 then
									impact()
								end
							end
						end
					else
						v44 = startTurn
						wave2 = GameState.Replicator:Get("Wave") or 0
						v45 = getTotal() -- inferred equivalent call

						if v45 <= 0 or wave2 <= 0 then
							v45 = 0
						elseif v15 then
							v46 = getTotal() -- inferred equivalent call
							v47 = not v16

							if v47 then
								if v46 > 0 then
									v47 = v46 <= (GameState.Replicator:Get("Wave") or 0)
								else
									v47 = false
								end
							end

							if not v47 then
								v45 = math.clamp(wave2 - 1, 0, v45 - 1)
							end
						else
							v45 = math.clamp(wave2 - 1, 0, v45 - 1)
						end

						v44(v45)
					end
				end
			else
				v17 = math.max(v17 - v22 * 2, 0)
			end
		elseif v21 then
			v23 = v21
			v23.time += v22
			v24 = math.min(v21.time / v21.duration, 1)
			click = math.min(math.floor(v24 * v21.clicks), v21.clicks - 1)

			if v21.click < click then
				v21.click = click
				v25 = numberRange.Min + math.random() * (numberRange.Max - numberRange.Min)
				playSound(v10, v25)
			end

			from = v21.from
			to = v21.to
			clicks = v21.clicks
			v26 = math.min(v24, 1) * clicks
			v27 = math.min(math.floor(v26), clicks - 1)
			v28 = math.clamp((v26 - v27) / 0.4, 0, 1)
			v29 = to - from
			v30 = v28 - 1
			from2 = from + v29 * (v27 + (v30 * 3 * v30 * v30 + 1 + v30 * 2 * v30)) / clicks

			if v24 >= 1 then
				targetStep = v21.step
				from2 = v21.to
				v21 = nil
				v18 = 0.3
			end
		else
			v31 = targetStep
			wave = GameState.Replicator:Get("Wave") or 0
			v32 = getTotal() -- inferred equivalent call

			if v32 <= 0 or wave <= 0 then
				v32 = 0
			elseif v15 then
				v38 = getTotal() -- inferred equivalent call
				v39 = not v16

				if v39 then
					if v38 > 0 then
						v39 = v38 <= (GameState.Replicator:Get("Wave") or 0)
					else
						v39 = false
					end
				end

				if not v39 then
					v32 = math.clamp(wave - 1, 0, v32 - 1)
				end
			else
				v32 = math.clamp(wave - 1, 0, v32 - 1)
			end

			if v31 == v32 then
				if v18 > 0 then
					v18 -= v22
				elseif v17 < 2.6 then
					v40 = getTotal() -- inferred equivalent call
					v41 = not v16

					if v41 then
						if v40 > 0 then
							v41 = v40 <= (GameState.Replicator:Get("Wave") or 0)
						else
							v41 = false
						end
					end

					if v41 then
						v42 = v17

						if v42 == 0 then
							v43 = sound
							clone = v43:Clone()
							clone.PlaybackSpeed = 1 * GameState.TimeScale
							clone.Parent = v43.Parent
							clone.Ended:Once(function()
								clone:Destroy()
							end)
							clone:Play()
						end

						v17 = math.min(v17 + v22, 2.6)

						if v42 < 2 and v17 >= 2 then
							impact()
						end
					end
				end
			else
				v44 = startTurn
				wave2 = GameState.Replicator:Get("Wave") or 0
				v45 = getTotal() -- inferred equivalent call

				if v45 <= 0 or wave2 <= 0 then
					v45 = 0
				elseif v15 then
					v46 = getTotal() -- inferred equivalent call
					v47 = not v16

					if v47 then
						if v46 > 0 then
							v47 = v46 <= (GameState.Replicator:Get("Wave") or 0)
						else
							v47 = false
						end
					end

					if not v47 then
						v45 = math.clamp(wave2 - 1, 0, v45 - 1)
					end
				else
					v45 = math.clamp(wave2 - 1, 0, v45 - 1)
				end

				v44(v45)
			end
		end

		render()
	end))

	render()
end

local function observeExoViewport(p)
	local flag = false
	local v = nil

	task.spawn(function()
		local success, result = pcall(ExoViewport, p)

		if not success then
			warn(`Totality Tower: ExoViewport failed: {result}`)
		elseif flag then
			result()
		else
			v = result
		end
	end)

	return function()
		flag = true

		if v then
			v()
			v = nil
		end
	end
end

local function setupPenumbra(instance, object)
	local penumbraThrow = instance:FindFirstChild("PenumbraThrow", true)
	local animationController = penumbraThrow and penumbraThrow:FindFirstChildOfClass("AnimationController")
	local animator = animationController
		and (animationController:FindFirstChildOfClass("Animator") or animationController)

	if not (penumbraThrow and animator) then
		return
	end

	local enabledsByEmitter = {}

	for _, emitter in penumbraThrow:GetDescendants() do
		if not (emitter:IsA("ParticleEmitter") and emitter:FindFirstAncestor("Flame")) then
			continue
		end

		enabledsByEmitter[emitter] = emitter.Enabled
		emitter.Enabled = false
	end

	local v = Animation.new({
		Id = 83652700159067,
		Target = animator,
		IgnorePriority = true,
		Properties = { Priority = Enum.AnimationPriority.Idle, Looped = true },
		Entity = { TimeScaled = true }
	})

	v:Play(0)

	object:Mark(function()
		v:Stop(0)

		for k, enabled in enabledsByEmitter do
			k.Enabled = enabled
		end
	end)
end

local function setPortalDoorState(instance, portalDoorsOpened: boolean)
	local portal = instance:WaitForChild("Environment"):WaitForChild("Tower"):WaitForChild("Portal")
	local doors = portal:WaitForChild("Doors")
	local portalVFX = portal:WaitForChild("PortalVFX")
	local pointLight = portal:WaitForChild("Neon"):WaitForChild("PointLight")

	for _, childName in { "DoorL", "DoorR" } do
		local child = doors:FindFirstChild(childName)

		if not child then
			continue
		end

		local cframe = child:GetAttribute("OriginalPivot")

		if not cframe then
			cframe = child:GetPivot()
			child:SetAttribute("OriginalPivot", cframe)
		end

		local v = childName == "DoorL" and -1 or 1

		if portalDoorsOpened then
			local cframe2 = cframe * CFrame.Angles(0, v * 2.2689280275926285, 0)
			TweenService:Create(child, TweenInfo.new(4, Enum.EasingStyle.Linear), {
				CFrame = cframe2
			}):Play()
		else
			TweenService:Create(child, TweenInfo.new(1, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
				CFrame = cframe
			}):Play()
		end
	end

	EmitterManager.toggle(portalVFX, portalDoorsOpened)

	local brightness = pointLight:GetAttribute("OriginalBrightness")

	if not brightness then
		brightness = pointLight.Brightness
		pointLight:SetAttribute("OriginalBrightness", brightness)
	end

	local range = pointLight:GetAttribute("OriginalRange")

	if not range then
		range = pointLight.Range
		pointLight:SetAttribute("OriginalRange", range)
	end

	if portalDoorsOpened then
		pointLight.Enabled = true
		pointLight.Brightness = 0
		pointLight.Range = 0

		TweenService:Create(pointLight, TweenInfo.new(4, Enum.EasingStyle.Linear), {
			Brightness = brightness,
			Range = range
		}):Play()
	else
		local tween = TweenService:Create(
			pointLight,
			TweenInfo.new(1, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
			{ Brightness = 0, Range = 0 }
		)

		tween:Play()
		tween.Completed:Once(function()
			if not instance:GetAttribute("PortalDoorsOpened") then
				pointLight.Enabled = false
			end
		end)
	end
end

return function(instance, object)
	setupEclipse(instance, object)

	if Players.LocalPlayer then
		object:Mark(TagObserver("ExoViewport", observeExoViewport, { instance }))
	end

	setPortalDoorState(instance, instance:GetAttribute("PortalDoorsOpened") or false)
	object:Mark(instance:GetAttributeChangedSignal("PortalDoorsOpened"):Connect(function()
		setPortalDoorState(instance, instance:GetAttribute("PortalDoorsOpened"))
	end))

	setupPenumbra(instance, object)

	local darkestHour = instance:FindFirstChild("DarkestHour", true)

	if not darkestHour then
		return
	end

	for _, descendant in darkestHour:GetDescendants() do
		if descendant:IsA("BasePart") and descendant:FindFirstAncestor("Highlight") then
			descendant.Material = Enum.Material.SmoothPlastic
		elseif descendant:IsA("Highlight") then
			descendant.Enabled = false
		end
	end
end