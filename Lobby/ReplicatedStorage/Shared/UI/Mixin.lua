local Mixin = {}

Mixin.__index = Mixin
setmetatable(Mixin, {
	__call = function(p)
		return p.new()
	end
})

function Mixin.new()
	return (setmetatable({ _events = {} }, Mixin))
end

function Mixin:Destroy()
	table.clear(self._events)
	setmetatable(self, nil)
end

function Mixin:Include(p, p2)
	self._events[p] = p2
end

function Mixin:Use(p, ...)
	if self._events[p] then
		return self._events[p](...)
	end

	return nil
end

return Mixin