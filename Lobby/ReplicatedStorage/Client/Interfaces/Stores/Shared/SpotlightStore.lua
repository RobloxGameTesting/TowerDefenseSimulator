local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({ objects = {}, selected = nil })
local events = {}

local SpotlightStore = {}
SpotlightStore.getState = signal

local function getEvent(p: string) -- 4 equivalent calls inferred from this helper
	local event = events[p]

	if not event then
		event = Signal.new()
		events[p] = event
	end

	return event
end

function SpotlightStore.connect(p: string, callback)
	return getEvent(p):Connect(callback) -- inferred equivalent call
end

function SpotlightStore.wait(p: string)
	return getEvent(p):Wait() -- inferred equivalent call
end

function SpotlightStore.waitWithTimeout(p: string, duration: number)
	local thread = coroutine.running()
	local flag = false
	local connection = nil

	connection = getEvent(p):Connect(function() -- inferred equivalent call
		if flag then
			return
		end

		flag = true
		connection:Disconnect()
		task.spawn(thread, true)
	end)

	task.delay(duration, function()
		if flag then
			return
		end

		flag = true
		connection:Disconnect()
		task.spawn(thread, false)
	end)

	return coroutine.yield()
end

function SpotlightStore.fire(p: string, ...)
	getEvent(p):Fire(...) -- inferred equivalent call
end

function SpotlightStore.add(p: string, p2)
	local v2 = signal()

	if v2.objects[p] then
		if v2.objects[p] == p2 then
			return
		end

		assert(false, `SpotlightStore: Attempted to add an object with the same name as an existing object ({p})`)
	end

	local clone = tbl.clone(v2)
	clone.objects = tbl.clone(v2.objects)
	clone.objects[p] = p2
	v(clone)
end

function SpotlightStore.remove(p: string)
	local v2 = signal()

	if not v2.objects[p] then
		return
	end

	local clone = tbl.clone(v2)
	clone.objects = tbl.clone(v2.objects)
	clone.objects[p] = nil
	v(clone)
end

function SpotlightStore.select(selected: string?)
	local v2 = signal()

	if v2.selected == selected then
		return
	end

	local clone = tbl.clone(v2)
	clone.selected = selected
	v(clone)
end

return SpotlightStore