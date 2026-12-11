local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local TagObserver = require(ReplicatedStorage.Shared.Modules.TagObserver)

local v = {}

RunService.Heartbeat:Connect(function()
	if next(v) == nil then
		return
	end

	local v2 = os.clock() * 6.283185307179586

	for k, v3 in v do
		local v4 = math.sin(v2 / 3 + v3.phase) * 0.25
		local v5 = math.sin(v2 / 5 + v3.phase) * 0.17453292519943295

		k.CFrame = CFrame.new(v3.pivot + Vector3.new(0, 1, 0) * v4) * CFrame.Angles(0, v5, 0) * v3.offset
	end
end)

TagObserver("UmbraBow", function(folder)
	local v2 = {}

	local function rephase()
		local v3 = {}
		local total = Vector3.new(0, 0, 0)

		for k, v4 in v2 do
			table.insert(v3, k)
			total += v4.Position
		end

		if #v3 == 0 then
			return
		end

		local average = total / #v3

		table.sort(v3, function(a, b): boolean
			return a.Name < b.Name
		end)

		for k, v4 in v3 do
			v[v4] = {
				pivot = average,
				offset = CFrame.new(-average) * v2[v4],
				phase = -(k - 1) * 0.8
			}
		end
	end

	local function add(part) -- 2 equivalent calls inferred from this helper
		if part:IsA("BasePart") and not v2[part] then
			v2[part] = part.CFrame
			rephase()
		end
	end

	local function remove(p)
		if v2[p] then
			v2[p] = nil
			v[p] = nil
			rephase()
		end
	end

	add(folder) -- inferred equivalent call

	for _, descendant in folder:GetDescendants() do
		add(descendant) -- inferred equivalent call
	end

	local descendantAddedConnection = folder.DescendantAdded:Connect(add)
	local descendantRemovingConnection = folder.DescendantRemoving:Connect(remove)

	return function()
		descendantAddedConnection:Disconnect()
		descendantRemovingConnection:Disconnect()

		for k, cframe in v2 do
			v[k] = nil
			k.CFrame = cframe
		end
	end
end, { workspace })

return nil