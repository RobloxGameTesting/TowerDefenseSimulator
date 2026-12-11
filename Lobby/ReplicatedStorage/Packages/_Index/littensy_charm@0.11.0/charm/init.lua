local system = require(script.system)

local link = system.link
local unlink = system.unlink
local propagate = system.propagate
local checkDirty = system.checkDirty
local shallowPropagate = system.shallowPropagate
local createReactiveSystem = system.createReactiveSystem

local count = 0

local v = {}
local count2 = 0
local count3 = 0

local v2 = 0

local activeSub = nil

local function isStudio()
	if game == nil then
		return false
	else
		local RunService = game:GetService("RunService")
		return (RunService:IsStudio())
	end
end

local flags2 = { strict = 0, frozen = 0, trackInnerEffects = true }
local strict

if game == nil then
	strict = false
else
	local RunService = game:GetService("RunService")
	strict = RunService:IsStudio()
end

flags2.strict = strict
local frozen

if game == nil then
	frozen = false
else
	local RunService = game:GetService("RunService")
	frozen = RunService:IsStudio()
end

flags2.frozen = frozen

local function wrapUserSpace(callback)
	if not (flags2.strict and debug.info(1, "s") ~= debug.info(callback, "s")) then
		return callback
	end

	local function fn(thread: thread, flag: boolean, ...)
		if flag then
			if coroutine.status(thread) == "dead" then
				return ...
			end

			error(debug.traceback(thread, "Attempted to yield in an effect or scope"), 0)
		else
			local v3 = ...

			if type(v3) == "string" then
				error(debug.traceback(thread, v3), 0)
			else
				error(tostring(v3), 0)
			end
		end
	end

	return function(...)
		local thread = coroutine.create(callback)
		return fn(thread, coroutine.resume(thread, ...))
	end
end

local function deepFreeze(list)
	if type(list) == "table" and not table.isfrozen(list) and getmetatable(list) == nil then
		table.freeze(list)

		for _, item in list do
			deepFreeze(item)
		end
	end
end

local function getActiveSub()
	return activeSub
end

local function setActiveSub(p)
	local v3 = activeSub
	activeSub = p
	return v3
end

local function purgeDeps(p)
	local depsTail = p.depsTail
	local v3 = if depsTail then depsTail.nextDep else p.deps

	while v3 do
		v3 = unlink(v3, p)
	end
end

local function runCleanups(cleanups)
	local v3 = {}
	local flag = false

	for k, callback in cleanups do
		cleanups[k] = nil
		local v4 = activeSub
		activeSub = nil

		local success, result = pcall(callback)
		activeSub = v4

		if success then
			continue
		end

		table.insert(v3, (tostring(result)))
		flag = true
	end

	if flag then
		error(`Errors occurred during effect cleanup:\n\n{table.concat(v3, "\n\n")}`, 0)
	end
end

local function run(state)
	local flags = state.flags

	if bit32.btest(flags, 16) or bit32.btest(flags, 32) and checkDirty(state.deps, state) then
		runCleanups(state.cleanups)

		if state.flags == 0 then
			return
		end

		count += 1
		state.depsTail = nil
		state.flags = 2
		local v3 = activeSub
		activeSub = state

		local success, result = pcall(state.fn)
		activeSub = v3
		local depsTail = state.depsTail
		local v4 = if depsTail then depsTail.nextDep else state.deps

		while v4 do
			v4 = unlink(v4, state)
		end

		if success and result then
			table.insert(state.cleanups, wrapUserSpace(result))
		elseif not success then
			error(result, 0)
		end

		if state.flags == 0 then
			runCleanups(state.cleanups)
		end
	else
		state.flags = 2
	end
end

local function flush()
	if v2 ~= 0 or count3 ~= 0 then
		return
	end

	local success, result = pcall(function()
		while count3 < count2 do
			count3 += 1
			local v3 = v[count3]
			v[count3] = nil
			run(v3)
		end
	end)

	while count3 < count2 do
		count3 += 1
		local v3 = v[count3]
		v[count3] = nil
		v3.flags = bit32.bor(v3.flags, 10)
	end

	count3 = 0
	count2 = 0

	if not success then
		error(result, 0)
	end
end

local function startBatch()
	v2 += 1
end

local function endBatch()
	v2 -= 1
	flush()
end

local function updateComputed(state)
	count += 1
	state.depsTail = nil
	state.flags = 5
	local v3 = activeSub
	activeSub = state

	local value = state.value
	local success, result = pcall(state.getter, value)
	activeSub = v3

	state.flags = bit32.band(state.flags, 4294967291)
	local depsTail = state.depsTail
	local v4 = if depsTail then depsTail.nextDep else state.deps

	while v4 do
		v4 = unlink(v4, state)
	end

	if success then
		state.value = result
		return value ~= result
	end

	error(result, 0)
end

local function updateSignal(state): boolean
	state.flags = 1
	local pendingValue = state.pendingValue

	if state.currentValue == pendingValue then
		return false
	end

	state.currentValue = pendingValue
	return true
end

local function stopEffect(state)
	state.depsTail = nil
	state.flags = 0
	local depsTail = state.depsTail
	local v3 = if depsTail then depsTail.nextDep else state.deps

	while v3 do
		v3 = unlink(v3, state)
	end

	local subs = state.subs

	if subs then
		unlink(subs, state)
	end

	runCleanups(state.cleanups)
end

local function update(state)
	if state.depsTail then
		return updateComputed(state)
	end

	state.flags = 1
	local pendingValue = state.pendingValue

	if state.currentValue == pendingValue then
		return false
	end

	state.currentValue = pendingValue
	return true
end

local function notify(state)
	local v3 = count2 + 1

	repeat
		count2 += 1
		v[count2] = state

		state.flags = bit32.band(state.flags, 4294967293)

		state = state.subs and state.subs.sub
	until not state or bit32.band(state.flags, 2) == 0

	local v4 = count2

	while v3 < v4 do
		local v5 = v
		local v6 = v
		local v7 = v[v4]
		local v8 = v[v3]
		v5[v3] = v7
		v6[v4] = v8
		v3 += 1
		v4 -= 1
	end
end

local function unwatched(state)
	if bit32.band(state.flags, 1) == 0 then
		state.depsTail = nil
		state.flags = 0
		local depsTail = state.depsTail
		local v3 = if depsTail then depsTail.nextDep else state.deps

		while v3 do
			v3 = unlink(v3, state)
		end

		local subs = state.subs

		if subs then
			unlink(subs, state)
		end

		runCleanups(state.cleanups)
	elseif state.depsTail then
		state.depsTail = nil
		state.flags = 17
		local depsTail = state.depsTail
		local v3 = if depsTail then depsTail.nextDep else state.deps

		while v3 do
			v3 = unlink(v3, state)
		end
	end
end

local function signal(p, callback)
	local v3 = { currentValue = p, pendingValue = p, flags = 1 }

	if flags2.frozen then
		deepFreeze(p)
	end

	local function signalGetter()
		if bit32.btest(v3.flags, 16) then
			local v4 = v3
			v4.flags = 1
			local pendingValue = v4.pendingValue
			local v5

			if v4.currentValue == pendingValue then
				v5 = false
			else
				v4.currentValue = pendingValue
				v5 = true
			end

			local subs = v5 and v3.subs

			if subs then
				shallowPropagate(subs)
			end
		end

		local v4 = activeSub

		while v4 do
			if bit32.btest(v4.flags, 3) then
				link(v3, v4, count)
				break
			end

			local subs = v4.subs
			v4 = if subs then subs.sub else nil
		end

		return v3.currentValue
	end

	local function signalSetter(callback2)
		local pendingValue = nil

		if type(callback2) == "function" then
			local v4 = activeSub
			activeSub = nil

			local success, result = pcall(wrapUserSpace(callback2), v3.pendingValue)
			activeSub = v4

			if success then
				pendingValue = result
			else
				error(result, 2)
			end
		else
			pendingValue = callback2
		end

		local v4

		if callback then
			v4 = not callback(v3.pendingValue, pendingValue)
		else
			v4 = v3.pendingValue ~= pendingValue
		end

		if not v4 then
			return v3.pendingValue
		end

		if flags2.frozen then
			deepFreeze(pendingValue)
		end

		v3.pendingValue = pendingValue
		v3.flags = 17

		local subs = v3.subs

		if subs then
			propagate(subs)
			flush()
		end

		return v3.pendingValue
	end

	return signalGetter, signalSetter
end

local function computed(callback)
	local v3 = { flags = 0, getter = wrapUserSpace(callback) }

	local function computedOper()
		local flags = v3.flags

		if bit32.btest(flags, 16) then
			local subs = updateComputed(v3) and v3.subs

			if subs then
				shallowPropagate(subs)
			end
		elseif bit32.btest(flags, 32) then
			if checkDirty(v3.deps, v3) then
				local subs = updateComputed(v3) and v3.subs

				if subs then
					shallowPropagate(subs)
				end
			else
				v3.flags = bit32.band(flags, 4294967263)
			end
		elseif flags == 0 then
			v3.flags = 5
			local v4 = activeSub
			activeSub = v3

			local success, result = pcall(v3.getter)
			activeSub = v4

			v3.flags = bit32.band(v3.flags, 4294967291)

			if success then
				v3.value = result
			else
				error(result, 2)
			end
		end

		if activeSub then
			link(v3, activeSub, count)
		end

		return v3.value
	end

	return computedOper
end

local function effect(fn)
	local v3 = { fn = wrapUserSpace(fn), flags = 2, cleanups = {} }

	if activeSub and (flags2.trackInnerEffects or activeSub.flags == 0) then
		link(v3, activeSub, 0)
	end

	v2 += 1
	local v4 = activeSub
	activeSub = v3

	local success, result = pcall(v3.fn)
	activeSub = v4

	if success and result then
		table.insert(v3.cleanups, wrapUserSpace(result))
	elseif not success then
		v2 -= 1
		flush()

		error(result, 2)
	end

	v2 -= 1
	flush()

	return function()
		local v5 = v3
		v5.depsTail = nil
		v5.flags = 0
		local depsTail = v5.depsTail
		local v6 = if depsTail then depsTail.nextDep else v5.deps

		while v6 do
			v6 = unlink(v6, v5)
		end

		local subs = v5.subs

		if subs then
			unlink(subs, v5)
		end

		runCleanups(v5.cleanups)
	end
end

local function effectScope(fn, flag: boolean?)
	local v3 = { flags = 0, cleanups = {} }

	if activeSub and not flag then
		link(v3, activeSub, 0)
	end

	local v4 = activeSub
	activeSub = v3

	local success, result = pcall(wrapUserSpace(fn))
	activeSub = v4

	if success and result then
		table.insert(v3.cleanups, wrapUserSpace(result))
	elseif not success then
		error(result, 2)
	end

	return function()
		local v5 = v3
		v5.depsTail = nil
		v5.flags = 0
		local depsTail = v5.depsTail
		local v6 = if depsTail then depsTail.nextDep else v5.deps

		while v6 do
			v6 = unlink(v6, v5)
		end

		local subs = v5.subs

		if subs then
			unlink(subs, v5)
		end

		runCleanups(v5.cleanups)
	end
end

local function trigger(callback)
	local v3 = { flags = 2 }
	local v4 = activeSub
	activeSub = v3

	local success, result = pcall(wrapUserSpace(callback))
	activeSub = v4
	v3.flags = 0

	local deps = v3.deps

	while deps do
		local subs = deps.dep.subs
		deps = unlink(deps, v3)

		if not subs then
			continue
		end

		propagate(subs)
		shallowPropagate(subs)
	end

	flush()

	if not success then
		error(result, 2)
	end
end

local function onCleanup(callback, flag: boolean?)
	if activeSub and activeSub.cleanups then
		table.insert(activeSub.cleanups, wrapUserSpace(callback))
	elseif not flag then
		warn(debug.traceback("onCleanup() can only be called inside an effect or a scope.", 2))
	end
end

local function untracked(callback, ...)
	if not activeSub then
		return callback(...)
	end

	local v3 = activeSub
	activeSub = nil

	local v4 = { pcall(wrapUserSpace(callback), ...) }
	activeSub = v3

	if not v4[1] then
		error(v4[2], 2)
	end

	return unpack(v4, 2)
end

local function batch(callback, ...)
	v2 += 1

	local v3 = { pcall(wrapUserSpace(callback), ...) }
	v2 -= 1
	flush()

	if not v3[1] then
		error(v3[2], 2)
	end

	return unpack(v3, 2)
end

local function isSignal(callback): boolean
	local v3 = debug.info(callback, "n")
	return v3 == "signalGetter" or v3 == "computedOper" or v3 == "atomOper"
end

local function listen(computedOper, callback)
	local v3 = debug.info(computedOper, "n")

	if v3 ~= "signalGetter" and v3 ~= "computedOper" and v3 ~= "atomOper" then
		local v4 = { flags = 0, getter = wrapUserSpace(computedOper) }

		computedOper = function()
			local flags = v4.flags

			if bit32.btest(flags, 16) then
				local subs = updateComputed(v4) and v4.subs

				if subs then
					shallowPropagate(subs)
				end
			elseif bit32.btest(flags, 32) then
				if checkDirty(v4.deps, v4) then
					local subs = updateComputed(v4) and v4.subs

					if subs then
						shallowPropagate(subs)
					end
				else
					v4.flags = bit32.band(flags, 4294967263)
				end
			elseif flags == 0 then
				v4.flags = 5
				local v5 = activeSub
				activeSub = v4

				local success, result = pcall(v4.getter)
				activeSub = v5

				v4.flags = bit32.band(v4.flags, 4294967291)

				if success then
					v4.value = result
				else
					error(result, 2)
				end
			end

			if activeSub then
				link(v4, activeSub, count)
			end

			return v4.value
		end
	end

	local v4 = nil

	return effect(function()
		local v5 = v4
		v4 = computedOper()
		untracked(callback, v4, v5)
	end)
end

local function subscribe(computedOper, callback)
	local v3 = debug.info(computedOper, "n")

	if v3 ~= "signalGetter" and v3 ~= "computedOper" and v3 ~= "atomOper" then
		local v4 = { flags = 0, getter = wrapUserSpace(computedOper) }

		computedOper = function()
			local flags = v4.flags

			if bit32.btest(flags, 16) then
				local subs = updateComputed(v4) and v4.subs

				if subs then
					shallowPropagate(subs)
				end
			elseif bit32.btest(flags, 32) then
				if checkDirty(v4.deps, v4) then
					local subs = updateComputed(v4) and v4.subs

					if subs then
						shallowPropagate(subs)
					end
				else
					v4.flags = bit32.band(flags, 4294967263)
				end
			elseif flags == 0 then
				v4.flags = 5
				local v5 = activeSub
				activeSub = v4

				local success, result = pcall(v4.getter)
				activeSub = v5

				v4.flags = bit32.band(v4.flags, 4294967291)

				if success then
					v4.value = result
				else
					error(result, 2)
				end
			end

			if activeSub then
				link(v4, activeSub, count)
			end

			return v4.value
		end
	end

	local v4 = nil
	local flag = true

	return effect(function()
		local v5 = v4
		v4 = computedOper()

		if flag then
			flag = false
		else
			untracked(callback, v4, v5)
		end
	end)
end

local function mapped(callback, callback2)
	local v3 = wrapUserSpace(callback)
	local v4 = wrapUserSpace(callback2)

	local v5 = {}
	local v6 = {}
	local v7 = {
		flags = 0,
		getter = wrapUserSpace(function(options)
			local clone = options or {}
			local v7 = v5
			v5 = v3()

			for k in v7 do
				if v5[k] ~= nil then
					continue
				end

				local v8 = v6[k]

				if v8 == nil then
					continue
				end

				if clone == options then
					clone = table.clone(clone)
				end

				clone[v8] = nil
				v6[k] = nil
			end

			for k, v8 in v5 do
				if v8 == v7[k] then
					continue
				end

				local v9, v10 = v4(v8, k)

				if v10 == nil then
					v10 = k
				end

				local v11 = v6[k]

				if v11 == nil or v11 == v10 then
					if clone[v10] ~= v9 then
						if clone == options then
							clone = table.clone(clone)
						end

						clone[v10] = v9
						v6[k] = v10
					end
				else
					if clone == options then
						clone = table.clone(clone)
					end

					clone[v11] = nil
					clone[v10] = v9
					v6[k] = v10
				end
			end

			return clone
		end)
	}

	local function computedOper()
		local flags = v7.flags

		if bit32.btest(flags, 16) then
			local subs = updateComputed(v7) and v7.subs

			if subs then
				shallowPropagate(subs)
			end
		elseif bit32.btest(flags, 32) then
			if checkDirty(v7.deps, v7) then
				local subs = updateComputed(v7) and v7.subs

				if subs then
					shallowPropagate(subs)
				end
			else
				v7.flags = bit32.band(flags, 4294967263)
			end
		elseif flags == 0 then
			v7.flags = 5
			local v8 = activeSub
			activeSub = v7

			local success, result = pcall(v7.getter)
			activeSub = v8

			v7.flags = bit32.band(v7.flags, 4294967291)

			if success then
				v7.value = result
			else
				error(result, 2)
			end
		end

		if activeSub then
			link(v7, activeSub, count)
		end

		return v7.value
	end

	return computedOper
end

createReactiveSystem(update, notify, unwatched)
local Charm = {}
Charm.ReactiveFlags = system.ReactiveFlags
Charm.flags = flags2

function Charm.atom(p, callback)
	local v3, v4 = signal(p, callback)

	local function atomOper(...)
		if select("#", ...) == 0 then
			return (v3())
		end

		return (v4((...)))
	end

	return atomOper
end

Charm.signal = signal
Charm.computed = computed
Charm.effect = effect
Charm.effectScope = effectScope
Charm.trigger = trigger
Charm.untracked = untracked
Charm.batch = batch
Charm.subscribe = subscribe
Charm.listen = listen

function Charm.observe(callback, callback2)
	local v3 = wrapUserSpace(callback)
	local v4 = wrapUserSpace(callback2)

	local v5 = {}
	local flag = false

	local function updateScopes(items)
		for k, v6 in v5 do
			if items[k] ~= nil then
				continue
			end

			v5[k] = nil
			v6()

			if flag then
				return
			end
		end

		for k, item in items do
			if v5[k] ~= nil then
				continue
			end

			local v6 = effectScope(function()
				return v4(item, k)
			end, true)

			if flag then
				v6()
				break
			end

			v5[k] = v6
		end
	end

	return effectScope(function()
		effect(function()
			untracked(updateScopes, v3())
		end)

		return function()
			flag = true

			for k, v6 in v5 do
				v5[k] = nil
				v6()
			end
		end
	end)
end

Charm.mapped = mapped
Charm.onCleanup = onCleanup
Charm.getActiveSub = getActiveSub
Charm.setActiveSub = setActiveSub
Charm.startBatch = startBatch
Charm.endBatch = endBatch
return Charm