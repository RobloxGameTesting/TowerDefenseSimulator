game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local BSplineCamera = require(ReplicatedStorage.Client.Modules.BSplineCamera)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
require(ReplicatedStorage.Shared.Modules.EasySound)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Client.Controllers.Shared.LightingController)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local MusicController = require(ReplicatedStorage.Client.Controllers.Shared.MusicController)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local TowerPetsController = require(script.Parent.TowerPetsController)
local eventDoor = require(script.eventDoor)

local v = Maid.new()

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local create = Create("Sound", {
	SoundId = "rbxassetid://138118576381998",
	Volume = 0.7,
	Parent = SoundService
})

local tweenInfo = TweenInfo.new(6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local v2 = false
local v3 = false

local channel = NewNetwork.Channel("LiveEvent")
local LiveEventEffectsController = {}

function LiveEventEffectsController.OnSequenceComplete()
	channel:fireServer("OnSequenceComplete", v3)
end

local function setDoorOpen(flag: boolean) -- 2 equivalent calls inferred from this helper
	if v2 == flag then
		return
	end

	v2 = flag

	if flag then
		eventDoor.play()
	else
		eventDoor.close()
	end
end

local v4 = Maid.new()
local v5 = nil
local v6 = nil
local v7 = nil
local v8 = nil
local v9 = nil
local fn = nil

local function cancelCharacterTweens() -- 4 equivalent calls inferred from this helper
	if fn then
		fn()
		fn = nil
	end

	if v8 then
		v8:Cancel()
		v8:Destroy()
		v8 = nil
	end

	if v9 then
		v9:Cancel()
		v9:Destroy()
		v9 = nil
	end
end

local function releaseCharacter() -- 3 equivalent calls inferred from this helper
	cancelCharacterTweens() -- inferred equivalent call
	v4:Sweep()
	v5 = nil
	v6 = nil
	v7 = nil
end

local function setCharacterPosition(p, tweenInfo2): boolean
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if
		not humanoidRootPart
		or not humanoidRootPart:IsA("BasePart")
		or humanoidRootPart.Anchored
		or not humanoid
		or humanoid.Health <= 0
	then
		return false
	end

	if v5 ~= humanoidRootPart then
		releaseCharacter() -- inferred equivalent call
		v5 = humanoidRootPart
		local autoRotate = humanoid.AutoRotate
		local platformStand = humanoid.PlatformStand
		humanoid.AutoRotate = false
		humanoid.PlatformStand = true

		local liveEventCharacterAlignment = Instance.new("Attachment")
		liveEventCharacterAlignment.Name = "LiveEventCharacterAlignment"
		liveEventCharacterAlignment.Parent = humanoidRootPart

		local alignPosition = Instance.new("AlignPosition")
		alignPosition.Mode = Enum.PositionAlignmentMode.OneAttachment
		alignPosition.Attachment0 = liveEventCharacterAlignment
		alignPosition.ApplyAtCenterOfMass = true
		alignPosition.MaxForce = 1e999
		alignPosition.MaxVelocity = 1e999
		alignPosition.Responsiveness = 200
		alignPosition.Position = humanoidRootPart.Position
		alignPosition.Parent = humanoidRootPart
		v6 = alignPosition

		local alignOrientation = Instance.new("AlignOrientation")
		alignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
		alignOrientation.Attachment0 = liveEventCharacterAlignment
		alignOrientation.MaxTorque = 1e999
		alignOrientation.MaxAngularVelocity = 1e999
		alignOrientation.Responsiveness = 200
		alignOrientation.CFrame = humanoidRootPart.CFrame.Rotation
		alignOrientation.Parent = humanoidRootPart
		v7 = alignOrientation

		v4:Mark(alignPosition)
		v4:Mark(alignOrientation)
		v4:Mark(liveEventCharacterAlignment)
		v4:Mark(humanoid.Died:Connect(releaseCharacter))
		v4:Mark(humanoidRootPart.Destroying:Connect(releaseCharacter))
		v4:Mark(function()
			if humanoidRootPart.Parent then
				humanoidRootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
				humanoidRootPart.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
			end

			if humanoid.Parent then
				humanoid.AutoRotate = autoRotate
				humanoid.PlatformStand = platformStand
			end
		end)
	end

	cancelCharacterTweens() -- inferred equivalent call
	local v10 = tweenInfo2 or TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	local v11 = v6
	local v12 = v7
	local position = if typeof(p) == "CFrame" then p.Position else p
	local tween = TweenService:Create(v11, v10, { Position = position })
	v8 = tween
	tween:Play()

	if typeof(p) == "CFrame" then
		local tween2 = TweenService:Create(v12, v10, { CFrame = p.Rotation })
		v9 = tween2
		tween2:Play()
	end

	return true
end

local function pullCharacterIntoDoor(p: number): boolean
	local lobby = workspace:FindFirstChild("Lobby")
	local doorEntrence = lobby and lobby:FindFirstChild("DoorEntrence")
	local doorEnding = lobby and lobby:FindFirstChild("DoorEnding")
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

	if not (humanoidRootPart and humanoidRootPart:IsA("BasePart") and doorEntrence and doorEntrence:IsA("BasePart") and doorEnding and doorEnding:IsA("BasePart")) then
		warn("Character pull requires HumanoidRootPart, Lobby.DoorEntrence and Lobby.DoorEnding")
		return false
	end

	local cframe = humanoidRootPart.CFrame
	local position = doorEntrence.Position
	local cframe2 = doorEnding.CFrame
	local v10 = cframe2.Position - position

	if v10.Magnitude < 0.01 or p <= 0 or not setCharacterPosition(cframe, TweenInfo.new(0)) then
		return false
	end

	cancelCharacterTweens() -- inferred equivalent call
	local v11 = v6
	local v12 = v7
	local unit = v10.Unit
	local v13 = math.abs((unit:Dot(Vector3.new(0, 1, 0)))) > 0.95 and Vector3.new(1, 0, 0) or Vector3.new(0, 1, 0)

	local cframe3 = CFrame.lookAt(position, cframe2.Position, v13)
	local magnitude = (position - cframe.Position).Magnitude
	local v14 = math.min(magnitude, v10.Magnitude) * 0.3
	local v15 = cframe.Position + cframe3.RightVector * math.min(magnitude * 0.3, 12) + Vector3.new(0, 1, 0) * math.min(magnitude * 0.2, 8)
	local v16 = math.min(v10.Magnitude * 0.15, 4)

	local function bezier(position2: Vector3, vector3: Vector3, vector3_2: Vector3, position3: Vector3, p2: number) -- 2 equivalent calls inferred from this helper
		local v17 = 1 - p2
		return position2 * v17 ^ 3 + vector3 * (v17 ^ 2 * 3 * p2) + vector3_2 * (v17 * 3 * p2 ^ 2) + position3 * p2 ^ 3
	end

	local canCollidesByPart = {}

	for _, part in character:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		canCollidesByPart[part] = part.CanCollide
		part.CanCollide = false
	end

	local preSimulationConnection = nil
	fn = function()
		if preSimulationConnection then
			preSimulationConnection:Disconnect()
		end

		for k, canCollide in canCollidesByPart do
			if k.Parent then
				k.CanCollide = canCollide
			end
		end
	end

	local total = 0
	preSimulationConnection = RunService.PreSimulation:Connect(function(dt)
		if humanoidRootPart.Parent == LocalPlayer.Character and v5 == humanoidRootPart then
			total += dt
			local v17 = math.clamp(total / p, 0, 1)

			local value = TweenService:GetValue(v17, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			local position2

			if value < 0.5 then
				position2 = bezier(cframe.Position, v15, position - unit * v14, position, value * 2) -- inferred equivalent call
			else
				local v18 = (value - 0.5) * 2

				local v19 = bezier( -- inferred equivalent call
					position,
					position + unit * v14,
					cframe2.Position - unit * v14,
					cframe2.Position,
					v18
				)

				local v20 = v16 * math.sin(3.141592653589793 * v18) ^ 2
				local v21 = v18 * 3.141592653589793 * 4
				position2 = v19 + (cframe3.RightVector * math.cos(v21) + cframe3.UpVector * math.sin(v21)) * v20
			end

			local v18 = value * value * (3 - 2 * value)

			local cframe4 = CFrame.Angles(
				math.sin(value * 3.141592653589793 * 2) * 0.3,
				0,
				value * 3.141592653589793 * 6
			)
			v11.Position = position2
			v12.CFrame = cframe.Rotation:Lerp(cframe2.Rotation, v18) * cframe4

			if v17 >= 1 then
				v11.Position = cframe2.Position
				v12.CFrame = cframe2.Rotation

				if preSimulationConnection then
					preSimulationConnection:Disconnect()
				end
			end
		else
			cancelCharacterTweens() -- inferred equivalent call
		end
	end)
	return true
end

local animation = Instance.new("Animation")
animation.AnimationId = "rbxassetid://15633504956"

local animation2 = Instance.new("Animation")
animation2.AnimationId = "rbxassetid://15633509599"

local numberValue = Instance.new("NumberValue")
numberValue.Value = 1

local liveEventDepthOfField = Instance.new("DepthOfFieldEffect")
liveEventDepthOfField.Name = "LiveEventDepthOfField"
liveEventDepthOfField.Enabled = true
liveEventDepthOfField.FarIntensity = 0
liveEventDepthOfField.FocusDistance = 12
liveEventDepthOfField.InFocusRadius = 0
liveEventDepthOfField.NearIntensity = 0

local function tween(...)
	local tween2 = TweenService:Create(...)
	tween2:Play()
	tween2.Completed:Once(function()
		tween2:Destroy()
	end)
end

local function setSpeedMult(p, tweenInfo2) -- 4 equivalent calls inferred from this helper
	tween(numberValue, tweenInfo2, { Value = p })
end

local function zoomOutEffect(duration)
	local function fn2(...)
		local TweenService2 = game:GetService("TweenService")
		TweenService2:Create(...):Play()
	end

	local camera = game.Workspace.Camera
	local numberValue2 = Instance.new("NumberValue")
	local numberValue3 = Instance.new("NumberValue")
	local numberValue4 = Instance.new("NumberValue")

	local numberValue5 = Instance.new("NumberValue")
	local numberValue6 = Instance.new("NumberValue")
	local numberValue7 = Instance.new("NumberValue")

	local numberValue8 = Instance.new("NumberValue")
	local numberValue9 = Instance.new("NumberValue")
	local numberValue10 = Instance.new("NumberValue")

	numberValue2.Value = 1
	numberValue6.Value = 1
	numberValue10.Value = 1

	RunService.RenderStepped:Connect(function()
		camera.CFrame *= CFrame.new(
			0,
			0,
			0,
			numberValue2.Value,
			numberValue3.Value,
			numberValue4.Value,
			numberValue5.Value,
			numberValue6.Value,
			numberValue7.Value,
			numberValue8.Value,
			numberValue9.Value,
			numberValue10.Value
		)
	end)

	fn2(workspace.CurrentCamera, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
		FieldOfView = 120
	})

	fn2(numberValue3, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
		Value = 0.1
	})

	fn2(numberValue2, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
		Value = 0
	})

	fn2(numberValue6, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
		Value = 0.4
	})
end

local function createPathFlash(_: boolean?)
	local liveEventWhiteFlash = Instance.new("ScreenGui")
	liveEventWhiteFlash.Name = "LiveEventWhiteFlash"
	liveEventWhiteFlash.IgnoreGuiInset = true
	liveEventWhiteFlash.ScreenInsets = Enum.ScreenInsets.None
	liveEventWhiteFlash.DisplayOrder = 999999
	liveEventWhiteFlash.ResetOnSpawn = false

	local frame = Instance.new("Frame")
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Size = UDim2.fromScale(1, 1)
	frame.Parent = liveEventWhiteFlash
	liveEventWhiteFlash.Parent = LocalPlayer.PlayerGui

	local liveEventFlashColorCorrection = Instance.new("ColorCorrectionEffect")
	liveEventFlashColorCorrection.Name = "LiveEventFlashColorCorrection"
	liveEventFlashColorCorrection.Parent = Lighting
	local tween2 = TweenService:Create(
		frame,
		TweenInfo.new(0.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		{ BackgroundColor3 = Color3.new(0, 0, 0) }
	)

	local flag = false
	local v10 = false
	local function cleanup()
		if flag then
			return
		end

		flag = true
		tween2:Cancel()
		tween2:Destroy()
		liveEventFlashColorCorrection:Destroy()
		liveEventWhiteFlash:Destroy()

		GameState.Replicator:Set("TextGlitchEffectEvent", false)
	end
	v:Mark(cleanup)

	return function(value: number)
		if flag or v10 then
			return
		end

		local brightness = TweenService:GetValue(
			math.clamp(value, 0, 1),
			Enum.EasingStyle.Sine,
			Enum.EasingDirection.InOut
		)

		liveEventFlashColorCorrection.Brightness = brightness
		frame.BackgroundTransparency = 1 - brightness

		if value >= 1 then
			v10 = true

			liveEventFlashColorCorrection.Brightness = 0
			tween2:Play()

			task.delay(1, function()
				if not flag then
					GameState.Replicator:Set("TextGlitchEffectEvent", "EVENT_START")
				end
			end)
		end
	end
end

local function cameraSpline(humanoidRootPart, flag: boolean?)
	local y = humanoidRootPart.Position.Y

	local eventCameraRig = ReplicatedStorage.EventCameraRig
	eventCameraRig:PivotTo(humanoidRootPart.CFrame)

	local cframes = {}
	local v10 = {}
	local flag2 = true
	local y2 = nil

	for i = 1, #eventCameraRig.Camera:GetChildren() do
		local child = eventCameraRig.Camera:FindFirstChild((tostring(i)))

		if not child then
			continue
		end

		table.insert(cframes, child.CFrame)
		table.insert(v10, CFrame.new(0, 1, 0))
	end

	local camera = workspace.Lobby.EventDoor.Camera

	for i = 1, #camera:GetChildren() do
		local part = camera:FindFirstChild((tostring(i)))

		if not (part and part:IsA("BasePart")) then
			continue
		end

		table.insert(cframes, part.CFrame)
		table.insert(v10, CFrame.identity)
	end

	local v11 = BSplineCamera.new(cframes, "ControlPoints")

	local v12 = BSplineCamera.new(v10, "ControlPoints")

	local total = 0

	local v13 = nil

	setSpeedMult(2.8, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)) -- inferred equivalent call

	task.delay(1, function()
		if flag2 then
			setDoorOpen(true) -- inferred equivalent call
		end
	end)

	task.delay(0.25, function()
		setSpeedMult(0.5, TweenInfo.new(2, Enum.EasingStyle.Linear)) -- inferred equivalent call
		task.wait(2)

		setSpeedMult(1.25, TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)) -- inferred equivalent call

		task.wait(1.5)

		warn("doing this")

		if not flag2 then
			return
		end

		if pullCharacterIntoDoor(3.7) then
			y2 = humanoidRootPart.Position.Y
		end

		local eventSuckEffect = workspace.Lobby:FindFirstChild("EventSuckEffect")

		if eventSuckEffect then
			for _, emitter in eventSuckEffect:GetDescendants() do
				if not emitter:IsA("ParticleEmitter") then
					continue
				end

				local enabled = emitter.Enabled
				local rate = emitter.Rate
				emitter.Rate = 0
				emitter.Enabled = true
				local tween2 = TweenService:Create(
					emitter,
					TweenInfo.new(4, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
					{ Rate = 90 }
				)

				v:Mark(function()
					tween2:Cancel()
					tween2:Destroy()

					if emitter.Parent then
						emitter.Enabled = enabled
						emitter.Rate = rate
					end
				end)
				tween2:Play()
			end
		end

		Shaker:Shake({ 6, 12, 5, 4, 4 }, 10, 15)

		tween(liveEventDepthOfField, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
			FarIntensity = 0
		})

		tween(workspace.CurrentCamera, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
			FieldOfView = 48
		})

		task.wait(2)

		if not flag2 then
			return
		end

		setSpeedMult(100, TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.In)) -- inferred equivalent call
		zoomOutEffect(1.7)
	end)

	RunService:BindToRenderStep("LiveEventCameraSpline", Enum.RenderPriority.Camera.Value + 1, function(p)
		if not humanoidRootPart.Parent or humanoidRootPart.Parent ~= LocalPlayer.Character then
			return
		end

		total += p * numberValue.Value

		local v14 = math.clamp(total / 15, 0, 1)
		local uniformParameter = v11:GetUniformParameter(v14)
		local solveCFrame = v11:SolveCFrame(uniformParameter)
		local y3 = v12:SolvePosition(uniformParameter).Y
		local vector3 = Vector3.new(0, ((y2 or humanoidRootPart.Position.Y) - y) * y3, 0)

		workspace.CurrentCamera.CFrame = solveCFrame + vector3

		if v14 >= 0.55 then
			local v15 = v13 or createPathFlash(flag)
			v13 = v15
			v15((v14 - 0.55) / 0.44999999999999996)
		end
	end)

	return function()
		flag2 = false
		RunService:UnbindFromRenderStep("LiveEventCameraSpline")
	end
end

local function runEffects(flag: boolean?)
	v3 = flag == false
	local track = LocalPlayer.Character.Humanoid:LoadAnimation(animation)
	local track2 = LocalPlayer.Character.Humanoid:LoadAnimation(animation2)

	while track.Length <= 0 do
		task.wait()
	end

	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

	if not (humanoidRootPart and humanoidRootPart:IsA("BasePart")) then
		return
	end

	numberValue.Value = 1
	liveEventDepthOfField.FarIntensity = 0
	liveEventDepthOfField.Parent = Lighting

	local tween2 = TweenService:Create(
		liveEventDepthOfField,
		TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
		{ FarIntensity = 1 }
	)

	v:Mark(function()
		tween2:Cancel()
		tween2:Destroy()
		liveEventDepthOfField.Parent = nil
	end)
	tween2:Play()

	for _, screenGui in LocalPlayer.PlayerGui:GetChildren() do
		if not screenGui:IsA("ScreenGui") then
			continue
		end

		if
			screenGui:GetAttribute("LiveEventControl")
			or string.find(string.lower(screenGui.Name), "glitcheffect")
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

	create:Play()

	local ControlModule = require(LocalPlayer.PlayerScripts.PlayerModule.ControlModule)

	GameState.Replicator:Set("GlitchEffect", true)
	task.delay(1, function()
		GameState.Replicator:Set("GlitchEffect", false)
	end)

	task.spawn(function()
		TowerPetsController.SetEnabled(false)
	end)

	ControlModule:Disable()

	v:Mark(cameraSpline(humanoidRootPart, flag))
	setCharacterPosition(humanoidRootPart.CFrame + Vector3.new(0, 15, 0), tweenInfo)

	track:Play(0)
	track.Stopped:Connect(function()
		track2:Play()
	end)

	Shaker:Shake({ 6, 15, 0, 7, 4 }, 0.1, 6)
end

function LiveEventEffectsController.PlaySequence()
	local v10 = v2
	local thread = task.spawn(runEffects, false)
	return function()
		if coroutine.status(thread) ~= "dead" then
			task.cancel(thread)
		end

		releaseCharacter() -- inferred equivalent call
		v:Sweep()
		setDoorOpen(v10) -- inferred equivalent call
		local ControlModule = require(LocalPlayer.PlayerScripts.PlayerModule.ControlModule)
		ControlModule:Enable()
	end
end

local function init()
	local function updatePortal()
		local eventDoorOpen = workspace:GetAttribute("EventDoorOpen") == true

		if eventDoorOpen then
			local lobby = workspace:FindFirstChild("Lobby")
			local eventDoor2 = lobby and lobby:FindFirstChild("EventDoor")

			if eventDoor2 and eventDoor2:IsA("Model") then
				pcall(function()
					LocalPlayer:RequestStreamAroundAsync(eventDoor2:GetPivot().Position)
				end)
			end

			if workspace:GetAttribute("EventDoorOpen") ~= true then
				return
			end
		end

		if v2 == eventDoorOpen then
			return
		end

		v2 = eventDoorOpen

		if eventDoorOpen then
			eventDoor.play()
		else
			eventDoor.close()
		end
	end
	workspace:GetAttributeChangedSignal("EventDoorOpen"):Connect(updatePortal)

	task.spawn(updatePortal)

	local function update(flag: boolean) -- 1 equivalent call inferred from this helper
		if flag then
			runEffects()
			return
		end

		if fn then
			fn()
			fn = nil
		end

		if v8 then
			v8:Cancel()
			v8:Destroy()
			v8 = nil
		end

		if v9 then
			v9:Cancel()
			v9:Destroy()
			v9 = nil
		end

		v4:Sweep()
		v5 = nil
		v6 = nil
		v7 = nil

		v:Sweep()
	end

	LocalPlayer.CharacterRemoving:Connect(releaseCharacter)
	workspace:GetAttributeChangedSignal("AdminAbuseEffects"):Connect(function()
		if workspace:GetAttribute("AdminAbuseEffects") == true then
			runEffects()
			return
		end

		update(false) -- inferred equivalent call
	end)

	if workspace:GetAttribute("AdminAbuseEffects") == true then
		runEffects()
		return
	end

	releaseCharacter() -- inferred equivalent call
	v:Sweep()
end

task.spawn(init)

LiveEventEffectsController.SetCharacterPosition = setCharacterPosition
LiveEventEffectsController.ReleaseCharacter = releaseCharacter

return LiveEventEffectsController