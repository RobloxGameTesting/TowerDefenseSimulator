local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Bezier = require(ReplicatedStorage.Shared.Modules.Bezier)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local LightingUtil = require(ReplicatedStorage.Shared.Modules.LightingUtil)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService2 = require(ReplicatedStorage.Client.Modules.TweenService)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local random = Random.new()

local function animateLighting()
	local colorCorrection = LightingUtil.getColorCorrection()

	colorCorrection:animate({
		tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Exponential, Enum.EasingDirection.In),
		saturation = 0.3,
		contrast = 1
	})

	LightingUtil.animateVignette({
		transparency = 0.6,
		tweenInfo = TweenInfo.new(0.02, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		color = Color3.new(0.698039, 0.207843, 0.980392)
	})

	TimescaleUtilities.Delay(0.1, function()
		TimescaleUtilities.Delay(0.5, function()
			LightingUtil.animateVignette({
				transparency = 1,
				tweenInfo = TweenInfo.new(6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				color = Color3.new(0, 0, 0)
			})
		end)

		colorCorrection:animate({
			tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
			srightness = 0,
			contrast = 0
		})

		TimescaleUtilities.Delay(1, function()
			colorCorrection:destroy()
		end)
	end)

	Shaker:Shake({ 1, 10, 0.01, 1 }, 0.2, 0.5)
end

local function hideParts(folder, flag: boolean?)
	for _, part in { folder, unpack(folder:GetDescendants()) } do
		if not part:IsA("BasePart") then
			continue
		end

		part.LocalTransparencyModifier = flag and 1 or 0
		part.CanCollide = not flag and part.Transparency < 1
	end
end

local function hidePartsAndVFX(folder, flag: boolean?)
	for _, instance in { folder, unpack(folder:GetDescendants()) } do
		if instance:IsA("BasePart") then
			instance.LocalTransparencyModifier = flag and 1 or 0
			instance.CanCollide = not flag and instance.Transparency < 1
		elseif instance:IsA("ParticleEmitter") or instance:IsA("Beam") then
			instance.Enabled = not flag

			if flag then
				instance:Clear()
			end
		end
	end
end

local function toggleProxmityPrompts(folder, enabled: boolean)
	for _, proximityPrompt in folder:GetDescendants() do
		if proximityPrompt:IsA("ProximityPrompt") then
			proximityPrompt.Enabled = enabled
		end
	end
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
	local parent

	if target:IsA("Model") then
		parent = target.PrimaryPart
	else
		parent = target
	end

	target.Parent = model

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

		target:PivotTo(lerped * CFrame.Angles(math.rad(lerped2.X), 0, (math.rad(lerped2.Y))))

		local v7 = (lerped.Position - Vector3.new(0, 0, 0)) / v5
		v4 = v4:Lerp(v7, (math.clamp(v5 * 5, 0, 1)))
		local v8 = math.clamp(v4.Magnitude / 20, 0.5, 1.6)

		sound.PlaybackSpeed = math.lerp(v8 + math.sin((tick() - lastTime) * 2) / 2.5, sound.PlaybackSpeed, v5 * 4) * 0.7 * GameState.TimeScale

		if v6 >= 1 then
			heartbeatConnection:Disconnect()

			spr.bump(model, 0.6, 2, { Scale = 4 })

			spr.target(model, 0.6, 2, { Scale = 1 })

			local model2 = Instance.new("Model")
			local clone = effects.Explosion:Clone()
			clone:PivotTo(CFrame.new(pivot.Position))
			clone.Parent = model2

			model2:ScaleTo(4 * extentsSize.Magnitude / 10)
			model2.Parent = workspace.Terrain

			v:Mark(model2)
			EmitterManager.manualEmit(clone)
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

			task.spawn(function()
				if complete then
					complete()
				end
			end)

			TimescaleUtilities.Delay(3, function()
				v:Sweep()
			end)
		end
	end)

	local clone = rift:Clone()
	clone:PivotTo(CFrame.new(v2.Position) + Vector3.new(0, extentsSize.Y * 0.3, 0))
	clone.Parent = workspace.Terrain
	clone:ScaleTo((math.max(0.6, extentsSize.Magnitude / 20)))
	v:Mark(clone)

	animateLighting()
	EmitterManager.manualEmit(clone)

	task.delay(0, function()
		spr.target(numberValue, 1, 4, { Value = 0 })

		spr.target(model, 1, 2, { Scale = 1 })

		TimescaleUtilities.Wait(1)

		if target:IsA("BasePart") then
			createTrail(target, target.Size)
		else
			createTrail(target.PrimaryPart, extentsSize)
		end
	end)

	numberValue.Value = 1
	model.Parent = workspace.Terrain

	v:Mark(numberValue)
	v:Mark(model)
	v:Mark(heartbeatConnection)

	return v
end

local function shootScrap(folder, clone)
	local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Linear)

	local clone2 = folder:Clone()
	local meshPart = clone2:FindFirstChildOfClass("MeshPart") or clone2.PrimaryPart
	local halfSize = meshPart.Size / 2

	hideParts(clone2, false)
	hidePartsAndVFX(folder, true)
	createTrail(meshPart, halfSize)

	clone2.Part:Destroy()

	for _, descendant in clone2:GetDescendants() do
		if not (descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") or descendant:IsA("ProximityPrompt")) then
			continue
		end

		descendant:Destroy()
	end

	local pivot = clone:GetPivot()
	local pivot2 = folder:GetPivot()

	local magnitude = (pivot.Position - pivot2.Position).Magnitude
	local v = pivot:Lerp(pivot2, 0.5) + Vector3.new(0, magnitude * 1.5, 0)

	local v2 = Bezier.new(pivot.Position, v.Position, pivot2.Position)

	local numberValue = Instance.new("NumberValue")
	numberValue.Value = 0
	numberValue.Changed:Connect(function(p)
		local v3 = v2:Get(p)
		local rotation = pivot:Lerp(pivot2, p).Rotation

		clone2:PivotTo(CFrame.new(v3) * rotation)
	end)

	clone2:PivotTo(pivot)
	clone2.Parent = workspace.Trash

	TweenService2:Create(numberValue, tweenInfo, { Value = 1 }):Play()

	TimescaleUtilities.Delay(tweenInfo.Time, function()
		local clone3 = ReplicatedStorage.Assets.Effects.Particles["32GroundSmash"]:Clone()
		clone3.Warning:Destroy()

		clone3.Attachment.GlowfFlash:Destroy()
		clone3.Attachment.GlowfFlash:Destroy()
		clone3.Attachment.GlowWave:Destroy()
		clone3.Attachment.Blast:Destroy()
		clone3.Attachment.DarkBGSmoke:Destroy()
		clone3.Attachment.Mist.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.87),
			NumberSequenceKeypoint.new(0.298005, 0.86, 0.0625),
			NumberSequenceKeypoint.new(1, 1)
		})

		clone3.Attachment.Crater.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.0124154, 0.493976),
			NumberSequenceKeypoint.new(1, 1)
		})

		clone3.Parent = workspace.Terrain
		clone3.CFrame = pivot2 - Vector3.new(0, halfSize.Y, 0)

		EmitterManager.manualEmit(clone3)
		EasySound.Play({
			id = 17494811439,
			audioGroup = "Enemies",
			position = pivot2.Position,
			volume = 1,
			destroyOnEnd = true,
			parent = clone3
		})

		TimescaleUtilities.Wait(1)

		hideParts(folder, false)
		toggleProxmityPrompts(folder, true)

		for _, effect in folder:GetDescendants() do
			local v3 = effect:IsA("ParticleEmitter") or effect:IsA("Beam")

			if v3 then
				effect:Clear()
				effect.Enabled = true
			end

			if not (effect.Name == "Part" or v3) then
				continue
			end

			effect.LocalTransparencyModifier = 1
			TweenService2:Create(effect, TweenInfo.new(1, Enum.EasingStyle.Exponential), {
				LocalTransparencyModifier = 0
			}):Play()
		end

		clone2:Destroy()
		numberValue:Destroy()
		clone3:Destroy()
	end)
end

local function setupMap(p) -- 3 equivalent calls inferred from this helper
	local environment = p.Environment
	local scrapMetal = p.ScrapMetal
	local starCannon = environment.StarCannon

	hideParts(starCannon, true)
	hidePartsAndVFX(scrapMetal, true)
	toggleProxmityPrompts(scrapMetal, false)

	starCannon:SetAttribute("Used", nil)
end

local StarCannonEntrance = {}

function StarCannonEntrance.init(p)
	setupMap(p) -- inferred equivalent call
end

function StarCannonEntrance.run(p)
	setupMap(p) -- inferred equivalent call
end

function StarCannonEntrance.cleanup(p)
	setupMap(p) -- inferred equivalent call
end

function StarCannonEntrance.onWave(map, p: number)
	local starCannon = map.Environment:FindFirstChild("StarCannon")
	local scrapMetal = map.ScrapMetal

	if not starCannon or (p < 7 or starCannon:GetAttribute("Used")) then
		return
	end

	starCannon:SetAttribute("Used", true)
	TimescaleUtilities.Wait(3)

	local parent = starCannon.Parent
	starCannon.Parent = nil

	local clone = starCannon:Clone()

	if clone:FindFirstChild("Replicator") then
		clone.Replicator:Destroy()
	end

	for _, descendant in clone:GetDescendants() do
		if descendant:IsA("SurfaceAppearance") then
			descendant.Color = Color3.new(1, 1, 1)
		elseif descendant:IsA("BasePart") then
			descendant.LocalTransparencyModifier = 0
			descendant.Transparency = 0
		end
	end

	clone.PrimaryPart = clone.CannonFoundation.FoundationPart2
	clone.Parent = workspace.Trash

	riftIn({
		map = map,
		target = clone,
		complete = function()
			local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Exponential)

			for _, child in scrapMetal:GetChildren() do
				shootScrap(child, clone)
			end

			TimescaleUtilities.Wait(0.2)

			for _, descendant in clone:GetDescendants() do
				if descendant:IsA("SurfaceAppearance") then
					TweenService2:Create(descendant, tweenInfo, { Color = Color3.new(0, 0, 0) }):Play()
				elseif descendant:IsA("BasePart") then
					TweenService2:Create(descendant, tweenInfo, { Transparency = 0.8 }):Play()
				end
			end

			TimescaleUtilities.Wait(1)
			clone:Destroy()

			starCannon.Parent = parent
			hideParts(starCannon, false)
		end
	})
end

return StarCannonEntrance