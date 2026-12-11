local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local JointTransform = require(ReplicatedStorage.Shared.Modules.JointTransform)

local random = Random.new()

local _ = {
	forwards = "rbxassetid://102218275360560",
	jumping = "rbxassetid://108105973069738",
	idle = "rbxassetid://139421502600949"
}

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self._connections = {}
	local instance = self.Character.Instance
	local humanoidRootPart = instance:WaitForChild("HumanoidRootPart")
	local humanoid = instance:WaitForChild("Humanoid")

	local beachBall = instance:WaitForChild("BeachBall")
	local beachball = beachBall:WaitForChild("beachball")
	local beachball2 = beachball:WaitForChild("beachball")
	beachball2.Part0 = humanoidRootPart
	beachball2.Part1 = beachball

	beachBall:ScaleTo(humanoid.HipHeight / 2)

	if self.Preview then
		return
	end

	self._character = instance
	self._root = humanoidRootPart
	self._humanoid = humanoid
	self._currentAnimation = nil

	self._moveTrack = self:PreloadTrack("rbxassetid://102218275360560")
	self._idleTrack = self:PreloadTrack("rbxassetid://139421502600949")
	self._jumpTrack = self:PreloadTrack("rbxassetid://108105973069738")

	local v = 0
	local v2 = Vector3.new()

	self._connections.Movement = RunService.PostSimulation:Connect(function(dt: number)
		local v3 = humanoid.MoveDirection
		v2 = humanoidRootPart.CFrame:VectorToObjectSpace(v3)

		local v4 = -v2.Z * 15
		v = math.lerp(v, v4, dt)

		if self.Local then
			humanoidRootPart.CFrame *= CFrame.new(0, 0, -v * dt)

			if math.abs(v3.X) > 0 then
				local cframe = CFrame.lookAt(humanoidRootPart.Position, humanoidRootPart.Position + v3)
				humanoidRootPart.CFrame = humanoidRootPart.CFrame:Lerp(cframe, dt * 0.2)
			end
		end

		if not (v3.Magnitude > 0.1) then
			v3 = humanoidRootPart.CFrame.LookVector
		end

		local rotation = CFrame.new(Vector3.new(0, 0, 0), v3).Rotation

		beachball.VFX.WorldCFrame = CFrame.new(beachball.VFX.WorldPosition) * rotation
		beachball.VFX.Sparks.TinySparks.Rate = math.clamp(v / 7.5, 0, 1) * 40
	end)

	if not self.Local then
		return
	end

	self._idleTrack:Play()

	local root = instance:WaitForChild("LowerTorso"):WaitForChild("Root")
	self._jointData = {}

	if JointTransform.isSupported(root) then
		self._jointData.Root = JointTransform.new(root)
	end

	local root2 = self._jointData.Root

	self._connections.RestorePose = RunService.PreAnimation:Connect(function()
		for _, v3 in self._jointData do
			JointTransform.restore(v3)
		end
	end)

	local number = random:NextNumber(-100000, 100000)
	local number2 = random:NextNumber(-100000, 100000)
	local number3 = random:NextNumber(-100000, 100000)

	local v3 = 0

	self._connections.Jump = humanoid.Jumping:Connect(function()
		self._moveTrack:Stop()
		self._jumpTrack:Play()
	end)

	self._connections.Hover = RunService.PreSimulation:Connect(function(dt: number)
		local v4 = time()

		if v3 < 0.999 then
			v3 = math.lerp(v3, 1, dt)
		end

		local v5 = Vector3.new(
			math.noise(v4 / 250 * 100, v4 / 250 * 100, number),
			math.noise(v4 / 250 * 100, v4 / 250 * 100, number2),
			(math.noise(v4 / 250 * 100, v4 / 250 * 100, number3))
		) * v3

		if root2 then
			JointTransform.apply(root2, CFrame.new(v5))
		end

		if v < 1.5 then
			if not self._idleTrack.IsPlaying then
				self._idleTrack:Play()
			end

			if self._moveTrack.IsPlaying then
				self._moveTrack:Stop()
			end
		else
			if self._idleTrack.IsPlaying then
				self._idleTrack:Stop(0.2)
			end

			if not (self._moveTrack.IsPlaying or self._jumpTrack.IsPlaying) then
				self._moveTrack:Play(0.2)
			end

			if not self._jumpTrack.IsPlaying then
				self._moveTrack:AdjustSpeed((math.clamp(v / 7.5, 0, 1.2)))
			end
		end
	end)
end

function Animator.update(_, _: number) end

function Animator:Destroy()
	if self.Preview then
		return
	end

	for _, connection in pairs(self._connections) do
		connection:Disconnect()
	end

	if self._jointData then
		for _, v in pairs(self._jointData) do
			JointTransform.restore(v)
		end
	end

	self._moveTrack:Stop()
	self._idleTrack:Stop()
	self._jumpTrack:Stop()
end

return Animator