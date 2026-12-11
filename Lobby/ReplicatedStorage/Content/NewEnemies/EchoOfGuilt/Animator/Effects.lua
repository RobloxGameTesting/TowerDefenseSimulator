local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Effects = {}
Effects.__index = Effects

local v = { CoreSparkle = true, Glow = true }

local function scaleSequence(size, p: number)
	local numberSequenceKeypoints = {}

	for k, keypoint in size.Keypoints do
		numberSequenceKeypoints[k] = NumberSequenceKeypoint.new(
			keypoint.Time,
			keypoint.Value * p,
			keypoint.Envelope * p
		)
	end

	return NumberSequence.new(numberSequenceKeypoints)
end

local function cloneTemplate(name: string)
	local clone = ReplicatedStorage.Assets.Effects.Mob.EchoOfGuilt[name]:Clone()
	local parent

	if clone:IsA("Model") then
		parent = clone
	else
		parent = Instance.new("Model")
		parent.Name = name
		clone.Parent = parent
		parent.PrimaryPart = clone
	end

	for _, part in parent:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
	end

	return parent, clone
end

local function create(folder, startedAt: number, continuous: boolean, p: number)
	local object = setmetatable({
		Container = folder,
		StartedAt = startedAt,
		Emitters = {},
		Beams = {},
		Trails = {},
		Continuous = continuous
	}, Effects)

	for _, effect in folder:GetDescendants() do
		if effect:IsA("ParticleEmitter") then
			local emitDelay = effect:GetAttribute("EmitDelay") or 0
			effect.Enabled = false
			table.insert(object.Emitters, {
				instance = effect,
				delay = emitDelay,
				count = effect:GetAttribute("EmitCount") or 0,
				duration = effect:GetAttribute("EmitDuration"),
				emitted = emitDelay + 0.25 < p,
				rate = effect.Rate,
				timeScale = effect.TimeScale,
				lifetime = effect.Lifetime,
				speed = effect.Speed,
				acceleration = effect.Acceleration,
				drag = effect.Drag,
				rotationSpeed = effect.RotSpeed,
				flipbookRate = effect.FlipbookFramerate
			})
		elseif effect:IsA("Beam") then
			effect.Enabled = false
			table.insert(object.Beams, {
				instance = effect,
				speed = effect.TextureSpeed,
				delay = effect:GetAttribute("EmitDelay") or 0,
				width0 = effect.Width0,
				width1 = effect.Width1
			})
		elseif effect:IsA("Trail") then
			effect.Enabled = false
			table.insert(object.Trails, { instance = effect, lifetime = effect.Lifetime })
		end
	end

	if not folder.Parent then
		folder.Parent = workspace.Trash
	end

	return object
end

function Effects.Step(data, p: number, appliedTimeScale: number)
	local v2 = math.max(0, p - data.StartedAt)

	for _, emitter in data.Emitters do
		local instance = emitter.instance

		if emitter.appliedTimeScale ~= appliedTimeScale then
			emitter.appliedTimeScale = appliedTimeScale
			local v3 = emitter.timeScale * appliedTimeScale

			local v4 = math.max(1, v3)
			instance.TimeScale = math.clamp(v3, 0, 1)
			instance.Rate = emitter.rate * appliedTimeScale
			instance.Lifetime = NumberRange.new(emitter.lifetime.Min / v4, emitter.lifetime.Max / v4)
			instance.Speed = NumberRange.new(emitter.speed.Min * v4, emitter.speed.Max * v4)
			instance.Acceleration = emitter.acceleration * v4 ^ 2
			instance.Drag = emitter.drag * v4
			instance.RotSpeed = NumberRange.new(emitter.rotationSpeed.Min * v4, emitter.rotationSpeed.Max * v4)

			instance.FlipbookFramerate = NumberRange.new(emitter.flipbookRate.Min * v4, emitter.flipbookRate.Max * v4)
		end

		local enabled = emitter.delay <= v2

		if enabled and not emitter.emitted and appliedTimeScale > 0 then
			emitter.emitted = true

			if emitter.count > 0 then
				instance:Emit(emitter.count)
			end
		end

		local duration = emitter.duration

		if enabled then
			if appliedTimeScale > 0 then
				enabled = duration ~= nil and duration > 0 and v2 < emitter.delay + duration
					or data.Continuous and duration == nil
			else
				enabled = false
			end
		end

		instance.Enabled = enabled
	end

	for _, beam in data.Beams do
		beam.instance.Enabled = beam.delay <= v2
		beam.instance.TextureSpeed = beam.speed * appliedTimeScale

		if not data.BeamWidth then
			continue
		end

		local beamWidth = data.BeamWidth(v2 - beam.delay)
		beam.instance.Width0 = beam.width0 * beamWidth
		beam.instance.Width1 = beam.width1 * beamWidth
	end

	for _, trail in data.Trails do
		trail.instance.Lifetime = trail.lifetime / math.max(appliedTimeScale, 0.01)
		trail.instance.Enabled = appliedTimeScale > 0
	end
end

function Effects:Destroy()
	self.Released = true

	if self.ScaleTween then
		self.ScaleTween:Cancel()
	end

	self.Container:Destroy()
end

function Effects:Release(callback)
	if self.Released then
		return
	end

	self.Released = true
	local v2 = 0

	for _, emitter in self.Emitters do
		emitter.instance.Enabled = false
		v2 = math.max(v2, emitter.instance.Lifetime.Max)
	end

	local tweenInfo = TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.In)

	for _, beam in self.Beams do
		TweenService:Create(beam.instance, tweenInfo, { Width0 = 0, Width1 = 0 }):Play()
	end

	for _, trail in self.Trails do
		local instance = trail.instance
		instance.Enabled = false
		v2 = math.max(v2, instance.Lifetime, 0.75)
		TweenService:Create(instance, TweenInfo.new(0.75), {
			Brightness = 0,
			LightEmission = 1,
			LightInfluence = 0
		}):Play()
	end

	local container = self.Container
	task.delay(math.clamp(v2, 0.35, 3.5), function()
		if self.ScaleTween then
			self.ScaleTween:Cancel()
		end

		container:Destroy()

		if callback then
			callback()
		end
	end)
end

function Effects.zone(data, p: number)
	local template = cloneTemplate("Attack1")
	local spotlightFloor = template.SpotlightFloor
	local rotation = spotlightFloor.CFrame.Rotation
	local v2 = math.max(spotlightFloor.Size.Y, spotlightFloor.Size.Z)
	template:ScaleTo(template:GetScale() * data.radius * 2 / v2)
	local scale = template:GetScale()
	local v3 = CFrame.new(data.position) * rotation
	local function scaleZone(p2: number) -- 1 equivalent call inferred from this helper
		template:ScaleTo(p2)

		template:PivotTo(v3 * template:GetPivot():ToObjectSpace(spotlightFloor.CFrame):Inverse())
	end

	local v4

	if p < 0.75 then
		v4 = math.max(
			0.001,
			scale * TweenService:GetValue(p / 0.75, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
		)
	else
		v4 = scale
	end

	template:ScaleTo(v4)

	template:PivotTo(v3 * template:GetPivot():ToObjectSpace(spotlightFloor.CFrame):Inverse())

	local v5 = create(template, data.startedAt, true, p)

	if p < 0.75 then
		v5.ScaleTween = TweenService:Create(
			template,
			TweenInfo.new(0.75 - p, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
			function(p2: number)
				scaleZone(math.lerp(v4, scale, p2)) -- inferred equivalent call
			end
		)

		v5.ScaleTween:Play()
	end

	return v5
end

function Effects.beam(data, position: Vector3, p: number, flag: boolean)
	local template, v2 = cloneTemplate("Attack2")

	if not flag then
		for _, effect in v2.Core:GetDescendants() do
			if not (effect:IsA("ParticleEmitter") or effect:IsA("Beam") and effect.Name == "StartGlow") then
				continue
			end

			effect:Destroy()
		end
	end

	template:ScaleTo(template:GetScale() * data.width / v2.Size.X)
	local v3 = 0

	for _, beam in template:GetDescendants() do
		if beam:IsA("Beam") then
			v3 = math.max(v3, beam.Width0, beam.Width1)
		end
	end

	if v3 > 0 then
		for _, beam in template:GetDescendants() do
			if not beam:IsA("Beam") then
				continue
			end

			local v4 = data.width / v3
			beam.Width0 *= v4 * 0.4
			beam.Width1 *= v4
		end
	end

	local function place(vector3: Vector3)
		local magnitude = (position - vector3).Magnitude
		v2.Size = Vector3.new(v2.Size.X, v2.Size.Y, (math.max(magnitude, 0.001)))
		v2.Core.Position = Vector3.new(0, 0, magnitude / 2)
		v2.Core.BeamStart.Position = Vector3.new(0, 0, 0)
		v2.Core.BeamEnd.Position = Vector3.new(0, 0, -magnitude)

		if magnitude > 0 then
			template:PivotTo(CFrame.lookAt((vector3 + position) / 2, position))
		else
			template:PivotTo(CFrame.new(position))
		end
	end
	place(data.origin + Vector3.new(0, 1.25, 0))
	local v4 = create(template, data.startedAt + data.damageDelay, true, p)
	v4.Place = place
	return v4
end

function Effects.stun(p, position: Vector3, p2: number)
	local template = cloneTemplate("Attack2Stun")
	template:PivotTo(CFrame.new(position))
	return create(template, p.startedAt, true, p2)
end

local function pathFrame(path, p: number)
	if p < 0 or path.PathDistance < p then
		return nil, nil
	end

	local v2 = path:GetScalar((math.min(p + 1.5, path.PathDistance))) - path:GetScalar((math.max(p - 1.5, 0)))

	if v2.Magnitude <= 0.0001 then
		local segment = path:_FindSegment(p)
		local point = path.Points[segment - 1]
		v2 = not point and Vector3.new(0, 0, 0) or path.Points[segment] - point
	end

	if v2.Magnitude <= 0.0001 then
		return nil, nil
	end

	return path:GetScalar(p), v2.Unit
end

function Effects.wave(snapshot, path, p: number)
	local template, v2 = cloneTemplate("Attack3")
	local v3 = create(template, snapshot.startedAt, true, p)
	v3.Path = path
	v3.Snapshot = snapshot

	local floorLeft = v2:FindFirstChild("FloorLeft") or v2:FindFirstChild("Start")
	local height

	if floorLeft and floorLeft:IsA("Attachment") then
		height = math.max(-floorLeft.Position.Y, 0) + 0.01
	else
		height = v2.Size.Y / 2
	end

	v3.Height = height

	return v3
end

function Effects.MoveWave(data, p: number)
	local snapshot = data.Snapshot
	local path = data.Path

	local v2, v3 = pathFrame(path, math.clamp(snapshot.pathStart + p * snapshot.projectileSpeed, 0, path.PathDistance))

	if v2 and v3 then
		local vector3 = Vector3.new(v3.X, 0, v3.Z)

		if vector3.Magnitude > 0.0001 then
			v3 = vector3.Unit
		end

		local v4 = v2 + Vector3.new(0, data.Height, 0)
		data.Container:PivotTo(CFrame.lookAt(v4, v4 + v3))
	end
end

local function portalPillarWidth(p: number)
	if p < 0.1 then
		return math.max(p, 0) / 0.1
	end

	local v2 = math.clamp((p - 0.1 - 0.1) / 0.5, 0, 1)
	return 1 - v2 * 1 * v2 * (3 - v2 * 2)
end

function Effects.portal(data, position: Vector3, p: number)
	local template, v2 = cloneTemplate("Attack4")
	local v3 = math.max(v2.Size.X, v2.Size.Z)
	template:ScaleTo(template:GetScale() * data.spawnRadius * 2 / v3)

	local windupTime = data.windupTime

	for _, descendant in template:GetDescendants() do
		if descendant:IsA("Beam") then
			descendant:SetAttribute("EmitDelay", windupTime)
			descendant.TextureLength *= 0.35
			descendant.Brightness = math.min(descendant.Brightness, 2)
		elseif
			descendant:IsA("ParticleEmitter")
			and descendant.Orientation == Enum.ParticleOrientation.FacingCamera
		then
			descendant:SetAttribute("EmitDelay", windupTime + (descendant:GetAttribute("EmitDelay") or 0))

			descendant:SetAttribute("EmitDuration", 0.35)

			if descendant.Name == "FlatGlow" then
				descendant.Size = scaleSequence(descendant.Size, 0.35)
			elseif descendant.Name == "HugeColorFlecks" then
				descendant.Lifetime = NumberRange.new(0.6)
				descendant.Speed = NumberRange.new(descendant.Speed.Min * 0.5, descendant.Speed.Max * 0.5)
			end
		elseif descendant:IsA("ParticleEmitter") then
			if descendant:GetAttribute("EmitDuration") == 0 then
				descendant:SetAttribute("EmitDuration", windupTime)
			end

			if descendant.LightEmission <= 0 then
				descendant:SetAttribute("EmitDelay", windupTime)
			elseif descendant.Name == "BorederGlow" or descendant.Name == "Glow" then
				descendant.Brightness *= 2
			end

			if descendant.Name == "BorederGlow" then
				local value = descendant.Size.Keypoints[#descendant.Size.Keypoints].Value
				descendant.Size = scaleSequence(descendant.Size, data.spawnRadius * 2 / value)
			end
		elseif descendant:IsA("Attachment") and descendant.Position.Y > 0 then
			descendant.Position *= Vector3.new(1, 0.35, 1)
		end
	end

	template:PivotTo(CFrame.new(position))
	local v4 = create(template, data.startedAt, true, p)
	v4.BeamWidth = portalPillarWidth
	return v4
end

function Effects.glint(p, parent, cframe: CFrame, p2: number)
	local attack4 = ReplicatedStorage.Assets.Effects.Mob.EchoOfGuilt.Attack4

	local reinforcementsGlint = Instance.new("Bone")
	reinforcementsGlint.Name = "ReinforcementsGlint"
	reinforcementsGlint.CFrame = cframe

	for _, emitter in attack4:GetDescendants() do
		if not (emitter:IsA("ParticleEmitter") and v[emitter.Name] and emitter.Orientation == Enum.ParticleOrientation.FacingCamera) then
			continue
		end

		local clone = emitter:Clone()
		clone.Size = scaleSequence(clone.Size, 0.55)
		clone:SetAttribute("EmitDelay", p.windupTime)
		clone:SetAttribute("EmitDuration", 0.35)
		clone:SetAttribute("EmitCount", 1)
		clone.Parent = reinforcementsGlint
	end

	reinforcementsGlint.Parent = parent
	return create(reinforcementsGlint, p.startedAt, true, p2)
end

return Effects