local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local UmbraEffects = require(script.Parent.UmbraEffects)

local color = Color3.fromRGB(52, 96, 255)

local PenumbraThrowEffects = {}

local function easeOut(value: number) -- 3 equivalent calls inferred from this helper
	return 1 - (1 - math.clamp(value, 0, 1)) ^ 3
end

local function getBezierPoint(flight, p: number) -- 1 equivalent call inferred from this helper
	local v = 1 - p
	return flight[1] * v ^ 3 + flight[2] * 3 * v * v * p + flight[3] * 3 * v * p * p + flight[4] * p ^ 3
end

local function scaleSequence(siz, p: number)
	local numberSequenceKeypoints = {}

	for k, keypoint in siz.Keypoints do
		numberSequenceKeypoints[k] = NumberSequenceKeypoint.new(
			keypoint.Time,
			keypoint.Value * p,
			keypoint.Envelope * p
		)
	end

	return NumberSequence.new(numberSequenceKeypoints)
end

local function createOrb(trash)
	local clone = UmbraEffects.clone("PenumbraThrow", "TheSunBue")

	if clone and clone:IsA("BasePart") then
		local v = {
			part = clone,
			size = clone.Size,
			attachments = {},
			sizes = {},
			light = Instance.new("PointLight")
		}

		for _, descendant in clone:GetDescendants() do
			if descendant:IsA("Attachment") then
				v.attachments[descendant] = descendant.Position
			elseif descendant:IsA("ParticleEmitter") then
				v.sizes[descendant] = descendant.Size
			end
		end

		v.light.Color = color
		v.light.Brightness = 0
		v.light.Range = 14
		v.light.Shadows = false
		v.light.Parent = clone
		clone.Parent = trash

		return v
	end

	if clone then
		clone:Destroy()
	end

	return nil
end

local function scaleOrb(data, p: number)
	data.part.Size = data.size * (math.max)(p, 0.01)
	data.part.Transparency = p > 0.01 and 0 or 1

	for k, attachment in data.attachments do
		k.Position = attachment * p
	end

	for k, siz in data.sizes do
		k.Size = scaleSequence(siz, p)
	end
end

local function retireOrb(orb)
	orb.part.Transparency = 1

	for _, descendant in orb.part:GetDescendants() do
		if descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") then
			descendant.Enabled = false
		elseif descendant:IsA("Light") then
			descendant:Destroy()
		end
	end

	task.delay(0.6, function()
		orb.part:Destroy()
	end)
end

local function playExplosion(target: Vector3, explosionScale: number)
	local clone = UmbraEffects.clone("Nova", "SuperNovaExplosion")

	if clone and clone:IsA("Model") then
		UmbraEffects.recolorDescendants(clone, color)
		clone:PivotTo(CFrame.new(target))
		clone:ScaleTo(explosionScale)
		clone.Parent = workspace.Trash
		EmitterManager.manualEmit(clone)
		task.delay(8, function()
			clone:Destroy()
		end)
	elseif clone then
		clone:Destroy()
	end
end

local function getHandPosition(bone) -- 2 equivalent calls inferred from this helper
	local attachment = bone:FindFirstChildOfClass("Attachment")

	if attachment then
		return attachment.WorldPosition
	end

	return bone.TransformedWorldCFrame.Position
end

local function createRigLight(rig) -- 1 equivalent call inferred from this helper
	local penumbraThrowLight = Instance.new("PointLight")
	penumbraThrowLight.Name = "PenumbraThrowLight"
	penumbraThrowLight.Color = color
	penumbraThrowLight.Brightness = 0
	penumbraThrowLight.Range = 22
	penumbraThrowLight.Shadows = false
	penumbraThrowLight.Parent = rig:FindFirstChild("DEF_Torso", true)
		or rig.PrimaryPart
		or rig:FindFirstChildWhichIsA("BasePart")
	return penumbraThrowLight
end

local function fadeOutLight(instance, p: number)
	local brightness = instance.Brightness
	local total = 0
	local heartbeatConnection = nil
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		total += dt * math.max(GameState.TimeScale, 0.1)
		local v = math.clamp(total / p, 0, 1)
		instance.Brightness = brightness * (1 - v)

		if v >= 1 or not instance.Parent then
			heartbeatConnection:Disconnect()
			instance:Destroy()
		end
	end)
end

local function getFlameEmitters(folder)
	local emitters = {}

	for _, emitter in folder:GetDescendants() do
		if emitter:IsA("ParticleEmitter") and emitter:FindFirstAncestor("Flame") then
			table.insert(emitters, emitter)
		end
	end

	return emitters
end

function PenumbraThrowEffects.setFlames(instance, enabled: boolean)
	for _, v in getFlameEmitters(instance) do
		v.Enabled = enabled
	end

	if enabled then
		for _, child in instance:GetChildren() do
			if child.Name == "Flame" then
				EmitterManager.manualEmit(child)
			end
		end
	end
end

function PenumbraThrowEffects.findRig()
	local map = workspace:FindFirstChild("Map")
	local penumbraThrow = map and map:FindFirstChild("PenumbraThrow", true)

	if penumbraThrow and penumbraThrow:IsA("Model") then
		return penumbraThrow
	end

	return nil
end

function PenumbraThrowEffects.play(data)
	local rig = PenumbraThrowEffects.findRig()
	local animationController = rig and rig:FindFirstChildOfClass("AnimationController")
	local animator = animationController
		and (animationController:FindFirstChildOfClass("Animator") or animationController)
	local primaryPart = data.Model.PrimaryPart

	if not (rig and animator and primaryPart) then
		return
	end

	local penumbraThrow = data.Stats.PenumbraThrow
	local v = Maid.new()
	data.Maid:Mark(v)
	local function finish()
		data.Maid:Unmark(v)
		v:Sweep()
	end

	PenumbraThrowEffects.setFlames(rig, true)
	local rigLight = createRigLight(rig) -- inferred equivalent call
	v:Mark(function()
		PenumbraThrowEffects.setFlames(rig, false)
		local v2 = rigLight
		local brightness = v2.Brightness
		local total = 0
		local heartbeatConnection = nil
		local v3 = 0.6
		heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			total += dt * math.max(GameState.TimeScale, 0.1)
			local v4 = math.clamp(total / v3, 0, 1)
			v2.Brightness = brightness * (1 - v4)

			if v4 >= 1 or not v2.Parent then
				heartbeatConnection:Disconnect()
				v2:Destroy()
			end
		end)
	end)

	Animation.new({
		Id = penumbraThrow.Animation,
		Target = animator,
		IgnorePriority = true,
		Properties = { Priority = Enum.AnimationPriority.Action, Looped = false },
		Entity = { TimeScaled = true }
	}):Play(0.15)

	local function getTarget() -- 1 equivalent call inferred from this helper
		return primaryPart.Position + Vector3.new(0, 1, 0) * primaryPart.Size.Y * 0.5
	end

	local v2 = {}

	for k, hand in penumbraThrow.Hands do
		local bone = rig:FindFirstChild(hand.Bone, true)
		local orb

		if bone and bone:IsA("Bone") then
			orb = createOrb(workspace.Trash)
		end

		if not orb then
			continue
		end

		scaleOrb(orb, 0)
		local v3 = orb
		v:Mark(function()
			if v3.part.Parent then
				v3.part:Destroy()
			end
		end)
		table.insert(v2, {
			orb = orb,
			bone = bone,
			releaseTime = hand.ReleaseTime,
			side = k % 2 == 1 and -1 or 1,
			phase = math.random() * 3.141592653589793 * 2,
			trails = UmbraEffects.addOrbTrails(orb.part, 0.9, color),
			flight = nil
		})
	end

	local penumbraThrowSound = Instance.new("Attachment")
	penumbraThrowSound.Name = "PenumbraThrowSound"
	penumbraThrowSound.Parent = workspace.Terrain
	penumbraThrowSound.WorldPosition = rig:GetPivot().Position
	UmbraEffects.playSound("ShotOfTheCenturyDisruptionOrbs", penumbraThrowSound)
	task.delay(10, function()
		penumbraThrowSound:Destroy()
	end)

	local impactTime = penumbraThrow.ImpactTime
	local v3 = false
	local total = 0
	local heartbeatConnection = nil
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		total += dt * GameState.TimeScale
		local now = os.clock()
		local target = getTarget() -- inferred equivalent call
		rigLight.Brightness = easeOut(total / 0.35) * 4 * (math.sin(now * 7) * 0.12 + 1) -- inferred equivalent call

		if not v3 and total >= impactTime - penumbraThrow.ExplosionLead then
			v3 = true
			playExplosion(target, penumbraThrow.ExplosionScale)
		end

		for _, v4 in v2 do
			local orb = v4.orb
			local cframe = CFrame.Angles(now * 10 + v4.phase, now * 10 * 0.7, 0)

			if v4.flight then
				local flight = v4.flight
				flight[4] = target
				local v5 = math.clamp((total - v4.launchedAt) / v4.flightTime, 0, 1)
				local v6 = math.sin(v5 * 3.141592653589793) * 1.2
				local v7 = getBezierPoint(flight, v5 ^ 1.35) + Vector3.new( -- inferred equivalent call
					math.sin(now * 9 + v4.phase),
					math.cos(now * 9 * 0.8 + v4.phase),
					0
				) * v6

				orb.part.CFrame = CFrame.new(v7) * cframe
				scaleOrb(orb, easeOut(v5 * 3) * 0.20000000000000007 + 0.35) -- inferred equivalent call
				orb.light.Brightness = v5 * 2 + 3
			else
				local v5 = math.clamp(total / v4.releaseTime, 0, 1)
				local part = orb.part
				part.CFrame = CFrame.new(getHandPosition(v4.bone)) * cframe -- inferred equivalent call
				scaleOrb(orb, easeOut(v5) * 0.35 * (math.sin(now * 16 + v4.phase) * 0.05 + 1)) -- inferred equivalent call

				orb.light.Brightness = v5 * 3

				if total >= v4.releaseTime then
					local handPosition = getHandPosition(v4.bone) -- inferred equivalent call
					local v6 = target - handPosition
					local v7 = v6 * Vector3.new(1, 0, 1)
					local v8 = (not (v7.Magnitude > 0.01) and Vector3.new(0, 0, 1) or v7.Unit):Cross(Vector3.new(0, 1, 0)) * 12 * v4.side
					v4.flight = {
						handPosition,
						handPosition + v6 * 0.25 + v8 + Vector3.new(0, 22, 0),
						target - v6 * 0.25 + v8 * 0.5 + Vector3.new(0, 17.6, 0),
						target
					}

					v4.flightTime = math.max(impactTime - v4.releaseTime, 0.1)
					v4.launchedAt = total

					for _, trail in v4.trails do
						trail.Enabled = true
					end

					Shaker:Shake({ 1, 16, 0, 0.3 }, 0.02, 0.2)
				end
			end
		end

		if #v2 > 0 then
			local total2 = Vector3.new(0, 0, 0)

			for _, v4 in v2 do
				total2 += v4.orb.part.Position
			end

			penumbraThrowSound.WorldPosition = total2 / #v2
		end

		if impactTime <= total then
			heartbeatConnection:Disconnect()

			for _, v4 in v2 do
				retireOrb(v4.orb)
			end

			Shaker:Shake({ 3, 14, 0, 0.8 }, 0.02, 0.6)
			task.delay(0.6, finish)
		end
	end)
	v:Mark(heartbeatConnection)
end

return PenumbraThrowEffects