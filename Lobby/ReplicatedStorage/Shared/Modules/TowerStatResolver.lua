local TowerStatResolver = {}
local function deepAssign(p, items)
	for k, item in items do
		if type(item) == "table" then
			local v = p[k]

			if type(v) ~= "table" then
				v = {}
				p[k] = v
			end

			deepAssign(v, item)
		else
			p[k] = item
		end
	end
end

function TowerStatResolver:mergeStats(p)
	self.Extras = nil

	deepAssign(self, p)

	return self
end

return TowerStatResolver