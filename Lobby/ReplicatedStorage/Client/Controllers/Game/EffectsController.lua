local Debris = game:GetService("Debris")
game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local EffectsController = {}

local Bezier = require(ReplicatedStorage.Shared.Modules.Bezier)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local EmitterUtil = require(ReplicatedStorage.Shared.Modules.EmitterUtil)
require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local MapManager = require(ReplicatedStorage.Shared.Modules.MapManager)
local NewTween = require(ReplicatedStorage.Shared.Modules.NewTween)
local ParticleLODController = require(ReplicatedStorage.Client.Modules.ParticleLODController)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local SettingsController = require(ReplicatedStorage.Client.Controllers.Shared.SettingsController)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TransientVFX = require(ReplicatedStorage.Client.Modules.TransientVFX)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
require(ReplicatedStorage.Shared.Modules.UserPolicies)
local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local effects = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects")
local Game = SettingsController.Game

local function scaledEmitCount(p: number, oneShotMultiplier: number) -- 2 equivalent calls inferred from this helper
	if oneShotMultiplier <= 0 or p <= 0 then
		return 0
	end

	return Math.max(1, Math.round(p * oneShotMultiplier))
end

local v = { Normal = {}, Safe = {} }

local function ensureTrashFolder() -- 1 equivalent call inferred from this helper
	local trash = workspace:FindFirstChild("Trash")

	if not trash then
		trash = Instance.new("Folder")
		trash.Name = "Trash"
		trash.Parent = workspace
	end

	return trash
end

local function acquirePuddle(p: string)
	local v2 = v[p == "Safe" and "Safe" or "Normal"]
	local v3 = tbl.remove(v2)
	local trashFolder = ensureTrashFolder() -- inferred equivalent call

	if v3 then
		v3.Parent = trashFolder
		v3.Transparency = 0
		v3.Size = Vector3.new(0, 0, 0)
		return v3
	else
		local clone = ReplicatedStorage.Assets.Effects.Misc[`BloodPuddle{p}`]:Clone()
		clone.Parent = trashFolder
		clone.Size = Vector3.new(0, 0, 0)
		clone.Transparency = 0
		return clone
	end
end

local function releasePuddle(instance, p: string)
	if not instance then
		return
	end

	local v2 = p == "Safe" and "Safe" or "Normal"

	instance.Transparency = 1
	instance:PivotTo(CFrame.new(0, -1000, 0))
	tbl.insert(v[v2], instance)
end

local function _ScaleSequence(sequence, p)
	local v2 = {}

	for _, keypoint in pairs(sequence.Keypoints) do
		tbl.insert(v2, NumberSequenceKeypoint.new(keypoint.Time, keypoint.Value * p, keypoint.Envelope * p))
	end

	return NumberSequence.new(v2)
end

local function linearTween(duration: number, fn)
	local numberValue = Instance.new("NumberValue")
	numberValue.Value = 0
	numberValue.Changed:Connect(function()
		fn(numberValue.Value)
	end)

	local tween = TweenService:Create(numberValue, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
		Value = 1
	})
	tween.Completed:Connect(function()
		numberValue:Destroy()
	end)

	tween:Play()
	return tween
end

local random = Random.new()

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Include

local function onMap(instance)
	if not instance then
		return
	end

	raycastParams.FilterDescendantsInstances = {
		workspace:WaitForChild("Ground"),
		workspace:WaitForChild("Cliff"),
		workspace:WaitForChild("Boundaries"),
		instance:WaitForChild("Environment")
	}
end

task.spawn(function()
	MapManager.MapChanged:Connect(function(p)
		onMap(p)
	end)

	onMap(MapManager.GetLoadedMapRaw())
end)

function EffectsController.BloodDrop(_) end

function EffectsController.CreateVines(data)
	local clone = ReplicatedStorage.Assets.Effects.Misc.Vines:Clone()
	clone:PivotTo(data.cframe)
	local root = clone.Root
	local function playSound(id: number) -- 3 equivalent calls inferred from this helper
		EasySound.Play({
			id = id,
			parent = root,
			volume = 0.5,
			audioGroup = "Towers",
			timeScaled = true,
			destroyOnEnd = true
		})
	end

	local number = random:NextNumber(-100, 100)
	local v2 = {}
	local flag = false

	for i = 0, 5 do
		local v3 = data.radius / 2 * Math.sin(i / 5 * Math.pi)
		local v4 = data.radius * 2 * i / 5

		local v5 = data.cframe * CFrame.new(0, v3, -v4)

		tbl.insert(v2, v5.Position)
	end

	local v3 = Bezier.new(tbl.unpack(v2))
	clone.Parent = workspace.CurrentCamera
	TransientVFX.track(clone, { profileName = "Vines" })
	local children = clone.Curve:GetChildren()

	local function update(p: number)
		if flag then
			return
		end

		for _, child in ipairs(children) do
			local v4 = tonumber((string.gsub(child.Name, "Vine", "")))
			local v5 = v4 and (v4 - 1 or v4)
			local v6 = p - 1 / (#children - 1) * (#children - v5 - 1)

			if v5 == 0 then
				child.WorldCFrame = CFrame.new(v3:Get(v6))
			else
				local clamped = Math.clamp(Math.noise(v6 / 100 * 50, v6 / 100 * 50, number), -0.5, 0.5)

				child.WorldCFrame = CFrame.lookAt(v3:Get(v6), v3:Get(v6 + 0.1)) * CFrame.Angles(0, Math.rad(180), 0) * CFrame.Angles(Math.rad(90), 0, 0) * CFrame.Angles(0, Math.rad(clamped * 360), 0) * CFrame.new(clamped * 2, 0, 0)
			end
		end
	end

	local tweenInfo = TweenInfo.new(data.growthTime, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	NewTween(clone, tweenInfo, function(p: number)
		update(p)
	end)

	clone.Destroying:Connect(function()
		flag = true
	end)

	local function reverse(duration: number)
		tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
		NewTween(clone, tweenInfo, function(p: number)
			update((1 - p) * 1.5 + -0.5)
		end)
		playSound(101670539040796) -- inferred equivalent call
	end

	if data.baseColor then
		clone.Curve.Color = data.baseColor
	end

	if data.material then
		clone.Curve.Material = data.material
	end

	local thorns = clone:FindFirstChild("Thorns")

	if thorns then
		for _, surfaceAppearance in thorns:GetDescendants() do
			if not surfaceAppearance:IsA("SurfaceAppearance") then
				continue
			end

			if data.thornsColor then
				surfaceAppearance.Color = data.thornsColor
			end

			surfaceAppearance.EmissiveTint = Color3.new(1, 1, 1)
			surfaceAppearance.EmissiveStrength = data.brightness or 0
		end
	end

	local numberRange = NumberRange.new(Math.huge)

	for _, emitter in pairs(clone.Curve:GetDescendants()) do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		if data.thornsColor then
			emitter.Color = ColorSequence.new(data.thornsColor)
		end

		if data.brightness and data.brightness > 1 then
			emitter.LightInfluence = 0
			emitter.LightEmission = 1
			emitter.Brightness = data.brightness
		end

		emitter.Lifetime = numberRange
	end

	EmitterManager.manualEmit(clone)
	playSound(88077928409742) -- inferred equivalent call
	playSound(97289088545149) -- inferred equivalent call
	return clone, reverse
end

function EffectsController.ToggleModelTransparency(folder, p)
	for _, part in pairs(folder:GetDescendants()) do
		if not part:IsA("BasePart") then
			continue
		end

		local localTransparencyModifier = p and 0.5 or 0

		if not part:FindFirstChild("TransparencyTag") then
			Create("NumberValue", {
				Value = part.LocalTransparencyModifier,
				Name = "TransparencyTag",
				Parent = part
			})
		end

		if not p and part:FindFirstChild("TransparencyTag") then
			localTransparencyModifier = part.TransparencyTag.Value
		end

		part.LocalTransparencyModifier = localTransparencyModifier
	end
end

local random2 = Random.new()

function EffectsController.NewDamageIndicator(model, p: number, color: Color3?)
	local v2, v3

	if model:IsA("Model") then
		v2 = model.PrimaryPart
		v3 = model:GetExtentsSize()
	else
		v3 = model.Size
		v2 = model
	end

	assert(model, "BasePart not found")

	local v4 = color or Color3.new(1, 0, 0)
	local vector3 = Vector3.new(
		random2:NextNumber(-v3.X / 2, v3.X / 2),
		random2:NextNumber(-v3.Y / 2, v3.Y / 2),
		random2:NextNumber(-v3.Z / 2, v3.Z / 2)
	)

	local worldCFrame = v2.CFrame + vector3

	local v5 = worldCFrame + Vector3.new(
		random2:NextInteger(-2, 2),
		random2:NextNumber(1, 5),
		random2:NextInteger(-2, 2)
	)

	local v6 = v5 + Vector3.new(0, -random2:NextNumber(5, 10), 0) + (v5.Position - worldCFrame.Position).Unit * random2:NextNumber(1.5, 2)

	local damageIndicator = {
		nil,
		Name = "DamageIndicator",
		WorldCFrame = worldCFrame,
		Parent = workspace.Terrain
	}

	local display = {
		["Name"] = nil,
		Name = "Display",
		AlwaysOnTop = true,
		LightInfluence = 0,
		Size = UDim2.fromScale(1, 1)
	}

	local damage = {}
	damage.Name = "Damage"
	damage.BackgroundTransparency = 1
	damage.Size = UDim2.fromScale(1, 1)
	damage.Position = UDim2.fromScale(0.5, 0.5)
	damage.AnchorPoint = Vector2.new(0.5, 0.5)

	damage.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
	local v7

	if p >= 1 then
		v7 = Math.floor(p + 1e-6)
	else
		v7 = Math.round(p * 1000) / 1000
	end

	damage.Text = tostring(v7)

	damage.TextColor3 = Color3.fromRGB(255, 0, 0)
	damage.TextScaled = true

	damage[1] = Create("UIStroke", {
		Thickness = 2,
		Transparency = 0.5,
		Color = Color3.fromRGB(0, 0, 0)
	})

	damage[2] = Create("UIScale", { Scale = 1 })
	display[2] = Create("TextLabel", damage)
	damageIndicator[1] = Create("BillboardGui", display)
	local create = Create("Attachment", damageIndicator)

	local v8 = Bezier.new(worldCFrame.Position, v5.Position, v6.Position)
	linearTween(1, function(p2)
		local v9 = v8:Get(p2)
		create.WorldCFrame = CFrame.new(v9)

		if create:FindFirstChild("Display") then
			create.Display.Damage.UIScale.Scale = 1 - p2
			create.Display.Damage.TextColor3 = v4:Lerp(Color3.new(1, 1, 1), Math.min(1, p2 + 0.2))
		end
	end)

	task.delay(1, function()
		create:Destroy()
	end)
end

function EffectsController.IndicateDamage(p, p2)
	local random3 = Random.new()

	local function fade(p3, instance, duration: number)
		TweenService:Create(
			instance,
			TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
			p3 and { TextTransparency = 0, TextStrokeTransparency = 0.8 } or {
				TextTransparency = 1,
				TextStrokeTransparency = 1
			}
		):Play()

		if not p3 then
			TimescaleUtilities.Delay(duration, function()
				instance:Destroy()
			end)
		end
	end

	local function count(p3, duration, fn)
		local create = Create("NumberValue", { Value = 0 })
		create:GetPropertyChangedSignal("Value"):Connect(function()
			fn(create.Value)
		end)
		TweenService:Create(create, TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Value = tonumber(p3)
		}):Play()
		task.delay(duration + 0.1, function()
			create:Destroy()
		end)
	end

	local function getBezierPoints()
		local number = random3:NextNumber(-4, 4)
		local number2 = random3:NextNumber(-4, 4)

		local position = p.Position
		local v2 = position + Vector3.new(number, random3:NextNumber(2, 5), number2)

		return
			position,
			v2,
			v2 + Vector3.new(number * random3:NextNumber(-1, 1.3), -6, number2 * random3:NextNumber(-1, 1.3))
	end

	local parent = Create("BillboardGui", {
		AlwaysOnTop = true,
		LightInfluence = 0,
		Size = UDim2.fromScale(2, 2),
		Adornee = p,
		Parent = p
	})

	local create = Create("TextLabel", {
		BackgroundTransparency = 1,
		TextScaled = true,
		Font = Enum.Font.SourceSansSemibold,
		TextColor3 = Color3.fromRGB(255, 35, 35),
		TextStrokeColor3 = Color3.fromRGB(249, 0, 0),
		TextTransparency = 1,
		TextStrokeTransparency = 1,
		Parent = parent
	})

	fade(true, create, 0.4)
	count(p2, 1, function(text)
		create.Text = text
	end)

	local number = random3:NextNumber(0.02, 0.05)
	local v2 = false

	Bezier:bezierV3(getBezierPoints(), number, function(p3, _)
		parent.StudsOffset = parent.StudsOffset:Lerp(p3, 0.75)

		if not v2 and 1 - number >= 0.6 then
			v2 = true
			fade(false, create, 0.5)
		end
	end)
end

function EffectsController.Impale(origin, model, instance)
	local raycastParams2 = RaycastParams.new()
	raycastParams2.FilterType = Enum.RaycastFilterType.Include
	raycastParams2.FilterDescendantsInstances = { model }

	if model:IsA("Model") then
		local filterDescendantsInstances = {}

		for _, part in ipairs(model:GetChildren()) do
			if part:IsA("BasePart") and part.Transparency < 1 then
				tbl.insert(filterDescendantsInstances, part)
			end
		end

		raycastParams2.FilterDescendantsInstances = filterDescendantsInstances
	end

	local position = model:IsA("Model")
		and (model:FindFirstChild("Torso") and model.Torso.Position or model:GetPivot().Position)
		or model.Position

	local raycastResult = workspace:Raycast(origin, (position - origin) * 1.2, raycastParams2)

	if not raycastResult then
		return
	end

	local clone = instance:Clone()

	if raycastResult then
		clone:PivotTo(CFrame.lookAt(raycastResult.Position, origin))
	else
		clone:PivotTo(CFrame.lookAt(position, origin))
	end

	if clone:IsA("BasePart") then
		clone.Anchored = true
		clone.CanCollide = false
	else
		for _, part in ipairs(clone:GetDescendants()) do
			if not part:IsA("BasePart") then
				continue
			end

			part.Anchored = true
			part.CanCollide = false
		end
	end

	clone.Parent = workspace.Trash
	TransientVFX.track(clone, { profileName = "Impale" })

	local destroyingConnection = model.Destroying:Once(function()
		clone:Destroy()
	end)

	TimescaleUtilities.Delay(20, function()
		destroyingConnection:Disconnect()
		clone:Destroy()
	end)

	return clone
end

function EffectsController.Explosion(data)
	local v2 = Game:Get("HQ Explosions")
	local radius = data.Radius or 6
	local position = data.Position
	local v3 = data.Sound or 2814354338

	if v2 then
		if radius < 5 then
			EffectsController.SmallExplosion(position, radius)
		else
			EffectsController.BigExplosion(position, radius)
			v3 = v3 or 1452071798
		end
	else
		local create = Create("Part", {
			Anchored = true,
			CastShadow = false,
			CanCollide = false,
			CanTouch = false,
			CanQuery = false,
			Transparency = 0.8,
			BrickColor = BrickColor.new("Bright orange"),
			Material = Enum.Material.Neon,
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(1, 1, 1) * radius * 2,
			Position = position,
			Parent = workspace.CurrentCamera
		})

		TransientVFX.track(create, { ttl = 0.2, profileName = "ExplosionLow" })
		TimescaleUtilities.CleanUp(create, 0.2)
	end

	local parent = Create("Attachment", { Parent = workspace.Terrain, Position = data.Position })

	if not data.ignoreSound then
		local create = Create("Sound", {
			SoundGroup = SoundService.Towers,
			Parent = parent,
			SoundId = "rbxassetid://" .. v3
		})

		create:Play()
		create.Ended:Connect(function()
			parent:Destroy()
		end)
	end
end

function EffectsController.HolyExplosion(data)
	local radius = data.Radius or 6
	local position = data.Position

	EmitterManager.Emit("HolyClapback", CFrame.new(position), radius)

	local parent = Create("Attachment", { Parent = workspace.Terrain, Position = data.Position })

	if not data.ignoreSound then
		local create = Create("Sound", {
			SoundGroup = SoundService.Towers,
			Parent = parent,
			SoundId = "rbxassetid://76537715852614",
			Volume = 2.5
		})

		create:Play()
		create.Ended:Connect(function()
			parent:Destroy()
		end)
	end
end

local v2 = {}
local v3 = {}

local function addRenderStepCallback(p: string, fn) -- 1 equivalent call inferred from this helper
	v2[fn] = p
end

local function removeRenderStepCallback(fn) -- 1 equivalent call inferred from this helper
	if fn then
		v2[fn] = nil
	end
end

local function queueEffectPartMove(clone, cframe: CFrame) -- 1 equivalent call inferred from this helper
	v3[clone] = cframe
end

local function clearEffectPartMove(clone) -- 1 equivalent call inferred from this helper
	if clone then
		v3[clone] = nil
	end
end

local function flushEffectPartMoves()
	debug.profilebegin("Effect_RenderFlushMoves")
	local count = 0

	for _ in v3 do
		count += 1
	end

	if count == 0 then
		debug.profileend()
		return
	end

	debug.profilebegin("Effect_RenderBuildMoves")
	local v4 = tbl.create(count)
	local v5 = tbl.create(count)
	local v6 = 1

	for k, v7 in v3 do
		v4[v6] = k
		v5[v6] = v7
		v6 += 1
	end

	tbl.clear(v3)
	debug.profileend()

	debug.profilebegin("Effect_RenderBulkMoveTo")
	local success, result = xpcall(function()
		workspace:BulkMoveTo(v4, v5, Enum.BulkMoveMode.FireCFrameChanged)
	end, debug.traceback)
	debug.profileend()
	debug.profileend()

	if not success then
		error(result, 0)
	end
end

local function runRenderStepCallbacks(p: number)
	for callback, v4 in v2 do
		debug.profilebegin(`Effect_Render_{v4}`)
		local success, result = xpcall(callback, debug.traceback, p)
		debug.profileend()

		if not success then
			error(result, 0)
		end
	end
end

Scheduler.add("Effect_Render", RunService.RenderStepped, function(p)
	debug.profilebegin("Effect_RenderCallbacks")
	local success, result = xpcall(runRenderStepCallbacks, debug.traceback, p)
	debug.profileend()

	if not success then
		error(result, 0)
	end

	flushEffectPartMoves()
end)

function EffectsController.Cash(p, p2, instance)
	local oneShotMultiplier = ParticleLODController.getOneShotMultiplier(p)

	if oneShotMultiplier <= 0 then
		return
	end

	local clone = instance and instance:Clone() or effects.Client.Cash:Clone()

	if clone:GetAttribute("Transparency") then
		clone.Transparency = clone:GetAttribute("Transparency")
	end

	for _, effect in clone:GetDescendants() do
		if effect:IsA("ParticleEmitter") and effect:HasTag("CashEffect") then
			effect.Enabled = true
		end

		if effect:IsA("Trail") then
			effect.Enabled = true
		end
	end

	clone.CFrame = CFrame.new(p, p2)
	clone.Parent = workspace.CurrentCamera
	TransientVFX.track(clone, { profileName = "Cash" })

	local number = Random.new():NextNumber(-90, 90)
	local magnitude = (p - p2).Magnitude
	Random.new():NextNumber(0.5, 2)

	local _ = Random.new():NextNumber() > 0.5

	local v4 = CFrame.new(p, p2) * CFrame.Angles(0, Math.rad(number), 0) * CFrame.new(
		0,
		2,
		-magnitude / 2 * Random.new():NextNumber(0.8, 1.2)
	)
	local _ = 360 * Random.new():NextNumber(0.8, 1.5)
	Random.new():NextNumber(0.02, 0.05)

	local v5 = Bezier.new(p, v4.p, p2)

	local length = v5:GetLength(0.01)
	local v6 = 360 * Random.new():NextNumber(0.8, 1.5)

	task.spawn(function()
		local total = 0
		local function fn(p3)
			total += p3

			local v7 = total * 140 / length

			if v7 > 1 or not clone.Parent then
				debug.profilebegin("Effect_CashFinish")
				clearEffectPartMove(clone) -- inferred equivalent call
				clone.Transparency = 1

				if clone:FindFirstChild("Collect") then
					debug.profilebegin("Effect_CashCollectSound")
					clone.Collect.PlaybackSpeed = Random.new():NextNumber(0.8, 1.25)
					clone.Collect:Play()
					debug.profileend()
				end

				if clone:FindFirstChild("Center") and clone.Center:FindFirstChild("Sparks") then
					debug.profilebegin("Effect_CashSparksEmit")

					local v8 = scaledEmitCount( -- inferred equivalent call
						tonumber(clone.Center.Sparks:GetAttribute("EmitCount")) or Random.new():NextInteger(6, 12),
						oneShotMultiplier
					)

					if v8 > 0 then
						clone.Center.Sparks:Emit(v8)
					end

					debug.profileend()
				end

				debug.profilebegin("Effect_CashDisableDescendants")

				for _, descendant in clone:GetDescendants() do
					if descendant:IsA("ParticleEmitter") then
						descendant.Enabled = false
					end

					if descendant:IsA("BasePart") then
						descendant.Transparency = 1
					end
				end

				debug.profileend()

				Debris:AddItem(clone, 1)
				removeRenderStepCallback(fn) -- inferred equivalent call
				debug.profileend()
			else
				debug.profilebegin("Effect_CashMove")
				local v8 = v5:Get(v7)

				queueEffectPartMove(clone, CFrame.new(v8) * CFrame.Angles(0, Math.rad(v6 * total), 0)) -- inferred equivalent call

				debug.profileend()
			end
		end

		addRenderStepCallback("Cash", fn) -- inferred equivalent call
	end)
end

function EffectsController.IceExplosion(p)
	local oneShotMultiplier = ParticleLODController.getOneShotMultiplier(p.Position)

	if oneShotMultiplier <= 0 then
		return
	end

	local clone = effects.Misc.FreezeExp:Clone()
	clone.Parent = workspace.Terrain
	clone.CFrame = CFrame.new(p.Position)
	TransientVFX.track(clone, { ttl = 2, profileName = "IceExplosion" })

	clone.Effect.Effect:Emit(scaledEmitCount(Math.random(1, 4), oneShotMultiplier))
	clone.Effect.Shards:Emit(scaledEmitCount(25, oneShotMultiplier))
	clone.Effect.Wave:Emit(scaledEmitCount(1, oneShotMultiplier))

	if p.Sound ~= "" then
		local sound = Instance.new("Sound")
		sound.SoundId = "rbxassetid://" .. p.Sound
		sound.PlayOnRemove = true
		sound.Parent = clone
		sound:Destroy()
	end

	Debris:AddItem(clone, 2)
end

function EffectsController.Projectile(data)
	task.spawn(function()
		local clone = data.Projectile:Clone()
		clone.Parent = workspace.CurrentCamera
		clone.CFrame = data.Start
		local ttl

		if typeof(data.Duration) == "number" then
			ttl = data.Duration
		else
			ttl = typeof(data.Decay) ~= "number" and 5 or data.Decay
		end

		debug.profilebegin("VFX_EffectsProjectileTTL")
		TransientVFX.track(clone, { ttl = ttl, profileName = "EffectsProjectile" })
		debug.profileend()
	end)
end

function EffectsController.Tix(cframe: CFrame)
	local oneShotMultiplier = ParticleLODController.getOneShotMultiplier(cframe.Position)

	if oneShotMultiplier <= 0 then
		return
	end

	local clone = ReplicatedStorage.Assets.Effects.Particles.TixVFX:Clone()
	clone:PivotTo(cframe)
	clone.Parent = workspace
	TransientVFX.track(clone, { ttl = 8, profileName = "Tix" })

	clone.EmitPoint.Sparks:Emit(scaledEmitCount(50, oneShotMultiplier))
	clone.EmitPoint.Star:Emit(scaledEmitCount(2, oneShotMultiplier))

	clone.Pickup:Play()

	for _, emitter in clone:GetChildren() do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		emitter.Enabled = true

		TimescaleUtilities.Delay(1.25, function()
			emitter.Enabled = false
		end)
	end

	TimescaleUtilities.Delay(8, function()
		clone:Destroy()
	end)
end

function EffectsController.StunRaidus(cframe: CFrame, p: number)
	local clone = ReplicatedStorage.Assets.Effects.Particles.GroundSmash.Shock:Clone()
	clone.Parent = workspace.Terrain
	clone:PivotTo(cframe)
	TransientVFX.track(clone, { ttl = 2, profileName = "StunRadius" })

	TweenService:Create(clone.Mesh, TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		Scale = Vector3.new(p * 1.8, 3, p * 1.8)
	}):Play()

	TweenService:Create(clone.Decal, TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		Transparency = 1
	}):Play()

	TimescaleUtilities.Delay(2, function()
		clone:Destroy()
	end)
end

function EffectsController.GroundSmash(cframe: CFrame, value: number, value2: number?)
	if ParticleLODController.getOneShotMultiplier(cframe.Position) <= 0 then
		return
	end

	local clone = ReplicatedStorage.Assets.Effects.Particles.GroundSmash:Clone()

	local v4 = (value or 1) * (value2 or 1)

	for _, emitter in clone:GetDescendants() do
		if emitter:IsA("ParticleEmitter") then
			EmitterUtil:scaleEmitter(emitter, v4 / 20, true)
		end
	end

	clone.Parent = workspace.Terrain
	clone:PivotTo(cframe)
	TransientVFX.track(clone, { ttl = 7, profileName = "GroundSmash" })
	EmitterManager.manualEmit(clone)

	clone.GroundCrackMesh.Size = Vector3.new(0, 0, 0)

	clone.RockMesh.Size = Vector3.new(2, 1.629, 2)
	clone.RockMesh.CFrame *= CFrame.new(0, -1, 0)

	TweenService:Create(clone.RockMesh, TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		Size = Vector3.new(v4 * 0.3, 2, v4 * 0.3 + 3),
		CFrame = clone.RockMesh.CFrame * CFrame.new(0, 1, 0)
	}):Play()

	TweenService:Create(
		clone.GroundCrackMesh,
		TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		{
			Size = Vector3.new(v4 * 0.3, 0.431, v4 * 0.3)
		}
	):Play()

	TweenService:Create(clone.Shock.Mesh, TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		Scale = Vector3.new(v4 * 1.8, 3, v4 * 1.8)
	}):Play()

	TweenService:Create(clone.Shock.Decal, TweenInfo.new(5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		Transparency = 1
	}):Play()

	TimescaleUtilities.Delay(2, function()
		local v5 = clone.GroundCrackMesh.Size * 0.9

		TweenService:Create(clone.GroundCrackMesh, TweenInfo.new(3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Size = Vector3.new(v5.X, 0, v5.Z),
			Transparency = 1
		}):Play()

		TweenService:Create(clone.RockMesh, TweenInfo.new(4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			CFrame = clone.RockMesh.CFrame * CFrame.new(0, -1, 0),
			Transparency = 1
		}):Play()

		TimescaleUtilities.Wait(4)

		clone:Destroy()
	end)
end

function EffectsController.Radius(cframe: CFrame, value: number, value2: number?)
	if ParticleLODController.getOneShotMultiplier(cframe.Position) <= 0 then
		return
	end

	local clone = ReplicatedStorage.Assets.Effects.Particles.GroundSmash:Clone()

	clone.RockMesh:Destroy()
	clone.GroundCrackMesh:Destroy()

	local v4 = (value or 1) * (value2 or 1)

	for _, emitter in clone:GetDescendants() do
		if emitter:IsA("ParticleEmitter") then
			EmitterUtil:scaleEmitter(emitter, v4 / 20, true)
		end
	end

	clone.Parent = workspace.Terrain
	clone:PivotTo(cframe)
	TransientVFX.track(clone, { ttl = 7, profileName = "Radius" })
	EmitterManager.manualEmit(clone)

	TweenService:Create(clone.Shock.Mesh, TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		Scale = Vector3.new(v4 * 1.8, 3, v4 * 1.8)
	}):Play()

	TweenService:Create(clone.Shock.Decal, TweenInfo.new(5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		Transparency = 1
	}):Play()

	TimescaleUtilities.Delay(2, function()
		TimescaleUtilities.Wait(4)
		clone:Destroy()
	end)
end

function EffectsController.SmallExplosion(position: Vector3, value: number?)
	EmitterManager.Emit("SmallExplosion", CFrame.new(position), value or 6)
end

function EffectsController.BigExplosion(position: Vector3, value: number?)
	local v4 = value or 8
	EmitterManager.Emit("BigExplosion", CFrame.new(position), v4)
	local oneShotMultiplier = ParticleLODController.getOneShotMultiplier(position)

	if oneShotMultiplier <= 0 then
		return
	end

	local random3 = Random.new()

	for _ = 1, scaledEmitCount(random3:NextInteger(2, 4), oneShotMultiplier) do -- inferred equivalent call
		local clone = ReplicatedStorage.Assets.Effects.Particles.ExplosionTrail:Clone()
		clone.Parent = workspace.Terrain
		TransientVFX.track(clone, { ttl = 8, profileName = "ExplosionTrail" })

		local v5 = v4 * 1.2
		local v6 = v4 * 1.8
		local v7 = {
			start = CFrame.new(position + Vector3.new(0, v4 / 2, 0)),
			goal = CFrame.new(position) * CFrame.Angles(0, random3:NextNumber(0, 2 * Math.pi), 0) * CFrame.new(
				0,
				v4 * random3:NextNumber(0.25, 0.5),
				-random3:NextNumber(v5, v6)
			),
			dtMultiplier = 5,
			gravity = -2,
			velocity = random3:NextNumber(v4 * 0.3, v4 * 0.5)
		}

		ItemDrop.Drop(v7.start, v7.goal, clone, v7.dtMultiplier, v7.gravity, v7.velocity, function()
			return CFrame.Angles(0, 0, 0)
		end):andThen(function()
			clone.Center.Smoke2.Enabled = false
			clone.Flames2.Enabled = false
			TimescaleUtilities.Delay(2.5, function()
				clone:Destroy()
			end)
		end)
	end
end

return EffectsController