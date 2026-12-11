local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local PlayerCharacterReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerCharacterReplicator)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService2 = require(ReplicatedStorage.Client.Modules.TweenService)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local LocalPlayer = Players.LocalPlayer

local Nuke = ReplicatedStorage.Assets.Effects.Client.Nuke

local function getRayParams()
	local raycastParams = RaycastParams.new()
	raycastParams.RespectCanCollide = true
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = {
		workspace:WaitForChild("Map"),
		workspace:WaitForChild("Cliff"),
		workspace:WaitForChild("Ground")
	}

	return raycastParams
end

local function getGroundRay(position: Vector3) -- 1 equivalent call inferred from this helper
	return workspace:Raycast(position + Vector3.new(0, 1, 0), Vector3.new(0, -10, 0), getRayParams())
end

local function lightingEffect()
	local create = Create("Atmosphere", {
		Name = "Atmosphere",
		Color = Color3.fromRGB(255, 85, 0),
		Decay = Color3.fromRGB(0, 0, 0),
		Density = 0.899,
		Haze = 10
	})

	create:AddTag("DONT_TOUCH")
	create.Parent = Lighting

	return function()
		TimescaleUtilities.Wait(10)

		TweenService:Create(create, TweenInfo.new(5), {
			Color = Color3.new(1, 1, 1),
			Density = 0,
			Haze = 0
		}):Play()

		TimescaleUtilities.Delay(5, function()
			create:Destroy()
		end)
	end
end

local function particleEffect()
	local formatted = `UPDATE_SPECS_{HttpService:GenerateGUID(false)}`

	local create = Create("Part", {
		Name = "Part",
		Anchored = true,
		BottomSurface = Enum.SurfaceType.Smooth,
		CFrame = CFrame.new(7.64935303, 21.6255646, -2.56286621, -1, 0, 0, 0, 1, 0, 0, 0, -1),
		CanCollide = false,
		EnableFluidForces = false,
		Rotation = Vector3.new(180, 0, 180),
		Size = Vector3.new(77.2, 77.2, 77.2),
		TopSurface = Enum.SurfaceType.Smooth,
		Transparency = 1,
		Create("ParticleEmitter", {
			Name = "Specs",
			Acceleration = Vector3.new(0, 7.14, 0),
			Brightness = 10,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 85, 0)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 85, 0))
			}),
			EmissionDirection = Enum.NormalId.Right,
			Lifetime = NumberRange.new(4, 8),
			LightEmission = 1,
			LockedToPart = false,
			Rate = 40,
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.78), NumberSequenceKeypoint.new(1, 1.78) }),
			Speed = NumberRange.new(17.8),
			SpreadAngle = Vector2.new(-45, 45),
			Texture = "rbxassetid://8030760338",
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.0286, 0.0938, 0.0813),
				NumberSequenceKeypoint.new(0.247, 0.0625, 0.0454),
				NumberSequenceKeypoint.new(0.418, 0.144, 0.0305),
				NumberSequenceKeypoint.new(0.646, 0.294, 0.022),
				NumberSequenceKeypoint.new(0.907, 0.706, 0.0125),
				NumberSequenceKeypoint.new(1, 1)
			}),
			ZOffset = 1
		}),
		(Create("PointLight", {
			Name = "Light",
			Range = 60,
			Brightness = 4,
			Color = Color3.fromRGB(255, 85, 0)
		}))
	})

	create.Parent = Players.LocalPlayer.Character

	RunService:BindToRenderStep(formatted, Enum.RenderPriority.Camera.Value - 1, function()
		if workspace.CurrentCamera then
			create.CFrame = workspace.CurrentCamera.CFrame * CFrame.new(0, 0, -create.Size.Z / 2)
		end
	end)

	return function()
		TweenService:Create(create.Specs, TweenInfo.new(2), { Rate = 0, Enabled = false }):Play()

		TweenService:Create(create.Light, TweenInfo.new(2), { Brightness = 0 }):Play()

		TimescaleUtilities.Delay(10, function()
			RunService:UnbindFromRenderStep(formatted)
			create:Destroy()
		end)
	end
end

local function flashEffect()
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local screenGui = Instance.new("ScreenGui")
	screenGui.IgnoreGuiInset = true

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	frame.BackgroundTransparency = 0
	frame.BorderSizePixel = 0

	TweenService:Create(frame, TweenInfo.new(3), {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1
	}):Play()

	frame.Parent = screenGui
	screenGui.Parent = playerGui

	TimescaleUtilities.Delay(3, function()
		screenGui:Destroy()
	end)

	TimescaleUtilities.Wait(0.1)
end

local function explosionEffect(position: Vector3, explosionRadius: number)
	local groundRay = getGroundRay(position) -- inferred equivalent call
	flashEffect()

	EmitterManager.Emit("Nuke", CFrame.new(position), explosionRadius / 80, nil, nil, nil, {
		priority = "GameplayCritical"
	})

	if groundRay then
		EmitterManager.Emit(
			"BombHit",
			CFrame.lookAt(groundRay.Position, groundRay.Position + groundRay.Normal) * CFrame.Angles(1.5707963267948966, 0, 0) * CFrame.new(0, -0.05, 0),
			4
		)
	end

	local shake = Shaker:Shake({ 30, 10, 0, 1.5 }, 1, 0.5)

	shake.PositionInfluence = Vector3.new(0, 0, 0.15)
	shake.RotationInfluence = Vector3.new(2, 1, 4)
end

local function dropBomb(position: Vector3, duration: number, started: number)
	local cframe = CFrame.Angles(Random.new():NextInteger(-2, 2), 0, 0)
	local v = CFrame.new(position) * CFrame.Angles(-1.5707963267948966, 0, 0)
	local cframe2 = v + Vector3.new(0, 50, 0)

	local clone = Nuke:Clone()
	clone.PrimaryPart.CFrame = cframe2
	clone.Parent = workspace.Terrain

	local create = Create("Sound", {
		Name = "LoopingSFX",
		SoundId = "rbxassetid://17428226390",
		Looped = true,
		Volume = 1,
		PlaybackSpeed = 1
	})

	create.Parent = clone.PrimaryPart

	if not create.Loaded then
		create.Loaded:Wait()
	end

	create:Play()

	TweenService2:Create(create, TweenInfo.new(duration * 2), { PlaybackSpeed = 0.1 }):Play()

	local tween = TweenService:Create(
		clone.PrimaryPart,
		TweenInfo.new(duration, Enum.EasingStyle.Linear),
		function(p: number)
			if not clone.PrimaryPart then
				return
			end

			clone.PrimaryPart.CFrame = cframe2:Lerp(v, p ^ 2) * CFrame.identity:Lerp(cframe, p) * CFrame.Angles(0, 3.141592653589793, 0)
		end
	)

	tween._time = workspace:GetServerTimeNow() - started
	tween.PlaybackState = Enum.PlaybackState.Paused
	tween:Play()

	return clone
end

local function createSound(humanoidRootPart)
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://17410058300"

	if not sound.Loaded then
		sound.Loaded:Wait()
	end

	sound.PlaybackSpeed = 1 * GameState.TimeScale
	sound.Parent = humanoidRootPart
	sound:Play()
	sound.Ended:Connect(function()
		sound:Destroy()
	end)
end

local Animator = {}

function Animator.OnEquip(state)
	return TypedPromise.new(function(callback, _, _)
		local playerByUserId = Players:GetPlayerByUserId(state.PlayerId)

		if not playerByUserId.Character then
			return
		end

		local radio = ReplicatedStorage.Assets.Effects.Client.Radio
		PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character):AddAccessories({ radio })

		if state.Executor == Players.LocalPlayer then
			local v = Animation.new({
				Track = radio.Animations.Equip,
				Target = playerByUserId.Character.Humanoid.Animator,
				IsPersistent = true,
				IgnorePriority = true
			})

			local v2 = Animation.new({
				Track = radio.Animations.Idle,
				Target = playerByUserId.Character.Humanoid.Animator,
				IsPersistent = true,
				IgnorePriority = true
			})

			v2:Play(0)
			v:Play(0)

			state.currentAnimations = { v2, v }
		end

		callback()
	end)
end

function Animator.OnUnequip(data)
	return TypedPromise.new(function(callback)
		local playerByUserId = Players:GetPlayerByUserId(data.PlayerId)

		if not playerByUserId.Character then
			return
		end

		PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character):RemoveAccessories(true)

		if data.Executor == Players.LocalPlayer then
			for _, currentAnimation in data.currentAnimations do
				currentAnimation:Stop(0)
			end
		end

		callback()
	end)
end

function Animator.OnUse(p)
	task.spawn(function()
		local character = Players:GetPlayerByUserId(p.PlayerId).Character

		if character and character:FindFirstChild("HumanoidRootPart") then
			createSound(character.HumanoidRootPart)
		end
	end)

	return TypedPromise.new(function(callback, _, callback2)
		local context = p.Context
		local v = math.max(0, context.explosionStarts - workspace:GetServerTimeNow())
		local v2 = dropBomb(context.position, v, context.started)

		TimescaleUtilities.Wait(v)
		v2:Destroy()

		local v3 = lightingEffect()
		local v4 = particleEffect()

		explosionEffect(context.position, context.explosionRadius)

		local create = Create("Sound", {
			Name = "Kaboom",
			SoundId = "rbxassetid://17428226874",
			Volume = 0.6
		})

		create.Parent = workspace

		if not create.Loaded then
			create.Loaded:Wait()
		end

		create:Play()

		TimescaleUtilities.Delay(4, function()
			v3()
			v4()
			callback()
		end)

		callback2(function()
			v3()
			v4()
		end)
	end)
end

return Animator