local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local JointTransform = require(ReplicatedStorage.Shared.Modules.JointTransform)

local Animator = {}
Animator.__index = Animator

local function getJointC0(instance) -- 2 equivalent calls inferred from this helper
	if instance:IsA("JointInstance") then
		return instance.C0
	end

	if instance:IsA("AnimationConstraint") and instance.Attachment0 then
		return instance.Attachment0.CFrame
	end

	return nil
end

function Animator:Initialize()
	local instance = self.Character.Instance
	local humanoidRootPart = instance:WaitForChild("HumanoidRootPart")
	local humanoid = instance:WaitForChild("Humanoid")

	if self.Preview then
		humanoid.HipHeight = 2
		return
	end

	local sleighAccessory = instance:WaitForChild("SleighAccessory")

	local v = {
		instance:WaitForChild("LowerTorso"):WaitForChild("Root"),
		instance:WaitForChild("Head"):WaitForChild("Neck"),
		sleighAccessory.Handle:WaitForChild("HumanoidRootPart")
	}

	self._jointData = {}
	local v2 = {}

	for _, v3 in pairs(v) do
		if JointTransform.isSupported(v3) then
			self._jointData[v3.Name] = JointTransform.new(v3)
		end
	end

	local neck = self._jointData.Neck
	local root = self._jointData.Root
	local humanoidRootPart2 = self._jointData.HumanoidRootPart

	local v3 = CFrame.identity
	local jointC0 = getJointC0(v[1]) -- inferred equivalent call
	local jointC0_2 = getJointC0(v[3]) -- inferred equivalent call

	if jointC0 and jointC0_2 then
		v3 = jointC0_2:Inverse() * jointC0
	end

	self._connections = {}

	local function toggleParticles(enabled: boolean) -- 1 equivalent call inferred from this helper
		for _, v4 in pairs(v2) do
			v4.Enabled = enabled
		end
	end

	local v4 = self:PlayTrack("rbxassetid://87945441841544")
	v4:AdjustWeight(0.01)

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { instance }
	raycastParams.RespectCanCollide = true

	local v5 = 0
	local v6 = 0
	local v7 = Vector3.new()
	self._connections.Movement = RunService.PostSimulation:Connect(function(dt: number)
		local moveDirection = humanoid.MoveDirection
		v7 = humanoidRootPart.CFrame:VectorToObjectSpace(moveDirection)

		local v8 = -v7.Z * 30
		v5 = math.lerp(v5, v8, dt * 1.5)
		v6 = math.lerp(v6, 1, dt)

		if self.Local then
			local v9 = humanoidRootPart.CFrame.LookVector * v5 * dt
			local magnitude = v9.Magnitude

			if magnitude > 0 then
				raycastParams.CollisionGroup = humanoidRootPart.CollisionGroup

				local blockcast = workspace:Blockcast(humanoidRootPart.CFrame, humanoidRootPart.Size, v9, raycastParams)

				if blockcast then
					v9 *= math.max(blockcast.Distance - 0.05, 0) / magnitude
					v5 = 0
				end

				humanoidRootPart.CFrame += v9
			end

			if math.abs(moveDirection.X) > 0 then
				local cframe = CFrame.lookAt(humanoidRootPart.Position, humanoidRootPart.Position + moveDirection)
				humanoidRootPart.CFrame = humanoidRootPart.CFrame:Lerp(cframe, dt * 2)
			end
		end
	end)

	self._connections.RestorePose = RunService.PreAnimation:Connect(function()
		for _, v8 in self._jointData do
			JointTransform.restore(v8)
		end
	end)

	local v8 = 0
	local v9 = 0
	self._connections.Hover = RunService.PreSimulation:Connect(function(dt: number)
		local v10 = -v7.X * 30
		local v11 = v7.Z * 15
		v8 = math.lerp(v8, v10, dt * 2)
		v9 = math.lerp(v9, v11, dt * 2)

		if neck then
			JointTransform.apply(neck, CFrame.Angles(math.rad(-v9), 0, 0) * CFrame.Angles(0, 0, (math.rad(-v8))))
		end

		if root then
			local v12 = CFrame.new(0, v6 + math.sin(time() * 1.5) * 0.5, 0) * CFrame.Angles(math.rad(v9), 0, 0) * CFrame.Angles(0, 0, (math.rad(v8)))
			JointTransform.apply(root, v12)

			if humanoidRootPart2 then
				JointTransform.apply(humanoidRootPart2, v3 * v12)
			end
		end

		toggleParticles(v5 > 10) -- inferred equivalent call
		v4:AdjustWeight((math.clamp(v5 / 7.5, 0.01, 1)))
	end)
end

function Animator:Destroy()
	if self.Preview then
		return
	end

	for _, connection in pairs(self._connections) do
		connection:Disconnect()
	end

	for _, v in pairs(self._jointData) do
		JointTransform.restore(v)
	end
end

return Animator