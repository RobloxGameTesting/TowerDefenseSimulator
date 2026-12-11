local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Types = require(ReplicatedStorage.Shared.Data.Nights.Types)

local Bezier = require(ReplicatedStorage.Shared.Modules.Bezier)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Timezone = require(ReplicatedStorage.Shared.Data.Events.Timezone)
local spr = require(ReplicatedStorage.Shared.Modules.spr)
local Shaker, VignetteStore

if RunService:IsClient() then
	Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
	VignetteStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.VignetteStore)
else
	VignetteStore = nil
	Shaker = nil
end

local tweenInfo = TweenInfo.new(2)

local color = Color3.fromRGB(242, 197, 234)

local color2 = Color3.fromRGB(170, 90, 255)

local v = { 13, 20 }
local v2 = { 15, 22 }

local color3 = Color3.fromRGB(150, 70, 255)

local v3 = {
	{ "Days", 86400 },
	{ "Hours", 3600 },
	{ "Minutes", 60 },
	{ "Seconds", 1 }
}

local tweenInfo2 = TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local random = Random.new()
local v4 = nil

local function getDescendantsOfClass(folder, className: string)
	local descendants = {}

	if not folder then
		return descendants
	end

	for _, descendant in folder:GetDescendants() do
		if descendant:IsA(className) then
			table.insert(descendants, descendant)
		end
	end

	return descendants
end

local function getStatueParts(model)
	local primaryPart

	if model and model:IsA("Model") then
		primaryPart = model.PrimaryPart
	end

	local statueParts = {}

	for _, v5 in getDescendantsOfClass(model, "BasePart") do
		if v5 == primaryPart or v5:FindFirstChildWhichIsA("Bone") then
			continue
		end

		table.insert(statueParts, v5)
	end

	return statueParts
end

local function setModelCanCollide(model, canCollide: boolean) -- 3 equivalent calls inferred from this helper
	for _, v5 in getStatueParts(model) do
		v5.CanCollide = canCollide
	end

	if model and model:IsA("Model") and model.PrimaryPart then
		model.PrimaryPart.CanCollide = canCollide
	end
end

local function rigStatue(statue, character)
	local primaryPart = character.PrimaryPart
	local animation = character:FindFirstChildWhichIsA("Animation")

	if
		statue:FindFirstChildWhichIsA("Animation")
		or not (primaryPart and animation and primaryPart:FindFirstChildWhichIsA("Bone"))
	then
		return
	end

	local clone = nil

	for _, part in statue:GetChildren() do
		local part2 = character:FindFirstChild(part.Name)
		local motor6D = part2 and part2:FindFirstChildWhichIsA("Motor6D")

		if not (part:IsA("MeshPart") and part2 and part2:IsA("BasePart") and motor6D) then
			continue
		end

		if not clone then
			clone = primaryPart:Clone()
			clone.CFrame = part.CFrame * part2.CFrame:ToObjectSpace(primaryPart.CFrame)
			clone.Parent = statue
		end

		local clone2 = motor6D:Clone()
		clone2.Part0 = clone
		clone2.Part1 = part
		clone2.Parent = part
		part.Anchored = false
	end

	if clone then
		local animationController = Instance.new("AnimationController")
		animationController.Parent = statue
		local clone_2 = animation:Clone()
		clone_2.Parent = statue
	end
end

local function freezeStatuePose(statue)
	local animation = statue:FindFirstChildWhichIsA("Animation")
	local animationController = statue:FindFirstChildWhichIsA("AnimationController")
		or statue:FindFirstChildWhichIsA("Humanoid")

	if not (animation and animationController) then
		return nil
	end

	local v5 = animationController:FindFirstChildWhichIsA("Animator")

	if not v5 then
		v5 = Instance.new("Animator")
		v5.Parent = animationController
	end

	local track = v5:LoadAnimation(animation)
	track.Priority = Enum.AnimationPriority.Action
	track:Play(0, 1, 0)
	track.TimePosition = 0

	return track
end

local function sinkLockPart(part)
	if part and part:IsA("BasePart") then
		TweenService:Create(part, tweenInfo, {
			Position = part.Position - Vector3.new(0, 6, 0)
		}):Play()
	end
end

local function getTime(dateTime) -- 5 equivalent calls inferred from this helper
	return Timezone("EST")(dateTime)
end

local time = getTime(DateTime.fromUniversalTime(2026, 9, 1, 17, 0)) -- inferred equivalent call
local endsAt = Timezone("EST")(DateTime.fromUniversalTime(2026, 12, 1, 15, 0))

local v5 = false

local function getSound(parent, name: string, soundId: string) -- 1 equivalent call inferred from this helper
	local sound = parent:FindFirstChild(name)

	if sound and sound:IsA("Sound") then
		return sound
	end

	local sound2 = Instance.new("Sound")
	sound2.Name = name
	sound2.SoundId = soundId
	sound2.Volume = 1.75
	sound2.Parent = parent

	return sound2
end

local function getModel(instance, name: string) -- 6 equivalent calls inferred from this helper
	local model = instance and instance:FindFirstChild(name)
	return if model and model:IsA("Model") then model else nil
end

local function ease(p: number, p2: number, p3, p4) -- 5 equivalent calls inferred from this helper
	return TweenService:GetValue(math.clamp(p / p2, 0, 1), p3, p4)
end

local function getDoorRig(instance)
	local model = getModel(instance, "Left") -- inferred equivalent call
	local model2 = getModel(instance, "Right") -- inferred equivalent call
	local model3 = getModel(model, "Gear") -- inferred equivalent call
	local model4 = getModel(model2, "Gear") -- inferred equivalent call

	if model and model2 and model3 and model4 then
		return {
			model = instance,
			left = model,
			right = model2,
			leftGear = model3,
			rightGear = model4,
			leftHinge = model:GetPivot(),
			rightHinge = model2:GetPivot(),
			leftCentre = model3:GetPivot(),
			rightCentre = model4:GetPivot()
		}
	end

	return nil
end

local function turnGear(data, p: number) -- 1 equivalent call inferred from this helper
	local cframe = CFrame.Angles(0, 0, (math.rad(p)))
	data.leftGear:PivotTo(data.leftCentre * cframe)
	data.rightGear:PivotTo(data.rightCentre * cframe)
end

local function swingDoor(data, p: number)
	local v6 = (math.rad)(p)
	data.left:PivotTo(data.leftHinge * CFrame.Angles(0, v6, 0))
	data.right:PivotTo(data.rightHinge * CFrame.Angles(0, -v6, 0))
end

local function releaseDoor(p) -- 2 equivalent calls inferred from this helper
	for _, v6 in getDescendantsOfClass(p.model, "BasePart") do
		v6.CanCollide = false
	end
end

local function chargeCamera(duration: number)
	local currentCamera = workspace.CurrentCamera
	local fieldOfView = currentCamera.FieldOfView
	local exposureCompensation = Lighting.ExposureCompensation

	TweenService:Create(currentCamera, TweenInfo.new(duration, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {
		FieldOfView = fieldOfView - 18
	}):Play()

	VignetteStore.setAnimationData({
		transparency = 1,
		tweenInfo = TweenInfo.new(0),
		color = color3
	})

	VignetteStore.setAnimationData({
		transparency = 0.55,
		tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		color = color3
	})

	Shaker:Shake({ 1.5, 12, duration }, duration, 0.2)

	return function()
		TweenService:Create(currentCamera, TweenInfo.new(0.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
			FieldOfView = fieldOfView + 15
		}):Play()
		TweenService:Create(Lighting, TweenInfo.new(0.03), {
			ExposureCompensation = exposureCompensation + 1
		}):Play()
		VignetteStore.setAnimationData({
			transparency = 0.35,
			tweenInfo = TweenInfo.new(0.05, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			color = color3
		})

		Shaker:Shake({ 6, 15, 0 }, 0.1, 0.8)

		task.delay(0.2, function()
			local tweenInfo3 = TweenInfo.new(3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)

			TweenService:Create(currentCamera, tweenInfo3, { FieldOfView = fieldOfView }):Play()
			TweenService:Create(Lighting, tweenInfo3, {
				ExposureCompensation = exposureCompensation
			}):Play()
			VignetteStore.setAnimationData({
				transparency = 1,
				tweenInfo = tweenInfo3,
				color = color3
			})
		end)
	end
end

local function openDoors(doorRigs)
	v5 = true

	local model = doorRigs[1].model
	local gearDoorOpen = model:FindFirstChild("GearDoorOpen")

	if not (gearDoorOpen and gearDoorOpen:IsA("Sound")) then
		gearDoorOpen = Instance.new("Sound")
		gearDoorOpen.Name = "GearDoorOpen"
		gearDoorOpen.SoundId = "rbxassetid://79419482790834"
		gearDoorOpen.Volume = 1.75
		gearDoorOpen.Parent = model
	end

	gearDoorOpen:Play()

	local v6 = chargeCamera(2.6)

	local total = 0
	local v7 = false
	local heartbeatConnection = nil
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		total += dt

		if total < 2.6 then
			local v8 = ease(total, 0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut) * -36 + ease( -- inferred equivalent call
				total - 0.6,
				2,
				Enum.EasingStyle.Quad,
				Enum.EasingDirection.In
			) * 756

			for _, item in doorRigs do
				turnGear(item, v8) -- inferred equivalent call
			end
		else
			if not v7 then
				v7 = true
				v6()

				for _, item in doorRigs do
					local cframe = CFrame.Angles(0, 0, 0)
					item.leftGear:PivotTo(item.leftCentre * cframe)
					item.rightGear:PivotTo(item.rightCentre * cframe)
					releaseDoor(item) -- inferred equivalent call
				end
			end

			local v8 = total - 2.6
			local v9 = ease(v8, 0.9, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out) * 95 -- inferred equivalent call

			for _, item in doorRigs do
				swingDoor(item, v9)
			end

			if v8 >= 0.9 then
				heartbeatConnection:Disconnect()

				task.delay(3, function()
					v5 = false
				end)
			end
		end
	end)
end

local function updateDoor(data, model, serverTimeNow: number, p: number): boolean
	local v6 = data.night <= p
	getSound(model, "GearDoorOpen", "rbxassetid://79419482790834") -- inferred equivalent call
	local lock = model:FindFirstChild("Lock")
	local surfaceGui = lock and lock:FindFirstChildOfClass("SurfaceGui")

	if surfaceGui then
		surfaceGui.Enabled = not v6
	end

	local v7

	if data.starts[1] == nil then
		v7 = false
	else
		v7 = data.starts[1] <= serverTimeNow
	end

	if model:GetAttribute("Open") or not (v6 and v7) then
		return false
	end

	if not data.opened then
		return true
	end

	local doorRig = getDoorRig(model)

	if doorRig then
		releaseDoor(doorRig) -- inferred equivalent call
		swingDoor(doorRig, 95)
		model:SetAttribute("Open", true)
	end

	return false
end

local function updateDoorTimer(items, surfaceGui, serverTimeNow: number)
	local v6 = nil

	for _, item in items do
		if serverTimeNow < item then
			v6 = item
			break
		end
	end

	surfaceGui.Enabled = v6 ~= nil
	local frame = surfaceGui:FindFirstChild("Frame")

	if not (v6 and frame) then
		return
	end

	local v7 = math.ceil(v6 - serverTimeNow)
	local v8 = false
	local v9 = {}
	local v10 = {}

	for _, v11 in v3 do
		local v12 = v11[1]
		local v13 = v11[2]
		local v14 = v7 // v13
		v7 %= v13
		v8 = v8 or v14 > 0 or v12 == "Seconds"
		v9[v12] = string.format("%02d", v14)
		v10[v12] = v8
		v10[`{v12}Text`] = v8
	end

	for _, frame2 in frame:GetChildren() do
		if not (frame2:IsA("Frame") and v10[frame2.Name] ~= nil) then
			continue
		end

		frame2.Visible = v10[frame2.Name]

		local text = v9[frame2.Name]
		local v11 = os.clock() + frame2.LayoutOrder

		for _, label in frame2:GetChildren() do
			if not label:IsA("TextLabel") then
				continue
			end

			local v12 = label:GetAttribute("RestPosition")

			if typeof(v12) ~= "UDim2" then
				v12 = label.Position
				label:SetAttribute("RestPosition", v12)
			end

			label.Position = v12 + UDim2.fromScale(0, math.sin(v11) * 0.1)
			label.Rotation = math.cos(v11) * 5

			if not (text and label.Text ~= text) then
				continue
			end

			label.Text = text

			local uiScale = label:FindFirstChildOfClass("UIScale")

			if uiScale then
				spr.target(uiScale, 0.65, 4, { Scale = 1.2 })
				task.delay(0.1, spr.target, uiScale, 0.65, 2, { Scale = 1 })
			end

			local v13

			if label.Name == "GradientText" then
				v13 = label:FindFirstChildOfClass("UIGradient")
			else
				v13 = false
			end

			if not v13 then
				continue
			end

			v13.Offset = Vector2.new(-1, 0)
			TweenService:Create(v13, tweenInfo2, { Offset = Vector2.new(1, 0) }):Play()
		end
	end
end

local function runDoors(nights)
	local v6 = {}
	local v7 = {}

	for k, item in nights do
		local unixTimestamp = (item.startsAt or time).UnixTimestamp

		if item.timer then
			local unixTimestamps = v6[item.timer] or {}
			v6[item.timer] = unixTimestamps
			table.insert(unixTimestamps, unixTimestamp)
			table.sort(unixTimestamps)
		end

		if not item.door then
			continue
		end

		local v8 = v7[item.door]

		if not v8 then
			v8 = { name = item.door, night = k, starts = {}, opened = false }

			v7[item.door] = v8
		end

		v8.night = math.min(v8.night, k)
		table.insert(v8.starts, unixTimestamp)
		table.sort(v8.starts)
	end

	local nights2 = Players.LocalPlayer:WaitForChild("Nights")

	RunService.Heartbeat:Connect(function()
		local lobby = workspace:FindFirstChild("Lobby")
		local eventArea = lobby and lobby:FindFirstChild("EventArea")

		if not eventArea then
			return
		end

		local serverTimeNow = workspace:GetServerTimeNow()
		local halloween2026 = nights2:GetAttribute("Halloween2026")
		local v8 = type(halloween2026) ~= "number" and 1 or halloween2026
		local doors = eventArea:FindFirstChild("Doors")
		local v9 = false
		local models = {}

		for _, v10 in v7 do
			local model = getModel(doors, v10.name) -- inferred equivalent call

			if not (model and updateDoor(v10, model, serverTimeNow, v8)) then
				continue
			end

			local position = model:GetPivot().Position
			local distanceFromCharacter = Players.LocalPlayer:DistanceFromCharacter(position)

			if not v9 then
				if distanceFromCharacter > 0 then
					v9 = distanceFromCharacter <= 10
				else
					v9 = false
				end
			end

			models[v10] = model
		end

		for childName, v10 in v6 do
			local child = eventArea:FindFirstChild(childName)
			local timer = child and child:FindFirstChild("Timer")
			local surfaceGui = timer and timer:FindFirstChildOfClass("SurfaceGui")

			if surfaceGui then
				updateDoorTimer(v10, surfaceGui, serverTimeNow)
			end
		end

		if not v9 or v5 then
			return
		end

		local doorRigs = {}

		for k, v10 in models do
			local doorRig = getDoorRig(v10)

			if not doorRig then
				continue
			end

			k.opened = true
			v10:SetAttribute("Open", true)
			table.insert(doorRigs, doorRig)
		end

		if doorRigs[1] then
			openDoors(doorRigs)
		end
	end)
end

local v6 = {}

local function animate(p: number, callback) -- 2 equivalent calls inferred from this helper
	local total = 0
	local heartbeatConnection = nil
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		total += dt
		callback((math.clamp(total / p, 0, 1)))

		if p <= total then
			heartbeatConnection:Disconnect()
		end
	end)
end

local function createRock(size: Vector3, raycastResult: RaycastResult)
	local instance = raycastResult.Instance

	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Material = Enum.Material.Slate
	local v7

	if instance:IsA("BasePart") then
		v7 = instance.Color
	else
		v7 = Color3.new(0.4, 0.4, 0.45)
	end

	part.Color = v7:Lerp(Color3.new(0, 0, 0), random:NextNumber(0.45, 0.65))

	part.Size = size

	return part
end

local function createGlowTrail()
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.new(0.7, 0.7, 0.7)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = color2

	local attachment = Instance.new("Attachment")
	attachment.Position = Vector3.new(0, 0.35, 0)
	attachment.Parent = part

	local attachment2 = Instance.new("Attachment")
	attachment2.Position = Vector3.new(0, -0.35, 0)
	attachment2.Parent = part

	local trail = Instance.new("Trail")
	trail.Attachment0 = attachment
	trail.Attachment1 = attachment2
	trail.Color = ColorSequence.new(Color3.new(1, 1, 1), color2)
	trail.Transparency = NumberSequence.new(0, 1)
	trail.WidthScale = NumberSequence.new(1, 0)
	trail.Lifetime = 0.55
	trail.LightEmission = 1
	trail.FaceCamera = true
	trail.Parent = part

	local pointLight = Instance.new("PointLight")
	pointLight.Color = color2
	pointLight.Range = 12
	pointLight.Brightness = 0.8
	pointLight.Parent = part

	return part
end

local function getReach(vector3: Vector3, vector3_2: Vector3, p: number, raycastParams) -- 3 equivalent calls inferred from this helper
	local raycastResult = workspace:Raycast(vector3 + Vector3.new(0, 1.5, 0), vector3_2 * p, raycastParams)

	if raycastResult then
		return (math.max(raycastResult.Distance - 1, 0))
	end

	return p
end

local function addHighlight(instance, p: number) -- 2 equivalent calls inferred from this helper
	local highlight = Instance.new("Highlight")
	highlight.Adornee = instance
	highlight.FillColor = color2
	highlight.OutlineColor = color2
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.Parent = instance

	Debris:AddItem(highlight, p)

	return highlight
end

local function flashHighlight(instance)
	instance.FillColor = Color3.new(1, 1, 1)
	instance.FillTransparency = 0
	instance.OutlineTransparency = 0

	TweenService:Create(instance, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		FillTransparency = 1,
		OutlineTransparency = 1
	}):Play()
end

local function smash(instance, raycastResult: RaycastResult, raycastParams)
	local position = raycastResult.Position

	Shaker:Shake({ 8, 16, 0 }, 0.15, 1, { position = position, radius = 90 })

	local explosion = instance:FindFirstChild("Explosion")

	if explosion and explosion:IsA("BasePart") then
		local clone = explosion:Clone()
		clone.CFrame = CFrame.new(position + Vector3.new(0, 3, 0))
		clone.Parent = workspace.Terrain
		EmitterManager.manualEmit(clone)
		Debris:AddItem(clone, 8)
	end

	for i = 1, 14 do
		local v7 = (i + random:NextNumber(-0.3, 0.3)) / 14 * 2 * 3.141592653589793
		local vector3 = Vector3.new(math.cos(v7), 0, (math.sin(v7)))
		local v8 = 7 + random:NextNumber(-1, 1)

		if getReach(position, vector3, v8 + 2, raycastParams) < v8 + 1 then -- inferred equivalent call
			continue
		end

		local vector3_2 = Vector3.new(random:NextNumber(1.4, 2.8), random:NextNumber(1, 1.8), random:NextNumber(1.6, 3))
		local v9 = position + vector3 * v8
		local cframe = CFrame.lookAt(v9, v9 + vector3) * CFrame.Angles(
			math.rad((random:NextNumber(20, 45))),
			random:NextNumber(-0.4, 0.4),
			random:NextNumber(-0.3, 0.3)
		)

		local cframe2 = cframe - Vector3.new(0, 1, 0) * vector3_2.Magnitude

		local rock = createRock(vector3_2, raycastResult)
		rock.CFrame = cframe2
		rock.Parent = workspace.Terrain

		TweenService:Create(rock, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			CFrame = cframe
		}):Play()

		task.delay(3.5 + random:NextNumber(0, 0.6), function()
			TweenService:Create(rock, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				CFrame = cframe2
			}):Play()
			Debris:AddItem(rock, 1.3)
		end)
	end

	for _ = 1, 16 do
		local number = random:NextNumber(0, 6.283185307179586)
		local vector3 = Vector3.new(math.cos(number), 0, (math.sin(number)))

		local reach = getReach(position, vector3, random:NextNumber(7, 15.400000000000002), raycastParams) -- inferred equivalent call
		local number2 = random:NextNumber(0.35, 0.9)

		local v7 = position + Vector3.new(0, 1, 0)
		local v8 = position + vector3 * reach + Vector3.new(0, 1, 0) * (number2 / 2)

		local v9 = Bezier.new(v7, v7:Lerp(v8, 0.5) + Vector3.new(0, 1, 0) * random:NextNumber(7, 13), v8)
		local v10 = random:NextUnitVector() * random:NextNumber(6, 14)

		local rock = createRock(Vector3.new(1, 1, 1) * number2, raycastResult)
		rock.CFrame = CFrame.new(v7)
		rock.Parent = workspace.Terrain

		local function fn(p)
			rock.CFrame = CFrame.new(v9:Get(p)) * CFrame.Angles(v10.X * p, v10.Y * p, v10.Z * p)
		end

		animate(random:NextNumber(0.55, 0.95), fn) -- inferred equivalent call

		task.delay(3.5, function()
			TweenService:Create(rock, TweenInfo.new(0.8), { Transparency = 1 }):Play()
			Debris:AddItem(rock, 0.9)
		end)
	end
end

local function getStatuePieces(instance, items)
	local result = {}

	local descendantsOfClass = getDescendantsOfClass(instance, "Bone")

	if #descendantsOfClass == 0 then
		for _, item in items do
			local size = item.Size
			table.insert(result, {
				rest = item.CFrame,
				place = function(cframe: CFrame, p: number)
					item.Size = size * p
					item.CFrame = cframe
				end
			})
		end

		return result, function() end
	else
		local scale = instance:GetScale()
		local v7 = {}

		for _, v8 in descendantsOfClass do
			local transformedWorldCFrame = v8.TransformedWorldCFrame
			v7[v8] = transformedWorldCFrame
			table.insert(result, {
				rest = transformedWorldCFrame,
				place = function(cframe: CFrame)
					v7[v8] = cframe
				end
			})
		end

		return result, function(p: number)
			instance:ScaleTo(scale * p)

			for _, v8 in descendantsOfClass do
				local parent = v8.Parent
				local v9

				if parent:IsA("Bone") then
					v9 = v7[parent]
				else
					v9 = parent.CFrame
				end

				v8.Transform = (v9 * v8.CFrame):ToObjectSpace(v7[v8])
			end
		end
	end
end

local function assembleStatue(position: Vector3, position2: Vector3, vector3: Vector3, statuePieces, callback, raycastParams)
	local position3 = position + Vector3.new(0, 1, 0)
	local maxValue = 0
	local v7 = {}

	for i = 1, math.max(10, #statuePieces) do
		local item = statuePieces[i]
		local v8

		if item then
			local v9 = not (#statuePieces > 1) and 0 or (i - 1) / (#statuePieces - 1) - 0.5
			v8 = CFrame.Angles(0, v9 * 3.839724354387525, 0):VectorToWorldSpace(vector3)
		else
			local v9 = (i + random:NextNumber(-0.3, 0.3)) / 10 * 2 * 3.141592653589793
			v8 = Vector3.new(math.cos(v9), 0, (math.sin(v9)))
		end

		local rest

		if item then
			rest = item.rest
		else
			rest = CFrame.new(position2)
		end

		local v9 = position + v8 * getReach(position, v8, random:NextNumber(v[1], v[2]), raycastParams) + Vector3.new(0, 1, 0) * random:NextNumber(1, 4) -- inferred equivalent call

		local v10 = position + v8 * random:NextNumber(3, 8) + Vector3.new(0, 1, 0) * random:NextNumber(v2[1], v2[2])

		local glowTrail = createGlowTrail()
		glowTrail.Position = position3
		glowTrail.Parent = workspace.Terrain

		local duration = 1.1 * (item and 1 or random:NextNumber(0.85, 1.05))
		maxValue = math.max(maxValue, duration)

		local tweenInfo3 = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, duration)

		TweenService:Create(glowTrail, tweenInfo3, { Transparency = 1 }):Play()
		local pointLight = glowTrail:FindFirstChildWhichIsA("PointLight")

		if pointLight then
			TweenService:Create(pointLight, tweenInfo3, { Brightness = 0 }):Play()
		end

		Debris:AddItem(glowTrail, duration + 0.6)

		table.insert(v7, {
			piece = item,
			rest = rest,
			path = Bezier.new(position3, v9, v10, rest.Position),
			tumble = random:NextUnitVector() * random:NextNumber(2, 5),
			orb = glowTrail,
			duration = duration
		})
	end

	local function step(p: number)
		local v8 = p * maxValue
		local v9 = 0.1

		for _, v10 in v7 do
			local value = TweenService:GetValue(
				math.clamp(v8 / v10.duration, 0, 1),
				Enum.EasingStyle.Sine,
				Enum.EasingDirection.InOut
			)

			local position4 = v10.path:Get(value)
			v10.orb.Position = position4

			local piece = v10.piece

			if not piece then
				continue
			end

			local v11 = 1 - value
			local v12 = v10.tumble * v11
			v9 = 0.1 + 0.9 * value
			piece.place(CFrame.new(position4) * v10.rest.Rotation * CFrame.Angles(v12.X, v12.Y, v12.Z), v9)
		end

		callback(v9)
	end

	step(0)
	animate(maxValue, step) -- inferred equivalent call
end

local function playEntrance(model, parent, instance, vector3: Vector3, descendantsOfClass, statueParts)
	local position = parent:GetBoundingBox().Position
	local position2 = instance:GetBoundingBox().Position
	local cframe = CFrame.new(position)
	local objectSpace = cframe:ToObjectSpace(parent:GetPivot())

	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = { model, Players.LocalPlayer.Character }
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	local highlight = addHighlight(parent, 2.5) -- inferred equivalent call
	local total = 0

	while total < 1.3 do
		total += RunService.Heartbeat:Wait()

		local v7 = ease(total, 1.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In) -- inferred equivalent call
		local v8 = 6.283185307179586 * (1 - math.clamp(total / 1.3, 0, 1))
		parent:PivotTo((cframe + Vector3.new(0, 1, 0) * ((1 - v7) * 27)) * CFrame.Angles(0, 1.25 * v8, 0) * CFrame.Angles(1 * v8, 0, 0) * objectSpace)

		local v9 = 1 - math.clamp(total / 0.35, 0, 1)

		for _, item in descendantsOfClass do
			item.LocalTransparencyModifier = v9
		end

		highlight.FillTransparency = v9 * 0.35 + 0.65
		highlight.OutlineTransparency = v9
	end

	local highlight2 = addHighlight(instance, 2.5) -- inferred equivalent call
	highlight2.FillTransparency = 0.65

	local raycastResult = workspace:Raycast(position, Vector3.new(0, -20, 0), raycastParams)

	if raycastResult then
		local statuePieces, v7 = getStatuePieces(instance, statueParts)
		smash(model, raycastResult, raycastParams)
		assembleStatue(raycastResult.Position, position2, vector3, statuePieces, v7, raycastParams)
	end

	for _, item in statueParts do
		item.LocalTransparencyModifier = 0
	end

	flashHighlight(highlight)
	local total2 = 0

	while total2 < 0.3 do
		total2 += RunService.Heartbeat:Wait()
		local v7 = (1 - ease(total2, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)) * 0.5 -- inferred equivalent call
		parent:PivotTo((cframe - Vector3.new(0, 1, 0) * v7) * objectSpace)
	end

	parent:PivotTo(cframe * objectSpace)

	task.wait(0.8)
	flashHighlight(highlight2)
	Shaker:Shake({ 3, 14, 0 }, 0.1, 0.5, { position = position2, radius = 90 })
end

local function isNightOpen(data): boolean
	local attribute = Players.LocalPlayer:WaitForChild("Nights"):GetAttribute(data.Event)
	local v7 = type(attribute) ~= "number" and 1 or attribute
	local unixTimestamp = (data.Starts or time).UnixTimestamp

	return data.Night <= v7 and unixTimestamp <= workspace:GetServerTimeNow()
end

local function stageEntrance(player, model, statue)
	local model2 = player.Model
	local position = model:GetBoundingBox().Position
	local pivot = model:GetPivot()

	local descendantsOfClass = getDescendantsOfClass(model, "BasePart")
	local canCollides = {}

	for _, v7 in descendantsOfClass do
		canCollides[v7] = v7.CanCollide
	end

	local statueParts = getStatueParts(statue)
	local scale = statue:GetScale()
	local v7 = {}

	for _, statuePart in statueParts do
		v7[statuePart] = { cframe = statuePart.CFrame, size = statuePart.Size }
	end

	local function setHidden(items, flag: boolean)
		for _, item in items do
			item.LocalTransparencyModifier = flag and 1 or 0
		end
	end

	local function setPedestalCanCollide(canCollide: boolean) -- 2 equivalent calls inferred from this helper
		for _, v8 in descendantsOfClass do
			v8.CanCollide = canCollide
		end
	end

	for _, v8 in descendantsOfClass do
		v8.LocalTransparencyModifier = 1
	end

	for _, statuePart in statueParts do
		statuePart.LocalTransparencyModifier = 1
	end

	setPedestalCanCollide(false) -- inferred equivalent call
	v6[model2] = true
	local statueFalling = model:FindFirstChild("StatueFalling")

	if not (statueFalling and statueFalling:IsA("Sound")) then
		statueFalling = Instance.new("Sound")
		statueFalling.Name = "StatueFalling"
		statueFalling.SoundId = "rbxassetid://115356411141443"
		statueFalling.Volume = 1.75
		statueFalling.Parent = model
	end

	local thread = task.spawn(function()
		repeat
			task.wait(0.2)
			local distanceFromCharacter = Players.LocalPlayer:DistanceFromCharacter(position)
		until distanceFromCharacter > 0 and distanceFromCharacter <= 40 and isNightOpen(player)

		local character = Players.LocalPlayer.Character

		local v8 = not character and Vector3.new(0, 0, 0)
			or (character:GetPivot().Position - position) * Vector3.new(1, 0, 1)

		local v9 = not (v8.Magnitude > 0) and Vector3.new(0, 0, 1) or v8.Unit

		statueFalling:Play()
		playEntrance(model2, model, statue, v9, descendantsOfClass, statueParts)
		setPedestalCanCollide(true) -- inferred equivalent call
		v6[model2] = nil
	end)

	player.Maid:Mark(function()
		if coroutine.status(thread) ~= "dead" then
			task.cancel(thread)
		end

		v6[model2] = nil

		for _, v8 in descendantsOfClass do
			v8.LocalTransparencyModifier = 0
		end

		for _, statuePart in statueParts do
			statuePart.LocalTransparencyModifier = 0
		end

		for k, canCollide in canCollides do
			k.CanCollide = canCollide
		end

		model:PivotTo(pivot)

		if statue:FindFirstChildWhichIsA("Bone", true) then
			statue:ScaleTo(scale)
			return
		end

		for k, v8 in v7 do
			k.CFrame = v8.cframe
			k.Size = v8.size
		end
	end)
end

local types = Types({
	name = "Halloween2026",
	startsAt = time,
	endsAt = endsAt,
	nights = {
		{
			map = "Sorrowful Remains",
			mode = "Halloween2026",
			newGamemodes = true,
			door = "N1",
			timer = "N1_TIMER",
			startsAt = getTime(DateTime.fromUniversalTime(2026, 10, 9, 12, 0)) -- inferred equivalent call
		},
		{
			map = "Nightmare Flash",
			mode = "Halloween2026",
			newGamemodes = true,
			door = "N2",
			timer = "N2_TIMER",
			startsAt = getTime(DateTime.fromUniversalTime(2026, 10, 16, 12, 0)) -- inferred equivalent call
		},
		{
			map = "Poor Recollection",
			mode = "Halloween2026",
			newGamemodes = true,
			door = "N2",
			timer = "N3_TIMER",
			startsAt = getTime(DateTime.fromUniversalTime(2026, 10, 23, 12, 0)) -- inferred equivalent call
		},
		{
			map = "Totality Tower",
			mode = "Halloween2026",
			newGamemodes = true,
			door = "N4",
			timer = "N4_TIMER",
			startsAt = getTime(DateTime.fromUniversalTime(2026, 10, 20, 12, 0)) -- inferred equivalent call
		}
	},
	init = function(player)
		local model = player.Model

		local explosion = model:FindFirstChild("Explosion")
		local sound = explosion and explosion:FindFirstChildWhichIsA("Sound")

		if sound then
			sound.Volume = 6
		end

		local lock = model:FindFirstChild("Lock")

		if lock then
			local function removeCountdown(child) -- 1 equivalent call inferred from this helper
				if child.Name == "Countdown" then
					task.defer(child.Destroy, child)
				end
			end

			player.Maid:Mark(lock.ChildAdded:Connect(removeCountdown))

			for _, child in lock:GetChildren() do
				removeCountdown(child) -- inferred equivalent call
			end
		end

		local serverTimeNow = workspace:GetServerTimeNow()
		local v7

		if time.UnixTimestamp <= serverTimeNow then
			v7 = serverTimeNow <= endsAt.UnixTimestamp
		else
			v7 = false
		end

		if v7 ~= v4 then
			v4 = v7

			if v7 then
				task.spawn(function()
					local eventDoor = workspace:WaitForChild("Lobby"):WaitForChild("EventDoor")

					repeat
						task.wait(0.25)

						local distanceFromCharacter = Players.LocalPlayer:DistanceFromCharacter(eventDoor:GetPivot().Position)
					until distanceFromCharacter > 0 and distanceFromCharacter <= 50

					workspace:SetAttribute("EventDoorOpen", true)
				end)
			else
				workspace:SetAttribute("EventDoorOpen", nil)
			end
		end

		local character = player.Character
		local statue = model:FindFirstChild("Statue")

		if not (statue and character) then
			return
		end

		character.Parent = nil
		player.Interaction.Enabled = false

		player.Maid:Mark(function()
			if character.Parent == nil then
				character.Parent = model
			end
		end)

		rigStatue(statue, character)

		for _, v8 in getStatueParts(statue) do
			v8.Transparency = 0
		end

		setModelCanCollide(statue, false) -- inferred equivalent call
		local v8 = freezeStatuePose(statue)

		if v8 then
			player.Maid:Mark(v8, "StatuePose")
		end

		local model2 = getModel(model, "Pedestal") -- inferred equivalent call

		if model2 and statue:IsA("Model") then
			stageEntrance(player, model2, statue)
		end
	end,
	intro = function(p)
		local model = p.Model

		while v6[model] do
			task.wait()
		end

		local lock = model:FindFirstChild("Lock")
		local tombstone = lock and lock:FindFirstChild("Tombstone")

		sinkLockPart(tombstone)
		sinkLockPart(lock and lock:FindFirstChild("Lock"))

		if tombstone then
			local shift = tombstone:FindFirstChild("Shift")

			if shift and shift:IsA("Sound") then
				shift:Play()
			end

			local dirt = tombstone:FindFirstChild("Dirt")

			if dirt and dirt:IsA("ParticleEmitter") then
				dirt.Enabled = true
			end
		end

		local descendantsOfClass = getDescendantsOfClass(model:FindFirstChild("Active"), "ParticleEmitter")

		for _, v7 in descendantsOfClass do
			v7.Enabled = true
		end

		local statue = model:FindFirstChild("Statue")

		if not (statue and statue:IsA("Model")) then
			return
		end

		local statueParts = getStatueParts(statue)
		local v7 = statue:GetAttribute("NeonColor")

		if typeof(v7) ~= "Color3" then
			v7 = color
		end

		local lerped = v7:Lerp(Color3.new(0, 0, 0), 0.9)

		for _, statuePart in statueParts do
			statuePart.Material = Enum.Material.Neon
			statuePart.Color = lerped
		end

		local riser = model:FindFirstChild("Riser", true)

		if riser and riser:IsA("Sound") then
			riser:Play()
		end

		local pivot = statue:GetPivot()
		local scale = statue:GetScale()
		local total = 0

		local steppedConnection = RunService.Stepped:Connect(function(_, dt)
			total += dt

			local v8 = math.clamp(total / 3.5, 0, 1)
			local lerped2 = lerped:Lerp(v7, v8)
			local v9 = v8 * 0.2 + 0.1

			for _, v10 in descendantsOfClass do
				v10.Rate = math.round(v8 * 50) + 25
			end

			for _, statuePart in statueParts do
				statuePart.Color = lerped2
			end

			statue:ScaleTo(scale * (v8 * 0.1 + 1))
			statue:PivotTo(pivot * CFrame.new(
				random:NextNumber(-v9, v9),
				random:NextNumber(-v9, v9),
				random:NextNumber(-v9, v9)
			))
		end)
		p.Maid:Mark(steppedConnection)

		task.wait(3.5)

		steppedConnection:Disconnect()
		statue:PivotTo(pivot)
	end,
	unlock = function(player)
		local model = player.Model

		for _, v7 in getStatueParts(model:FindFirstChild("Statue")) do
			v7.Transparency = 1
		end

		setModelCanCollide(model:FindFirstChild("Statue"), false) -- inferred equivalent call

		local statuePose = player.Maid:Get("StatuePose")

		if statuePose then
			statuePose:Stop(0)
		end

		local explosion = model:FindFirstChild("Explosion")

		if explosion then
			EmitterManager.manualEmit(explosion)
		end

		local lock = model:FindFirstChild("Lock")

		if lock then
			lock:Destroy()
		end

		if player.Character then
			setModelCanCollide(player.Character, false) -- inferred equivalent call
			player.Character.Parent = model
			player.Interaction.Enabled = true
		end

		for _, v7 in getDescendantsOfClass(model:FindFirstChild("Active"), "ParticleEmitter") do
			v7.Rate = 0
		end

		if Shaker then
			Shaker:Shake({ 5, 10, 0, 1.5 }, 0.5, 1, {
				position = model:GetPivot().Position,
				radius = 100
			})
		end
	end
})

if RunService:IsClient() then
	task.spawn(function()
		if workspace:WaitForChild("Type").Value == "Lobby" then
			runDoors(types.nights)
		end
	end)
end

return types