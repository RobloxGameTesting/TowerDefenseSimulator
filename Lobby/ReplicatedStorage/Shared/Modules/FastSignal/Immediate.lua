--!native
local Deferred = require(script.Parent.Deferred)

local Immediate = {}

for k, v in pairs(Deferred) do
	Immediate[k] = v
end

Immediate.__index = Immediate

local v = nil
local function RunHandlerInFreeThread(callback, ...)
	local v2 = v
	v = nil

	callback(...)

	v = v2
end

local function CreateFreeThread()
	v = coroutine.running()

	while true do
		RunHandlerInFreeThread(coroutine.yield())
	end
end

function Immediate.new()
	return (setmetatable({ _active = true, _head = nil }, Immediate))
end

function Immediate.Is(p): boolean
	return typeof(p) == "table" and getmetatable(p) == Immediate
end

function Immediate:Fire(...)
	local v2 = self._head

	while v2 ~= nil do
		if v2._connection ~= nil then
			if v == nil then
				task.spawn(CreateFreeThread)
			end

			task.spawn(v, v2._handler, ...)
		end

		v2 = v2._next
	end
end

return Immediate