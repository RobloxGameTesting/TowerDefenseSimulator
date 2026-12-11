--!native
local none = newproxy(true)
local object = setmetatable({ none = none, NONE = none }, { __index = table })

function object.reconcile(items, p)
	for k, item in pairs(items) do
		if type(k) ~= "string" then
			continue
		end

		if p[k] == nil then
			if type(item) == "table" then
				p[k] = object.deepClone(item)
			else
				p[k] = item
			end
		elseif type(p[k]) == "table" and type(item) == "table" then
			object.reconcile(item, p[k])
		end
	end

	return p
end

function object.index(items, p)
	for k, item in pairs(items) do
		if item == p then
			return k
		end
	end

	return nil
end

function object.merge(...)
	local result = {}

	for i = 1, select("#", ...) do
		local v = select(i, ...)

		if type(v) ~= "table" then
			continue
		end

		for k, v2 in v do
			if v2 == none then
				v2 = nil
			end

			result[k] = v2
		end
	end

	return result
end

function object.mergeList(...)
	local v = {}

	for _, v2 in { ... } do
		for _, v3 in v2 do
			object.insert(v, v3)
		end
	end

	return v
end

function object.reverse(list)
	local v = {}

	for i = #list, 1, -1 do
		object.insert(v, list[i])
	end

	return v
end

function object.pull(p, p2)
	object.remove(p, object.index(p, p2))
end

function object.deepClone(items)
	local clones = {}

	if getmetatable(items) then
		return items
	end

	for k, clone in pairs(items) do
		if type(clone) == "table" then
			clone = object.deepClone(clone)
		end

		clones[k] = clone
	end

	return clones
end

function object.deepCompare(items, items2): boolean
	if items == items2 then
		return true
	end

	if not (items and items2) then
		return false
	end

	if next(items) == nil and next(items2) == nil then
		return true
	end

	if next(items) == nil or next(items2) == nil then
		return false
	end

	for k, item in pairs(items) do
		if type(item) == "table" and not getmetatable(item) then
			if not object.deepCompare(item, items2[k]) then
				return false
			end
		elseif item ~= items2[k] then
			return false
		end
	end

	for k, item in pairs(items2) do
		if type(item) == "table" and not getmetatable(item) then
			if not object.deepCompare(item, items[k]) then
				return false
			end
		elseif item ~= items[k] then
			return false
		end
	end

	return true
end

function object.shallowCompare(items, items2): boolean
	for k, item in pairs(items) do
		if items2[k] ~= item then
			return false
		end
	end

	for k, item in pairs(items2) do
		if items[k] ~= item then
			return false
		end
	end

	return true
end

function object.move(p, p2, p3)
	local v = p[p2]

	if p2 < p3 then
		p3 -= 1
	end

	object.remove(p, p2)
	object.insert(p, p3, v)
end

function object.flatMap(items, callback)
	local v = {}

	for k, item in pairs(items) do
		local v2 = callback(item, k)

		if not v2 then
			continue
		end

		for _, v3 in pairs(v2) do
			object.insert(v, v3)
		end
	end

	return v
end

function object.map(items, callback)
	local v = {}

	for k, item in pairs(items) do
		local v2 = callback(item, k)

		if v2 then
			object.insert(v, v2)
		end
	end

	return v
end

function object.flatten(items)
	local v = {}

	for _, item in pairs(items) do
		if type(item) == "table" then
			for _, v2 in pairs(object.flatten(item)) do
				object.insert(v, v2)
			end
		else
			object.insert(v, item)
		end
	end

	return v
end

function object.count(items)
	local count = 0

	for _ in items do
		count += 1
	end

	return count
end

function object.keys(items)
	local v = {}

	for k in items do
		object.insert(v, k)
	end

	return v
end

function object.values(items)
	local v = {}

	for _, item in items do
		object.insert(v, item)
	end

	return v
end

function object.random(list)
	if #list == 0 then
		return nil, nil
	end

	local integer = Random.new():NextInteger(1, #list)
	return list[integer], integer
end

function object.weightedRandom(items, p)
	local v = {}
	local total = 0

	for _, item in items do
		local weight = item.weight
		object.insert(v, {
			value = item.value,
			min = total,
			max = total + weight
		})

		total += weight
	end

	local v2 = p or Random.new()
	local number = v2:NextNumber(0, total)
	v2:NextNumber()

	for _, v3 in v do
		if v3.min <= number and number < v3.max then
			return v3.value
		end
	end

	return nil
end

function object.filter(items, callback)
	local result = {}

	for k, item in items do
		if callback(item, k) then
			result[k] = item
		end
	end

	return result
end

function object.filterList(items, callback)
	local v = {}

	for k, item in items do
		if callback(item, k) then
			object.insert(v, item)
		end
	end

	return v
end

function object:shuffle()
	local random = Random.new()

	for i = #self, 2, -1 do
		local integer = random:NextInteger(1, i)
		local item = self[integer]
		local item2 = self[i]
		self[i] = item
		self[integer] = item2
	end

	return self
end

function object.reduce(items, callback, p)
	for k, item in pairs(items) do
		p = callback(p, item, k)
	end

	return p
end

return object