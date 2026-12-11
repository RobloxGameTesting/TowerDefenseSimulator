local number = require(script.Parent.Parent:WaitForChild("number"))

return function(p)
	local v = p and true or false

	if v then
		if p == 0 or p == "" then
			return false
		end

		return not number.isNaN(p)
	end

	return v
end