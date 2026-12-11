local RunService = game:GetService("RunService")
local _ = { Intro = "rbxassetid://118908946731673" }

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	if self.Preview then
		return
	end

	if self.Local then
		local humanoidRootPart = self.Character.Instance:WaitForChild("HumanoidRootPart")

		local linearVelocity = Instance.new("LinearVelocity")
		linearVelocity.ForceLimitMode = Enum.ForceLimitMode.PerAxis
		linearVelocity.MaxAxesForce = Vector3.new(1e999, 0, 1e999)
		linearVelocity.Attachment0 = humanoidRootPart:FindFirstChild("RootRigAttachment")
		linearVelocity.Parent = humanoidRootPart
		self._linearVelocity = linearVelocity

		self._connection = RunService.Stepped:Connect(function(_, dt)
			if self._linearVelocity and self.Local then
				local instance = self.Character.Instance
				local v = instance:WaitForChild("Humanoid").MoveDirection * 12

				self._linearVelocity.VectorVelocity = self._linearVelocity.VectorVelocity:Lerp(
					Vector3.new(v.X, 0, v.Z),
					dt * 4
				)

				local magnitude = self._linearVelocity.VectorVelocity.Magnitude

				if magnitude > 0.5 then
					local position = humanoidRootPart.Position

					instance.HumanoidRootPart.CFrame = instance.HumanoidRootPart.CFrame:Lerp(
						CFrame.new(position, position - self._linearVelocity.VectorVelocity),
						dt * 20
					)
				end

				self.Track:AdjustSpeed(1 * (magnitude / 12))
			end
		end)
	end

	self:PlayTrack("rbxassetid://118908946731673", 0)
end

function Animator.update(_, _: number) end

function Animator:Destroy()
	if self.Local then
		if self._connection then
			self._connection:Disconnect()
			self._connection = nil
		end

		if self._linearVelocity then
			self._linearVelocity:Destroy()
		end
	end
end

return Animator