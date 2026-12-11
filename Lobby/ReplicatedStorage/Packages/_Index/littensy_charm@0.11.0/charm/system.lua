local frozen = table.freeze({
	None = 0,
	Mutable = 1,
	Watching = 2,
	RecursedCheck = 4,
	Recursed = 8,
	Dirty = 16,
	Pending = 32
})

local v = nil
local v2 = nil
local v3 = nil

local function isValidLink(p, p2): boolean
	local v4 = p2.depsTail

	while v4 do
		if v4 == p then
			return true
		end

		v4 = v4.prevDep
	end

	return false
end

local function propagate(subs)
	repeat
		local sub = subs.sub
		local v4 = sub.flags

		if bit32.band(v4, 60) == 0 then
			sub.flags = bit32.bor(v4, 32)
		elseif bit32.band(v4, 12) == 0 then
			v4 = 0
		elseif bit32.band(v4, 4) == 0 then
			sub.flags = bit32.bor(bit32.band(v4, 4294967287), 32)
		elseif bit32.band(v4, 48) == 0 then
			local v5 = sub.depsTail
			local flag

			while true do
				if not v5 then
					flag = false
					break
				end

				if v5 == subs then
					flag = true
					break
				end

				v5 = v5.prevDep
			end

			if flag then
				sub.flags = bit32.bor(v4, 40)
				v4 = bit32.band(v4, 1)
			else
				v4 = 0
			end
		else
			v4 = 0
		end

		if bit32.band(v4, 6) == 2 then
			v2(sub)
		end

		local subs2 = bit32.btest(v4, 1) and sub.subs

		if subs2 then
			propagate(subs2)
		end

		subs = subs.nextSub
	until not subs
end

local function shallowPropagate(subs)
	repeat
		local sub = subs.sub
		local flags = sub.flags

		if bit32.band(flags, 48) == 32 then
			sub.flags = bit32.bor(flags, 16)

			if bit32.band(flags, 6) == 2 then
				v2(sub)
			end
		end

		subs = subs.nextSub
	until not subs
end

local function checkDirty(deps, dep)
	while true do
		local dep2 = deps.dep
		local flags = dep2.flags

		if bit32.btest(dep.flags, 16) then
			return true
		end

		if bit32.band(flags, 17) == 17 then
			if v(dep2) then
				local subs = dep2.subs

				if subs.nextSub then
					shallowPropagate(subs)
				end

				return true
			end
		elseif bit32.band(flags, 33) == 33 then
			if checkDirty(dep2.deps, dep2) then
				if v(dep2) then
					local subs = dep2.subs

					if subs.nextSub then
						shallowPropagate(subs)
					end

					return true
				end
			else
				dep2.flags = bit32.band(flags, 4294967263)
			end
		end

		deps = deps.nextDep

		if not deps then
			return false
		end
	end
end

local System = {}
System.ReactiveFlags = frozen

function System.link(dep, state, version: number)
	local depsTail = state.depsTail

	if depsTail and depsTail.dep == dep then
		return
	end

	local v4 = if depsTail then depsTail.nextDep else state.deps

	if v4 and v4.dep == dep then
		v4.version = version
		state.depsTail = v4
	else
		local subsTail = dep.subsTail

		if subsTail and subsTail.version == version and subsTail.sub == state then
			return
		end

		local v5 = {
			version = version,
			dep = dep,
			sub = state,
			prevDep = depsTail,
			nextDep = v4,
			prevSub = subsTail
		}

		state.depsTail = v5
		dep.subsTail = v5

		if v4 then
			v4.prevDep = v5
		end

		if depsTail then
			depsTail.nextDep = v5
		else
			state.deps = v5
		end

		if subsTail then
			subsTail.nextSub = v5
		else
			dep.subs = v5
		end
	end
end

function System.unlink(data, p)
	local v4 = p or data.sub
	local dep = data.dep
	local prevDep = data.prevDep
	local nextDep = data.nextDep
	local nextSub = data.nextSub
	local prevSub = data.prevSub

	if nextDep then
		nextDep.prevDep = prevDep
	else
		v4.depsTail = prevDep
	end

	if prevDep then
		prevDep.nextDep = nextDep
	else
		v4.deps = nextDep
	end

	if nextSub then
		nextSub.prevSub = prevSub
	else
		dep.subsTail = prevSub
	end

	if prevSub then
		prevSub.nextSub = nextSub
		return nextDep
	end

	dep.subs = nextSub

	if not nextSub then
		v3(dep)
	end

	return nextDep
end

System.propagate = propagate
System.checkDirty = checkDirty
System.shallowPropagate = shallowPropagate

function System.createReactiveSystem(callback, callback2, callback3)
	v = callback
	v2 = callback2
	v3 = callback3
end

return System