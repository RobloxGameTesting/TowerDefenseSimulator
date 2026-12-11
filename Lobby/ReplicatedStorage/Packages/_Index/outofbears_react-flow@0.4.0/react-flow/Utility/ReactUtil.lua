return {
	updateReactChild = function(items)
		if type(items) ~= "table" then
			return items
		end

		local result = {}

		for k, item in items do
			result[k] = item
		end

		return result
	end
}