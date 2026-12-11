local Concur = require(script.Parent.Concur)
local Loader = {}

function Loader.LoadChildren(instance, callback)
	local children = {}

	for _, moduleScript in instance:GetChildren() do
		if not (moduleScript:IsA("ModuleScript") and (not callback or callback(moduleScript))) then
			continue
		end

		local success, result = pcall(require, moduleScript)

		if success then
			children[moduleScript.Name] = result
		else
			warn("Failed to load module: " .. moduleScript:GetFullName())
			warn(result)
		end
	end

	return children
end

function Loader.LoadDescendants(folder, callback)
	local descendants = {}

	for _, moduleScript in folder:GetDescendants() do
		if not (moduleScript:IsA("ModuleScript") and (not callback or callback(moduleScript))) then
			continue
		end

		local success, result = pcall(require, moduleScript)

		if success then
			descendants[moduleScript.Name] = result
		else
			warn("Failed to load module: " .. moduleScript:GetFullName())
			warn(result)
		end
	end

	return descendants
end

function Loader.MatchesName(p: string)
	return function(p2): boolean
		return p2.Name:match(p) ~= nil
	end
end

function Loader.SpawnAll(items, p: string)
	local all = {}

	for k, item in items do
		if typeof(item) ~= "table" then
			continue
		end

		local v = item[p]

		if type(v) ~= "function" then
			continue
		end

		local v2 = Concur.spawn(function()
			debug.setmemorycategory(k)
			v(item)
		end)

		task.delay(5, function()
			if v2:IsCompleted() then
				return
			end

			warn(`Module '{k}' took longer than 5 seconds to start. Please check your {p} function.`)
		end)
		v2:OnCompleted(function(p2)
			if p2 then
				warn(p2)
			end
		end)

		table.insert(all, v2)
	end

	return all
end

return Loader