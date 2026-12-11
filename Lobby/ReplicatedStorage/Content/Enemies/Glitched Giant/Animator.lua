game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

function Animator.Initialize(object)
	while object:IsAlive() do
		for _, part in pairs(object.Model:GetDescendants()) do
			if part:IsA("MeshPart") or part:IsA("Part") then
				part.BrickColor = BrickColor.random()
			end
		end

		object:Delay(Random.new():NextNumber(0.2, 1))
	end
end

return Animator