local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local Animator = {}
Animator.__index = Animator

local _ = {
	player = "rbxassetid://112602256572924",
	bodyDeath = 112602256572924,
	ghostIdle = 72862824273590,
	ghostSpawn = 116303735611415,
	ghostMove = 109567111271379
}

function Animator:Initialize()
	self._connections = {}
	local instance = self.Character.Instance
	local humanoid = instance:WaitForChild("Humanoid")
	local humanoidRootPart = instance:WaitForChild("HumanoidRootPart")
	local ghost = instance:WaitForChild("Ghost")
	local rootMotor = ghost:WaitForChild("RootPart"):WaitForChild("RootMotor")
	local animator = ghost:WaitForChild("AnimationController"):WaitForChild("Animator")

	for _, descendant in ghost:GetDescendants() do
		if not (descendant ~= ghost.PrimaryPart and (descendant:IsA("BasePart") or descendant:IsA("Decal"))) then
			continue
		end

		descendant:SetAttribute("EmoteFreeSpirit_OriginalTransparency", descendant.Transparency)
		descendant.Transparency = 1
	end

	ghost:PivotTo(humanoidRootPart.CFrame)
	rootMotor.Part1 = humanoidRootPart

	local v = {
		spawn = Animation.new({ Id = 116303735611415, Target = animator, Preload = true }),
		idle = Animation.new({ Id = 72862824273590, Target = animator, Preload = true }),
		move = Animation.new({ Id = 109567111271379, Target = animator, Preload = true })
	}

	local flag = true
	self:OnTrackPlayed("rbxassetid://112602256572924", function(object)
		v.spawn:Play()

		if self.Preview then
			task.spawn(function()
				task.wait(2)
				object:AdjustSpeed(0)
			end)
		end

		task.spawn(function()
			task.wait(1)

			for _, descendant in ghost:GetDescendants() do
				if not (descendant:IsA("BasePart") or descendant:IsA("Decal")) then
					continue
				end

				local emoteFreeSpirit_OriginalTransparency = descendant:GetAttribute("EmoteFreeSpirit_OriginalTransparency")

				if not emoteFreeSpirit_OriginalTransparency then
					continue
				end

				descendant.Transparency = emoteFreeSpirit_OriginalTransparency
				descendant:SetAttribute("EmoteFreeSpirit_OriginalTransparency", nil)
			end

			task.wait(2.9)
			v.idle:Play()
			flag = false
		end)

		task.wait(2)

		if not self.Preview then
			object:Stop()
		end
	end)

	if self.Preview then
		return
	end

	local v2 = 0
	local v3 = Vector3.new()
	local v4 = false
	local v5 = v.idle

	self._connections.Movement = RunService.PostSimulation:Connect(function(dt: number)
		if flag then
			return
		end

		local moveDirection = humanoid.MoveDirection
		v3 = humanoidRootPart.CFrame:VectorToObjectSpace(moveDirection)
		v4 = math.abs(moveDirection.X) > 0

		local v6 = -v3.Z * 15
		v2 = math.lerp(v2, v6, dt)

		if self.Local then
			humanoidRootPart.CFrame *= CFrame.new(0, 0, -v2 * dt)

			if v4 then
				local cframe = CFrame.lookAt(humanoidRootPart.Position, humanoidRootPart.Position + moveDirection)
				humanoidRootPart.CFrame = humanoidRootPart.CFrame:Lerp(cframe, dt * 0.2)
			end
		end

		if v4 and v5 ~= v.move then
			v5:Stop()
			v5 = v.move
			v5:Play()
		elseif not v4 and v5 ~= v.idle then
			v5:Stop()
			v5 = v.idle
			v5:Play()
		end
	end)
end

function Animator:Destroy()
	for _, connection in pairs(self._connections) do
		connection:Disconnect()
	end
end

return Animator