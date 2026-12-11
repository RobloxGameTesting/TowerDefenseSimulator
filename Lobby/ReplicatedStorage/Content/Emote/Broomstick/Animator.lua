local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local JointTransform = require(ReplicatedStorage.Shared.Modules.JointTransform)

local random = Random.new()
local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self._connections = {}
	self._jointData = {}
	local instance = self.Character.Instance
	local humanoidRootPart = instance:WaitForChild("HumanoidRootPart")
	local humanoid = instance:WaitForChild("Humanoid")

	if self.Preview then
		local hipHeight = humanoid.HipHeight
		humanoid.HipHeight = 2
		self.Maid:Mark(function()
			humanoid.HipHeight = hipHeight
		end)
	else
		local broomAccessory = instance:WaitForChild("BroomAccessory")
		local effects = {}

		for _, effect in pairs(broomAccessory.Part:GetDescendants()) do
			if not (effect:IsA("ParticleEmitter") or effect:IsA("Trail") or effect:IsA("Beam")) then
				continue
			end

			table.insert(effects, effect)
		end

		local function toggleParticles(enabled: boolean) -- 1 equivalent call inferred from this helper
			for _, v in pairs(effects) do
				v.Enabled = enabled
			end
		end

		self._character = instance
		self._root = humanoidRootPart
		self._humanoid = humanoid

		self:PlayTrack("rbxassetid://125388025345166").Stopped:Wait()

		if not self:IsPlaying() then
			return
		end

		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = { instance }
		raycastParams.RespectCanCollide = true

		local v = 0
		local v2 = Vector3.new()
		self._connections.Movement = RunService.PostSimulation:Connect(function(dt: number)
			local moveDirection = humanoid.MoveDirection
			v2 = humanoidRootPart.CFrame:VectorToObjectSpace(moveDirection)

			local v3 = -v2.Z * 30
			v = math.lerp(v, v3, (math.min(dt * 1.5, 1)))

			if self.Local then
				local v4 = humanoidRootPart.CFrame.LookVector * v * dt
				local magnitude = v4.Magnitude

				if magnitude > 0 then
					raycastParams.CollisionGroup = humanoidRootPart.CollisionGroup

					local blockcast = workspace:Blockcast(
						humanoidRootPart.CFrame,
						humanoidRootPart.Size,
						v4,
						raycastParams
					)

					if blockcast then
						v4 *= math.max(blockcast.Distance - 0.05, 0) / magnitude
						v = 0
					end

					humanoidRootPart.CFrame += v4
				end

				if math.abs(moveDirection.X) > 0 then
					local cframe = CFrame.lookAt(humanoidRootPart.Position, humanoidRootPart.Position + moveDirection)
					humanoidRootPart.CFrame = humanoidRootPart.CFrame:Lerp(cframe, (math.min(dt * 2, 1)))
				end
			end
		end)

		local v3 = {
			instance:WaitForChild("LowerTorso"):WaitForChild("Root"),
			instance:WaitForChild("Head"):WaitForChild("Neck")
		}

		for _, v4 in pairs(v3) do
			assert(JointTransform.isSupported(v4), "Unsupported avatar joint")
			self._jointData[v4.Name] = JointTransform.new(v4)
		end

		self._connections.RestorePose = RunService.PreAnimation:Connect(function()
			for _, v4 in self._jointData do
				JointTransform.restore(v4)
			end
		end)

		local number = random:NextNumber(-100000, 100000)
		local number2 = random:NextNumber(-100000, 100000)
		local number3 = random:NextNumber(-100000, 100000)

		local v4 = 0
		local v5 = 0
		local v6 = 0

		self._connections.Hover = RunService.PreSimulation:Connect(function(dt: number)
			local v7 = time()

			if v6 < 0.999 then
				v6 = math.lerp(v6, 1, dt)
			end

			local v8 = Vector3.new(
				math.noise(v7 / 250 * 100, v7 / 250 * 100, number),
				math.noise(v7 / 250 * 100, v7 / 250 * 100, number2),
				(math.noise(v7 / 250 * 100, v7 / 250 * 100, number3))
			) * v6

			local v9 = -v2.X * 30
			local v10 = v2.Z * 25
			v4 = math.lerp(v4, v9, dt * 2)
			v5 = math.lerp(v5, v10, dt * 2)

			JointTransform.apply(self._jointData.Neck, CFrame.Angles(math.rad(-v5), 0, 0))
			JointTransform.apply(
				self._jointData.Root,
				CFrame.new(v8) * CFrame.Angles(math.rad(v5), 0, 0) * CFrame.Angles(0, 0, (math.rad(v4)))
			)
			toggleParticles(v > 10) -- inferred equivalent call
		end)
	end
end

function Animator.update(_, _: number) end

function Animator:Destroy()
	if self.Preview then
		return
	end

	for _, connection in pairs(self._connections) do
		connection:Disconnect()
	end

	for _, v in self._jointData do
		JointTransform.restore(v)
	end
end

return Animator