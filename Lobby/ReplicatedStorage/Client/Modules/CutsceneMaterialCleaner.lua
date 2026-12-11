local MaterialService = game:GetService("MaterialService")

local v = {}
return {
	Mount = function(instance)
		local customMaterials = instance:FindFirstChild("CustomMaterials")

		if not customMaterials then
			return function() end
		end

		assert(customMaterials:IsA("Folder"), "Cutscene CustomMaterials must be a Folder")

		local names = {}
		local nameSet = {}
		local function release()
			for _, v2 in names do
				local v3 = v[v2]

				if not v3 then
					continue
				end

				v3.Users -= 1

				if v3.Users ~= 0 then
					continue
				end

				v[v2] = nil
				v3.Instance:Destroy()
			end

			table.clear(names)
		end

		local success, result = pcall(function()
			for _, materialVariant in customMaterials:GetDescendants() do
				if not materialVariant:IsA("MaterialVariant") then
					continue
				end

				local name = materialVariant.Name
				assert(not nameSet[name], `Duplicate custom material {name} in cutscene package`)
				nameSet[name] = true
				local v2 = v[name]

				if v2 then
					assert(v2.Instance.Parent == MaterialService, `Custom material {name} was removed`)

					v2.Users += 1
				else
					assert(
						not MaterialService:FindFirstChild(name),
						`Custom material {name} conflicts with an existing MaterialService variant`
					)

					local clone = materialVariant:Clone()
					clone.Parent = MaterialService
					v[name] = { Instance = clone, Users = 1 }
				end

				table.insert(names, name)
			end
		end)

		if not success then
			release()
			error(result, 2)
		end

		local flag = false
		return function()
			if flag then
				return
			end

			flag = true
			release()
		end
	end
}