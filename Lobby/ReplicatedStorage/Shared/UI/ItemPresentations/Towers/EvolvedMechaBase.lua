local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local Troops = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Troops)
local channel = Network.Channel("Streaming")
local EvolvedMechaBase = {}

function EvolvedMechaBase.Init(instance, p, p2, value)
	local default = Troops("EvolvedMechaBase").Stats.Default
	local unitQueues = default.Defaults.Attributes.UnitQueues

	for i = 1, instance:GetAttribute("Level") or 0 do
		local v = default.Upgrades[i]

		if v[1] then
			v = v[value or 1]
		end

		local attributes = v.Stats.Attributes
		unitQueues = attributes and attributes.UnitQueues or unitQueues
	end

	local unitName = unitQueues[1].UnitName
	channel:FireServer("SelectUnit", unitName, "Default")

	local units = ReplicatedStorage.Assets:WaitForChild("Units", 5)
	local child = units and units:WaitForChild(unitName, 5)
	local skins = child and child:WaitForChild("Skins", 5)
	local default2 = skins and skins:WaitForChild("Default", 5)

	if not default2 then
		return
	end

	local clone = default2:Clone()
	clone.Hitbox.Transparency = 1
	clone:ScaleTo(0.3)
	p.Rotation = CFrame.Angles(0, 3.9269908169872414, 0)
	p.Offset = unitName == "EvolvedMech3" and Vector3.new(-0.5, 0, -2) or Vector3.new(-0.25, 0, -1)

	if p2 then
		p.Offset += Vector3.new(0, 0, -7)
	end

	instance:Destroy()
	clone.Destroying:Once(function()
		channel:FireServer("RemoveUnits", {
			[unitName] = { "Default" }
		})
	end)

	return clone
end

function EvolvedMechaBase.Animation(instance)
	local animations = instance:FindFirstChild("Animations")
	return animations and animations:FindFirstChild("Walk")
end

return EvolvedMechaBase