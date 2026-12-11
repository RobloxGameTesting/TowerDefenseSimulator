local AliasTable = {}
AliasTable.__index = AliasTable

function AliasTable.new(options, p)
	local self = setmetatable({}, AliasTable)

	self._probabilities = options or {}
	self._rng = p or Random.new()

	self._sum = 0

	return self
end

function AliasTable:_refreshSum()
	local total = 0

	for _, probability in ipairs(self._probabilities) do
		total += probability.probability
	end

	self._sum = total
end

function AliasTable:Add(id, probability: number)
	table.insert(self._probabilities, { id = id, probability = probability })

	self:_refreshSum()
end

function AliasTable:Remove(p)
	for i, probability in ipairs(self._probabilities) do
		if probability.id == p then
			table.remove(self._probabilities, i)
			break
		end
	end

	self:_refreshSum()
end

function AliasTable:Update(p, probability: number)
	for i, probability2 in ipairs(self._probabilities) do
		if probability2.id == p then
			self._probabilities[i].probability = probability
			break
		end
	end

	self:_refreshSum()
end

function AliasTable:Roll()
	local number = self._rng:NextNumber(0, self._sum)
	local total = 0

	for _, probability in ipairs(self._probabilities) do
		total += probability.probability

		if number <= total then
			return probability.id
		end
	end
end

return AliasTable