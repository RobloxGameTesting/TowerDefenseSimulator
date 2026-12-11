local children = {}
local function parentChild(instance, item)
	if item == nil then
		return
	end

	if typeof(item) == "Instance" then
		item.Parent = instance
	elseif type(item) == "table" then
		for _, item2 in pairs(item) do
			parentChild(instance, item2)
		end
	end
end

local Create = { Children = children }

local function create(className, items)
	local instance = Instance.new(className)

	if not items then
		return instance
	end

	for k, item in pairs(items) do
		if k == children then
			parentChild(instance, item)
		elseif type(k) == "string" then
			instance[k] = item
		else
			parentChild(instance, item)
		end
	end

	return instance
end

setmetatable(Create, {
	__call = function(_, p, p2)
		return create(p, p2)
	end
})

return Create