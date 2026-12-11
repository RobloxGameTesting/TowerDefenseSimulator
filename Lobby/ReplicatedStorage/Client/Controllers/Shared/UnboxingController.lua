local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

local AudioPreloader = require(ReplicatedStorage.Shared.Modules.AudioPreloader)
local RichText = require(ReplicatedStorage.Shared.UI.Components.RichText)
local LegacyInterface = ReplicatedStorage.Client.Interfaces.LegacyInterface
local InstanceButton = require(LegacyInterface.Components.InstanceButton)
local ItemController = require(LegacyInterface.Controllers.ItemController)
local TowerDisplayName = require(ReplicatedStorage.Shared.Modules.TowerDisplayName)
local ViewController = require(LegacyInterface.Controllers.ViewController)

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)

local PlayerCharacterReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerCharacterReplicator)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local EmitterUtil = require(ReplicatedStorage.Shared.Modules.EmitterUtil)
local EmoteReplicator = require(ReplicatedStorage.Client.Modules.Replicators.EmoteReplicator)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local ItemPresentations = require(ReplicatedStorage.Shared.UI.ItemPresentations)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)
local channel = Network.Channel("Streaming")

local v = {}
local bindableEvent = Instance.new("BindableEvent")

local mouse = Players.LocalPlayer:GetMouse()
local Effect = ReplicatedStorage.Assets.Effects.Misc.Unboxing.Effect
local random = Random.new()

local depthOfFieldEffect = Lighting:FindFirstChildOfClass("DepthOfFieldEffect")
	or Create("DepthOfFieldEffect", { Parent = Lighting })

local v2 = {}
setmetatable(v2, { __mode = "k" })

local v3 = {}
local UnboxingController = {}

AudioPreloader:queue({ 15670476628, 15670473959, 15670474777, 15670475749 })

local function emitParticles(folder)
	for _, emitter in folder:GetDescendants() do
		if emitter:IsA("ParticleEmitter") then
			emitter:Emit(emitter:GetAttribute("EmitCount") or 1)
		end
	end
end

local function colorParticles(folder, exclusivityColor: Color3)
	for _, emitter in folder:GetDescendants() do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		local v4

		if emitter.Name == "Sparkles" then
			v4 = Color3.new(1, 0.890196, 0.258824)
		else
			v4 = exclusivityColor
		end

		emitter.Color = ColorSequence.new(emitter.Color.Keypoints[1].Value:Lerp(v4, 0.8))
	end
end

local function createParticles(p: number)
	local particles = Create("Part", {
		Name = "FX",
		Size = Vector3.new(1, 1, 1),
		Transparency = 1,
		CanCollide = false,
		CanTouch = false,
		CanQuery = false,
		Anchored = true,
		[0] = Create("PointLight", { Brightness = 2, Range = 8 }),
		[1] = Create("Attachment", {
			Name = "Front",
			CFrame = CFrame.new(0, 0, 0.1),
			WorldAxis = Vector3.new(0.906, -0.0266, 0.424),
			WorldSecondaryAxis = Vector3.new(0.0606, 0.996, -0.067)
		}),
		[2] = Create("Attachment", {
			Name = "Behind",
			CFrame = CFrame.new(0, 0, 0),
			WorldAxis = Vector3.new(0.906, -0.0266, 0.424),
			WorldSecondaryAxis = Vector3.new(0.0606, 0.996, -0.067),
			Create("ParticleEmitter", {
				Name = "Glow",
				Lifetime = NumberRange.new(0.5),
				LightEmission = 1,
				LockedToPart = true,
				Enabled = false,
				Rate = 5,
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.64), NumberSequenceKeypoint.new(1, 1.64) }),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://867619398",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0.75),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = -1
			}),
			(Create("ParticleEmitter", {
				Name = "Rays",
				Lifetime = NumberRange.new(1),
				LightEmission = 1,
				LockedToPart = true,
				Enabled = false,
				Rate = 8,
				RotSpeed = NumberRange.new(-25, 25),
				Rotation = NumberRange.new(-180, 180),
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.64), NumberSequenceKeypoint.new(1, 1.64) }),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://1084999891",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0.75),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = -1
			}))
		})
	})

	local clone = Effect.ItemObtain:Clone()
	local clone2 = Effect.CrateHit:Clone()

	clone.Parent = particles.Front
	clone2.Parent = particles.Front

	if not p then
		return particles
	end

	EmitterUtil:scaleEmitter(particles.Behind.Glow, p, false)
	EmitterUtil:scaleEmitter(particles.Behind.Rays, p, false)

	for _, emitter in clone2:GetChildren() do
		if emitter:IsA("ParticleEmitter") then
			EmitterUtil:scaleEmitter(emitter, p * 0.5, false)
		end
	end

	for _, emitter in clone:GetChildren() do
		if emitter:IsA("ParticleEmitter") then
			EmitterUtil:scaleEmitter(emitter, p * 0.5, false)
		end
	end

	return particles
end

local function createDisplay(data, clicked)
	local display = Create("BillboardGui", {
		Size = UDim2.fromScale(2, 0.33),
		StudsOffset = Vector3.new(0, -0.85, 0),
		AlwaysOnTop = true,
		Active = true,
		(Create("Frame", {
			Name = "Info",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, -60),
			Create("TextLabel", {
				Name = "ItemName",
				FontFace = Font.new(
					"rbxasset://fonts/families/SourceSansPro.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Text = data.title and data.title:upper() or "",
				TextColor3 = data.titleColor or Color3.new(1, 1, 1),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.fromScale(1, 0.5),
				ZIndex = 10,
				(Create("UIStroke", {
					Name = "UIStroke",
					LineJoinMode = Enum.LineJoinMode.Miter,
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					Thickness = 0.1,
					Transparency = 0
				}))
			}),
			(Create("TextLabel", {
				Name = "ItemRarity",
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Text = data.subTitle or "",
				TextColor3 = data.subTitleColor or Color3.new(1, 1, 1),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 0.4),
				ZIndex = 10,
				(Create("UIStroke", {
					Name = "UIStroke",
					LineJoinMode = Enum.LineJoinMode.Miter,
					Transparency = 0,
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					Thickness = 0.1
				}))
			}))
		}))
	})

	if clicked then
		local claimed = InstanceButton({
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 1, -45),
			Size = UDim2.fromOffset(130, 45),
			Color = data.claimText and data.claimText:lower() == "next" and Color3.fromRGB(10, 220, 80) or Color3.fromRGB(255, 226, 0),
			Text = data.claimText and data.claimText:upper() or "CLAIM",
			Clicked = clicked
		})

		claimed.Name = "Claimed"
		claimed.Parent = display
	end

	return display
end

local function tween(instance, tweenInfo, goal, flag: boolean?) -- 2 equivalent calls inferred from this helper
	local tween2 = TweenService:Create(instance, tweenInfo, goal)
	tween2:Play()

	if flag == true then
		tween2.Completed:Wait()
	end

	return tween2
end

local function customTween(tweenInfo, fn, flag: boolean?)
	local create = Create("NumberValue", { Value = 0 })

	create:GetPropertyChangedSignal("Value"):Connect(function()
		fn(create.Value)
	end)
	local tween2 = TweenService:Create(create, tweenInfo, { Value = 1 })
	tween2:Play()

	tween2.Completed:Connect(function()
		create:Destroy()
	end)

	if flag == true then
		tween2.Completed:Wait()
	end

	return tween2
end

local function fixCollisions(folder)
	for _, part in folder:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
	end
end

local function springUpdate(p, fn) -- 2 equivalent calls inferred from this helper
	local renderSteppedConnection = RunService.RenderStepped:Connect(function()
		fn(p.p)
	end)

	return function()
		if renderSteppedConnection.Connected then
			renderSteppedConnection:Disconnect()
		end
	end
end

local function processAttached() -- 1 equivalent call inferred from this helper
	local renderSteppedConnection = nil
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local currentCamera = workspace.CurrentCamera
		local cframe = currentCamera and currentCamera.CFrame or CFrame.identity
		local v4 = false

		for instance, v5 in v2 do
			v4 = true

			if instance:IsA("Model") then
				instance:PivotTo(cframe * v5)
			elseif instance:IsA("BasePart") then
				instance.CFrame = cframe * v5
			else
				v2[instance] = nil
			end
		end

		if not v4 then
			renderSteppedConnection:Disconnect()
		end
	end)

	return function()
		if renderSteppedConnection.Connected then
			renderSteppedConnection:Disconnect()
		end
	end
end

local function playStage(p: string, ...)
	local v4 = v3[p]
	assert(v4, string.format("Crate stage %q does not exist", p))
	return v4(v3, ...)
end

local v4 = nil

local function recoverFromFailedUnbox()
	local v5 = v4
	v4 = nil

	if not v5 then
		return
	end

	if v5.disableAttached then
		v5.disableAttached()
	end

	for _, v6 in { v5.crateModel, v5.rewardModel, v5.itemContainer } do
		v2[v6] = nil
		v6:Destroy()
	end

	local rewardOpenUI = LocalPlayer.PlayerGui:FindFirstChild("RewardOpenUI")

	if rewardOpenUI then
		rewardOpenUI:Destroy()
	end

	if v5.previousBlur then
		for k, v6 in v5.previousBlur do
			depthOfFieldEffect[k] = v6
		end
	end

	depthOfFieldEffect.Enabled = false

	ViewController:setView(v5.oldView)
	LocalPlayer.CameraMinZoomDistance = 0.5

	if v5.finished then
		local success, result = pcall(v5.finished)

		if not success then
			warn(`ERROR while finishing a failed unbox:\n{result}`)
		end
	end
end

local function process(): boolean
	local v5 = table.remove(v, 1)

	if not v5 then
		return false
	end

	if not v5.reward or not v5.metadata or typeof(v5.reward) ~= "Instance" then
		return true
	end

	local currentView = ViewController:getCurrentView()
	local v6 = { oldView = currentView, finished = v5.metadata.finished }
	v4 = v6
	ViewController:setView("Crate")

	LocalPlayer.CameraMinZoomDistance = 4

	local particles = createParticles(1)
	local itemContainer = Create("Model", {
		Name = "Item Open",
		Parent = workspace.CurrentCamera,
		Create("Highlight", {
			FillTransparency = 1,
			OutlineTransparency = 0.8,
			OutlineColor = Color3.new(0, 0, 0),
			FillColor = Color3.new(1, 1, 1)
		}),
		particles
	})

	v6.itemContainer = itemContainer

	local clone = nil

	local metadata = v5.metadata
	local clone2

	if v5.crate then
		clone2 = v5.crate:Clone()
		v6.crateModel = clone2
		clone2:ScaleTo(metadata.crateScale or 1)
		fixCollisions(clone2)

		local display = createDisplay({ title = "SPAM TAP TO OPEN!" })

		display.Parent = clone2
	end

	if v5.reward then
		clone = v5.reward:Clone()
		v6.rewardModel = clone
		clone:ScaleTo(metadata.rewardScale or 1)
		fixCollisions(clone)
	end

	if clone2 then
		v2[clone2] = metadata.cratePosition or CFrame.identity
	end

	v2[clone] = metadata.rewardPosition or CFrame.identity
	v2[particles] = CFrame.new(0, 0, -2)
	local disableAttached = processAttached() -- inferred equivalent call
	v6.disableAttached = disableAttached

	local previousBlur = playStage("Blur", true, nil, metadata.fadeIn)
	v6.previousBlur = previousBlur

	if clone2 then
		if clone2 and metadata.crateCreated then
			metadata.crateCreated(clone2)
		end

		playStage("CrateOpen", clone2, itemContainer, metadata)
	end

	playStage("Flash", clone)

	if metadata.exclusivityColor then
		colorParticles(particles, metadata.exclusivityColor)
	end

	playStage("RewardOpen", clone, itemContainer, metadata)()

	playStage("Blur", false, previousBlur, metadata.fadeOut)
	playStage("RewardLeave", clone, itemContainer, metadata.fadeOut)

	if clone2 then
		clone2:Destroy()
	end

	clone:Destroy()
	itemContainer:Destroy()

	disableAttached()

	ViewController:setView(currentView)

	v6.finished = nil

	if metadata.finished then
		metadata.finished()
	end

	LocalPlayer.CameraMinZoomDistance = 0.5
	v4 = nil

	return true
end

function v3.Blur(_, flag: boolean, goal, flag2: boolean?)
	local v5 = {
		FarIntensity = depthOfFieldEffect.FarIntensity,
		FocusDistance = depthOfFieldEffect.FocusDistance,
		InFocusRadius = depthOfFieldEffect.InFocusRadius,
		NearIntensity = depthOfFieldEffect.NearIntensity
	}

	if flag then
		depthOfFieldEffect.Enabled = true

		local v6 = { FarIntensity = 1, FocusDistance = 0, InFocusRadius = 1, NearIntensity = 0 }

		if flag2 == false then
			for k, v7 in pairs(v6) do
				depthOfFieldEffect[k] = v7
			end
		else
			tween(depthOfFieldEffect, TweenInfo.new(0.4), v6, true) -- inferred equivalent call
		end

		return v5
	elseif flag2 == false then
		for k, v6 in pairs(goal) do
			depthOfFieldEffect[k] = v6
		end

		depthOfFieldEffect.Enabled = false
	else
		TweenService:Create(depthOfFieldEffect, TweenInfo.new(0.2), goal):Play()

		task.delay(0.2, function()
			depthOfFieldEffect.Enabled = false
		end)
	end
end

function v3.Flash(_)
	local create = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0
	})

	local create2 = Create("ScreenGui", {
		Name = "Flash",
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		create
	})

	task.spawn(function()
		tween(create, TweenInfo.new(1), { BackgroundTransparency = 1 }, true) -- inferred equivalent call

		create2:Destroy()
	end)
end

function v3.CrateOpen(_, p, parent, data)
	local cratePosition = data.cratePosition or CFrame.identity
	local rotation = (data.crateRotation or CFrame.identity).Rotation

	local v5 = SpringClass.new(70, 0.8, 20)
	v5.t = 70
	v5.p = 70
	v5.v = 0

	local v6 = SpringClass.new(Vector3.new(0, 0, 0), 0.2, 30)
	v6.t = Vector3.new(0, 0, 0)

	local function fn(fieldOfView: number)
		if workspace.CurrentCamera then
			workspace.CurrentCamera.FieldOfView = fieldOfView
		end
	end

	local v7 = springUpdate(v5, fn) -- inferred equivalent call

	local function fn2(vector3: Vector3)
		if not v2[p] then
			return nil
		end

		v2[p] = cratePosition * rotation * CFrame.Angles(vector3.X, vector3.Y, vector3.Z)
	end

	local v8 = springUpdate(v6, fn2) -- inferred equivalent call
	p.Parent = parent

	if data.crateCreated then
		data.crateCreated(p)
	end

	Promise.new(function(callback)
		local count = 0
		local button1DownConnection = nil

		button1DownConnection = mouse.Button1Down:Connect(function()
			local unit = (Vector2.new(mouse.ViewSizeX, mouse.ViewSizeY) / 2 - Vector2.new(mouse.X, mouse.Y)).Unit

			count += 1
			v6.v += Vector3.new(unit.Y, unit.X, 0) * 8 * count
			emitParticles(parent.FX.Front.CrateHit)

			if workspace.CurrentCamera then
				v5.v -= count / 2 * 187
			end

			Sound(`GiftHit{math.random(1, 3)}`):Play(true, 0.9 + count * math.random(0.2, 0.3))

			if count >= 5 then
				button1DownConnection:Disconnect()
				callback()
			else
				parent.Highlight.FillTransparency = 0

				TweenService:Create(parent.Highlight, TweenInfo.new(0.8, Enum.EasingStyle.Sine), {
					FillTransparency = 1
				}):Play()
			end
		end)
	end):await()

	v7()
	v8()

	p.Parent = nil
end

function v3.RewardOpen(_, instance, parent, data)
	instance.Parent = parent

	if data.rewardCreated then
		data.rewardCreated(instance)
	end

	local rewardPosition = data.rewardPosition or CFrame.identity
	local rewardRotation = data.rewardRotation or CFrame.identity

	local flag = true

	local v5 = rewardPosition * CFrame.new(0, 0, -2) * rewardRotation.Rotation
	local scale = instance:GetScale()

	local v6 = v5

	local bindableEvent2 = Instance.new("BindableEvent")
	local parent2 = Create("ScreenGui", {
		Name = "RewardOpenUI",
		ResetOnSpawn = false,
		Parent = Players.LocalPlayer.PlayerGui
	})

	local flag2 = false
	local function completeClaim() -- 1 equivalent call inferred from this helper
		if flag2 then
			return
		end

		flag2 = true
		bindableEvent2:Fire()
	end

	local display = createDisplay(
		{
			title = data.name,
			subTitle = data.exclusivity,
			subTitleColor = data.exclusivityColor,
			claimText = data.claimText
		},
		completeClaim
	)

	display.Adornee = parent.FX
	display.Parent = parent2

	parent.FX.Behind.Glow.Enabled = true
	parent.FX.Behind.Rays.Enabled = true

	emitParticles(parent.FX.Front.ItemObtain)

	if data.rewardSound ~= "" then
		Sound(data.rewardSound or "GiftOpen"):Play(true)
	end

	task.spawn(function()
		local v7 = SpringClass.new(-3.141592653589793, 0.3, 20)
		v7.t = 0

		local v8 = SpringClass.new(Vector3.new(0, 0, 0), 0.5, 1)
		v8.t = Vector3.new(0.075, 0.075, 0)
		v8.v += random:NextUnitVector() * 0.075

		while flag do
			local p = v8.p

			v2[instance] = v6 * CFrame.new(math.cos((tick())) * p.X, math.sin((tick())) * p.Y, 0) * CFrame.Angles(0, v7.p, v7.p)

			RunService.RenderStepped:Wait()
		end
	end)

	customTween(TweenInfo.new(0.4, Enum.EasingStyle.Exponential), function(p)
		v6 = v5:Lerp(rewardPosition * rewardRotation.Rotation, p)
		instance:ScaleTo((math.max(0.01, scale * p)))
	end, false)

	local inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
			or input.KeyCode == Enum.KeyCode.ButtonA
		then
			completeClaim() -- inferred equivalent call
		end
	end)
	bindableEvent2.Event:Wait()
	inputEndedConnection:Disconnect()

	customTween(TweenInfo.new(0.2), function(p)
		local info = display:FindFirstChild("Info")

		if info then
			info.ItemName.TextTransparency = p
			info.ItemName.UIStroke.Transparency = 0.5 + p * 0.5

			info.ItemRarity.TextTransparency = p
			info.ItemRarity.UIStroke.Transparency = 0.5 + p * 0.5
		end

		local claimed = display:FindFirstChild("Claimed")

		if claimed then
			claimed.Button.ImageTransparency = p
			claimed.Button.Value.TextTransparency = p
			claimed.Button.Value.UIStroke.Transparency = 0.5 + p * 0.5
		end
	end, false)

	task.delay(0.2, function()
		parent2:Destroy()
	end)

	return function()
		flag = false
	end
end

function v3.RewardLeave(_, _, instance, flag: boolean?)
	if flag == false then
		return
	end

	customTween(TweenInfo.new(0.2, Enum.EasingStyle.Sine), function(p)
		instance:ScaleTo((math.max(0.01, 1 - p)))
	end, true)
end

task.spawn(function()
	while true do
		local success, result = pcall(process)

		if not success then
			pcall(recoverFromFailedUnbox)
			warn(`ERROR while attempting to unbox:\n{result}`)
		end

		if not success or result then
			continue
		end

		bindableEvent.Event:Wait()
	end
end)

function UnboxingController.Unbox(crate, reward, metadata)
	local v5 = #v < 1
	table.insert(v, { crate = crate, reward = reward, metadata = metadata })

	if v5 then
		bindableEvent:Fire()
	end
end

function UnboxingController.Present(reward, metadata)
	local v5 = #v < 1
	table.insert(v, { reward = reward, metadata = metadata })

	if v5 then
		bindableEvent:Fire()
	end
end

function UnboxingController.GetMetadataForReward(p: string, value: string, ...)
	local v5 = nil
	local v6 = {}

	if p == "Tower" or p == "Skin" then
		local v7 = ...
		local v8 = v7 ~= nil
		local v9 = not v8 and "Default" or v7
		channel:FireServer("SelectTower", value, v9)

		local asset = Asset("Troops", value)
		local v10 = asset.Properties.SkinData[v9]
		local asset2 = Asset("TroopsModel", value, v9)

		local itemPresentations = ItemPresentations("Towers", value)
		asset2 = itemPresentations and value ~= "Mercenary Base" and itemPresentations.Init(asset2, {}, false) or asset2

		asset2.WorldPivot = asset2.PrimaryPart.CFrame

		local name = TowerDisplayName.fromAsset(value, nil)
		local v11

		if v10 then
			v11 = v10.DisplayName or v9
		else
			v11 = v9
		end

		if v8 then
			name = `{v11} {name}`
		end

		return asset2, {
			name = name,
			exclusivity = (p ~= "Skin" or not (asset and v10)) and "Common" or Enum2.SkinRarity.ToString(v10.Rarity),
			rewardPosition = CFrame.new(0, 0, -2),
			rewardRotation = CFrame.Angles(0, 0.7853981633974483, 0) * CFrame.Angles(0, 3.141592653589793, 0),
			rewardScale = 0.5,
			rewardCreated = function(instance)
				local animationController = instance:FindFirstChildOfClass("AnimationController")
				local animations = instance and instance:FindFirstChild("Animations")
				local idle = animations and animations:FindFirstChild("Idle")

				if animationController and idle then
					local track = animationController:LoadAnimation(idle:FindFirstChild("0") or idle:GetChildren()[1])

					track:Play(0)
					track:AdjustSpeed(0)
				end

				asset2:Destroy()
			end,
			finished = function()
				channel:FireServer("RemoveTowers", {
					[value] = { v9 }
				})
			end
		}
	elseif p == "Crate" then
		local asset = Asset("NewCrates", value)
		assert(asset, `Crate "{value}" does not exist!`)

		local create = Create("Model")

		return create, {
			name = `{value}`,
			exclusivity = "",
			rewardPosition = CFrame.new(0, 0, -2),
			rewardRotation = CFrame.Angles(0, 0, 0),
			rewardScale = 0.2,
			rewardCreated = function(parent)
				create:Destroy()

				local display = {
					nil,
					Name = "Display",
					CanvasSize = Vector2.new(300, 60),
					Brightness = 2,
					LightInfluence = 0,
					PixelsPerStud = 300,
					SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
					ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
					ZOffset = -0.1,
					Face = Enum.NormalId.Back,
					AutoLocalize = false,
					AlwaysOnTop = true
				}
				local image

				if tonumber(asset.Icon) then
					image = `rbxassetid://{asset.Icon}`
				else
					image = asset.Icon
				end

				display[1] = Create("ImageLabel", {
					Name = "Icon",
					Image = image,
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					ScaleType = Enum.ScaleType.Fit
				})
				local primaryPart = Create("Part", {
					Name = "Root",
					Size = Vector3.new(1, 1, 0.1),
					Anchored = true,
					CanCollide = false,
					CanQuery = false,
					CanTouch = false,
					Transparency = 1,
					(Create("SurfaceGui", display))
				})

				primaryPart.Parent = parent
				parent.PrimaryPart = primaryPart
			end
		}
	elseif p == "Emote" then
		local v7 = nil
		local asset = Asset("NewEmotes", value)
		assert(asset, `Emote "{value}" does not exist!`)

		local humanoidModelFromUserId = Players:CreateHumanoidModelFromUserId(LocalPlayer.UserId)

		return humanoidModelFromUserId, {
			name = `{value}`,
			exclusivity = asset and Enum2.SkinRarity.ToString(asset.Rarity) or "Common",
			rewardPosition = CFrame.new(0, 0, -2),
			rewardRotation = CFrame.Angles(0, 0.7853981633974483, 0) * CFrame.Angles(0, 3.141592653589793, 0),
			rewardScale = 0.2,
			rewardCreated = function(folder)
				humanoidModelFromUserId:Destroy()

				v7 = EmoteReplicator.new({
					Player = LocalPlayer,
					Instance = folder,
					Root = folder.PrimaryPart,
					Humanoid = folder.Humanoid,
					Animator = folder.Humanoid:FindFirstChild("Animator") or Instance.new("Animator", folder.Humanoid),
					AddAccessories = PlayerCharacterReplicator.AddAccessories,
					RemoveAccessories = PlayerCharacterReplicator.RemoveAccessories
				}, value)

				v7:Play(workspace:GetServerTimeNow())

				for _, part in folder:GetDescendants() do
					if part:IsA("BasePart") then
						part.CollisionGroup = "Players"
					end
				end
			end,
			finished = function()
				v7:Destroy()
			end
		}
	elseif p == "Consumable" then
		local asset = Asset("Consumables", value)
		assert(asset, `Consumable "{value}" does not exist!`)

		local create = Create("Model")

		return create, {
			name = `{value}`,
			exclusivityColor = ItemController:consumable(value).rarityColor,
			exclusivity = asset.Rarity and Enum2.ConsumableRarity.ToString(asset.Rarity) or "Common",
			rewardPosition = CFrame.new(0, 0, -2),
			rewardRotation = CFrame.Angles(0, 0, 0),
			rewardScale = 0.2,
			rewardCreated = function(parent)
				create:Destroy()

				local primaryPart = Create("Part", {
					Name = "Root",
					Size = Vector3.new(1, 1, 0.1),
					Anchored = true,
					CanCollide = false,
					CanQuery = false,
					CanTouch = false,
					Transparency = 1,
					(Create("SurfaceGui", {
						Name = "Display",
						CanvasSize = Vector2.new(300, 60),
						Brightness = 2,
						LightInfluence = 0,
						PixelsPerStud = 300,
						SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
						ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
						ZOffset = -0.1,
						Face = Enum.NormalId.Back,
						AutoLocalize = false,
						AlwaysOnTop = true,
						(Create("ImageLabel", {
							Name = "Icon",
							Image = `rbxassetid://{asset.Icon}`,
							BackgroundTransparency = 1,
							Size = UDim2.fromScale(1, 1),
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromScale(0.5, 0.5),
							ScaleType = Enum.ScaleType.Fit
						}))
					}))
				})

				primaryPart.Parent = parent
				parent.PrimaryPart = primaryPart
			end
		}
	elseif p == "Tag" then
		local asset = Asset("NewTags", value)
		assert(asset, `Nametag "{value}" does not exist!`)

		local create = Create("Model")

		return create, {
			name = `{value}`,
			exclusivity = asset and Enum2.SkinRarity.ToString(asset.Rarity) or "Common",
			rewardPosition = CFrame.new(0, 0, -2),
			rewardRotation = CFrame.Angles(0, 0, 0),
			rewardScale = 0.2,
			rewardCreated = function(parent)
				create:Destroy()

				local v7 = Create("Part", {
					Name = "Root",
					Size = Vector3.new(3, 1, 1),
					Anchored = true,
					CanCollide = false,
					CanQuery = false,
					CanTouch = false,
					Transparency = 1,
					[2] = Create("SurfaceGui", {
						Name = "Display",
						CanvasSize = Vector2.new(300, 60),
						Brightness = 2,
						LightInfluence = 0,
						PixelsPerStud = 300,
						SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
						ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
						ZOffset = -0.1,
						Face = Enum.NormalId.Back,
						AutoLocalize = false,
						AlwaysOnTop = true
					})
				})

				local richText = RichText({
					textScale = 1,
					textSettings = { Font = "GothamBold" },
					text = string.format("<%s>%s</%s>", value:lower(), value, value:lower()),
					adornee = v7,
					Parent = v7.Display
				})

				v7.Parent = parent

				local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
					richText:Step(dt)
				end)

				parent.PrimaryPart = v7
				parent.Destroying:Connect(function()
					renderSteppedConnection:Disconnect()
					richText:Destroy()
				end)
			end,
			finished = function() end
		}
	else
		if p ~= "Stat" then
			return v5, v6
		end

		local v7 = ...

		local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
		local icon = Icons[({
			Coins = "Coins",
			SpinTickets = "Spin",
			TimescaleTickets = "Timescale"
		})[value] or "Coins"]
		local v8 = ({
				Coins = "Coins",
				SpinTickets = "Spin Ticket(s)",
				TimescaleTickets = "Time Scale Ticket(s)"
			})[value]
			or value

		v5 = Create("Model")

		v6 = {
			name = `{v7} {v8}`,
			exclusivity = "Currency",
			exclusivityColor = Color3.fromRGB(255, 215, 0),
			rewardPosition = CFrame.new(0, 0, -2),
			rewardRotation = CFrame.Angles(0, 0, 0),
			rewardScale = 0.3,
			rewardCreated = function(parent)
				v5:Destroy()

				local primaryPart = Create("Part", {
					Name = "Root",
					Size = Vector3.new(1, 1, 0.1),
					Anchored = true,
					CanCollide = false,
					CanQuery = false,
					CanTouch = false,
					Transparency = 1,
					Create("Decal", { Texture = icon, Face = Enum.NormalId.Back }),
					(Create("SurfaceGui", {
						Name = "Display",
						CanvasSize = Vector2.new(200, 200),
						Brightness = 2,
						LightInfluence = 0,
						PixelsPerStud = 200,
						SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
						ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
						ZOffset = -0.1,
						Face = Enum.NormalId.Back,
						AutoLocalize = false,
						AlwaysOnTop = true,
						(Create("ImageLabel", {
							Name = "Icon",
							Size = UDim2.fromScale(1, 1),
							BackgroundTransparency = 1,
							Image = icon,
							ScaleType = Enum.ScaleType.Fit
						}))
					}))
				})

				primaryPart.Parent = parent
				parent.PrimaryPart = primaryPart
			end
		}

		return v5, v6
	end
end

return UnboxingController