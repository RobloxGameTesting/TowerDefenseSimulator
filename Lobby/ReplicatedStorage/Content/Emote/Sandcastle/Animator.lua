local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local instance = self.Character.Instance
	local humanoidRootPart = instance:WaitForChild("HumanoidRootPart")
	local humanoid = instance:WaitForChild("Humanoid")

	local sandcastle = instance:WaitForChild("Sandcastle")
	local ROOTPART_Motor = sandcastle:WaitForChild("ROOTPART_Motor")
	local rootpart = sandcastle:WaitForChild("ROOTPART")
	ROOTPART_Motor.Part0 = humanoidRootPart
	ROOTPART_Motor.Part1 = rootpart
	sandcastle.PrimaryPart = rootpart

	if self.Preview then
		return
	end

	self:OnTrackPlayed("rbxassetid://110340070503700", function(data)
		self._sound = EasySound.Play({
			id = 87114175082669,
			volume = 0.5,
			soundGroupName = "Emotes",
			position = humanoidRootPart.Position,
			parent = instance,
			timeScaled = false
		})

		self._connection = data.Stopped:Once(function()
			if not self.Playing and data.TimePosition ~= data.Length then
				return
			end

			local clone = sandcastle:Clone()

			for _, descendant in clone:GetDescendants() do
				if descendant:IsA("Motor6D") then
					descendant:Destroy()
				end

				if not descendant:IsA("BasePart") then
					continue
				end

				descendant.Anchored = true
				descendant.CanCollide = false
				descendant.CanTouch = false
				descendant.CanQuery = false
			end

			local v = humanoid.HipHeight + humanoidRootPart.Size.Y / 2 - 3 * instance:GetScale()
			clone:PivotTo(clone:GetPivot() - Vector3.new(0, v, 0))

			clone.Parent = workspace

			task.delay(20, function()
				clone:Destroy()
			end)
		end)
	end)
end

function Animator.update(_, _: number) end

function Animator:Destroy()
	if self._sound then
		self._sound:Destroy()
		self._sound = nil
	end

	if self._connection then
		self._connection:Disconnect()
		self._connection = nil
	end
end

return Animator