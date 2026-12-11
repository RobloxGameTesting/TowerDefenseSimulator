local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")

local BackroomsConfig = require(ReplicatedStorage.Shared.Data.BackroomsConfig)
local BackroomsLayout = require(ReplicatedStorage.Shared.Modules.BackroomsLayout)
local LightingController = require(ReplicatedStorage.Client.Controllers.Shared.LightingController)

local LocalPortalController = require(ReplicatedStorage.Client.Controllers.Shared.LocalPortalController)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local TwoBoneIK = require(ReplicatedStorage.Shared.Modules.TwoBoneIK)

local Floor = BackroomsLayout.Floor
local flat = BackroomsLayout.flat

local v = {
	{
		Upper = "RightUpperArm",
		Lower = "RightLowerArm",
		End = "RightHand",
		Side = 1,
		Forward = 5.5,
		Lateral = 3.4,
		Stride = 5,
		Group = 1,
		Arm = true
	},
	{
		Upper = "LeftUpperArm",
		Lower = "LeftLowerArm",
		End = "LeftHand",
		Side = -1,
		Forward = 5.5,
		Lateral = 3.4,
		Stride = 5,
		Group = 2,
		Arm = true
	},
	{
		Upper = "RightUpperLeg",
		Lower = "RightLowerLeg",
		End = "RightFoot",
		Side = 1,
		Forward = -2.2,
		Lateral = 2.6,
		Stride = 4,
		Group = 2,
		Arm = false
	},
	{
		Upper = "LeftUpperLeg",
		Lower = "LeftLowerLeg",
		End = "LeftFoot",
		Side = -1,
		Forward = -2.2,
		Lateral = 2.6,
		Stride = 4,
		Group = 1,
		Arm = false
	}
}

local v2 = { "rbxassetid://10396530900", "rbxassetid://10396531290", "rbxassetid://10396531672" }
local v3 = {
	"rbxassetid://85731596201394",
	"rbxassetid://96832287878492",
	"rbxassetid://132466950643723",
	"rbxassetid://86588865873392",
	"rbxassetid://91138387063897"
}

local v4 = {
	{ "HumanoidRootPart", "LowerTorso", "RootRigAttachment" },
	{ "LowerTorso", "UpperTorso", "WaistRigAttachment" },
	{ "UpperTorso", "Head", "NeckRigAttachment" },
	{ "UpperTorso", "RightUpperArm", "RightShoulderRigAttachment" },
	{ "RightUpperArm", "RightLowerArm", "RightElbowRigAttachment" },
	{ "RightLowerArm", "RightHand", "RightWristRigAttachment" },
	{ "UpperTorso", "LeftUpperArm", "LeftShoulderRigAttachment" },
	{ "LeftUpperArm", "LeftLowerArm", "LeftElbowRigAttachment" },
	{ "LeftLowerArm", "LeftHand", "LeftWristRigAttachment" },
	{ "LowerTorso", "RightUpperLeg", "RightHipRigAttachment" },
	{ "RightUpperLeg", "RightLowerLeg", "RightKneeRigAttachment" },
	{ "RightLowerLeg", "RightFoot", "RightAnkleRigAttachment" },
	{ "LowerTorso", "LeftUpperLeg", "LeftHipRigAttachment" },
	{ "LeftUpperLeg", "LeftLowerLeg", "LeftKneeRigAttachment" },
	{ "LeftLowerLeg", "LeftFoot", "LeftAnkleRigAttachment" }
}

local BackroomsController = {}

local LocalPlayer = Players.LocalPlayer
local v5 = {}
local v6 = nil
local v7 = nil
local v8 = nil
local v9 = {}
local v10 = nil
local ambientReverb = nil
local v11 = {
	Poolrooms = {
		{ Id = "rbxassetid://9116328602", Volume = 0.35 },
		{ Id = "rbxassetid://9120523922", Volume = 0.4 }
	},
	Level1 = {
		{ Id = "rbxassetid://9116328633", Volume = 0.45 }
	},
	Grasslands = {
		{ Id = "rbxassetid://9043358310", Volume = 0.5 }
	}
}

local v12 = {}
local channel = NewNetwork.Channel("Backrooms")
local value = nil
local v13 = false
local flag = false
local v14 = {}
local v15 = {
	Poolrooms = Enum.ReverbType.Hangar,
	Level1 = Enum.ReverbType.ParkingLot,
	Grasslands = Enum.ReverbType.Plain
}

local v16 = nil
local v17 = {}

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.IgnoreWater = true

local function setResetEnabled(flag2: boolean) -- 1 equivalent call inferred from this helper
	if v16 == not flag2 then
		return
	end

	if pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", flag2) then
		v16 = not flag2
	end
end

local function registerLamp(instance)
	local descendants = instance:IsA("BasePart") and { instance } or {}
	local instances = {}
	local colorsByInstance = {}

	for _, descendant in instance:GetDescendants() do
		table.insert(descendants, descendant)
	end

	for _, instance2 in descendants do
		if instance2:IsA("Light") or instance2:IsA("Beam") then
			table.insert(instances, instance2)
		elseif instance2:IsA("BasePart") and instance2.Material == Enum.Material.Neon then
			colorsByInstance[instance2] = instance2.Color
		end
	end

	local position

	if instance:IsA("Model") then
		position = instance:GetPivot().Position
	else
		position = not instance:IsA("BasePart") and Vector3.new(0, 0, 0) or instance.Position
	end

	v17[instance] = {
		Position = position,
		Lights = instances,
		Neon = colorsByInstance,
		Off = false
	}
end

local function setLamp(k, off: boolean)
	local v18 = v17[k]

	if not v18 or v18.Off == off then
		return
	end

	v18.Off = off

	for _, light in v18.Lights do
		light.Enabled = not off
	end

	for k2, color in v18.Neon do
		local material

		if off then
			material = Enum.Material.SmoothPlastic
		else
			material = Enum.Material.Neon
		end

		k2.Material = material

		if off then
			color = Color3.fromRGB(46, 44, 38)
		end

		k2.Color = color
	end
end

local function updateLamps(now: number, position: Vector3?)
	for k, v18 in v17 do
		local v19 = false

		if position and (v18.Position - position).Magnitude < 48 then
			local v20 = 1 - (v18.Position - position).Magnitude / 48
			local v21 = math.noise(now * 9, v18.Position.X * 0.13, v18.Position.Z * 0.13)
			v19 = 0.35 - v20 * 0.7 < v21
		elseif k:HasTag("BACKROOMS_FLICKER") then
			v19 = math.noise(now * 3.5, v18.Position.X * 0.21, v18.Position.Z * 0.21) > 0.32
		end

		setLamp(k, v19)
	end
end

local function allLamps(off: boolean, position: Vector3?, value2: number?)
	for k, v18 in v17 do
		if not position or (v18.Position - position).Magnitude < (value2 or 1e999) then
			setLamp(k, off)
		end
	end
end

local function playSound(soundId: string, parent, volume: number, value2: number?)
	local sound = Instance.new("Sound")
	sound.SoundId = soundId
	sound.Volume = volume
	sound.PlaybackSpeed = value2 or 1
	sound.Parent = parent
	sound:Play()
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	return sound
end

local function resetFrame(state) -- 2 equivalent calls inferred from this helper
	state.Frame = CFrame.fromMatrix(
		state.Position + Vector3.new(0, 3.2, 0),
		Vector3.new(1, 0, 0),
		-Vector3.new(0, 0, 1),
		Vector3.new(0, 1, 0)
	)

	for _, limb in state.Limbs do
		limb.Planted = nil
		limb.T = 1
	end
end

local function createStalker(instance)
	local userId = instance:GetAttribute("UserId")
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local backrooms = assets and assets:FindFirstChild("Backrooms")
	local stalkers = backrooms and backrooms:FindFirstChild("Stalkers")
	local model = stalkers and stalkers:FindFirstChild(`Stalker{userId}`)

	if typeof(userId) ~= "number" or not (model and model:IsA("Model")) then
		return nil
	end

	local clone = model:Clone()
	local partsByName = {}

	for _, part in clone:GetChildren() do
		if part:IsA("BasePart") then
			partsByName[part.Name] = part
		end
	end

	local joints = {}

	for _, v18 in v4 do
		local parent = partsByName[v18[1]]
		local child = partsByName[v18[2]]
		local attachment = parent and parent:FindFirstChild(v18[3])
		local attachment2 = child and child:FindFirstChild(v18[3])

		if not (attachment and attachment2 and attachment:IsA("Attachment") and attachment2:IsA("Attachment")) then
			continue
		end

		table.insert(joints, {
			Parent = parent,
			Child = child,
			C0 = attachment.CFrame,
			C1 = attachment2.CFrame:Inverse()
		})
	end

	local followers = {}

	for _, part in clone:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		local follow = part:GetAttribute("Follow")
		local follow2 = follow and partsByName[follow]

		if follow2 then
			table.insert(followers, {
				Part = part,
				Follow = follow2,
				Offset = follow2.CFrame:Inverse() * part.CFrame
			})
		end
	end

	local jointBy = {}

	for _, v18 in joints do
		jointBy[v18.Child.Name] = v18
	end

	local limbs = {}

	for _, chain in v do
		local shoulder = jointBy[chain.Upper]
		local elbow = jointBy[chain.Lower]
		local wrist = jointBy[chain.End]

		if shoulder and elbow and wrist then
			table.insert(limbs, {
				Chain = chain,
				Shoulder = shoulder,
				Elbow = elbow,
				Wrist = wrist,
				UpperLength = (shoulder.C1:Inverse().Position - elbow.C0.Position).Magnitude,
				LowerLength = (elbow.C1:Inverse().Position - wrist.C0.Position).Magnitude,
				Planted = nil,
				From = Vector3.new(0, 0, 0),
				To = Vector3.new(0, 0, 0),
				T = 1
			})
		end
	end

	local humanoidRootPart = partsByName.HumanoidRootPart

	if not (humanoidRootPart and jointBy.LowerTorso and jointBy.UpperTorso and jointBy.Head) then
		clone:Destroy()
		return nil
	end

	local _, yaw = instance.CFrame:ToOrientation()
	local v18 = {
		Hitbox = instance,
		Floor = instance.Name,
		UserId = userId,
		Model = clone,
		JointBy = jointBy,
		Limbs = limbs,
		Frame = CFrame.identity,
		Forward = -Vector3.new(0, 0, 1),
		Root = humanoidRootPart,
		Parts = partsByName,
		Joints = joints,
		Followers = followers,
		RestHeight = humanoidRootPart:GetAttribute("RestHeight") or 7,
		Position = flat(instance.Position),
		Yaw = yaw,
		Phase = 0,
		Twitch = nil,
		LastStomp = 0,
		LastWatch = 0,
		Mode = instance:GetAttribute("Mode"),
		Climb = instance:GetAttribute("Climb"),
		Dropping = instance:GetAttribute("Dropping") == true,
		Watched = false,
		LastMode = instance:GetAttribute("Mode"),
		WasDropping = instance:GetAttribute("Dropping") == true
	}
	resetFrame(v18) -- inferred equivalent call
	clone:PivotTo(CFrame.new(v18.Position + Vector3.new(0, 1, 0) * v18.RestHeight))
	clone.Parent = workspace
	return v18
end

local function destroyVisual(p) -- 2 equivalent calls inferred from this helper
	local v18 = v5[p]

	if v18 then
		v5[p] = nil

		if v8 == v18 then
			v18.Orphaned = true
		else
			v18.Model:Destroy()
		end
	end
end

local function rootFrame(data, p: number) -- 4 equivalent calls inferred from this helper
	return CFrame.new(data.Position.X, Floor + data.RestHeight + p, data.Position.Z) * CFrame.Angles(0, data.Yaw, 0)
end

local function applyFrames(p, items)
	local parts = {}
	local v18 = {}

	for k, item in items do
		local part = p.Parts[k]

		if not part then
			continue
		end

		table.insert(parts, part)
		table.insert(v18, item)
	end

	for _, follower in p.Followers do
		local item = items[follower.Follow.Name]

		if not item then
			continue
		end

		table.insert(parts, follower.Part)
		table.insert(v18, item * follower.Offset)
	end

	workspace:BulkMoveTo(parts, v18, Enum.BulkMoveMode.FireCFrameChanged)
end

local function solve(state, humanoidRootPart: CFrame, p, vector3: Vector3?)
	local v18 = { HumanoidRootPart = humanoidRootPart }

	for _, joint in state.Joints do
		local v19 = v18[joint.Parent.Name]
		local name = joint.Child.Name
		local v20 = p[name] or CFrame.identity

		if name == "Head" and vector3 then
			local cframe = v19 * joint.C0
			local vectorToObjectSpace = cframe:VectorToObjectSpace((vector3 - cframe.Position).Unit)
			local v21 = math.clamp(math.atan2(-vectorToObjectSpace.X, -vectorToObjectSpace.Z), -1.4, 1.4)
			local v22 = math.clamp(math.asin((math.clamp(vectorToObjectSpace.Y, -1, 1))), -0.8, 0.9)
			v20 = CFrame.Angles(0, v21, 0) * CFrame.Angles(v22, 0, 0) * v20
		end

		if state.Twitch and state.Twitch.Joint == name then
			v20 *= state.Twitch.Angle
		end

		v18[name] = v19 * joint.C0 * v20 * joint.C1
	end

	applyFrames(state, v18)
end

local function standPose()
	return {
		UpperTorso = CFrame.Angles(-0.12, 0, 0.05),
		Head = CFrame.Angles(0, 0, 0.35),
		RightUpperArm = CFrame.Angles(0.08, 0, 0.06),
		LeftUpperArm = CFrame.Angles(0.04, 0, -0.06),
		RightLowerArm = CFrame.Angles(0.1, 0, 0),
		LeftLowerArm = CFrame.Angles(0.1, 0, 0),
		RightHand = CFrame.Angles(0.2, 0, 0),
		LeftHand = CFrame.Angles(0.2, 0, 0)
	}
end

local function lungePose(value2: number)
	local v18 = (math.clamp)(value2, 0, 1)
	return {
		UpperTorso = CFrame.Angles(v18 * -0.35, 0, 0),
		Head = CFrame.Angles(0.35, 0, 0.5 - v18 * 0.3),
		RightUpperArm = CFrame.Angles(v18 * 0.4 + 1.4, 0, 1.1 - v18 * 0.9),
		RightLowerArm = CFrame.Angles(v18 * 0.5, 0, 0),
		RightHand = CFrame.Angles(0.4, 0, 0),
		LeftUpperArm = CFrame.Angles(v18 * 0.4 + 1.4, 0, v18 * 0.9 + -1.1),
		LeftLowerArm = CFrame.Angles(v18 * 0.5, 0, 0),
		LeftHand = CFrame.Angles(0.4, 0, 0),
		RightUpperLeg = CFrame.Angles(0.3, 0, 0),
		LeftUpperLeg = CFrame.Angles(-0.2, 0, 0)
	}
end

local function getCharacterRoot() -- 2 equivalent calls inferred from this helper
	local character = LocalPlayer.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

local function isWatched(state): boolean
	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return false
	end

	raycastParams.FilterDescendantsInstances = { state.Model, LocalPlayer.Character }
	local v18 = {
		state.Parts.Head and state.Parts.Head.Position,
		state.Parts.UpperTorso and state.Parts.UpperTorso.Position,
		state.Parts.LowerTorso and state.Parts.LowerTorso.Position,
		state.Parts.RightHand and state.Parts.RightHand.Position,
		state.Parts.LeftHand and state.Parts.LeftHand.Position
	}

	local position = currentCamera.CFrame.Position

	for _, v19 in v18 do
		if not v19 then
			continue
		end

		local worldToViewportPoint, v20 = currentCamera:WorldToViewportPoint(v19)

		if
			v20
			and worldToViewportPoint.Z > 0
			and worldToViewportPoint.Z < 260
			and not workspace:Raycast(position, v19 - position, raycastParams)
		then
			return true
		end
	end

	return false
end

local function jumpscaresAllowed() -- 2 equivalent calls inferred from this helper
	return BackroomsConfig.JumpscaresEnabled or table.find(BackroomsConfig.JumpscareUserIds, LocalPlayer.UserId) ~= nil
end

local function moveTo(instance, cframe: CFrame)
	LocalPortalController.Teleport(instance:GetPivot(), cframe, {
		UseEffects = false,
		ApplyRotation = false
	})

	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")

	if humanoidRootPart and humanoidRootPart:IsA("BasePart") then
		humanoidRootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	end
end

local function sendToEntrance(p)
	local backrooms = workspace:FindFirstChild("Lobby") and workspace.Lobby:FindFirstChild("Backrooms")
	local intp = backrooms and backrooms:FindFirstChild("INTP")

	if p and intp and intp:IsA("BasePart") then
		moveTo(p, intp.CFrame + Vector3.new(0, 3, 0))
	end
end

local function land(p, vector3: Vector3?) -- 2 equivalent calls inferred from this helper
	if vector3 then
		moveTo(p, CFrame.new(vector3 + Vector3.new(0, 3, 0)))
	else
		sendToEntrance(p)
	end
end

local function playScare(state, vector3: Vector3?, flag2: boolean, flag3: boolean, parent, p, object, parent2)
	local position = parent2.Position
	local v18 = Vector3.new(position.X - state.Frame.Position.X, 0, position.Z - state.Frame.Position.Z)

	if v18.Magnitude < 0.1 then
		v18 = -parent.CFrame.LookVector * Vector3.new(1, 0, 1)
	end

	local v19 = not (v18.Magnitude > 0.01) and Vector3.new(0, 0, -1) or v18.Unit
	state.Position = flat(position) - v19 * 5
	state.Yaw = math.atan2(-v19.X, -v19.Z)
	local vector3_2 = Vector3.new(-v19.Z, 0, v19.X)
	local midpoint = (state.Position + flat(position)) / 2
	local v20 = midpoint + vector3_2 * 16 - v19 * 4 + Vector3.new(0, 7, 0)
	parent.CameraType = Enum.CameraType.Scriptable
	parent.CFrame = CFrame.lookAt(v20, midpoint + Vector3.new(0, 5, 0))

	local backroomsCatch = Instance.new("ColorCorrectionEffect")
	backroomsCatch.Name = "BackroomsCatch"
	backroomsCatch:AddTag("DONT_TOUCH")
	backroomsCatch.Parent = Lighting

	if flag3 then
		playSound("rbxassetid://935829907", parent, 2, 1.05)
		backroomsCatch.Contrast = 0.4
		backroomsCatch.Saturation = -0.5
	end

	local lastTime = os.clock()

	while os.clock() - lastTime < 0.45 do
		local v21 = (os.clock() - lastTime) / 0.45
		solve(state, rootFrame(state, 0), lungePose(v21 * 0.6), position + Vector3.new(0, 2, 0)) -- inferred equivalent call

		if flag3 and math.random() < 0.3 then
			allLamps(math.random() < 0.5, position, 60)
		end

		RunService.RenderStepped:Wait()
	end

	object.PlatformStand = true
	parent2.AssemblyLinearVelocity = v19 * 95 + Vector3.new(0, 38, 0)
	parent2.AssemblyAngularVelocity = Vector3.new(math.random(-12, 12), math.random(-6, 6), math.random(-12, 12))
	playSound(v2[math.random(1, #v2)], parent2, flag3 and 1.6 or 0.9, 0.8)

	local lastTime2 = os.clock()

	while os.clock() - lastTime2 < 1.7 do
		local v21 = math.min(1, (os.clock() - lastTime2) / 0.25)
		solve(state, rootFrame(state, 0), lungePose(v21 * 0.4 + 0.6), parent2.Position) -- inferred equivalent call
		v20 = v20:Lerp(parent2.Position + vector3_2 * 18 + Vector3.new(0, 8, 0), 0.06)
		parent.CFrame = CFrame.lookAt(v20, parent2.Position)
		RunService.RenderStepped:Wait()
	end

	for k, _ in v17 do
		setLamp(k, false)
	end

	for i = 1, 15 do
		backroomsCatch.Brightness = -i / 15
		task.wait(0.03)
	end

	object.PlatformStand = false
	parent2.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	parent2.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
	parent.CameraType = Enum.CameraType.Custom

	if not flag2 then
		land(p, vector3) -- inferred equivalent call
		object:ChangeState(Enum.HumanoidStateType.GettingUp)
	end

	task.wait(0.3)

	for i = 1, 20 do
		backroomsCatch.Brightness = i / 20 + -1
		task.wait(0.04)
	end

	backroomsCatch:Destroy()
end

local function scare(p, vector3: Vector3?, flag2: boolean, flag3: boolean)
	if v8 then
		return
	end

	local currentCamera = workspace.CurrentCamera
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local characterRoot = getCharacterRoot() -- inferred equivalent call

	if not (currentCamera and character and humanoid and characterRoot) then
		return
	end

	v8 = p
	character:SetAttribute("MovementLocked", true)
	local success, result = pcall(
		playScare,
		p,
		vector3,
		flag2,
		flag3 or jumpscaresAllowed(), -- inferred equivalent call
		currentCamera,
		character,
		humanoid,
		characterRoot
	)

	if not success then
		warn(`Backrooms scare failed: {result}`)
		local backroomsCatch = Lighting:FindFirstChild("BackroomsCatch")

		if backroomsCatch then
			backroomsCatch:Destroy()
		end

		humanoid.PlatformStand = false
		currentCamera.CameraType = Enum.CameraType.Custom

		for k, _ in v17 do
			setLamp(k, false)
		end
	end

	character:SetAttribute("MovementLocked", nil)
	v8 = nil

	if p.Orphaned then
		p.Model:Destroy()
	end
end

local function findSurface(data, vector: Vector3)
	local vector3 = Vector3.new(data.Position.X, Floor, data.Position.Z)
	local climb = data.Climb

	if data.Dropping or climb ~= "Wall" and climb ~= "Ceiling" or data.Floor == "Grasslands" then
		return vector3, Vector3.new(0, 1, 0)
	end

	if climb == "Ceiling" then
		return
			Vector3.new(data.Position.X, BackroomsLayout.ceilingAt(data.Position), data.Position.Z),
			-Vector3.new(0, 1, 0)
	end

	raycastParams.FilterDescendantsInstances = { data.Model, LocalPlayer.Character }
	local vector3_2 = Vector3.new(data.Position.X, Floor + 7, data.Position.Z)
	local vector3_3 = Vector3.new(-vector.Z, 0, vector.X)
	local v18 = nil

	for _, v19 in { vector3_3, -vector3_3 } do
		local raycastResult = workspace:Raycast(vector3_2, v19 * 18, raycastParams)

		if not (raycastResult and math.abs(raycastResult.Normal.Y) < 0.3 and (not v18 or raycastResult.Distance < v18.Distance)) then
			continue
		end

		v18 = raycastResult
	end

	if v18 then
		return v18.Position, v18.Normal
	end

	return vector3, Vector3.new(0, 1, 0)
end

local function stomp(state)
	local now = os.clock()

	if now - state.LastStomp < 0.18 then
		return
	end

	state.LastStomp = now
	local playSound_2 = playSound(
		v3[math.random(1, #v3)],
		state.Root,
		0.55 * (0.85 + math.random() * 0.3),
		0.94 + math.random() * 0.12
	)

	playSound_2.RollOffMaxDistance = 120
end

local function crawl(state, p: number, vector: Vector3, flag2: boolean, position: Vector3?)
	local surface, vector2 = findSurface(state, vector)
	local v18 = vector - vector2 * vector:Dot(vector2)

	if v18.Magnitude < 0.1 then
		v18 = state.Forward - vector2 * state.Forward:Dot(vector2)
	end

	if v18.Magnitude < 0.1 then
		v18 = vector2:Cross(Vector3.new(1, 0, 0))
	end

	local unit = v18.Unit
	state.Forward = unit

	if flag2 then
		state.Phase += p * 9
	end

	local v19 = not flag2 and 0 or math.abs((math.sin(state.Phase))) * 0.35
	local cframe = CFrame.fromMatrix(surface + vector2 * (v19 + 3.2), unit:Cross(vector2), unit, vector2)

	state.Frame = state.Frame:Lerp(cframe, (math.min(1, p * (state.Dropping and 14 or 8))))

	local frame = state.Frame
	local zVector = frame.ZVector
	local yVector = frame.YVector
	local xVector = frame.XVector

	local v20 = not flag2 and 0 or math.sin(state.Phase) * 0.12
	local upperTorso2 = frame * CFrame.Angles(0, v20, 0)

	local upperTorso = state.JointBy.UpperTorso
	local lowerTorso2 = upperTorso2 * (upperTorso.C0 * upperTorso.C1):Inverse() * CFrame.Angles(0, -v20 * 1.5, 0)

	local lowerTorso = state.JointBy.LowerTorso
	local v21 = {
		["UpperTorso"] = upperTorso2,
		LowerTorso = lowerTorso2,
		HumanoidRootPart = lowerTorso2 * (lowerTorso.C0 * lowerTorso.C1):Inverse()
	}
	local head = state.JointBy.Head
	local position2 = (upperTorso2 * head.C0).Position
	local cframe2 = CFrame.lookAt(position2, position2 + yVector * 4 - zVector * 0.8, zVector)

	if position then
		cframe2 = cframe2:Lerp(CFrame.lookAt(position2, position, zVector), 0.85)
	end

	if state.Twitch and state.Twitch.Joint == "Head" then
		cframe2 *= state.Twitch.Angle
	end

	v21.Head = cframe2 * head.C1

	local v22 = frame.Position - zVector * (v19 + 3.2)
	local v23 = { false, false }

	for _, limb in state.Limbs do
		if limb.T < 1 then
			v23[limb.Chain.Group] = true
		end
	end

	for _, limb in state.Limbs do
		local chain = limb.Chain
		local v24 = v22 + yVector * chain.Forward + xVector * chain.Lateral * chain.Side

		if flag2 then
			v24 += yVector * chain.Stride * 0.45
		end

		if not limb.Planted then
			limb.Planted = v24
		end

		local from = limb.Planted
		local v25 = math.abs(((from - v22):Dot(zVector))) > 1.5
		local v26 = chain.Group == 1 and 2 or 1

		if limb.T >= 1 and ((from - v24).Magnitude > chain.Stride and not v23[v26] or v25) then
			limb.From = from
			limb.To = v24
			limb.T = 0
			v23[chain.Group] = true
		end

		if limb.T < 1 then
			limb.T = math.min(1, limb.T + p / 0.11)
			from = limb.From:Lerp(limb.To, limb.T) + zVector * math.sin(3.141592653589793 * limb.T) * 1.8

			if limb.T >= 1 then
				limb.Planted = limb.To

				if flag2 then
					stomp(state)
				end
			end
		end

		if state.Twitch and state.Twitch.Joint == chain.End then
			from += state.Twitch.Angle.LookVector * 1.2
		end

		local position3 = (v21[limb.Shoulder.Parent.Name] * limb.Shoulder.C0).Position
		local v27

		if chain.Arm then
			v27 = zVector * 1.2 + xVector * chain.Side * 0.6 - yVector * 0.3
		else
			v27 = zVector + yVector * 0.4 + xVector * chain.Side * 0.4
		end

		local v28 = from + zVector * 0.45

		local solve2, v29 = TwoBoneIK.solve(position3, v28, limb.UpperLength, limb.LowerLength, v27)
		v21[chain.Upper] = TwoBoneIK.segment(position3, solve2, limb.Shoulder.C1:Inverse().Position, v27)
		v21[chain.Lower] = TwoBoneIK.segment(solve2, v29, limb.Elbow.C1:Inverse().Position, v27)
		local cframe3

		if chain.Arm then
			cframe3 = CFrame.fromMatrix(Vector3.new(0, 0, 0), -xVector, -yVector, zVector)
		else
			cframe3 = CFrame.fromMatrix(Vector3.new(0, 0, 0), xVector, zVector, -yVector)
		end

		v21[chain.End] = cframe3 + (v29 - cframe3:VectorToWorldSpace(limb.Wrist.C1:Inverse().Position))
	end

	applyFrames(state, v21)
end

local function victimPosition(state)
	local playerByUserId = Players:GetPlayerByUserId(state.Hitbox:GetAttribute("Victim") or 0)
	local character = playerByUserId and playerByUserId.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

	if humanoidRootPart and humanoidRootPart:IsA("BasePart") then
		return humanoidRootPart.Position
	end

	return nil
end

local function twitch(state, p: number, lastWatch: number)
	if state.Twitch and lastWatch <= state.Twitch.Until then
		return
	end

	if math.random() < p * 2.5 then
		local v18 = { "Head", "RightHand", "LeftHand", "RightFoot", "LeftFoot" }
		state.Twitch = {
			Joint = v18[math.random(1, #v18)],
			Angle = CFrame.Angles((math.random() - 0.5) * 0.9, (math.random() - 0.5) * 0.9, (math.random() - 0.5) * 0.9),
			Until = lastWatch + 0.06 + math.random() * 0.12
		}
	else
		state.Twitch = nil
	end
end

local function cue(state, p, p2: string?)
	local v18

	if state.Mode == "Angry" then
		v18 = state.LastMode ~= "Angry"
	else
		v18 = false
	end

	local v19 = state.Dropping and not state.WasDropping

	if v19 then
		if state.Mode == "Angry" then
			v19 = false
		else
			v19 = state.Climb == "Ceiling"
		end
	end

	local v20

	if p2 == state.Floor then
		v20 = (state.Position - flat(p.Position)).Magnitude < 60
	else
		v20 = false
	end

	if (v18 or v19) and v20 and jumpscaresAllowed() then -- inferred equivalent call
		playSound(v2[math.random(1, #v2)], state.Root, 1.4, v18 and 0.7 or 1)
	end

	state.LastMode = state.Mode
	state.WasDropping = state.Dropping
end

local function render(state, p: number, lastWatch: number, p2, p3: string?)
	local hitbox = state.Hitbox
	local position3 = flat(hitbox.Position)
	local position = state.Position

	if (position3 - position).Magnitude > 30 then
		state.Position = position3
		resetFrame(state) -- inferred equivalent call
	else
		state.Position = position:Lerp(position3, (math.min(1, p * 10)))
	end

	local _, yaw = hitbox.CFrame:ToOrientation()
	state.Yaw = yaw
	state.Mode = hitbox:GetAttribute("Mode")
	state.Climb = hitbox:GetAttribute("Climb")
	state.Dropping = hitbox:GetAttribute("Dropping") == true
	state.Watched = hitbox:GetAttribute("Watched") == true
	cue(state, p2, p3)

	local mode = state.Mode

	if mode == "Ambush" then
		state.Twitch = nil
		solve(state, rootFrame(state, 0), standPose(), nil) -- inferred equivalent call
	elseif mode == "Catch" then
		state.Twitch = nil
		solve(state, rootFrame(state, 0), lungePose(1), victimPosition(state)) -- inferred equivalent call
	else
		local currentCamera = workspace.CurrentCamera
		local v18

		if p3 == state.Floor and currentCamera ~= nil and (state.Watched or lastWatch - state.LastWatch > 0.2) then
			v18 = isWatched(state)
		else
			v18 = false
		end

		if v18 and lastWatch - state.LastWatch > 0.2 then
			state.LastWatch = lastWatch
			channel:fireServer("Watch", state.Floor)
		end

		local position2 = nil

		if state.Watched then
			twitch(state, p, lastWatch)

			if v18 then
				position2 = currentCamera.CFrame.Position
			end
		else
			state.Twitch = nil
		end

		local v19 = state.Position - position
		local magnitude = v19.Magnitude
		local v20 = p * 1.5 < magnitude
		local v21 = if v20 then v19.Unit else state.Forward
		crawl(state, p, v21, v20, position2)
	end
end

local function visualFor(part, p: number)
	local v18 = v5[part]

	if v18 and v18.UserId ~= part:GetAttribute("UserId") and v8 ~= v18 then
		destroyVisual(part) -- inferred equivalent call
		v18 = nil
	end

	if v18 or p - (v9[part] or -1e999) < 1 then
		return v18
	end

	local stalker = createStalker(part)
	v5[part] = stalker

	if stalker then
		p = nil
	end

	v9[part] = p
	return stalker
end

local function updateHunters(p: number, now: number, characterRoot, p2: string?)
	local v18 = v6

	if not v18 then
		return nil
	end

	local v19 = characterRoot and flat(characterRoot.Position)
	local v20 = 1e999
	local v21 = nil

	for _, part in v18:GetChildren() do
		if not part:IsA("BasePart") then
			continue
		end

		if v19 and characterRoot and p2 and not ((flat(part.Position) - v19).Magnitude > 320) then
			local v22 = visualFor(part, now)

			if v22 and v8 ~= v22 then
				local magnitude = (v22.Position - v19).Magnitude
				render(v22, p, now, characterRoot, p2)

				if v22.Floor == p2 and magnitude < v20 then
					v21 = v22
					v20 = magnitude
				end
			end
		else
			local v22 = v5[part]

			if v22 and v22 ~= v8 then
				destroyVisual(part) -- inferred equivalent call
			end
		end
	end

	return v21
end

local function setDoor(instance, open: boolean)
	local tSync = instance:FindFirstChild("TSync")
	local glow = tSync and tSync:FindFirstChild("Glow")
	local v18 = v14[instance]

	if not tSync or not glow or not glow:IsA("BasePart") or not v18 or v18.Busy then
		return
	end

	v18.Busy = true
	v18.Open = open
	local v19 = glow.CFrame * glow:GetAttribute("Offset"):Inverse()
	local surfaceLight = glow:FindFirstChildOfClass("SurfaceLight")
	local beacon = tSync:FindFirstChild("Beacon")

	local parts = {}
	local parts2 = {}
	local v20 = nil

	for _, part in tSync:GetChildren() do
		if not part:IsA("BasePart") then
			continue
		end

		if part:GetAttribute("Leaf") then
			table.insert(parts, part)
		end

		if part.Name ~= "Status" then
			continue
		end

		table.insert(parts2, part)

		if not part:GetAttribute("Leaf") then
			v20 = part
		end
	end

	local function setStatus(color: Color3) -- 2 equivalent calls inferred from this helper
		for _, v21 in parts2 do
			v21.Color = color
		end
	end

	if open then
		if v20 then
			playSound("rbxassetid://9114285303", v20, 0.7)

			for _ = 1, 3 do
				v20.Color = Color3.fromRGB(255, 176, 40)
				task.wait(0.12)
				v20.Color = Color3.fromRGB(40, 40, 40)
				task.wait(0.1)
			end
		end

		setStatus(Color3.fromRGB(60, 255, 140)) -- inferred equivalent call
		playSound("rbxassetid://9113059926", glow, 0.9)

		if beacon then
			local spotLight = beacon:FindFirstChildOfClass("SpotLight")
			local cframe = v19 * beacon:GetAttribute("Offset")

			if spotLight then
				spotLight.Brightness = 5
			end

			task.spawn(function()
				local lastTime = os.clock()

				while os.clock() - lastTime < 2.2 and beacon.Parent do
					beacon.CFrame = cframe * CFrame.Angles(0, (os.clock() - lastTime) * 9, 0)
					RunService.RenderStepped:Wait()
				end

				beacon.CFrame = cframe

				if spotLight then
					spotLight.Brightness = 0
				end
			end)
		end

		for _, v21 in parts do
			local steam = v21:FindFirstChild("Steam")
			local particleEmitter = steam and steam:FindFirstChildOfClass("ParticleEmitter")

			if particleEmitter then
				particleEmitter:Emit(18)
			end
		end

		task.wait(0.25)
	else
		setStatus(Color3.fromRGB(255, 52, 40)) -- inferred equivalent call
	end

	local tweenInfo = TweenInfo.new(open and 1.1 or 0.8, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
	local v21 = playSound("rbxassetid://9119207863", glow, 0.8, open and 1.15 or 1.3)
	task.delay(tweenInfo.Time * 0.8, function()
		if v21.Parent then
			TweenService:Create(v21, TweenInfo.new(0.35), { Volume = 0 }):Play()
			task.delay(0.4, function()
				v21:Destroy()
			end)
		end
	end)

	if not open then
		task.delay(tweenInfo.Time * 0.9, function()
			if glow.Parent then
				playSound("rbxassetid://9120371080", glow, 0.8, 0.8)
			end
		end)
	end

	for _, v22 in parts do
		local leaf = v22:GetAttribute("Leaf")
		TweenService:Create(v22, tweenInfo, {
			CFrame = v19 * v22:GetAttribute("Offset") * CFrame.new(not open and 0 or leaf * 3.35, 0, 0)
		}):Play()
	end

	if surfaceLight then
		TweenService:Create(surfaceLight, tweenInfo, {
			Brightness = open and 3 or 0
		}):Play()
	end

	task.wait(tweenInfo.Time)
	v18.Busy = false
end

local function updateDoors(characterRoot)
	for _, v18 in CollectionService:GetTagged("TSYNC_DOOR") do
		local tSync = v18:FindFirstChild("TSync")
		local glow = tSync and tSync:FindFirstChild("Glow")

		if not (glow and glow:IsA("BasePart")) then
			continue
		end

		local v19 = v14[v18]

		if not v19 then
			v19 = { Open = false, Busy = false }
			v14[v18] = v19
		end

		if v19.Busy then
			continue
		end

		local magnitude = (characterRoot.Position - glow.Position).Magnitude

		if v19.Open or not (magnitude < 15) then
			if v19.Open and magnitude > 22 then
				task.spawn(setDoor, v18, false)
			end
		else
			task.spawn(setDoor, v18, true)
		end
	end
end

local function ambienceLayers(k: string)
	local result = v12[k]

	if result then
		return result
	end

	result = {}

	for _, v18 in v11[k] do
		local sound = Instance.new("Sound")
		sound.Name = `BackroomsAmbience{k}`
		sound.SoundId = v18.Id
		sound.Looped = true
		sound.Volume = 0
		sound.Parent = SoundService
		table.insert(result, sound)
	end

	v12[k] = result

	return result
end

local function updateAmbience(dt: number, characterRoot, p: string?, p2)
	local total = 1

	if p2 and characterRoot then
		local v18 = 1 - math.clamp(((p2.Position - characterRoot.Position).Magnitude - 10) / 80, 0, 1)
		total += v18 * v18
	end

	local v18 = math.min(1, dt * 1.5)

	for k, v19 in v11 do
		local v20 = k == p

		if not (v20 or v12[k]) then
			continue
		end

		for k2, v21 in ambienceLayers(k) do
			local v22 = not v20 and 0 or v19[k2].Volume * total
			v21.Volume += (v22 - v21.Volume) * v18

			if v20 and not v21.IsPlaying then
				v21:Play()
			elseif not v20 and v21.IsPlaying and v21.Volume < 0.01 then
				v21:Pause()
			end
		end
	end
end

local function registerProfiles()
	if not LightingController.GetProfile("Poolrooms") then
		local atmosphere = Instance.new("Atmosphere")
		atmosphere.Density = 0.3
		atmosphere.Offset = 0
		atmosphere.Color = Color3.fromRGB(150, 176, 180)
		atmosphere.Decay = Color3.fromRGB(70, 96, 104)
		atmosphere.Glare = 0
		atmosphere.Haze = 0.5
		local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
		colorCorrectionEffect.Saturation = -0.2
		colorCorrectionEffect.Contrast = 0.08
		colorCorrectionEffect.Brightness = -0.02
		colorCorrectionEffect.TintColor = Color3.fromRGB(222, 236, 238)
		LightingController.Profiles.Poolrooms = {
			Ambient = Color3.fromRGB(62, 74, 76),
			OutdoorAmbient = Color3.fromRGB(84, 98, 100),
			Brightness = 0,
			ColorShift_Bottom = Color3.new(),
			ColorShift_Top = Color3.new(),
			ExposureCompensation = -0.35,
			EnvironmentDiffuseScale = 0.15,
			EnvironmentSpecularScale = 0.4,
			GlobalShadows = true,
			Custom = { atmosphere, colorCorrectionEffect }
		}
	end

	if not LightingController.GetProfile("Level1") then
		local atmosphere = Instance.new("Atmosphere")
		atmosphere.Density = 0.38
		atmosphere.Offset = 0
		atmosphere.Color = Color3.fromRGB(120, 120, 114)
		atmosphere.Decay = Color3.fromRGB(70, 70, 66)
		atmosphere.Glare = 0
		atmosphere.Haze = 1.2
		local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
		colorCorrectionEffect.Saturation = -0.3
		colorCorrectionEffect.Contrast = 0.1
		colorCorrectionEffect.Brightness = -0.03
		colorCorrectionEffect.TintColor = Color3.fromRGB(236, 236, 226)
		LightingController.Profiles.Level1 = {
			Ambient = Color3.fromRGB(78, 78, 72),
			OutdoorAmbient = Color3.fromRGB(90, 90, 84),
			Brightness = 0,
			ClockTime = 0,
			ExposureCompensation = -0.2,
			EnvironmentDiffuseScale = 0.1,
			EnvironmentSpecularScale = 0.3,
			GlobalShadows = true,
			Custom = { atmosphere, colorCorrectionEffect }
		}
	end

	if not LightingController.GetProfile("Grasslands") then
		local atmosphere = Instance.new("Atmosphere")
		atmosphere.Density = 0.44
		atmosphere.Offset = 0.1
		atmosphere.Color = Color3.fromRGB(200, 206, 204)
		atmosphere.Decay = Color3.fromRGB(150, 160, 158)
		atmosphere.Glare = 0
		atmosphere.Haze = 2.4
		local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
		colorCorrectionEffect.Saturation = -0.35
		colorCorrectionEffect.Contrast = 0.06
		colorCorrectionEffect.TintColor = Color3.fromRGB(234, 240, 236)
		LightingController.Profiles.Grasslands = {
			Ambient = Color3.fromRGB(118, 122, 116),
			OutdoorAmbient = Color3.fromRGB(150, 154, 146),
			Brightness = 1.4,
			ClockTime = 15,
			ExposureCompensation = 0,
			EnvironmentDiffuseScale = 0.6,
			EnvironmentSpecularScale = 0.4,
			GlobalShadows = true,
			Custom = { atmosphere, colorCorrectionEffect }
		}
	end
end

local function updateZone(p: string?)
	if p == v10 then
		return
	end

	v10 = p
	local currentProfile = LightingController.CurrentProfile
	local v18 = p and BackroomsLayout.Levels[p]
	local profile = v18 and v18.Profile
	local v19 = false

	for _, level in BackroomsLayout.Levels do
		if level.Profile == currentProfile then
			v19 = true
		end
	end

	if profile and v19 and currentProfile ~= profile and LightingController.GetProfile(profile) then
		LightingController.ApplyProfile(profile, true)
	end

	local ambientReverb2 = p and v15[p]

	if ambientReverb2 then
		ambientReverb = ambientReverb or SoundService.AmbientReverb
		SoundService.AmbientReverb = ambientReverb2
	elseif ambientReverb then
		SoundService.AmbientReverb = ambientReverb
		ambientReverb = nil
	end
end

local function loadLayout(child) -- 1 equivalent call inferred from this helper
	local seed = child:GetAttribute("Seed")

	if typeof(seed) == "number" then
		v7 = BackroomsLayout.attempt(seed)
	end
end

local function onCaught(childName, p, p2, p3)
	if v8 or type(childName) ~= "string" then
		return
	end

	if typeof(p) ~= "Vector3" then
		p = nil
	end

	local part = v6 and v6:FindFirstChild(childName)
	local v18

	if part and part:IsA("BasePart") then
		v18 = visualFor(part, os.clock())
	end

	if v18 then
		task.spawn(scare, v18, p, p2 == true, p3 == true)
	elseif p2 ~= true and LocalPlayer.Character then
		land(LocalPlayer.Character, p) -- inferred equivalent call
	end
end

local function spawnIn(p: string) -- 2 equivalent calls inferred from this helper
	local v18 = v7 and BackroomsLayout.spawnsIn(v7, p)[1]

	if v18 then
		return (CFrame.new(v18 + Vector3.new(0, 3, 0)))
	end

	return nil
end

local v18 = false

local function rescueFall(characterRoot)
	local position = characterRoot.Position
	local sectionAt = BackroomsLayout.sectionAt(position)
	local character = LocalPlayer.Character

	if not v18 and not v8 and sectionAt and character then
		local y = position.Y

		if not (Floor - 25 < y) then
			v18 = true
			task.spawn(function()
				local v19

				if sectionAt == "Grasslands" then
					v19 = CFrame.new(position.X, Floor + 6, position.Z)
				else
					v19 = spawnIn(sectionAt) -- inferred equivalent call
				end

				if v19 then
					moveTo(character, v19)
				else
					sendToEntrance(character)
				end

				v18 = false
			end)
		end
	end
end

function BackroomsController.Enter(value2: string?)
	local character = LocalPlayer.Character
	local backrooms = workspace:FindFirstChild("Lobby") and workspace.Lobby:FindFirstChild("Backrooms")
	local intp = backrooms and backrooms:FindFirstChild("INTP")

	if not (character and intp and intp:IsA("BasePart")) then
		return false, "Backrooms or character not found."
	end

	local v19 = intp.CFrame + Vector3.new(0, 3, 0)

	if value2 and value2 ~= "hub" then
		if not v7 then
			return false, "Backrooms layout has not generated yet."
		end

		if value2 == "exit" then
			local exit = v7.Exit
			local vector3 = Vector3.new(exit.X + exit.NX * 14, Floor + 3, exit.Z + exit.NZ * 14)
			v19 = CFrame.lookAt(vector3, (Vector3.new(exit.X, vector3.Y, exit.Z)))
		elseif value2 == "grass" then
			local grasslands = BackroomsLayout.Grasslands
			v19 = CFrame.new((grasslands.X0 + grasslands.X1) / 2, Floor + 4, (grasslands.Z0 + grasslands.Z1) / 2)
		else
			v19 = spawnIn(value2 == "pool" and "Poolrooms" or value2 == "level1" and "Level1" or "Level0") or v19 -- inferred equivalent call
		end
	end

	LightingController.ApplyProfile("Backrooms", true)
	workspace.Music.Value = "backrooms"
	moveTo(character, v19)
	return true, `Teleported to backrooms ({value2 or "hub"}).`
end

function BackroomsController.init()
	if workspace.Type.Value ~= "Lobby" then
		return
	end

	registerProfiles()
	channel:onEvent("Summon", function()
		if not BackroomsController.Enter("level0") then
			BackroomsController.Enter("hub")
		end
	end)
	channel:onEvent("Caught", onCaught)

	local backroomsHunters = workspace:WaitForChild("BackroomsHunters")
	v6 = backroomsHunters
	backroomsHunters.ChildRemoved:Connect(function(part)
		if part:IsA("BasePart") then
			local v19 = v5[part]

			if v19 then
				v5[part] = nil

				if v8 == v19 then
					v19.Orphaned = true
				else
					v19.Model:Destroy()
				end
			end

			v9[part] = nil
		end
	end)

	local backrooms = workspace:WaitForChild("Lobby"):WaitForChild("Backrooms")

	local function watchGenerated(instance)
		if instance.Name == "Generated" then
			local seed = instance:GetAttribute("Seed")

			if typeof(seed) == "number" then
				v7 = BackroomsLayout.attempt(seed)
			end
		end
	end
	backrooms.ChildAdded:Connect(watchGenerated)

	for _, child in backrooms:GetChildren() do
		if child.Name == "Generated" then
			loadLayout(child) -- inferred equivalent call
		end
	end

	CollectionService:GetInstanceRemovedSignal("TSYNC_DOOR"):Connect(function(p)
		v14[p] = nil
	end)
	CollectionService:GetInstanceAddedSignal("BACKROOMS_LAMP"):Connect(registerLamp)
	CollectionService:GetInstanceRemovedSignal("BACKROOMS_LAMP"):Connect(function(p)
		v17[p] = nil
	end)

	for _, v19 in CollectionService:GetTagged("BACKROOMS_LAMP") do
		registerLamp(v19)
	end

	local v19 = 0
	RunService.Heartbeat:Connect(function(dt)
		local characterRoot = getCharacterRoot() -- inferred equivalent call
		local v20 = characterRoot and BackroomsLayout.sectionAt(characterRoot.Position)

		if v20 and characterRoot and math.abs(characterRoot.Position.Y - Floor) > 40 then
			v20 = nil
		end

		local now = os.clock()
		local v21 = updateHunters(math.min(dt, 0.1), now, characterRoot, v20)
		updateZone(v20)
		updateAmbience(dt, characterRoot, v20, v21)
		local music = workspace.Music

		if v20 then
			flag = true
		end

		if v20 == "Hub" or v20 == "Level0" then
			if v13 and music.Value == "" then
				music.Value = "backrooms"
			end

			v13 = false
		elseif v20 then
			if music.Value ~= "" then
				music.Value = ""
			end

			v13 = true
		elseif flag then
			flag = false
			v13 = false

			if music.Value == "" or music.Value == "backrooms" then
				music.Value = value or ""
			end
		elseif music.Value ~= "" and music.Value ~= "backrooms" then
			value = music.Value
		end

		if v20 and characterRoot then
			updateDoors(characterRoot)
		end

		setResetEnabled(v20 == nil) -- inferred equivalent call

		if characterRoot then
			rescueFall(characterRoot)
		end

		if v20 and now - v19 > 0.07 then
			v19 = now

			if not v8 then
				updateLamps(now, v21 and v21.Position)
			end
		end
	end)
end

task.spawn(BackroomsController.init)

return BackroomsController