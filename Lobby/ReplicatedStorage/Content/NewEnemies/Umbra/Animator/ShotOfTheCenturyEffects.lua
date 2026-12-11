local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local UmbraEffects = require(script.Parent.UmbraEffects)

local function getShotOfTheCenturyTemplate(p: string) -- 2 equivalent calls inferred from this helper
	local template = UmbraEffects.getTemplate("ShotOfTheCentury", p)

	if template and template:IsA("BasePart") then
		return template
	end

	return nil
end

local function cloneShotOfTheCenturyEffect(p: string) -- 3 equivalent calls inferred from this helper
	local clone = UmbraEffects.clone("ShotOfTheCentury", p)
	return if clone and clone:IsA("BasePart") then clone else nil
end

local function getShotEmitters(folder)
	local shotEmitters = {}

	for _, emitter in folder:GetDescendants() do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		table.insert(shotEmitters, {
			emitter = emitter,
			rate = emitter.Rate,
			transparency = emitter.Transparency
		})

		emitter.Rate = 0
		emitter.Enabled = true
	end

	return shotEmitters
end

local function setShotEmitterRates(items, p: number) -- 2 equivalent calls inferred from this helper
	for _, item in items do
		item.emitter.Rate = item.rate * p
	end
end

local function createShotSpinner(p: string, origin: CFrame, spin: number, buildSpin: number, buildRate: number, growFrom: number)
	local shotOfTheCenturyEffect = cloneShotOfTheCenturyEffect(p) -- inferred equivalent call

	if not shotOfTheCenturyEffect then
		return nil
	end

	local shotEmitters = getShotEmitters(shotOfTheCenturyEffect)
	local bursts = {}

	for _, shotEmitter in shotEmitters do
		local emitCount = shotEmitter.emitter:GetAttribute("EmitCount")

		if type(emitCount) == "number" and emitCount > 0 then
			table.insert(bursts, { emitter = shotEmitter.emitter, count = emitCount })
		end
	end

	local v = {
		part = shotOfTheCenturyEffect,
		emitters = shotEmitters,
		bursts = bursts,
		origin = origin,
		size = shotOfTheCenturyEffect.Size,
		angle = math.random() * 360,
		rate = 0,
		spin = spin,
		buildSpin = buildSpin,
		buildRate = buildRate,
		growFrom = growFrom
	}

	shotOfTheCenturyEffect.Transparency = 1
	shotOfTheCenturyEffect.Size = v.size * growFrom
	shotOfTheCenturyEffect.CFrame = origin * CFrame.Angles(0, math.rad(v.angle), 0)
	shotOfTheCenturyEffect.Parent = workspace.Trash

	return v
end

local function createShotPullTemplate(shotOfTheCenturyTemplate)
	local _1 = shotOfTheCenturyTemplate:FindFirstChild("1", true)
	local glow = _1 and _1:FindFirstChild("Glow")

	if not (glow and glow:IsA("Beam")) then
		return nil
	end

	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.new(0.2, 0.2, 0.2)

	local attachment = Instance.new("Attachment")
	attachment.Position = Vector3.new(0, 1.1, 0)
	attachment.Parent = part

	local attachment2 = Instance.new("Attachment")
	attachment2.Position = Vector3.new(0, -1.1, 0)
	attachment2.Parent = part

	local trail = Instance.new("Trail")
	trail.Attachment0 = attachment
	trail.Attachment1 = attachment2
	trail.Texture = glow.Texture
	trail.TextureMode = Enum.TextureMode.Stretch
	trail.Color = glow.Color
	trail.LightEmission = glow.LightEmission
	trail.Brightness = 6
	trail.Transparency = NumberSequence.new(0.1, 1)
	trail.WidthScale = NumberSequence.new(1, 0)
	trail.Lifetime = 0.45
	trail.FaceCamera = true
	trail.Parent = part

	local vfxSpark = shotOfTheCenturyTemplate:FindFirstChild("VFXSpark")

	if vfxSpark and vfxSpark:IsA("ParticleEmitter") then
		local clone = vfxSpark:Clone()
		clone.Rate = 6
		clone.Parent = part
	end

	return part
end

local function startPull(p, p2: number)
	local shotOfTheCenturyTemplate = getShotOfTheCenturyTemplate("Projectile") -- inferred equivalent call
	local v = shotOfTheCenturyTemplate and createShotPullTemplate(shotOfTheCenturyTemplate)

	if not (shotOfTheCenturyTemplate and v) then
		return function() end
	end

	local DEF_Arrow = p.Model:FindFirstChild("DEF_Arrow", true)
	local function getBowPosition() -- 2 equivalent calls inferred from this helper
		if DEF_Arrow and DEF_Arrow:IsA("Bone") then
			return DEF_Arrow.WorldPosition
		end

		return UmbraEffects.getGroundPosition(p) + Vector3.new(0, 5, 0)
	end

	local shotOfTheCenturyBow = Instance.new("Attachment")
	shotOfTheCenturyBow.Name = "ShotOfTheCenturyBow"
	local attachment = shotOfTheCenturyTemplate:FindFirstChild("Attachment")
	local attachment2 = attachment and attachment:FindFirstChild("Attachment")

	if attachment2 then
		for _, emitter in attachment2:GetChildren() do
			if not (emitter:IsA("ParticleEmitter") and emitter.Orientation == Enum.ParticleOrientation.FacingCamera) then
				continue
			end

			local clone = emitter:Clone()
			clone.Parent = shotOfTheCenturyBow
		end
	end

	shotOfTheCenturyBow.WorldPosition = getBowPosition() -- inferred equivalent call
	shotOfTheCenturyBow.Parent = workspace.Terrain

	local shotEmitters = getShotEmitters(shotOfTheCenturyBow)
	local spark = shotOfTheCenturyBow:FindFirstChild("Spark")
	local v2 = 0

	local v3 = {}
	local parts = {}
	local cframes = {}

	local function launchPull(p3: number)
		local v4 = math.random() * 3.141592653589793 * 2
		local vector3 = Vector3.new(math.cos(v4), 0, (math.sin(v4)))
		local vector3_2 = Vector3.new(-vector3.Z, 0, vector3.X)
		local from = UmbraEffects.getGroundPosition(p) + vector3 * (20 + math.random() * 18) + Vector3.new(0, 1, 0) * (6 + math.random() * 26)

		local clone = v:Clone()
		clone.CFrame = CFrame.new(from)
		clone.Parent = workspace.Trash

		table.insert(v3, {
			part = clone,
			trail = clone:FindFirstChildOfClass("Trail"),
			from = from,
			bend = vector3_2 * (10 + math.random() * 10) + Vector3.new(0, 1, 0) * math.random() * 8,
			t = 0,
			duration = p3 * (0.75 + math.random() * 0.5),
			active = true
		})
	end

	local function retirePull(p3)
		p3.active = false

		for _, effect in p3.part:GetChildren() do
			if effect:IsA("Trail") or effect:IsA("ParticleEmitter") then
				effect.Enabled = false
			end
		end

		Debris:AddItem(p3.part, 1)
	end

	local total = 0
	local v4 = nil
	local v5 = false
	local v6 = 0
	local heartbeatConnection = nil
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		local v7 = dt * GameState.TimeScale
		total += v7

		local v8 = math.clamp(total / p2, 0, 1)
		local v9 = math.clamp((total - p2 + 3) / 3, 0, 1) ^ 2

		local v10 = math.clamp((total - p2 + 0.6) / 0.6, 0, 1)
		local v11 = not v4 and 0 or math.clamp((total - v4) / 0.6, 0, 1)
		local v12 = 1.5 - v8 ^ 1.2 * 0.9
		local bowPosition = getBowPosition() -- inferred equivalent call
		local v13 = not v4 and v10 <= 0

		if v4 and not v5 then
			v5 = true

			for _, v14 in v3 do
				retirePull(v14)
			end

			table.clear(v3)
		end

		local v14 = math.floor(v8 ^ 1.4 * 22 + 2 + 0.5)

		if v13 and #v3 < v14 and v6 <= total then
			v6 = total + 0.08
			launchPull(v12)
		end

		table.clear(parts)
		table.clear(cframes)

		for i = #v3, 1, -1 do
			local v15 = v3[i]
			v15.t = math.min(v15.t + v7 / v15.duration * (v10 * 2 + 1), 1)

			if v15.t >= 1 then
				table.insert(parts, v15.part)
				table.insert(cframes, CFrame.new(bowPosition))
				table.remove(v3, i)
				retirePull(v15)

				if spark and spark:IsA("ParticleEmitter") then
					EmitterManager.emitParticle(spark, 2, shotOfTheCenturyBow)
				end

				if v13 then
					launchPull(v12)
				end
			else
				local v16 = v15.t * v15.t
				local v17 = 1 - v16
				local v18 = v15.from + v15.bend
				local v19 = bowPosition + (v15.from - bowPosition) * 0.35 + v15.bend * 0.5
				local v20 = v15.from * v17 ^ 3 + v18 * 3 * v17 * v17 * v16 + v19 * 3 * v17 * v16 * v16 + bowPosition * v16 ^ 3

				table.insert(parts, v15.part)
				table.insert(cframes, CFrame.new(v20))
			end
		end

		if #parts > 0 then
			workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
		end

		shotOfTheCenturyBow.WorldPosition = bowPosition

		local v15 = v4 and 0 or math.clamp(total / 1.5, 0, 1) * (v8 ^ 2 * 1.1 + 0.15 + v9 * 0.8) * (v10 * 0.8 + 1)

		if v15 ~= v2 and (v15 == 0 or math.abs(v15 - v2) > 0.02) then
			v2 = v15
			setShotEmitterRates(shotEmitters, v15) -- inferred equivalent call
		end

		if v4 then
			UmbraEffects.fadeEmitters(shotEmitters, v11)
		end

		if v11 >= 1 then
			heartbeatConnection:Disconnect()
			shotOfTheCenturyBow:Destroy()
			v:Destroy()
		end
	end)

	return function()
		if not v4 then
			v4 = total
		end
	end
end

local function startChargeSounds(object, p: number)
	local v = false
	local v2 = nil
	local v3 = nil
	local total = 0
	local heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		total += dt * GameState.TimeScale

		if v2 then
			local v4 = (math.exp(math.clamp(total / p, 0, 1) * 6) - 1) / 402.4287934927351

			v2:SetAttribute("PlaybackSpeed", v4 * 0.6000000000000001 + 1)
		end
	end)
	UmbraEffects.playSound("ShotOfTheCenturyIntro", object.Model)
	object:Delay(math.min(4.2, p), function()
		if not v and object.Model.Parent then
			v2 = UmbraEffects.playSound("ShotOfTheCenturyChargeLoop", object.Model)

			if v2 then
				local volume = v2.Volume
				v2.Volume = 0
				v3 = TweenService:Create(v2, TweenInfo.new(1.8 / GameState.TimeScale, Enum.EasingStyle.Sine), {
					Volume = volume
				})

				v3:Play()
			end
		end
	end)

	return function()
		v = true
		heartbeatConnection:Disconnect()

		if v3 then
			v3:Cancel()
			v3 = nil
		end

		UmbraEffects.stopSound(v2)
		v2 = nil
	end
end

local ShotOfTheCenturyEffects = {}

function ShotOfTheCenturyEffects.startCharge(p, p2: number)
	local v = {}
	local v2 = startPull(p, p2)
	local v3 = startChargeSounds(p, p2)
	local function stopPull() -- 1 equivalent call inferred from this helper
		v2()
		v3()
	end

	local groundPosition = UmbraEffects.getGroundPosition(p)
	local shotSpinner = createShotSpinner("Charge", CFrame.new(groundPosition), 40, 260, 0.8, 1)
	local pointLight

	if shotSpinner then
		table.insert(v, shotSpinner)

		pointLight = Instance.new("PointLight")
		pointLight.Color = Color3.fromRGB(196, 120, 255)
		pointLight.Brightness = 0
		pointLight.Range = 20
		pointLight.Parent = shotSpinner.part
	else
		pointLight = nil
	end

	local shotOfTheCenturyTemplate = getShotOfTheCenturyTemplate("SpaceAura") -- inferred equivalent call
	local v4 = shotOfTheCenturyTemplate
		and createShotSpinner(
			"SpaceAura",
			CFrame.new(groundPosition + Vector3.new(0, 1, 0) * shotOfTheCenturyTemplate.Size.Y / 2),
			-18,
			-70,
			0.5,
			0.45
		)

	if v4 then
		table.insert(v, v4)
	end

	if #v == 0 then
		return stopPull
	end

	local total = 0
	local v5 = nil
	local v6 = 0
	local v7 = 0
	local heartbeatConnection = nil
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		local v8 = dt * GameState.TimeScale
		total += v8

		local v9 = math.clamp(total / p2, 0, 1)
		local v10 = 1 - (1 - math.clamp(total / 1.5, 0, 1)) ^ 2
		local v11 = math.clamp((total - p2 + 3) / 3, 0, 1) ^ 2

		local v12 = math.clamp((total - p2 + 0.6) / 0.6, 0, 1) ^ 3

		local v13 = not v5 and 0 or math.clamp((total - v5) / 0.6, 0, 1)

		v7 *= math.exp(-6 * v8)

		if not v5 and v12 <= 0 and v6 <= total then
			v7 = 1
			v6 = total + 1.8 + v9 ^ 1.5 * -1.62

			if shotSpinner then
				for _, burst in shotSpinner.bursts do
					EmitterManager.emitParticle(
						burst.emitter,
						math.ceil(burst.count * (v9 * 0.5 + 0.25)),
						shotSpinner.part
					)
				end
			end
		end

		for _, v14 in v do
			local v15 = v14.spin * (v9 * 0.65 + 0.35) + v14.buildSpin * v11
			v14.angle += v15 * (1 - v13) * v8
			v14.part.CFrame = v14.origin * CFrame.Angles(0, math.rad(v14.angle), 0)

			local rate = v5 and 0 or v10 * (v9 ^ 1.5 * 0.6 + 0.4) * (v14.buildRate * v11 + 1) * (1 - v12 * 0.6)

			if rate ~= v14.rate and (rate == 0 or math.abs(rate - v14.rate) > 0.02) then
				v14.rate = rate
				setShotEmitterRates(v14.emitters, rate) -- inferred equivalent call
			end

			if v14.growFrom < 1 then
				local v16 = v14.growFrom + (1 - v14.growFrom) * (1 - (1 - v9) ^ 2) * v10
				v14.part.Size = v14.size * v16 * (v7 * 0.05 + 1) * (1 - v12 * 0.25)
			end

			if v5 then
				UmbraEffects.fadeEmitters(v14.emitters, v13)
			end
		end

		if pointLight then
			pointLight.Brightness = (v10 * (v9 ^ 2 * 2.2 + 0.3 + v11 * 2.5) + v7 * 3) * (1 - v12 * 0.7) * (1 - v13)
		end

		if v13 >= 1 then
			heartbeatConnection:Disconnect()

			for _, v14 in v do
				v14.part:Destroy()
			end
		end
	end)

	return function()
		stopPull() -- inferred equivalent call

		if not v5 then
			v5 = total
		end
	end
end

local function playExplosion(object, endPosition: Vector3, p: number)
	local shotOfTheCenturyEffect = cloneShotOfTheCenturyEffect("Explosion") -- inferred equivalent call
	local windup = shotOfTheCenturyEffect and shotOfTheCenturyEffect:FindFirstChild("Windup", true)

	if not (shotOfTheCenturyEffect and windup and windup:IsA("Attachment")) then
		return
	end

	local position = windup.Position

	shotOfTheCenturyEffect.Transparency = 1
	shotOfTheCenturyEffect.CFrame = CFrame.new(endPosition) * CFrame.Angles(0, math.random() * 3.141592653589793 * 2, 0)

	object:Delay(math.max(p - 1.45 * GameState.TimeScale, 0), function()
		shotOfTheCenturyEffect.Parent = workspace.Trash
		EmitterManager.manualEmit(shotOfTheCenturyEffect)

		local lastTime = os.clock()
		local heartbeatConnection = nil
		heartbeatConnection = RunService.Heartbeat:Connect(function()
			local v = math.min((os.clock() - lastTime) / 1.45, 1)
			windup.Position = position:Lerp(Vector3.new(0, 3, 0), v * v)

			if v >= 1 then
				heartbeatConnection:Disconnect()
			end
		end)

		TimescaleUtilities.CleanUp(shotOfTheCenturyEffect, 7)
	end)
end

local function fireProjectile(object, p)
	local projectileData = object.Stats.Moveset["Shot of the Century"].ProjectileData
	local shotOfTheCenturyEffect = cloneShotOfTheCenturyEffect("Projectile") -- inferred equivalent call

	if not shotOfTheCenturyEffect then
		return
	end

	local DEF_Arrow = object.Model:FindFirstChild("DEF_Arrow", true)
	local v

	if DEF_Arrow and DEF_Arrow:IsA("Bone") then
		v = DEF_Arrow.WorldPosition
	else
		v = p.startPosition
	end

	object:Delay(projectileData.LaunchDelay, function()
		shotOfTheCenturyEffect:PivotTo(CFrame.lookAt(v, p.endPosition))
		shotOfTheCenturyEffect.Parent = workspace.Trash
		EmitterManager.manualEmit(shotOfTheCenturyEffect)
		UmbraEffects.playSound("ShotOfTheCenturyShoot", object.Model)
		local v2 = UmbraEffects.playSound("ShotOfTheCenturyArrowFlyLoop", shotOfTheCenturyEffect)

		ItemDrop.Drop(
			v,
			p.endPosition,
			shotOfTheCenturyEffect,
			projectileData.DtMultiplier,
			projectileData.Gravity,
			projectileData.Velocity,
			projectileData.RotationFunction
		):andThen(function()
			UmbraEffects.stopSound(v2)
			UmbraEffects.playSound("ShotOfTheCenturyExplosion", p.endPosition)
			shotOfTheCenturyEffect.Transparency = 1
			EmitterManager.toggle(shotOfTheCenturyEffect, false)
			Shaker:Shake({ 2.5, 10, 0.05 }, 0.4, 0.5)
			TimescaleUtilities.CleanUp(shotOfTheCenturyEffect, 3)
		end)
	end)
end

function ShotOfTheCenturyEffects.fire(p, p2)
	local projectileData = p.Stats.Moveset["Shot of the Century"].ProjectileData

	fireProjectile(p, p2)
	playExplosion(p, p2.endPosition, projectileData.LaunchDelay + p2.travelTime)
end

function ShotOfTheCenturyEffects:tossArrow(data)
	local arrow = self.Model:FindFirstChild("Arrow")
	local DEF_Arrow = self.Model:FindFirstChild("DEF_Arrow", true)
	local primaryPart = self.Model.PrimaryPart

	if not (data and arrow and arrow:IsA("BasePart") and DEF_Arrow and DEF_Arrow:IsA("Bone") and primaryPart) then
		return
	end

	local function getHeldCFrame() -- 2 equivalent calls inferred from this helper
		local worldCFrame = DEF_Arrow.WorldCFrame
		return CFrame.new(worldCFrame.Position + worldCFrame.UpVector * arrow.Size.Z / 2) * worldCFrame.Rotation * CFrame.Angles(-1.5707963267948966, 0, 0)
	end

	local v = Maid.new()
	self.Maid:Mark(v)

	local function finish() -- 2 equivalent calls inferred from this helper
		self.Maid:Unmark(v)
		v:Sweep()
	end

	local function throw(cframe: CFrame, cframe2: CFrame)
		local clone = arrow:Clone()

		for _, descendant in clone:GetDescendants() do
			if descendant:IsA("JointInstance") or descendant:IsA("Constraint") then
				descendant:Destroy()
			end
		end

		clone.Anchored = true
		clone.CanCollide = false
		clone.CanQuery = false
		clone.CanTouch = false
		clone.CFrame = cframe
		clone.Parent = workspace.Trash
		v:Mark(clone)

		local v2 = cframe2:VectorToWorldSpace(Vector3.new(-1, 0, 0.35)) * Vector3.new(1, 0, 1)
		local v3 = v2.Unit * 40 + Vector3.new(0, 22, 0)
		local cross = v2.Unit:Cross(Vector3.new(0, 1, 0))
		local position = cframe.Position
		local rotation = cframe.Rotation
		local total = 0

		v:Mark(RunService.Heartbeat:Connect(function(dt)
			local v4 = dt * GameState.TimeScale
			total += v4

			local v5 = v3 - Vector3.new(0, 30, 0) * v4
			position += (v3 + v5) / 2 * v4
			v3 = v5
			rotation = CFrame.fromAxisAngle(cross, 6 * v4) * rotation
			clone.CFrame = CFrame.new(position) * rotation

			local transparency = math.clamp((total - 1.6) / 0.4, 0, 1)
			clone.Transparency = transparency

			if transparency >= 1 then
				finish() -- inferred equivalent call
			end
		end))
	end

	local heldCFrame = getHeldCFrame() -- inferred equivalent call
	local cframe = primaryPart.CFrame
	local v2 = false

	v:Mark(RunService.Heartbeat:Connect(function()
		if not v2 then
			if data.TimePosition < 2 then
				heldCFrame = getHeldCFrame() -- inferred equivalent call
				cframe = primaryPart.CFrame
				return
			end

			v2 = true
			self.arrowThrown = true
			UmbraEffects.playSound("ShotOfTheCenturyThrowArrow", heldCFrame.Position)
			throw(heldCFrame, cframe)
		end

		if not data.IsPlaying or data.TimePosition >= data.Length - 0.05 then
			self.arrowThrown = false
		end
	end))
	v:Mark(function()
		self.arrowThrown = false
	end)
	v:Mark(data.Stopped:Connect(function()
		self.arrowThrown = false

		if not v2 then
			finish() -- inferred equivalent call
		end
	end))
end

return ShotOfTheCenturyEffects