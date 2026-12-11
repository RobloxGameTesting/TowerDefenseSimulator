local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Abbreviate = require(ReplicatedStorage.Shared.Modules.Abbreviate)

return function(value)
	if type(value) == "number" and math.abs(value) >= 10000 and math.abs(value) ~= 1e999 then
		return (value < 0 and "-" or "") .. string.lower(Abbreviate(math.abs(value), 1))
	end

	return (tostring(value))
end