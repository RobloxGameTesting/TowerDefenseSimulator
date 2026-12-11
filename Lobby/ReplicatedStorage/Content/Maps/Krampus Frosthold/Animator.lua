local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local v = nil
local v2 = {}
local LocalPlayer = Players.LocalPlayer

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)

local channel = Network.Channel("Map")

local v3 = 8

local animation = Instance.new("Animation")
animation.AnimationId = "rbxassetid://15633504956"

local animation2 = Instance.new("Animation")
animation2.AnimationId = "rbxassetid://15633509599"

local track = nil
local track2 = nil

local function getAnimatableObjects(folder, p)
	local v4 = p > 0
	local v5 = folder:IsA("BasePart") and folder.Size.Y or folder:IsA("Model") and folder:GetExtentsSize().Y

	local v6 = {}
	local result = {}

	v5 = p < 0 and v5 * 1.5 or v5

	if folder:IsA("BasePart") and not folder:GetAttribute("Static") then
		if v4 then
			folder.CFrame += Vector3.new(0, v5 * -1, 0)
		end

		tbl.insert(v6, folder)
		result[folder] = v5
	elseif folder:IsA("Model") and not folder:GetAttribute("Static") then
		if v4 then
			folder:PivotTo(folder.WorldPivot + Vector3.new(0, v5 * -1, 0))
		end

		for _, part in folder:GetDescendants() do
			if not part:IsA("BasePart") then
				continue
			end

			tbl.insert(v6, part)
			result[part] = v5
		end
	end

	return v6, result
end

local function animateScene(p: number, p2: number)
	local map = v2[p].map

	Shaker:Shake({ 1.5, 25, 0.1, 1 }, v3, 2)
	local environment = v:FindFirstChild("Environment")
	local transitionVFX = environment and environment:FindFirstChild("TransitionVFX")

	if transitionVFX then
		for _, emitter in transitionVFX:GetChildren() do
			if not emitter:IsA("ParticleEmitter") then
				continue
			end

			emitter.Enabled = true

			task.delay(v3 * 2 + 4, function()
				emitter.Enabled = false
			end)
		end
	end

	local character = LocalPlayer.Character

	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

	if humanoidRootPart then
		humanoidRootPart.Anchored = true
		local tween = TweenService:Create(
			humanoidRootPart,
			TweenInfo.new(v3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0),
			{
				CFrame = humanoidRootPart.CFrame + Vector3.new(0, -p2 * 25, 0)
			}
		)

		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")

		if not track then
			track = animator and animator:LoadAnimation(animation)
		end

		if not track2 then
			track2 = animator and animator:LoadAnimation(animation2)
		end

		if track and track2 and p2 == -1 then
			track:Play()
			track.Stopped:Connect(function()
				track2:Play()
			end)
		end

		if p2 == 1 then
			tween.Completed:Connect(function()
				humanoidRootPart.Anchored = false

				if track then
					track:Stop()
					track = nil
				end

				if track2 then
					track2:Stop()
					track2 = nil
				end
			end)
		end

		tween:Play()
	end

	local v4 = {}

	for _, child in map:GetChildren() do
		if child:IsA("Model") or child:IsA("BasePart") then
			tbl.insert(v4, child)
		elseif child:IsA("Folder") then
			for _, child2 in child:GetChildren() do
				if child2:IsA("Model") or child2:IsA("BasePart") then
					tbl.insert(v4, child2)
				end
			end
		end
	end

	local v5 = {}
	local v6 = {}
	local v7 = {}

	if p2 == 1 then
		local ground = workspace:FindFirstChild("Ground")

		if ground then
			for _, part in ground:GetChildren() do
				if not part:IsA("BasePart") then
					continue
				end

				local animatableObjects, v8 = getAnimatableObjects(part, -p2)

				for k, v9 in v8 do
					v6[k] = v9
				end

				v5 = tbl.mergeList(v5, animatableObjects)
			end
		end
	end

	for _, v8 in v4 do
		local animatableObjects, v9 = getAnimatableObjects(v8, p2)

		for k, v10 in v9 do
			v6[k] = v10
		end

		v5 = tbl.mergeList(v5, animatableObjects)
	end

	for _, v8 in v5 do
		tbl.insert(v7, v8.CFrame)
	end

	local preSimulationConnection = nil
	local total = 0
	local sine = Enum.EasingStyle.Sine
	local v8 = Enum.EasingDirection.In

	preSimulationConnection = RunService.PreSimulation:Connect(function(dt)
		total += dt
		local v9 = total / v3
		local v10 = math.min(TweenService:GetValue(v9, sine, v8), 1)

		local v11 = {}
		local v12 = {}

		for k, v13 in v5 do
			local v14 = v6[v13]
			local lerped = v7[k]:Lerp(v7[k] + Vector3.new(0, v14 * p2, 0), v10)

			tbl.insert(v11, v13)
			tbl.insert(v12, lerped)
		end

		workspace:BulkMoveTo(v11, v12, Enum.BulkMoveMode.FireCFrameChanged)

		if v10 == 1 and preSimulationConnection and preSimulationConnection.Connected then
			preSimulationConnection:Disconnect()
			preSimulationConnection = nil
		end
	end)
end

return function(p, _)
	v = p
	local scenes = v:WaitForChild("Scenes")

	tbl.insert(v2, {
		map = scenes:WaitForChild("Default"),
		desiredCFrame = CFrame.new(0.757, 33.198, -0.342)
	})

	tbl.insert(v2, {
		map = scenes:WaitForChild("BridgeWorld"),
		desiredCFrame = CFrame.new(0.21, 29.677, -0.389)
	})

	tbl.insert(v2, {
		map = scenes:WaitForChild("IceWorld"),
		desiredCFrame = CFrame.new(-2.42809868, 37.7728195, -1.10333252, -1, 0, 0, 0, 1, 0, 0, 0, -1)
	})

	for k, v4 in {
		transitionScene = function(p2: number, p3: number, p4: number)
			if p2 == 3 then
				local music = workspace:WaitForChild("Music")
				music.Value = "Krampus"
			elseif p2 == 1 then
				local music = workspace:WaitForChild("Music")
				music.Value = "Winter Fall"
			end

			v3 = p4
			animateScene(p2, p3)
		end
	} do
		channel:On(k, v4)
	end
end