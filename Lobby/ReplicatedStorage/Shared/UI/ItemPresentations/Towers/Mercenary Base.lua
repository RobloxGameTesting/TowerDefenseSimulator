local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = ReplicatedStorage:WaitForChild("Assets")

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local channel = Network.Channel("Streaming")

local v = { "Rifleman", "Grenadier", "Field Medic", "Riot Guard" }
local MercenaryBase = {}

function MercenaryBase.Init(instance, p, p2)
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
			p.Offset = Vector3.new(0, -0.5, -4)
			p.Rotation = cframe
		end

		p.Rotation *= CFrame.Angles(0, 3.141592653589793, 0)
		return instance
	else
		local v2 = p2 and "Mercenary Base" or v[math.random(1, #v)]
		channel:FireServer("SelectUnit", v2, instance.Name)

		local child = Assets:WaitForChild("Units"):WaitForChild(v2)
		local v3 = child:WaitForChild("Skins"):WaitForChild(instance.Name, 1)
			or child:WaitForChild("Skins"):FindFirstChild("Default")

		if not v3 then
			return
		end

		local clone = v3:Clone()
		clone:PivotTo(CFrame.new(0, 2, 3))

		instance:Destroy()
		p.Rotation = CFrame.Angles(0, 3.9269908169872414, 0)
		p.ShadowRadius = 1

		clone.Destroying:Once(function()
			channel:FireServer("RemoveUnits", {
				[v2] = { instance.Name }
			})
		end)

		return clone
	end
end

function MercenaryBase.Animation(instance)
	if instance:GetAttribute("Preview") then
		return
	end

	return instance.Animations.Idle
end

return MercenaryBase