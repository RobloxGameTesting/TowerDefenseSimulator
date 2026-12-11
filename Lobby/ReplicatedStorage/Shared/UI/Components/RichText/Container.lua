local v = {
	Get = function(p)
		return p.value
	end,
	Set = function(p, p2)
		p.value = p2
		return p2
	end
}

return (setmetatable({}, {
	__call = function(_, p)
		return (setmetatable({ value = p }, { __index = v }))
	end
}))