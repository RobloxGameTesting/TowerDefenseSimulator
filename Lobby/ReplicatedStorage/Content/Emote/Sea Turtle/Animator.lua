local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local JointTransform = require(ReplicatedStorage.Shared.Modules.JointTransform)

local _ = { intro = "rbxassetid://137756286046394", loop = "rbxassetid://78645152839980" }

local random = Random.new()

local function toggleParticles(folder, enabled: boolean)
	for _, effect in folder:GetDescendants() do
		if effect:IsA("ParticleEmitter") or effect:IsA("Beam") then
			effect.Enabled = enabled
		end
	end
end

local function updateRate(folder, rate: number)
	for _, emitter in folder:GetDescendants() do
		if emitter:IsA("ParticleEmitter") then
			emitter.Rate = rate
		end
	end
end

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self._connections = {}
	local instance = self.Character.Instance
	local humanoidRootPart = instance:WaitForChild("HumanoidRootPart")
	local humanoid = instance:WaitForChild("Humanoid")

	local seaTurtle = instance:WaitForChild("SeaTurtle")
	local turtleMotor = seaTurtle:WaitForChild("TurtleMotor")
	local turtle = seaTurtle:WaitForChild("Turtle"):WaitForChild("Turtle")
	turtleMotor.Part0 = humanoidRootPart
	turtleMotor.Part1 = turtle

	self:PreloadTrack("rbxassetid://78645152839980")
	self:OnTrackPlayed("rbxassetid://137756286046394", function(object)
		toggleParticles(turtle.SpawnEmit, true)
		task.wait(1.7)
		toggleParticles(turtle.SpawnEmit, false)
		toggleParticles(turtle.ActiveVFX, true)
		object:Stop()
		self:PlayTrack("rbxassetid://78645152839980")
	end)

	if self.Preview then
		humanoid.HipHeight = 2
		return
	end

	local sound = EasySound.Play({
		id = 103306313533177,
		looped = true,
		volume = 0.5,
		soundGroupName = "Emotes",
		position = humanoidRootPart.Position,
		timeScaled = false,
		parent = humanoidRootPart
	})

	self._sound = sound

	local v = 0
	local v2 = Vector3.new()
	self._connections.Movement = RunService.PostSimulation:Connect(function(dt: number)
		local moveDirection = humanoid.MoveDirection
		v2 = humanoidRootPart.CFrame:VectorToObjectSpace(moveDirection)

		local v3 = -v2.Z * 30
		v = math.lerp(v, v3, dt * 1.5)

		if self.Local then
			humanoidRootPart.CFrame *= CFrame.new(0, 0, -v * dt)

			if math.abs(moveDirection.X) > 0 then
				local cframe = CFrame.lookAt(humanoidRootPart.Position, humanoidRootPart.Position + moveDirection)
				humanoidRootPart.CFrame = humanoidRootPart.CFrame:Lerp(cframe, dt * 2)
			end
		end
	end)

	local v3 = {
		instance:WaitForChild("LowerTorso"):WaitForChild("Root"),
		instance:WaitForChild("Head"):WaitForChild("Neck")
	}

	self._jointData = {}

	for _, v4 in pairs(v3) do
		if JointTransform.isSupported(v4) then
			self._jointData[v4.Name] = JointTransform.new(v4)
		end
	end

	local neck = self._jointData.Neck
	local root = self._jointData.Root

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

		if neck then
			JointTransform.apply(neck, CFrame.Angles(math.rad(-v5), 0, 0))
		end

		if root then
			JointTransform.apply(
				root,
				CFrame.new(v8) * CFrame.Angles(math.rad(v5), 0, 0) * CFrame.Angles(0, 0, (math.rad(v4)))
			)
		end

		local enabled = v > 10
		local playbackSpeed = math.map(math.clamp(v, 2, 20), 2, 20, 0, 1)

		toggleParticles(turtle.ActiveVFX, enabled)
		updateRate(turtle.ActiveVFX, 22 + 22 * playbackSpeed)

		sound.Volume = playbackSpeed * 0.5
		sound.PlaybackSpeed = playbackSpeed
	end)
end

function Animator.update(_, _: number) end

function Animator:Destroy()
	for _, connection in pairs(self._connections) do
		if connection.Connected then
			connection:Disconnect()
		end
	end

	if self._jointData then
		for _, v in self._jointData do
			JointTransform.restore(v)
		end
	end

	if self._sound then
		self._sound:Destroy()
	end
end

return Animator