local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LinearPath = require(ReplicatedStorage.Shared.Modules.LinearPath)

local HermiteCardinalSpline = {}
HermiteCardinalSpline.DEBUG = false

function HermiteCardinalSpline:Get(list, p: number, p2: number)
	local result = {}

	if HermiteCardinalSpline.DEBUG then
		for i = 1, #list do
			local part = Instance.new("Part")
			part.Anchored = true
			part.CanCollide = false
			part.Size = Vector3.new(0.1, 0.7, 0.1)
			part.Name = i
			part.Position = list[i]
			part.Color = Color3.new(0, 1, 0)
			part.Parent = workspace
		end
	end

	for i = 1, #list - 2, p2 do
		local v = math.floor(i)
		local v2 = i - v

		local item = list[v]
		local v3 = list[v + 1] or item
		local v4 = list[v + 2] or v3
		local v5 = list[v + 3] or v4

		local v6 = (1 - p) * (v5 - v3)
		local v7 = (1 - p) * (v4 - item)

		local v8 = v2 * v2
		local v9 = v8 * v2

		local v10 = v9 * 2 - v8 * 3 + 1
		local v11 = v9 - v8 * 2 + v2
		local v12 = v9 * -2 + v8 * 3
		local v13 = v9 - v8

		local position = v10 * v3 + v11 * v7 + v12 * v4 + v13 * v6

		if HermiteCardinalSpline.DEBUG then
			local part = Instance.new("Part")
			part.Anchored = true
			part.CanCollide = false
			part.Size = Vector3.new(0.2, 0.5, 0.2)
			part.Color = Color3.new(1, 0, 0)
			part.Position = position
			part.Parent = workspace
		end

		table.insert(result, position)
	end

	return result
end

function HermiteCardinalSpline.ToLinearPath(_, p, p2: number, p3: number)
	return LinearPath.new(HermiteCardinalSpline:Get(p, p2, p3), true)
end

return HermiteCardinalSpline