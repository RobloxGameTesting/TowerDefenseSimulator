local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Bezier = require(ReplicatedStorage.Shared.Modules.Bezier)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TweenService2 = require(ReplicatedStorage.Client.Modules.TweenService)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local random = Random.new()

local function hideParts(folder, flag: boolean?)
	for _, instance in { folder, unpack(folder:GetDescendants()) } do
		if instance:IsA("BasePart") then
			instance.LocalTransparencyModifier = flag and 0 or 1
		elseif instance:IsA("ParticleEmitter") or instance:IsA("Beam") then
			instance.Enabled = flag == true
		end
	end
end

local function getRandomPointInPart(spawnBox) -- 1 equivalent call inferred from this helper
	local halfSize = spawnBox.Size / 2

	return spawnBox.Position + Vector3.new(
		random:NextNumber(-halfSize.X, halfSize.X),
		random:NextNumber(-halfSize.Y, halfSize.Y),
		random:NextNumber(-halfSize.Z, halfSize.Z)
	)
end

local function getProjectileCFrame(p: number, object, p2: number)
	local v = object:Get(p2)
	local v2 = object:Get(((math.min)(1, p2 + 0.01)))

	local vector3 = Vector3.new(
		math.noise(v.X * 0.2, p) * 1,
		math.noise(v.Y * 0.2, p) * 1,
		math.noise(v.Z * 0.2, p) * 1
	)

	if p2 <= 0.1 then
		vector3 = (Vector3.new(0, 0, 0)):Lerp(vector3, p2 / 0.1)
	elseif p2 >= 0.9 then
		vector3 = vector3:Lerp(Vector3.new(0, 0, 0), (p2 - 0.9) / 0.1)
	end

	local v3 = v + vector3

	return CFrame.lookAt(v3, v2)
end

local function createTrail(parent, vector3: Vector3)
	local attachment = Instance.new("Attachment")
	local attachment2 = Instance.new("Attachment")

	attachment.WorldCFrame = CFrame.new(0, -vector3.X * 0.3, 0)
	attachment2.WorldCFrame = CFrame.new(0, vector3.X * 0.3, 0)

	attachment.Parent = parent
	attachment2.Parent = parent

	for _, child in ReplicatedStorage.Assets.Effects.Mob.Drakobloxxer.Projectile.Model.Part["3"]:GetChildren() do
		local clone = child:Clone()
		clone.Attachment0 = attachment
		clone.Attachment1 = attachment2
		clone.Parent = attachment
	end
end

local function fireProjectile(data)
	local v = Maid.new()

	local startPoint = data.startPoint
	local endPoint = data.endPoint
	local complete = data.complete
	local scale = data.scale or 1

	local effects = data.map.Effects
	local rift = effects.Rifts.Rift

	local v2 = startPoint:Lerp(endPoint, 0.2) + Vector3.new(random:NextNumber(-50, 50), 0, random:NextNumber(-50, 50))

	local v3 = startPoint:Lerp(endPoint, 0.8) + Vector3.new(random:NextNumber(-50, 50), 0, random:NextNumber(-50, 50)) * 0.4

	local v4 = random:NextInteger(-9999999, 9999999) / 1000
	local v5 = Bezier.new(startPoint, v2, v3, endPoint)

	local clone = ReplicatedStorage.Assets.Effects.Mob.Drakobloxxer.Projectile:Clone()
	local clone2 = rift:Clone()

	local pointLight = Instance.new("PointLight")
	pointLight.Brightness = 10
	pointLight.Range = 6
	pointLight.Parent = clone.Skull
	pointLight.Color = Color3.fromRGB(255, 0, 221)

	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://85772790444280"
	sound.Parent = clone.Skull
	sound.Looped = true
	sound.RollOffMinDistance = 50
	sound.RollOffMaxDistance = 180
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.Volume = 1.1
	sound:Play()

	local projectileContainer = Instance.new("Model")
	projectileContainer.Name = "ProjectileContainer"

	if data.projectile then
		clone.Skull.Transparency = 1

		local clone3 = data.projectile:Clone()
		clone3.CFrame = clone.Skull.CFrame
		clone3.Anchored = false
		clone3.CanCollide = false
		clone3.Size *= clone.Skull.Size.Magnitude / clone3.Size.Magnitude
		clone3.Parent = clone

		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Part0 = clone.Skull
		weldConstraint.Part1 = clone3
		weldConstraint.Parent = clone.Skull
	end

	clone:ScaleTo(0.5)
	clone.Skull.Size *= 0.6
	clone.Skull.Material = Enum.Material.Neon
	clone.Skull.Color = Color3.fromRGB(182, 129, 255)

	clone.Model.Part.Transparency = 1
	clone.Parent = projectileContainer
	clone:PivotTo(getProjectileCFrame(v4, v5, 0))

	clone2:PivotTo(clone:GetPivot() * CFrame.Angles(1.5707963267948966, 0, 0))
	clone2.Parent = projectileContainer

	v:Mark(clone2)
	v:Mark(clone)

	EmitterManager.manualEmit(clone2)

	local heartbeatConnection = nil
	local total = 0

	local v6 = Vector3.new(0, 0, 0)
	local lastTime = tick()

	heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
		local v7 = dt * GameState.TimeScale

		local magnitude = (v5:Get((math.min(total + 0.01, 1))) - v5:Get((math.max(total - 0.01, 0)))).Magnitude

		local v8 = not (magnitude > 0) and 0 or v7 * 0.8 / magnitude

		local v9 = (clone.Skull.Position - Vector3.new(0, 0, 0)) / v7
		v6 = v6:Lerp(v9, (math.clamp(v7 * 5, 0, 1)))
		local v10 = math.clamp(v6.Magnitude / 20, 0.5, 1.6)

		sound.PlaybackSpeed = math.lerp(v10 + math.sin((tick() - lastTime) * 2) / 2.5, sound.PlaybackSpeed, v7 * 4) * 0.7 * GameState.TimeScale

		total += v8

		if total >= 1 then
			heartbeatConnection:Disconnect()

			local model = Instance.new("Model")
			local clone3 = effects.Explosion:Clone()
			clone3:PivotTo(CFrame.new(endPoint))
			clone3.Parent = model
			model:ScaleTo(3)
			model.Parent = workspace.Terrain
			v:Mark(model)

			sound:Stop()
			clone.Skull.Impact:Destroy()

			Shaker:Shake({ 1, 10, 0.01, 1 }, 0.2, 0.5)
			EmitterManager.manualEmit(clone3)
			hideParts(clone)

			TweenService2:Create(pointLight, TweenInfo.new(2, Enum.EasingStyle.Exponential), {
				Brightness = 0
			}):Play()

			task.delay(2, function()
				v:Sweep()
			end)

			if complete then
				complete()
			end
		end

		clone:PivotTo(getProjectileCFrame(v4, v5, total))
	end)

	v:Mark(heartbeatConnection)
	v:Mark(projectileContainer)

	projectileContainer.Parent = workspace.Terrain

	if scale ~= 1 then
		projectileContainer:ScaleTo(scale)
	end

	return v
end

local function riftIn(data)
	local v = Maid.new()

	local target = data.target
	local complete = data.complete

	local effects = data.map.Effects
	local rift = effects.Rifts.Rift

	local pivot = target:GetPivot()
	local v2 = CFrame.new(pivot.Position * Vector3.new(1, 0, 1) + Vector3.new(0, 80, 0)) * pivot.Rotation

	local numberValue = Instance.new("NumberValue")
	local v3 = Vector2.new(random:NextNumber(-0.5, 0.5), random:NextNumber(-0.5, 0.5)) * 360

	local model = Instance.new("Model")
	local clone = target:Clone()
	local parent

	if clone:IsA("Model") then
		parent = clone.PrimaryPart
	else
		parent = clone
	end

	clone.Parent = model

	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://85772790444280"
	sound.Parent = parent
	sound.Looped = true
	sound.RollOffMinDistance = 50
	sound.RollOffMaxDistance = 180
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.Volume = 1.1
	sound:Play()

	local extentsSize = model:GetExtentsSize()
	model:ScaleTo(0.3)

	local heartbeatConnection = nil
	local total = 0

	local v4 = Vector3.new(0, 0, 0)
	local lastTime = tick()

	numberValue.Changed:Connect(function(localTransparencyModifier)
		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = localTransparencyModifier
			end
		end
	end)

	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		local v5 = dt * GameState.TimeScale
		total += v5

		local v6 = math.clamp(total / 2.5, 0, 1)

		local value = TweenService:GetValue(v6, Enum.EasingStyle.Quart, Enum.EasingDirection.In)

		local lerped = v2:Lerp(pivot, value)
		local lerped2 = v3:Lerp(Vector2.zero, value)

		clone:PivotTo(lerped * CFrame.Angles(math.rad(lerped2.X), 0, (math.rad(lerped2.Y))))

		local v7 = (lerped.Position - Vector3.new(0, 0, 0)) / v5
		v4 = v4:Lerp(v7, (math.clamp(v5 * 5, 0, 1)))
		local v8 = math.clamp(v4.Magnitude / 20, 0.5, 1.6)

		sound.PlaybackSpeed = math.lerp(v8 + math.sin((tick() - lastTime) * 2) / 2.5, sound.PlaybackSpeed, v5 * 4) * 0.7 * GameState.TimeScale

		if v6 >= 1 then
			heartbeatConnection:Disconnect()

			spr.bump(model, 0.6, 2, { Scale = 4 })

			spr.target(model, 0.6, 2, { Scale = 1 })

			local model2 = Instance.new("Model")
			local clone2 = effects.Explosion:Clone()
			clone2:PivotTo(CFrame.new(pivot.Position))
			clone2.Parent = model2

			model2:ScaleTo(4 * extentsSize.Magnitude / 10)
			model2.Parent = workspace.Terrain

			v:Mark(model2)
			EmitterManager.manualEmit(clone2)
			Shaker:Shake({ 1, 10, 0.01, 1 }, 0.2, 0.5)

			sound:Stop()
			EasySound.Play({
				id = 72258292922239,
				audioGroup = "Enemies",
				destroyOnEnd = true,
				position = pivot.Position,
				volume = 4,
				timeScaled = true
			})

			task.delay(3, function()
				if complete then
					complete()
				end

				v:Sweep()
			end)
		end
	end)

	local clone2 = rift:Clone()
	clone2:PivotTo(CFrame.new(v2.Position) + Vector3.new(0, extentsSize.Y * 0.3, 0))
	clone2.Parent = workspace.Terrain
	clone2:ScaleTo((math.max(0.6, extentsSize.Magnitude / 20)))
	v:Mark(clone2)
	EmitterManager.manualEmit(clone2)

	task.delay(0, function()
		spr.target(numberValue, 1, 4, { Value = 0 })

		spr.target(model, 1, 2, { Scale = 1 })

		task.wait(1)

		if clone:IsA("BasePart") then
			createTrail(clone, clone.Size)
		else
			createTrail(clone.PrimaryPart, extentsSize)
		end
	end)

	numberValue.Value = 1
	model.Parent = workspace.Terrain

	v:Mark(numberValue)
	v:Mark(model)
	v:Mark(heartbeatConnection)

	return v
end

local MapEffects = {}

function MapEffects.init(p)
	hideParts(p.Environment.EasterEggs)
end

function MapEffects.run(p)
	hideParts(p.Environment.EasterEggs)
end

function MapEffects.cleanup(p)
	for _, part in p.Environment.EasterEggs:GetChildren() do
		if not part:IsA("BasePart") then
			continue
		end

		part.LocalTransparencyModifier = 1
		part:SetAttribute("Used", nil)
	end
end

function MapEffects.onWave(map, p: number)
	for _, child in map.Environment.EasterEggs:GetChildren() do
		if p < (child:GetAttribute("Wave") or 0) or child:GetAttribute("Used") then
			continue
		end

		child:SetAttribute("Used", true)

		if child:HasTag("ProjectileEffect") then
			local v2

			if child:IsA("Model") then
				v2 = child:GetExtentsSize().Magnitude
			else
				v2 = child.Size.Magnitude
			end

			local v = {
				map = map,
				scale = v2 / 3.3,
				projectile = 0,
				startPoint = 0,
				endPoint = 0,
				complete = 0
			}
			local projectile

			if child:IsA("BasePart") then
				projectile = child
			end

			v.projectile = projectile
			v.startPoint = getRandomPointInPart(map.Effects.Rifts.SpawnBox) -- inferred equivalent call
			v.endPoint = child:GetPivot().Position
			function v.complete()
				hideParts(child, true)
			end

			fireProjectile(v)
		elseif child:HasTag("RiftEffect") then
			riftIn({
				map = map,
				target = child,
				complete = function()
					hideParts(child, true)
				end
			})
		end
	end
end

return MapEffects