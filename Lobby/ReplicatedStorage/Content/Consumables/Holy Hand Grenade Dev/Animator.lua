local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local LightningBolt = require(ReplicatedStorage.Shared.Modules.Lightning.LightningBolt)

local PlayerCharacterReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerCharacterReplicator)
local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local CurrentCamera = workspace.CurrentCamera

local ClockTime = Lighting.ClockTime
local Brightness = Lighting.Brightness

local function getRandomAngleCFrame() -- 1 equivalent call inferred from this helper
	local v = math.random() * 6.283185307179586
	local v2 = math.random() * 6.283185307179586
	local v3 = math.random() * 6.283185307179586

	return (CFrame.Angles(v, v2, v3))
end

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.IgnoreWater = false

local function lightingEffect()
	local create = Create("Atmosphere", {
		Name = "Atmosphere",
		Color = Color3.fromRGB(255, 255, 255),
		Decay = Color3.fromRGB(255, 255, 255),
		Density = 0.3,
		Glare = 1,
		Haze = 12
	})

	create:AddTag("DONT_TOUCH")
	create.Parent = Lighting

	return function()
		TimescaleUtilities.Wait(5)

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

local function toggleSun(flag: boolean) -- 2 equivalent calls inferred from this helper
	if Lighting:FindFirstChild("Sky") then
		Lighting.Sky.CelestialBodiesShown = flag
	end

	if not Lighting:FindFirstChild("SunRays") then
		return
	end

	Lighting.SunRays.Enabled = flag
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
		(Create("ParticleEmitter", {
			Name = "Specs",
			Acceleration = Vector3.new(0, 7.14, 0),
			Brightness = 10,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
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

		TimescaleUtilities.Delay(10, function()
			RunService:UnbindFromRenderStep(formatted)
			create:Destroy()
		end)
	end
end

local Animator = {}

function Animator.OnEquip(state)
	return TypedPromise.new(function(callback, _, _)
		local playerByUserId = Players:GetPlayerByUserId(state.PlayerId)

		if not playerByUserId.Character then
			return
		end

		local holyHandGrenade = ReplicatedStorage.Assets.Effects.Client:FindFirstChild("HolyHandGrenade")

		if holyHandGrenade then
			state.clearAccessories = PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character):AddAccessories({ holyHandGrenade })

			local create = Create("Sound", { SoundId = "rbxassetid://17428226590", Volume = 0.5 })

			create.Parent = playerByUserId.Character.Head
			create:Play()
			create.Ended:Connect(function()
				create:Destroy()
			end)

			if state.Executor == Players.LocalPlayer then
				local v = Animation.new({
					Track = holyHandGrenade.Animations.Equip,
					Target = playerByUserId.Character.Humanoid.Animator,
					IsPersistent = true,
					IgnorePriority = true
				})

				local v2 = Animation.new({
					Track = holyHandGrenade.Animations.Idle,
					Target = playerByUserId.Character.Humanoid.Animator,
					IsPersistent = true,
					IgnorePriority = true
				})

				local throw = Animation.new({
					Track = holyHandGrenade.Animations.Throw,
					Target = playerByUserId.Character.Humanoid.Animator,
					IsPersistent = true,
					IgnorePriority = true,
					Preload = true
				})

				v2:Play(0)
				v:Play(0)

				state.currentAnimations = {
					v2,
					v,
					throw = throw
				}
			end

			callback()
		else
			warn("Holy Hand Grenade Dev is missing its HolyHandGrenade effect asset")
			callback()
		end
	end)
end

function Animator.OnUnequip(state)
	return TypedPromise.new(function(callback)
		if not Players:GetPlayerByUserId(state.PlayerId).Character then
			return
		end

		if state.clearAccessories then
			state.clearAccessories()
			state.clearAccessories = nil
		end

		if state.Executor == Players.LocalPlayer and state.currentAnimations then
			for k, currentAnimation in state.currentAnimations do
				if k ~= "throw" then
					currentAnimation:Stop(0)
				end
			end
		end

		callback()
	end)
end

function Animator.OnUse(p)
	local client = ReplicatedStorage.Assets.Effects.Client

	if not (client:FindFirstChild("HolyHandGrenade") and client:FindFirstChild("Sun") and client:FindFirstChild("HolyCrater")) then
		return TypedPromise.new(function(_, callback)
			callback("Holy Hand Grenade Dev is missing its HolyHandGrenade, Sun or HolyCrater asset")
		end)
	end

	raycastParams.FilterDescendantsInstances = {
		workspace.Nametags,
		workspace.Items,
		workspace.Consumables,
		workspace.ClientUnits,
		workspace.Towers,
		workspace.NPCs
	}

	if p.currentAnimations then
		p.currentAnimations.throw:Play(0)
	end

	local context = p.Context

	if not workspace:GetAttribute("InHeaven") then
		ClockTime = Lighting.ClockTime
		Brightness = Lighting.Brightness
	end

	workspace:SetAttribute("InHeaven", true)

	local playerByUserId = Players:GetPlayerByUserId(context.playerId)
	local lifeTime = context.lifeTime or 4

	return TypedPromise.new(function(callback, callback2)
		if not playerByUserId then
			callback2("Invalid player")
			return
		end

		if not (playerByUserId.Character and playerByUserId.Character:FindFirstChild("RightHand")) then
			callback2("Invalid player character")
			return
		end

		local total = 0

		local clone = ReplicatedStorage.Assets.Effects.Client.HolyHandGrenade:Clone()
		clone.Parent = workspace
		local handle = clone.Handle
		handle.Anchored = true
		handle:PivotTo(playerByUserId.Character.RightHand.CFrame)

		local create = Create("Sound", { SoundId = "rbxassetid://17437371807", Volume = 0.5 })

		create.Parent = playerByUserId.Character.RightHand
		create:Play()
		create.Ended:Connect(function()
			create:Destroy()
		end)

		local v = 0
		local v2 = Lighting.ClockTime / 24 * 6.283185307179586
		local position = handle.Position

		local clone2 = ReplicatedStorage.Assets.Effects.Client.Sun:Clone()
		clone2.Parent = workspace
		clone2.Anchored = true
		toggleSun(false) -- inferred equivalent call
		TweenService:Create(Lighting, TweenInfo.new(3), { Brightness = 0 }):Play()

		local function EaseInOutSine(p2) -- 1 equivalent call inferred from this helper
			return (1 - math.cos(3.141592653589793 * p2)) * 0.5
		end

		local cframe = CFrame.Angles(0.7853981633974483, 0, 0)

		local cframe2 = CFrame.new(position)

		local heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			v = math.min(30, v + 6 * dt * GameState.TimeScale)
			v2 += v * dt * GameState.TimeScale
			v2 %= 6.283185307179586

			local cframe3 = CFrame.Angles(0, v2, 0)
			local cframe4 = CFrame.new(0, 0, 3000)

			clone2.Position = (cframe2 * cframe * cframe3 * cframe4).Position

			local v3 = math.clamp(v / 30, 0, 1)
			local v4 = math.lerp(0, 18.5, v3)
			local v5 = math.lerp(15, 21.5, v3)

			Lighting.ClockTime = math.lerp(v4, v5, EaseInOutSine(v2 / 6.283185307179586)) -- inferred equivalent call
		end)

		Projectile:throwWithPhysics({
			asset = handle,
			duration = lifeTime,
			start = handle.Position,
			target = context.position,
			rotation = function(vector3: Vector3)
				total += 0.1 * vector3.Magnitude / 10
				return CFrame.Angles(context.noise + total, context.noise + total, 0)
			end,
			include = {
				workspace:WaitForChild("Map"),
				workspace:WaitForChild("Cliff"),
				workspace:WaitForChild("Ground")
			}
		}):andThen(function(position2: Vector3)
			TimescaleUtilities.Wait(0.1)

			local v3 = false
			local count = 0

			local flag = false
			local flag2 = false
			local cframe3 = CFrame.new(position2)

			local attachment0 = Instance.new("Attachment")
			attachment0.Name = "Attachment0"
			attachment0.Parent = handle

			local function triggerAllRetraction() -- 1 equivalent call inferred from this helper
				if flag then
					return
				end

				flag = true
				TimescaleUtilities.Wait(1)
				flag2 = true
			end

			local v4 = {}
			local total2 = 0

			for _, v5 in next, Players:GetPlayers() do
				table.insert(raycastParams.FilterDescendantsInstances, v5.Character)
			end

			for i = 1, 15 do
				local folder = Instance.new("Folder")
				folder.Name = "Ray" .. i

				local attachment1 = Instance.new("Attachment")
				attachment1.Name = "Attachment1"

				local beam = Instance.new("Beam")
				beam.Attachment0 = attachment0
				beam.Attachment1 = attachment1
				beam.FaceCamera = true
				beam.Width0 = 0.1
				beam.Width1 = 0
				beam.Brightness = 1000
				beam.LightEmission = 1
				beam.LightInfluence = 0
				beam.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(1, 1)
				})

				beam.Parent = folder
				attachment1.Parent = folder
				folder.Parent = handle

				local number = Random.new():NextNumber(0.5, 1)

				TimescaleUtilities.Delay(1.5 + number, function()
					v4[i] = {
						attachment = attachment1,
						beam = beam,
						orientation = getRandomAngleCFrame(), -- inferred equivalent call
						rayTime = 4.5,
						timeElapsed = 0,
						origin = attachment0,
						maxRayLength = 23 - math.random(1, 5),
						progress = 0,
						phase = "Extend"
					}
				end)
			end

			RunService.Heartbeat:Connect(function(dt)
				total2 += dt * GameState.TimeScale

				if not v3 then
					local v5 = math.lerp(0, 30, (math.min(1, total2 / 10)))

					local v6 = math.noise(total2 * 15 * 1) * 0.5

					local v7 = math.noise(total2 * 15 * 1.2) * 0.5

					handle.CFrame = cframe3 * CFrame.new(v6, v5, v7)
				end

				for k, v5 in v4 do
					if v5.phase == "Extend" then
						v5.timeElapsed += dt
						v5.progress = math.min(1, v5.timeElapsed / v5.rayTime)

						local currentLength = math.lerp(0, v5.maxRayLength, v5.progress)

						if v5.progress >= 1 and v5.phase ~= "WaitingForRetract" then
							count += 1
							v5.phase = "WaitingForRetract"
						end

						v5.currentLength = currentLength
					elseif v5.phase == "WaitingForRetract" then
						v5.currentLength = v5.maxRayLength

						if flag2 then
							v5.phase = "Retract"
							v5.timeElapsed = 0
							v5.rayTime = 0.15
						end
					else
						if v5.phase ~= "Retract" then
							continue
						end

						v5.timeElapsed += dt
						v5.progress = math.min(1, v5.timeElapsed / v5.rayTime)

						local currentLength = math.lerp(v5.maxRayLength, 0, v5.progress)

						if v5.progress >= 1 then
							v5.phase = "Done"
							v5.attachment.Parent:Destroy()
							v4[k] = nil
							continue
						end

						v5.currentLength = currentLength
					end

					v5.beam.Width1 = math.lerp(0, 0.5, v5.currentLength / v5.maxRayLength)

					v5.attachment.CFrame = v5.origin.CFrame * v5.orientation * CFrame.new(v5.currentLength, 0, 0)
				end

				if count == 15 and not flag then
					triggerAllRetraction() -- inferred equivalent call
				end
			end)

			TimescaleUtilities.Wait(1)

			local create2 = Create("Sound", {
				SoundId = "rbxassetid://96059608437411",
				RollOffMaxDistance = 200,
				Volume = 2
			})

			create2.Parent = handle
			create2:Play()

			TimescaleUtilities.Wait(1.5)

			TweenService:Create(CurrentCamera, TweenInfo.new(10, Enum.EasingStyle.Sine), {
				FieldOfView = 120
			}):Play()

			TimescaleUtilities.Wait(2.5)

			for _, part in pairs(handle.Parent:GetChildren()) do
				if part:IsA("BasePart") and part ~= handle then
					part.Transparency = 1
				end
			end

			local billboardGui = Instance.new("BillboardGui")
			billboardGui.Size = UDim2.fromScale(23, 23)
			billboardGui.Brightness = 1000

			local imageLabel = Instance.new("ImageLabel")
			imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
			imageLabel.Position = UDim2.fromScale(0.5, 0.5)
			imageLabel.Size = UDim2.fromScale(0, 0)
			imageLabel.BackgroundTransparency = 1
			imageLabel.Image = "rbxassetid://6196665106"
			imageLabel.ImageTransparency = 1
			imageLabel.ImageColor3 = Color3.new(1, 1, 1)
			imageLabel.Parent = billboardGui
			billboardGui.Parent = handle

			TweenService:Create(imageLabel, TweenInfo.new(3), {
				ImageTransparency = 0,
				Size = UDim2.fromScale(1, 1)
			}):Play()

			local light = Instance.new("PointLight")
			light.Name = "Light"
			light.Range = 0
			light.Brightness = 0
			light.Parent = handle

			TweenService:Create(light, TweenInfo.new(3), { Brightness = 75, Range = 50 }):Play()

			TimescaleUtilities.Wait(2)

			local create3 = Create("Sound", {
				SoundId = "rbxassetid://18959502073",
				PlaybackSpeed = 0.75,
				Volume = 3
			})

			create3.Parent = handle
			create3:Play()

			create3.Ended:Connect(function()
				create3:Destroy()
			end)

			TimescaleUtilities.Wait(1)

			TweenService:Create(imageLabel, TweenInfo.new(0.17, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				ImageTransparency = 1,
				Size = UDim2.fromScale(0, 0)
			}):Play()

			TweenService:Create(light, TweenInfo.new(3), { Brightness = 0, Range = 0 }):Play()

			TimescaleUtilities.Wait(0.17)

			local attachment = Instance.new("Attachment")
			attachment.Parent = workspace.Terrain
			attachment.WorldCFrame = handle.CFrame * CFrame.new(0, 150, 0)

			local v5 = LightningBolt.new(attachment, attachment0, 10)
			v5.Thickness = 2
			v5.Color = Color3.new(1, 1, 1)

			v5.Frequency = 3
			v5.PulseSpeed = 5

			TimescaleUtilities.Wait(0.1)
			v3 = true

			TweenService:Create(handle, TweenInfo.new(0.17, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				CFrame = CFrame.new(position2)
			}):Play()

			TimescaleUtilities.Wait(0.05)

			TweenService:Create(CurrentCamera, TweenInfo.new(0.1, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
				FieldOfView = 50
			}):Play()

			local raycastResult = workspace:Raycast(attachment.WorldPosition, Vector3.new(0, -1000, 0), raycastParams)

			local shake = Shaker:Shake({ 50, 32, 0, 1.5 }, 0.5, 0.2)
			shake.PositionInfluence = Vector3.new(0, 0, 0.15)
			shake.RotationInfluence = Vector3.new(2, 1, 4)

			TimescaleUtilities.Wait(0.1)

			local clone3 = ReplicatedStorage.Assets.Effects.Mob.SonicBoom:Clone()
			clone3.CFrame = CFrame.new(position2)
			clone3.Orientation = Vector3.new(90, -90, 0)
			clone3.Color = Color3.fromRGB(255, 255, 255)
			clone3.Material = Enum.Material.Neon
			clone3.Parent = workspace.CurrentCamera

			TweenService:Create(
				clone3,
				TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Size = Vector3.new(500, 500, 2), Transparency = 1 }
			):Play()

			if raycastResult then
				TimescaleUtilities.Wait(0.05)

				local create4 = Create("Sound", {
					SoundId = "rbxassetid://76537715852614",
					RollOffMaxDistance = 200,
					PlaybackSpeed = 0.8,
					Volume = 7
				})

				create4.Parent = handle
				create4:Play()

				create4.Ended:Connect(function()
					create4:Destroy()
				end)

				local cframe4 = CFrame.new(raycastResult.Position)

				local clone4 = ReplicatedStorage.Assets.Effects.Client.HolyCrater:Clone()
				clone4.Parent = workspace.Terrain
				clone4.CFrame = cframe4

				local part = Instance.new("Part")
				part.Shape = Enum.PartType.Ball
				part.Material = Enum.Material.Neon
				part.Color = Color3.fromRGB(255, 255, 255)
				part.Size = Vector3.new(0, 0, 0)
				part.Anchored = true
				part.CanCollide = false
				part.CastShadow = false
				part.CFrame = cframe4
				part.Parent = handle

				for _, child in pairs(clone4:GetChildren()) do
					child:Emit(1)
				end

				TweenService:Create(
					part,
					TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
					{ Size = Vector3.new(100, 100, 100) }
				):Play()

				TimescaleUtilities.Delay(0.5, function()
					part:Destroy()
				end)
			end

			local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
			colorCorrectionEffect.Parent = Lighting

			local v6 = lightingEffect()
			local v7 = particleEffect()

			TimescaleUtilities.Wait(0.1)

			TweenService:Create(
				colorCorrectionEffect,
				TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Brightness = 5 }
			):Play()

			TimescaleUtilities.Wait(0.5)
			v5:Destroy()

			TweenService:Create(
				colorCorrectionEffect,
				TweenInfo.new(5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Brightness = 0 }
			):Play()

			TimescaleUtilities.Delay(0.5, function()
				clone3:Destroy()
			end)

			TimescaleUtilities.Delay(6, function()
				colorCorrectionEffect:Destroy()
			end)

			TimescaleUtilities.Wait(4)
			toggleSun(true) -- inferred equivalent call
			heartbeatConnection:Disconnect()
			clone2:Destroy()
			handle:Destroy()
			CurrentCamera.FieldOfView = 70

			TweenService:Create(Lighting, TweenInfo.new(5, Enum.EasingStyle.Linear), {
				Brightness = Brightness,
				ClockTime = ClockTime
			}):Play()

			TimescaleUtilities.Wait(5)
			workspace:SetAttribute("InHeaven", nil)
			v6()
			v7()
		end):finally(function()
			callback()
		end)
	end)
end

return Animator