local class = {}
class.__index = class

function class.new(p)
	local object = setmetatable({}, class)
	local writeFn

	if p == nil or typeof(p.write) ~= "function" then
		writeFn = print
	else
		writeFn = p.write
	end

	object._writeFn = writeFn
	object.isTTY = false
	return object
end

function class:write(p: string)
	self._writeFn(p)
end

return { Writeable = class }