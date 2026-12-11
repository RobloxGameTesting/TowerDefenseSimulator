local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = ReplicatedStorage:WaitForChild("Assets")

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local channel = Network.Channel("Streaming")
local MilitaryBase = {}

function MilitaryBase.Init(instance, p, p2)
	if instance:GetAttribute("Preview") then
		if p2 then
			p.Offset = Vector3.new(0, -3, -40)
			p.Rotation = CFrame.Angles(0.3490658503988659, 0.6981317007977318, 0)
		else
			local cframe = CFrame.Angles(0.3490658503988659, 0.6981317007977318, 0)
			local heightOffset = instance:FindFirstChild("HeightOffset", true)

			if heightOffset then
				heightOffset.WorldCFrame *= cframe * CFrame.new(3.8, -1.9, -4.5)
			end

			p.ShadowRadius = 3
			p.Offset = Vector3.new(0, -0.2, -4)
			p.Rotation = cframe
		end

		p.Rotation *= CFrame.Angles(0, 3.141592653589793, 0)
		return instance
	else
		channel:FireServer("SelectUnit", "Humvee", instance.Name)

		local skins = Assets:WaitForChild("Units"):WaitForChild("Humvee"):WaitForChild("Skins")
		local v = skins:WaitForChild(instance.Name, 1) or skins:FindFirstChild("Default")

		if not v then
			return
		end

		local v2 = skins.Name == "Default"

		local clone = v:Clone()
		clone:PivotTo(CFrame.new())
		instance:Destroy()
		local v3, v4, v5

		if p2 then
			v3 = v2 and -1.6 or -3
			v4 = v2 and -8 or 0
			v5 = -20
		else
			v3 = v2 and 0 or -1.5
			v4 = v2 and -8 or 0
			v5 = -4
		end

		if p2 then
			p.Offset = Vector3.new(v4, v3 + 1.2, v5)
		else
			p.Offset = Vector3.new(v4, v3 + 0.8, v5)
		end

		p.Rotation = CFrame.Angles(0, 3.490658503988659, 0)

		p.ShadowRadius = 0

		clone.Destroying:Once(function()
			channel:FireServer("RemoveUnits", {
				Humvee = { instance.Name }
			})
		end)

		return clone
	end
end

function MilitaryBase.Animation(instance)
	if instance:FindFirstChild("Animations") and instance.Animations:FindFirstChild("Walk") then
		return instance.Animations.Walk
	end

	return nil
end

return MilitaryBase