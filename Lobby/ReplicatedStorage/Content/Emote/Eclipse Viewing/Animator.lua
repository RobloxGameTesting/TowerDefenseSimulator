local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local instance = self.Character.Instance
	self._humanoid = instance:WaitForChild("Humanoid")
	local rightHand = instance:WaitForChild("RightHand")

	local pocketEclipseVFX = instance:FindFirstChild("PocketEclipseVFX") or instance:WaitForChild("PocketEclipseVFX")
	local handle = pocketEclipseVFX:FindFirstChild("Handle") or pocketEclipseVFX:WaitForChild("Handle")
	handle.Position = rightHand.Position
	handle.Parent = instance

	local handle2 = Instance.new("Motor6D")
	handle2.Name = "Handle"
	handle2.Part0 = rightHand
	handle2.Part1 = handle
	handle2.C0 = CFrame.new(Vector3.new(0.03, -0.37, -0.309))
	handle2.Parent = rightHand
	self.Maid:Mark(handle2)
	self.Maid:Mark(handle)

	if self.Preview then
		return
	end

	EmitterManager.toggle(pocketEclipseVFX, true)
end

return Animator