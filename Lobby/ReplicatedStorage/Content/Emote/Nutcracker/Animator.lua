game:GetService("RunService")

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local instance = self.Character.Instance
	local humanoid = instance:WaitForChild("Humanoid")
	local humanoidRootPart = instance:WaitForChild("HumanoidRootPart")

	if self.Preview then
		return
	end

	self._walking = false
	self._humanoid = humanoid
	self._root = humanoidRootPart

	self._thread = task.spawn(function()
		while task.wait(1 / 30) do
			humanoidRootPart.AssemblyLinearVelocity = humanoidRootPart.AssemblyLinearVelocity * Vector3.new(0, 1, 0) + humanoidRootPart.CFrame.LookVector * 2 * humanoidRootPart.AssemblyMass

			task.wait(1 / 30)
			humanoidRootPart.AssemblyLinearVelocity *= Vector3.new(0, 1, 0)
		end
	end)
end

function Animator:Destroy()
	if self._thread then
		task.cancel(self._thread)
	end
end

return Animator