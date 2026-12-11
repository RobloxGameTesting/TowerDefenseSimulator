local Animator = {}
Animator.__index = Animator

function Animator.Initialize(p)
	p.Model:WaitForChild("Head"):WaitForChild("Spawn"):Play()
end

return Animator