local WeightTable = {}

function WeightTable.new(options)
	local result = {}

	result._random = Random.new()
	result._sum = 0
	result._table = options or {}

	local function updateSum() -- 2 equivalent calls inferred from this helper
		result._sum = 0

		for _, v in result._table do
			result._sum += v.Chance
		end
	end

	function result:AddEntry(p)
		table.insert(self._table, p)
		updateSum() -- inferred equivalent call
	end

	function result:RemoveEntry(p)
		for k, v in pairs(self._table) do
			if v == p then
				table.remove(self._table, k)
				break
			end
		end

		updateSum() -- inferred equivalent call
	end

	function result:Select()
		local integer = self._random:NextInteger(1, self._sum)
		local total = 0

		for _, v in self._table do
			total += v.Chance

			if integer <= total and (not v.Prerequisite or v.Prerequisite()) then
				return v
			end
		end

		return nil
	end

	function result:IsEmpty(): boolean
		return next(self._table) == nil
	end

	function result:Clone()
		local clone = table.clone(self._table)

		return WeightTable.new(clone)
	end

	result._sum = 0

	for _, v in result._table do
		result._sum += v.Chance
	end

	return result
end

return WeightTable