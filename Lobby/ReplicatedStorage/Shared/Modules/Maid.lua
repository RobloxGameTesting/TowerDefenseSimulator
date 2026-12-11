local v = {
	["function"] = function(callback)
		callback()
	end,
	table = function(p)
		for _, v in { "Disconnect", "Destroy", "destroy", "disconnect" } do
			if p[v] then
				p[v](p)
				break
			end
		end
	end,
	RBXScriptConnection = function(connection)
		connection:Disconnect()
	end,
	Instance = function(instance)
		instance:Destroy()
	end,
	thread = function(p)
		if coroutine.status(p) == "running" then
			task.cancel(p)
		end
	end
}

local Maid = {}
Maid.__index = Maid

function Maid.Mark(p, p2, p3)
	if v[typeof(p2)] then
		p.trash[#p.trash + 1] = p2

		if p3 then
			p.keys[p3] = p2
		end
	else
		error(("Maid does not support type \"%s\""):format((typeof(p2))), 2)
	end
end

function Maid.Get(p, p2)
	return p.keys[p2]
end

function Maid:Unmark(p)
	if not p then
		self.trash = {}

		return
	end

	local trash = self.trash

	for i = 1, #trash do
		if trash[i] == p then
			table.remove(trash, i)
			self.keys[p] = nil
			break
		end
	end
end

function Maid:Sweep()
	local trash = self.trash

	for i = 1, #trash do
		local v2 = trash[i]
		v[typeof(v2)](v2)
	end

	self.trash = {}
	self.keys = {}
end

function Maid.new()
	local self = setmetatable({}, Maid)
	self.trash = {}
	self.keys = {}
	return self
end

Maid.Destroy = Maid.Sweep

return Maid