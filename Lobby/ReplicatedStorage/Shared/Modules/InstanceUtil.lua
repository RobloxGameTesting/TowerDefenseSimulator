local function getPath(instance, instance2)
	if not instance2:IsDescendantOf(instance) then
		error(`Instance {instance2:GetFullName()} is not a descendant of {instance:GetFullName()}`)
	end

	local v = { instance2.Name }

	while instance2.Parent and instance2.Parent ~= instance do
		instance2 = instance2.Parent
		table.insert(v, 1, instance2.Name)
	end

	return table.concat(v, "/")
end

local InstanceUtil = {}

function InstanceUtil.clearDescendantsByType(folder, items)
	for _, descendant in folder:GetDescendants() do
		for _, className in items do
			if descendant:IsA(className) then
				descendant:Destroy()
				break
			end
		end
	end
end

function InstanceUtil.create(className: string, items)
	local instance = Instance.new(className)

	if items then
		for k, item in items do
			instance[k] = item
		end
	end

	return instance
end

function InstanceUtil.move(instance, p, parent, flag: boolean?, flag2: boolean?)
	local path = getPath(p, instance)
	local child = parent

	for _, childName in string.split(path, "/") do
		child = child:FindFirstChild(childName)

		if not child then
			child = nil
			break
		end
	end

	if child then
		child:Destroy()
	end

	local v = string.split(path, "/")
	table.remove(v, #v)

	for k, childName in v do
		local child2 = parent:FindFirstChild(childName)

		if child2 then
			parent = child2
		elseif flag then
			local joined = table.concat(v, "/", 1, k)
			local folder = p

			for _, childName2 in string.split(joined, "/") do
				folder = folder:FindFirstChild(childName2)

				if not folder then
					folder = nil
					break
				end
			end

			assert(folder, `Could not find original Instance for path segment "{joined}"`)
			local v2

			if folder:IsA("Folder") then
				v2 = Instance.new("Folder")
				v2.Name = folder.Name
			else
				v2 = folder:Clone()
				v2:ClearAllChildren()
			end

			v2.Parent = parent
			parent = v2
		else
			error(`Could not find path segment "{childName}" in asset "{path}"`)
			parent = child2
		end
	end

	if flag2 ~= false then
		instance = instance:Clone()
	end

	instance.Parent = parent

	return instance
end

function InstanceUtil.resolvePath(instance, value: string, flag: boolean?)
	for _, childName in string.split(value, "/") do
		if flag then
			instance = instance:WaitForChild(childName)
		else
			instance = instance:FindFirstChild(childName)
		end

		if not instance then
			return nil
		end
	end

	return instance
end

function InstanceUtil.getPathName(value: string)
	local v = string.split(value, "/")
	return v[#v]
end

InstanceUtil.getPath = getPath
return InstanceUtil