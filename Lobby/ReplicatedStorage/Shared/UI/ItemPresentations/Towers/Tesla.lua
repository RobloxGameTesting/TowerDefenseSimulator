local Tesla = {}

function Tesla.Init(instance, p)
	p.Rotation = CFrame.Angles(0, 3.0543261909900767, 0)

	instance:WaitForChild("Weapon"):WaitForChild("Tower"):Destroy()
	p.Offset = Vector3.new(2.5, 0, -2)
end
function Tesla.Animation(instance)
	local animations = instance:FindFirstChild("Animations")
	local operatorIdle = animations and animations:FindFirstChild("OperatorIdle")

	return if operatorIdle then operatorIdle["0"] else nil
end

return Tesla