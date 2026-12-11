local CustomRandom = require(script.CustomRandom)

local random = Random.new()

local function resolveRandom(p) -- 3 equivalent calls inferred from this helper
	return p or random
end

return table.freeze({
	new = function(p: number, p2: number?)
		return CustomRandom.new(p, p2)
	end,
	choice = function(list, p)
		if #list == 0 then
			error("cannot choose from an empty array", 2)
		end

		return list[(resolveRandom(p)):NextInteger(1, #list)] -- inferred equivalent call
	end,
	weightedChoice = function(list, p)
		if #list == 0 then
			error("cannot choose from an empty weighted array", 2)
		end

		local total = 0

		for i = 1, #list do
			local item = list[i]

			if type(item) ~= "table" then
				error(`weighted entry at index {i} must be a table`, 2)
			end

			if item.value == nil then
				error(`weighted entry at index {i} must include a non-nil value`, 2)
			end

			local weight = item.weight

			if type(weight) ~= "number" then
				error(`weight at index {i} must be a number`, 2)
			end

			if weight ~= weight or weight == 1e999 or weight == -1e999 then
				error(`weight at index {i} must be finite`, 2)
			end

			if weight < 0 then
				error(`weight at index {i} cannot be negative`, 2)
			end

			total += weight

			if total == 1e999 then
				error("weighted array total weight must be finite", 2)
			end
		end

		if total == 0 then
			error("weighted array must have a positive total weight", 2)
		end

		local number = (resolveRandom(p)):NextNumber(0, total) -- inferred equivalent call
		local total2 = 0
		local value = nil

		for i = 1, #list do
			local item = list[i]

			if not (item.weight > 0) then
				continue
			end

			value = item.value
			total2 += item.weight

			if number < total2 then
				return item.value
			end
		end

		return value
	end,
	shuffle = function(p, p2)
		local clone = table.clone(p);
		(resolveRandom(p2)):Shuffle(clone) -- inferred equivalent call

		return clone
	end,
	CustomRandom = CustomRandom
})