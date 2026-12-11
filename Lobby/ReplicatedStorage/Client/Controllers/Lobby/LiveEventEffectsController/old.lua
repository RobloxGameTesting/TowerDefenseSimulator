local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local CatRom = require(ReplicatedStorage.Shared.Modules.CatRom)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local LightingController = require(ReplicatedStorage.Client.Controllers.Shared.LightingController)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local MusicController = require(ReplicatedStorage.Client.Controllers.Shared.MusicController)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local TowerPetsController = require(script.Parent.TowerPetsController)

local v = Maid.new()

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local animation = Instance.new("Animation")
animation.AnimationId = "rbxassetid://15633504956"

local animation2 = Instance.new("Animation")
animation2.AnimationId = "rbxassetid://15633509599"

local sound = Instance.new("Sound")
sound.SoundId = "rbxassetid://85772790444280"

local sound2 = Instance.new("Sound")
sound2.SoundId = "rbxassetid://84409020127285"

local v2 = { 93869978440702, 136466284570865, 102370030378314 }

local flag = false

local function toggleColissions(canCollide)
	for _, part in workspace.Halloween2025EventArea:GetDescendants() do
		if part:IsA("BasePart") then
			part.CanCollide = canCollide
		end
	end
end

local function createDing(position)
	local ding = Instance.new("Part")
	ding.Name = "Ding"
	ding.BottomSurface = Enum.SurfaceType.Smooth
	ding.CFrame = CFrame.new(0, 500, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
	ding.CanCollide = false
	ding.CanQuery = false
	ding.CanTouch = false
	ding.Size = Vector3.new(1, 1, 1)
	ding.TopSurface = Enum.SurfaceType.Smooth
	ding.Transparency = 1

	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Name = "BillboardGui"
	billboardGui.Active = true
	billboardGui.Brightness = 12
	billboardGui.Size = UDim2.new(10, 100, 10, 100)
	billboardGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = "ImageLabel"
	imageLabel.Image = "rbxassetid://8120666025"
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	imageLabel.BackgroundTransparency = 1
	imageLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
	imageLabel.BorderSizePixel = 0
	imageLabel.Position = UDim2.fromScale(0.5, 0.5)
	imageLabel.Size = UDim2.fromScale(1, 1)

	local uiScale = Instance.new("UIScale")
	uiScale.Name = "UIScale"
	uiScale.Scale = 1e-7
	uiScale.Parent = imageLabel

	imageLabel.Parent = billboardGui

	billboardGui.Parent = ding

	local clone = ding:Clone()
	clone.Parent = workspace
	clone.Anchored = true
	clone.Position = position
	TweenService:Create(clone.BillboardGui.ImageLabel, TweenInfo.new(5, Enum.EasingStyle.Linear), {
		Rotation = 720
	}):Play()
	TweenService:Create(clone.BillboardGui.ImageLabel.UIScale, TweenInfo.new(0.08, Enum.EasingStyle.Linear), {
		Scale = 2
	}):Play()
	task.delay(0.09, function()
		TweenService:Create(clone.BillboardGui.ImageLabel.UIScale, TweenInfo.new(0.25, Enum.EasingStyle.Linear), {
			Scale = 0
		}):Play()
	end)

	TimescaleUtilities.CleanUp(clone, 5)
end

local function projectiles()
	local projectile1 = workspace.Halloween2025EventArea:WaitForChild("Projectile1")
	local projectile2 = workspace.Halloween2025EventArea:WaitForChild("Projectile2")

	local riftCrack = workspace.Halloween2025EventArea:WaitForChild("RiftCrack")

	local points = workspace.Halloween2025EventArea:WaitForChild("Points")
	local random = Random.new()

	for _, child in points:GetChildren() do
		for _ = 1, 30 do
			if not flag then
				break
			end

			local v3 = {}

			for i = 1, #child:GetChildren() do
				local part = child:FindFirstChild((tostring(i)))

				if not (part and part:IsA("BasePart")) then
					continue
				end

				if i == #child:GetChildren() then
					table.insert(v3, part.Position)
				else
					table.insert(
						v3,
						part.Position + Vector3.new(
							random:NextNumber(-80, 80) * 2,
							random:NextNumber(-80, 80),
							random:NextNumber(-80, 80) * 2
						)
					)
				end
			end

			local v4 = random:NextNumber(5, 7) * 1.8

			local v5 = CatRom.new(v3, 0.5, 0)

			local clone = riftCrack:Clone()
			clone:ScaleTo(clone:GetScale() * 0.5)
			clone:PivotTo(CFrame.new(v5:SolvePosition(0)))
			clone.Parent = workspace
			EmitterManager.manualEmit(clone)

			TimescaleUtilities.CleanUp(clone, 4)

			local part = Instance.new("Part")
			part.Size = Vector3.new(1, 1, 1)
			part.Position = v5:SolvePosition(0)
			part.Anchored = true
			part.CanCollide = false
			part.Parent = workspace
			part.Transparency = 1

			EasySound.Play({
				parent = part,
				volume = flag and 0.58 or 0,
				id = 100215186043603,
				playbackspeed = Random.new():NextNumber(0.8, 1.2)
			})

			TimescaleUtilities.CleanUp(part, 9)

			local clone2 = math.random(1, 2) <= 1 and projectile1:Clone() or projectile2:Clone()

			local clone3 = sound2:Clone()
			clone3.Volume = flag and 1 or 0
			clone3.Parent = clone2.Skull
			clone3:Play()
			clone3.PlaybackSpeed = Random.new():NextNumber(0.8, 0.9)

			clone2.Parent = workspace

			local total = 0
			local heartbeatConnection = nil

			local pointLight = Instance.new("PointLight")
			pointLight.Brightness = 3
			pointLight.Range = 60
			pointLight.Parent = clone2.Skull
			pointLight.Color = clone2:GetAttribute("Color")

			local clone4 = sound:Clone()
			clone4.Parent = clone2.Skull
			clone4:Play()
			clone4.Looped = true
			clone4.RollOffMinDistance = 50
			clone4.RollOffMaxDistance = 180
			clone4.RollOffMode = Enum.RollOffMode.InverseTapered
			clone4.Volume = flag and 1 or 0

			local v6 = Vector3.new(0, 0, 0)
			local v7 = Vector3.new(0, 0, 0)

			local lastTime = tick()

			local v8 = false

			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				local v9 = dt * GameState.TimeScale

				local v10 = (clone2.Skull.Position - v6) / v9
				v7 = v7:Lerp(v10, (math.clamp(v9 * 5, 0, 1)))

				local v11 = math.clamp(v7.Magnitude / 20, 0.5, 1.6)

				if not flag then
					clone4.Volume = 0
					sound2.Volume = 0
					clone3:Stop()
				end

				clone4.PlaybackSpeed = math.lerp(
					v11 + math.sin((tick() - lastTime) * 2) / 2.5,
					clone4.PlaybackSpeed,
					v9 * 4
				) * 0.7 * GameState.TimeScale

				total += v9 / v4
				local v12 = math.clamp(total, 0, 1)

				if v12 >= 0.95 and not v8 then
					v8 = true

					local part2 = Instance.new("Part")
					part2.Size = Vector3.new(1, 1, 1)
					part2.Position = clone2.Skull.Position
					part2.Anchored = true
					part2.CanCollide = false
					part2.Parent = workspace
					part2.Transparency = 1

					EasySound.Play({
						parent = part2,
						volume = flag and 0.78 or 0,
						id = v2[random:NextInteger(1, #v2)],
						playbackspeed = Random.new():NextNumber(0.8, 1.2)
					})

					TimescaleUtilities.CleanUp(part2, 9)
				end

				if not (v12 >= 1) then
					clone2:PivotTo(CFrame.new(v5:SolvePosition(v12), v5:SolvePosition((math.clamp(v12 + 0.1, 0, 1)))))

					return
				end

				Shaker:Shake({ 1, 10, 0.01, 1 }, 0.2, 0.5)

				createDing(clone2.Skull.Position)

				local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
				colorCorrectionEffect.Parent = game.Lighting

				if flag then
					TweenService:Create(colorCorrectionEffect, TweenInfo.new(0.01), {
						Brightness = 0.4
					}):Play()

					TimescaleUtilities.Delay(0.01, function()
						TweenService:Create(
							colorCorrectionEffect,
							TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
							{ Brightness = 0 }
						):Play()
					end)
				end

				TimescaleUtilities.CleanUp(colorCorrectionEffect, 3)

				local clone5 = riftCrack:Clone()
				clone5:ScaleTo(clone5:GetScale() * 2)
				clone5:PivotTo(CFrame.new(v5:SolvePosition(1)))
				clone5.Parent = workspace
				EmitterManager.manualEmit(clone5)

				TweenService:Create(
					pointLight,
					TweenInfo.new(0.1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ Brightness = 10 }
				):Play()

				TimescaleUtilities.Delay(0.1, function()
					TweenService:Create(
						pointLight,
						TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ Brightness = 0 }
					):Play()
				end)

				heartbeatConnection:Disconnect()

				for _, descendant in clone2:GetDescendants() do
					if descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") or descendant:IsA("Beam") then
						descendant.Enabled = false
					end

					if descendant:IsA("BasePart") then
						descendant.Transparency = 1
					end

					if descendant:IsA("Sound") then
						descendant.PlayOnRemove = false
					end
				end

				TimescaleUtilities.CleanUp(clone5, 4)
				TimescaleUtilities.CleanUp(clone2, 4)
			end)

			v6 = clone2.Skull.Position

			TimescaleUtilities.Wait(random:NextNumber(0.5, 1))
		end
	end
end

local function rockFloat()
	local v3 = {}
	local v4 = {}
	local v5 = {}

	RunService:BindToRenderStep("ROCKS", Enum.RenderPriority.Camera.Value + 1, function(p)
		local tagged = CollectionService:GetTagged("FLOATING_ROCK")

		for _, v6 in tagged do
			if not v3[v6] then
				v3[v6] = 0
				v5[v6] = Random.new():NextNumber(0.8, 1.5) * 3.8
				v4[v6] = Random.new():NextUnitVector()
			end

			v3[v6] += p * v5[v6]

			v6.CFrame *= CFrame.Angles(0, p * v5[v6] / 2, 0)
			v6.Position += v4[v6] * p * v5[v6] * 3.8
		end
	end)
end

local function screenEffects()
	task.spawn(function()
		local SCREEN_EFFECT = workspace:WaitForChild("SCREEN_EFFECT")

		v:Mark(RunService.Heartbeat:Connect(function(_)
			local SCREEN_EFFECT2 = workspace:FindFirstChild("SCREEN_EFFECT")

			if SCREEN_EFFECT2 then
				SCREEN_EFFECT2.CFrame = workspace.CurrentCamera.CFrame * CFrame.new(0, 0, -3)
			end
		end))

		task.delay(6, function()
			for _, emitter in SCREEN_EFFECT:GetChildren() do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = true
				end
			end

			Shaker:Shake({ 0.6, 20, 5, 7, 4 }, 12, 12)

			TweenService:Create(
				SCREEN_EFFECT.Lightning,
				TweenInfo.new(8, Enum.EasingStyle.Exponential, Enum.EasingDirection.In),
				{ Rate = 12 }
			):Play()

			task.delay(3, function()
				TweenService:Create(
					SCREEN_EFFECT.Lines,
					TweenInfo.new(8, Enum.EasingStyle.Exponential, Enum.EasingDirection.In),
					{ Rate = 300 }
				):Play()

				TweenService:Create(Lighting, TweenInfo.new(8, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
					ExposureCompensation = 2
				}):Play()

				TweenService:Create(
					workspace.CurrentCamera,
					TweenInfo.new(12, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
					{ FieldOfView = 90 }
				):Play()
			end)
		end)
	end)
end

local function zoomOutEffect(duration)
	local function fn(...)
		local TweenService2 = game:GetService("TweenService")
		TweenService2:Create(...):Play()
	end

	local camera = game.Workspace.Camera
	local numberValue = Instance.new("NumberValue")
	local numberValue2 = Instance.new("NumberValue")
	local numberValue3 = Instance.new("NumberValue")

	local numberValue4 = Instance.new("NumberValue")
	local numberValue5 = Instance.new("NumberValue")
	local numberValue6 = Instance.new("NumberValue")

	local numberValue7 = Instance.new("NumberValue")
	local numberValue8 = Instance.new("NumberValue")
	local numberValue9 = Instance.new("NumberValue")

	numberValue.Value = 1
	numberValue5.Value = 1
	numberValue9.Value = 1

	RunService.RenderStepped:Connect(function()
		camera.CFrame *= CFrame.new(
			0,
			0,
			0,
			numberValue.Value,
			numberValue2.Value,
			numberValue3.Value,
			numberValue4.Value,
			numberValue5.Value,
			numberValue6.Value,
			numberValue7.Value,
			numberValue8.Value,
			numberValue9.Value
		)
	end)

	fn(workspace.CurrentCamera, TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
		FieldOfView = 120
	})

	fn(numberValue2, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
		Value = 0.1
	})

	fn(numberValue, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
		Value = 0
	})

	fn(numberValue5, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
		Value = 0.4
	})
end

local function floatEffect()
	for _, v3 in CollectionService:GetTagged("LOCAL_PORTAL") do
		v3.CanTouch = false
	end

	task.delay(0.02, function()
		TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.01), { FieldOfView = 120 }):Play()

		task.delay(0.01, function()
			TweenService:Create(
				workspace.CurrentCamera,
				TweenInfo.new(12, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out),
				{ FieldOfView = 62 }
			):Play()
		end)
	end)

	toggleColissions(false)

	local random = Random.new()
	local size = workspace.Teleport.PrimaryPart.Size
	local v3 = workspace.Teleport.PrimaryPart.Position + Vector3.new(
		random:NextNumber(-size.X / 2, size.X / 2),
		5,
		random:NextNumber(-size.Z / 2, size.Z / 2)
	)

	task.spawn(function()
		LocalPlayer.Character.PrimaryPart.CFrame = CFrame.new(v3, workspace.Teleport.Center.Position)
	end)

	local attachment = Instance.new("Attachment")
	attachment.Parent = LocalPlayer.Character.PrimaryPart

	local v4 = (LocalPlayer.Character.PrimaryPart.Position - workspace.Teleport.Center.Position).Unit * Vector3.new(1, 0, 1) * 20

	local v5 = (workspace.Teleport.Center.Position - LocalPlayer.Character.PrimaryPart.Position).Unit * 50

	local numberValue = Instance.new("NumberValue")

	local numberValue2 = Instance.new("NumberValue")
	numberValue2.Value = 100

	TweenService:Create(numberValue2, TweenInfo.new(8, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		Value = 1
	}):Play()

	task.delay(15.7, function()
		local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
		colorCorrectionEffect.Enabled = true
		colorCorrectionEffect:AddTag("DONT_TOUCH")
		colorCorrectionEffect.Parent = Lighting

		TweenService:Create(
			colorCorrectionEffect,
			TweenInfo.new(3, Enum.EasingStyle.Exponential, Enum.EasingDirection.In),
			{
				Brightness = 26,
				Contrast = 111,
				Saturation = -0.98,
				TintColor = Color3.fromRGB(255, 61, 106)
			}
		):Play()
	end)

	task.delay(13, function()
		TweenService:Create(numberValue, TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
			Value = 1
		}):Play()

		TweenService:Create(Lighting, TweenInfo.new(7, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
			ExposureCompensation = 6
		}):Play()
		task.delay(2.8, function()
			zoomOutEffect(4)
			task.wait(4)
			flag = false
			LocalPlayer.Character.PrimaryPart.Anchored = true

			workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
			workspace.CurrentCamera.CFrame = CFrame.new(0, 50000, 0)

			task.wait(5)

			GameState.Replicator:Set("TextGlitchEffectEvent", "EVENT_START")
		end)
	end)

	v:Mark(RunService.Stepped:Connect(function(_, dt)
		Lighting.Sky.SkyboxOrientation += Vector3.new(0, dt * numberValue2.Value, 0)

		v4 = v4:Lerp(Vector3.new(0, 0, 0), dt / 5)

		LocalPlayer.Character.PrimaryPart.AssemblyLinearVelocity = v4 + v5 * numberValue.Value + Vector3.new(0, 2, 0)

		toggleColissions(false)
	end))

	task.delay(4, function()
		TweenService:Create(numberValue2, TweenInfo.new(24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Value = 50
		}):Play()
	end)
end

local function runEffects()
	flag = true

	for _, screenGui in LocalPlayer.PlayerGui:GetChildren() do
		if not screenGui:IsA("ScreenGui") then
			continue
		end

		if
			string.find(string.lower(screenGui.Name), "glitcheffect")
			or string.find(string.lower(screenGui.Name), "loading")
		then
			continue
		end

		local enabled = screenGui.Enabled
		screenGui.Enabled = false
		v:Mark(function()
			screenGui.Enabled = enabled
		end)
	end

	MusicController.Disabled = true
	MusicController.Global:Stop()

	local track = LocalPlayer.Character.Humanoid:LoadAnimation(animation)
	local track2 = LocalPlayer.Character.Humanoid:LoadAnimation(animation2)

	local ControlModule = require(LocalPlayer.PlayerScripts.PlayerModule.ControlModule)

	EasySound.Play({ id = 111012858411668, volume = 0.7, parent = SoundService })

	GameState.Replicator:Set("GlitchEffect", true)

	task.spawn(function()
		TowerPetsController.SetEnabled(false)
	end)

	if LightingController.GetCurrentProfile() ~= "NilZone" then
		task.delay(3, function()
			GameState.Replicator:Set("GlitchEffect", false)
		end)

		TweenService:Create(
			workspace.CurrentCamera,
			TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.In),
			{ FieldOfView = 110 }
		):Play()

		TweenService:Create(Lighting, TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.In), {
			ExposureCompensation = 10
		}):Play()

		task.wait(4)
		LightingController.ApplyProfile("NilZone")

		floatEffect()

		TweenService:Create(
			workspace.CurrentCamera,
			TweenInfo.new(4.23, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
			{ FieldOfView = 70 }
		):Play()

		TweenService:Create(Lighting, TweenInfo.new(3.23, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
			ExposureCompensation = 0
		}):Play()
	end

	ControlModule:Disable()

	track:Play(0)
	track.Stopped:Connect(function()
		track2:Play()
	end)

	local colorCorrection = Instance.new("ColorCorrectionEffect")
	colorCorrection:AddTag("DONT_TOUCH")
	colorCorrection.Name = "ColorCorrection"
	colorCorrection.Parent = Lighting

	TweenService:Create(
		colorCorrection,
		TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, 0),
		{ Saturation = 0.6 }
	):Play()

	TweenService:Create(Lighting, TweenInfo.new(13, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
		ClockTime = 18.5
	}):Play()

	Shaker:Shake({ 0.6, 30, 0, 4, 4 }, 3, 3)

	rockFloat()
	task.spawn(function()
		local SCREEN_EFFECT = workspace:WaitForChild("SCREEN_EFFECT")

		v:Mark(RunService.Heartbeat:Connect(function(_)
			local SCREEN_EFFECT2 = workspace:FindFirstChild("SCREEN_EFFECT")

			if SCREEN_EFFECT2 then
				SCREEN_EFFECT2.CFrame = workspace.CurrentCamera.CFrame * CFrame.new(0, 0, -3)
			end
		end))

		task.delay(6, function()
			for _, emitter in SCREEN_EFFECT:GetChildren() do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = true
				end
			end

			Shaker:Shake({ 0.6, 20, 5, 7, 4 }, 12, 12)

			TweenService:Create(
				SCREEN_EFFECT.Lightning,
				TweenInfo.new(8, Enum.EasingStyle.Exponential, Enum.EasingDirection.In),
				{ Rate = 12 }
			):Play()

			task.delay(3, function()
				TweenService:Create(
					SCREEN_EFFECT.Lines,
					TweenInfo.new(8, Enum.EasingStyle.Exponential, Enum.EasingDirection.In),
					{ Rate = 300 }
				):Play()

				TweenService:Create(Lighting, TweenInfo.new(8, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
					ExposureCompensation = 2
				}):Play()

				TweenService:Create(
					workspace.CurrentCamera,
					TweenInfo.new(12, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
					{ FieldOfView = 90 }
				):Play()
			end)
		end)
	end)

	task.delay(2, function()
		projectiles()
	end)
end

local function init()
	local function update(flag2: boolean) -- 2 equivalent calls inferred from this helper
		if flag2 then
			runEffects()
		else
			v:Sweep()
		end
	end

	workspace:GetAttributeChangedSignal("HalloweenEventEffects2025"):Connect(function()
		update(workspace:GetAttribute("HalloweenEventEffects2025") == true) -- inferred equivalent call
	end)
	update(workspace:GetAttribute("HalloweenEventEffects2025") == true) -- inferred equivalent call
end

task.spawn(init)

local channel = NewNetwork.Channel("LiveEvent")
return {
	TextFinished = function()
		channel:fireServer("OnTextComplete")
	end
}