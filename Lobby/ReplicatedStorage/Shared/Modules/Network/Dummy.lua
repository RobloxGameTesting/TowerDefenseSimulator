local Dummy = {}
Dummy.__index = Dummy

local function fn() end

setmetatable(Dummy, {
	__index = function()
		return fn
	end
})

return Dummy