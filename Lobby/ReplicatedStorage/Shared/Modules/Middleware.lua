local v = {}

function v.new()
	return (setmetatable({ _registry = {} }, { __index = v }))
end

function v:use(p, callback, p2: number?)
	local v2 = self._registry[p]

	if not v2 then
		v2 = {}
		self._registry[p] = v2
	end

	if not table.find(v2, callback) then
		if p2 then
			table.insert(v2, p2, callback)
		else
			table.insert(v2, callback)
		end
	end

	return function()
		local index = table.find(v2, callback)

		if index then
			table.remove(v2, index)
		end
	end
end

function v:run(p, p2)
	local v2 = self._registry[p]

	if not v2 then
		return
	end

	local count = 0
	local function next()
		count += 1
		local v3 = v2[count]

		if v3 then
			v3(p2, next)
		end
	end

	count += 1
	local v3 = v2[count]

	if v3 then
		v3(p2, next)
	end
end

return (v.new())