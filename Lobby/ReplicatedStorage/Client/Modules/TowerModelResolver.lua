local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local TowerModelResolver = { Changed = Signal.new() }

local v = {}
local v2 = {}
local v3 = {}
local connections = {}

local flag = false
local count = 0
local flag2 = false
local v4 = nil

local function getTowersFolder() -- 4 equivalent calls inferred from this helper
	local towers = workspace:FindFirstChild("Towers")
	return if towers and towers:IsA("Folder") then towers else nil
end

local function normalizeId(p) -- 2 equivalent calls inferred from this helper
	if p == nil then
		return nil
	end

	return (tostring(p))
end

local function queueChanged() -- 4 equivalent calls inferred from this helper
	count += 1

	if flag2 then
		return
	end

	flag2 = true
	task.defer(function()
		flag2 = false
		TowerModelResolver.Changed:Fire(count)
	end)
end

local function findReplacementModel(p: string, p2) -- 2 equivalent calls inferred from this helper
	for k, v5 in v2 do
		if k ~= p2 and v5 == p and k.Parent ~= nil then
			return k
		end
	end

	return nil
end

local function unregisterModel(p) -- 2 equivalent calls inferred from this helper
	local v5 = false
	local v6 = v2[p]

	if v6 then
		v2[p] = nil

		if v[v6] == p then
			local replacementModel = findReplacementModel(v6, p) -- inferred equivalent call
			v[v6] = replacementModel

			if replacementModel ~= p then
				v5 = true
			end
		end
	end

	local connection = v3[p]

	if connection then
		connection:Disconnect()
		v3[p] = nil
	end

	return v5
end

local function refreshModel(instance)
	if v4 and instance:IsDescendantOf(v4) then
		local v5 = v2[instance]
		local id = normalizeId(instance:GetAttribute("TowerUID")) -- inferred equivalent call

		if v5 == id and (id == nil or v[id] == instance) then
			return false
		end

		local v6

		if v5 and v[v5] == instance then
			v[v5] = findReplacementModel(v5, instance) -- inferred equivalent call
			v6 = true
		else
			v6 = false
		end

		if not id then
			v2[instance] = nil

			return v6
		end

		local v7 = v[id] ~= instance or v6

		v[id] = instance
		v2[instance] = id
		return v7
	end

	return unregisterModel(instance) -- inferred equivalent call
end

local function registerModel(model) -- 2 equivalent calls inferred from this helper
	if not v3[model] then
		v3[model] = model:GetAttributeChangedSignal("TowerUID"):Connect(function()
			if refreshModel(model) then
				queueChanged() -- inferred equivalent call
			end
		end)
	end

	return (refreshModel(model))
end

local function registerTree(model)
	local tree = false

	if model:IsA("Model") then
		tree = registerModel(model) or false -- inferred equivalent call
	end

	for _, model2 in model:GetDescendants() do
		if model2:IsA("Model") then
			tree = registerModel(model2) or tree -- inferred equivalent call
		end
	end

	return tree
end

local function clearFolderState()
	for _, connection in connections do
		connection:Disconnect()
	end

	table.clear(connections)

	for _, connection in v3 do
		connection:Disconnect()
	end

	table.clear(v3)
	table.clear(v)
	table.clear(v2)
	v4 = nil
end

local function watchFolder(instance)
	if v4 == instance then
		return
	end

	clearFolderState()
	v4 = instance

	if instance then
		table.insert(connections, instance.DescendantAdded:Connect(function(model)
			if model:IsA("Model") then
				if not v3[model] then
					v3[model] = model:GetAttributeChangedSignal("TowerUID"):Connect(function()
						if refreshModel(model) then
							queueChanged() -- inferred equivalent call
						end
					end)
				end

				if refreshModel(model) then
					count += 1

					if flag2 then
						return
					end

					flag2 = true
					task.defer(function()
						flag2 = false
						TowerModelResolver.Changed:Fire(count)
					end)
				end
			end
		end))

		table.insert(connections, instance.DescendantRemoving:Connect(function(model)
			if model:IsA("Model") and unregisterModel(model) then -- inferred equivalent call
				count += 1

				if flag2 then
					return
				end

				flag2 = true
				task.defer(function()
					flag2 = false
					TowerModelResolver.Changed:Fire(count)
				end)
			end
		end))

		table.insert(connections, instance:GetPropertyChangedSignal("Name"):Connect(function()
			if instance.Name ~= "Towers" then
				watchFolder(getTowersFolder()) -- inferred equivalent call
			end
		end))

		table.insert(connections, instance.AncestryChanged:Connect(function()
			if instance.Parent ~= workspace then
				watchFolder(getTowersFolder()) -- inferred equivalent call
			end
		end))

		registerTree(instance)
	end

	queueChanged() -- inferred equivalent call
end

local function start()
	if flag then
		return
	end

	flag = true

	workspace.ChildAdded:Connect(function(child)
		if child.Name == "Towers" then
			watchFolder(getTowersFolder()) -- inferred equivalent call
		end
	end)

	workspace.ChildRemoved:Connect(function(child)
		if child == v4 then
			if v4 == nil then
				return
			end

			clearFolderState()
			v4 = nil
			queueChanged() -- inferred equivalent call
		end
	end)

	watchFolder(getTowersFolder()) -- inferred equivalent call
end

function TowerModelResolver.getVersion()
	start()
	return count
end

function TowerModelResolver.observe(callback)
	start()

	local flag3 = true
	local changedConnection = TowerModelResolver.Changed:Connect(function(p)
		if flag3 then
			callback(p)
		end
	end)

	task.defer(function()
		if flag3 then
			callback(count)
		end
	end)

	return function()
		flag3 = false
		changedConnection:Disconnect()
	end
end

function TowerModelResolver.getModel(p)
	start()
	local id = normalizeId(p) -- inferred equivalent call

	if id == nil then
		return nil
	end

	return v[id]
end

function TowerModelResolver.getTargetPart(instance)
	if not instance then
		return nil
	end

	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")

	if humanoidRootPart and humanoidRootPart:IsA("BasePart") then
		return humanoidRootPart
	end

	return instance.PrimaryPart
end

return TowerModelResolver