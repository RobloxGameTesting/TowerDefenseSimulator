require(script.Parent.Types)

local Paths = {}

function Paths.Child(Workspace, p: string, className: string?)
	if Workspace:IsA("Workspace") and p == "CurrentCamera" then
		local currentCamera = Workspace.CurrentCamera

		if currentCamera and (className == nil or currentCamera:IsA(className)) then
			return currentCamera
		end

		return nil
	else
		local v = nil

		for _, child in Workspace:GetChildren() do
			if not (child.Name == p and (className == nil or child.ClassName == className)) then
				continue
			end

			if v then
				return nil
			end

			v = child
		end

		return v
	end
end

function Paths.Walk(p, list, list2, value: number?)
	for i = value or 1, #list do
		if not p then
			return nil
		end

		p = Paths.Child(p, list[i], list2 and list2[i])
	end

	return p
end

function Paths.SceneSuffix(list, p)
	for k, item in list do
		if item == "CutScenes" then
			return k + 2
		end
	end

	if list[1] == "Asset" then
		return 2
	end

	if p then
		for k, item in list do
			if item == p.Name then
				return k + 1
			end
		end
	end

	return nil
end

function Paths.Target(data, data2)
	local selected = data2.Bindings and data2.Bindings[data.Id]

	if selected then
		return selected
	end

	if data2.ResolveTarget then
		return data2.ResolveTarget(data)
	end

	local path = data.Path

	if data2.ObjectRoot then
		local sceneSuffix = Paths.SceneSuffix(path, data2.ObjectRoot)

		local v = sceneSuffix and Paths.Walk(data2.ObjectRoot, path, data.Classes, sceneSuffix)

		if v then
			return v
		end
	end

	local root = data2.Root or game
	local v = (path[1] == "game" or path[1] == root.Name) and 2 or 1
	return Paths.Walk(root, path, data.Classes, v)
end

function Paths.Reference(data, data2)
	if data2.ResolveReference then
		return data2.ResolveReference(data)
	end

	local v

	if data.Scope == "Scene" then
		v = data2.ObjectRoot
	else
		v = data2.Root or game
	end

	if not v then
		return nil
	end

	local path = data.Path
	local v2 = (path[1] == "Asset" or path[1] == "game" or path[1] == v.Name) and 2 or 1

	return Paths.Walk(v, path, data.Classes, v2)
end

return Paths