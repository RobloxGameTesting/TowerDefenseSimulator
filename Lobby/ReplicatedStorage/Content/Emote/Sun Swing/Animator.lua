local Animator = {}
Animator.__index = Animator

function Animator.Initialize(player)
	local instance = player.Character.Instance
	local handle = instance:WaitForChild("Axe"):WaitForChild("Handle")
	local rightHand = instance:WaitForChild("RightHand")

	handle.Transparency = 1

	local handle2 = Instance.new("Motor6D")
	handle2.Part0 = rightHand
	handle2.Part1 = handle
	handle2.Name = "Handle"
	handle2.Parent = rightHand
	handle2.C0 = CFrame.new(Vector3.new(0.03, -0.37, -0.309))
end

return Animator