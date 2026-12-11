local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local v = {}
local v2 = {}
local random = Random.new()

local function onTaggedInstance(tag: string, fn)
	local v3 = {}

	CollectionService:GetInstanceAddedSignal(tag):Connect(function(instance)
		if instance:IsDescendantOf(workspace) then
			v3[instance] = fn(instance)
		end
	end)

	CollectionService:GetInstanceRemovedSignal(tag):Connect(function(p)
		local v4 = v3[p]

		if v4 then
			v4()
			v3[p] = nil
		end
	end)

	for _, v4 in ipairs(CollectionService:GetTagged(tag)) do
		if v4:IsDescendantOf(workspace) then
			v3[v4] = fn(v4)
		end
	end
end

RunService.Stepped:Connect(function(_, _)
	local v3 = tick() * 2
	local v4 = {}
	local v5 = {}

	for k, v6 in v do
		local v7 = v2[k]
		local rotation = k.CFrame.Rotation

		local v8 = math.max(0.2, 1 - k.Size.Magnitude / 60)

		local v9 = v8 * 0.005
		local v10 = math.clamp(v8 ^ 2, 0.4, 0.8) * 0.25 * 10

		local v11 = v7 + Vector3.new(0, math.sin(v6.Y * 100 + v3) * 0.5 * v10, 0)
		local v12 = rotation * CFrame.Angles(v6.X * v9, v6.Y * v9, v6.Z * v9)

		table.insert(v4, CFrame.new(v11) * v12)
		table.insert(v5, k)
	end

	workspace:BulkMoveTo(v5, v4, Enum.BulkMoveMode.FireCFrameChanged)
end)

onTaggedInstance("GodCube", function(instance)
	local total = 0
	local cframe = CFrame.Angles(0, 0, 0)

	local postSimulationConnection = RunService.PostSimulation:Connect(function(dt)
		total += dt

		if random:NextNumber() < 0.4 then
			cframe = CFrame.Angles(
				math.rad((random:NextNumber(-10, 10))),
				math.rad((random:NextNumber(-10, 10))),
				(math.rad((random:NextNumber(-10, 10))))
			)
		end

		instance:PivotTo(CFrame.new(instance.WorldPivot.Position) * CFrame.Angles(0, math.rad(total * 90), 0) * cframe)
	end)

	return function()
		postSimulationConnection:Disconnect()
	end
end)

onTaggedInstance("FloatingRock", function(p)
	v[p] = random:NextUnitVector()
	v2[p] = p.CFrame.Position

	return function()
		v[p] = nil
		v2[p] = nil
	end
end)

return nil