local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local Emitter = {}
Emitter.__index = Emitter

function Emitter.new()
	return (setmetatable({ Events = {} }, Emitter))
end

function Emitter:Get(p)
	if not self.Events[p] then
		self.Events[p] = Signal.new()
	end

	return self.Events[p]
end

function Emitter:On(p, p2)
	return self:Get(p):Connect(p2)
end

function Emitter:Emit(p, ...)
	self:Get(p):Fire(...)
end

return Emitter