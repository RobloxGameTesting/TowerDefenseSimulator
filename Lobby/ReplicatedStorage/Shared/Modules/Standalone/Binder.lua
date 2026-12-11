local Binder = {}
Binder.__index = Binder

function Binder.new()
	return (setmetatable({ Binds = {} }, Binder))
end

function Binder.Invoke(p, p2, ...)
	if p.Binds[p2] then
		return p.Binds[p2](...)
	end
end

function Binder.On(p, p2, p3)
	if not p.Binds[p2] then
		p.Binds[p2] = p3
	end

	return p.Binds[p2]
end

return Binder