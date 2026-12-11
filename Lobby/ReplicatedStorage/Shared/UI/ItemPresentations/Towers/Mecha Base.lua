local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = ReplicatedStorage:WaitForChild("Assets")

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local channel = Network.Channel("Streaming")
local MechaBase = {}

function MechaBase.Init(instance, p, p2)
	channel:FireServer("SelectUnit", "Mark1", instance.Name)

	local preview = instance:GetAttribute("Preview") == true
	local mark1 = Assets:WaitForChild("Units"):WaitForChild("Mark1")
	local v = mark1:WaitForChild("Skins"):WaitForChild(instance.Name, 1)
		or mark1:WaitForChild("Skins"):FindFirstChild("Default")

	if not v then
		return
	end

	local clone = v:Clone()
	clone:PivotTo(CFrame.new(0, 2, 3))

	instance:Destroy()
	p.Rotation = CFrame.Angles(0, 3.9269908169872414, 0)
	p.ShadowRadius = 2

	if p2 then
		p.Offset = Vector3.new(-0.5, -1.5, -32)
	else
		p.Offset = Vector3.new(0, preview and 0 or 1.6, preview and -1 or 1)
	end

	p.Offset += Vector3.new(0.5, 0, 0)

	clone.Destroying:Once(function()
		channel:FireServer("RemoveUnits", {
			Mark1 = { instance.Name }
		})
	end)

	return clone
end

function MechaBase.Animation(p)
	return p.Animations.Walk
end

return MechaBase