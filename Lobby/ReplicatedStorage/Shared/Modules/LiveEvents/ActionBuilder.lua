require(script.Parent.Types)

local ActionBuilder = {}

local v = {
	contexts = true,
	conflicts = true,
	chaos = true,
	destructive = true,
	confirmation = true,
	defaultTarget = true,
	stops = true,
	replaces = true,
	finishOnApply = true,
	lifetime = true,
	rehearsable = true,
	repeatable = true,
	allowConcurrent = true,
	version = true
}

local v2 = { Lobby = true, Game = true }

function ActionBuilder.number(p: string, label: string, default: number, min: number, max: number, integer: boolean?)
	return {
		key = p,
		label = label,
		kind = "number",
		default = default,
		min = min,
		max = max,
		integer = integer
	}
end

function ActionBuilder.duration(value: number?, flag: boolean?)
	return ActionBuilder.number("duration", "Duration (seconds)", value or 30, 1, 120, flag)
end

function ActionBuilder.select(p: string, label: string, options, default: string, preview: string?)
	return {
		key = p,
		label = label,
		kind = "select",
		options = options,
		default = default,
		preview = preview
	}
end

function ActionBuilder.toggle(p: string, label: string, default: boolean)
	return { key = p, label = label, kind = "boolean", default = default }
end

function ActionBuilder.text(p: string, label: string, default: string, max: number)
	return {
		key = p,
		label = label,
		kind = "text",
		default = default,
		max = max
	}
end

function ActionBuilder.content(p: string, label: string, default: string, value: number?)
	return {
		key = p,
		label = label,
		kind = "content",
		default = default,
		max = value or 80
	}
end

function ActionBuilder.seconds(p: number)
	return function()
		return p
	end
end

function ActionBuilder.untilRunEnd(): number
	return 1e999
end

function ActionBuilder.action(id: string, label: string, description: string, category: string, fields, options)
	local v3 = options or {}

	for k in v3 do
		assert(v[k], `Live event action "{id}" has unknown option "{k}"`)
	end

	assert(
		v3.lifetime == nil or type(v3.lifetime) == "function",
		`Live event action "{id}" needs a lifetime function, such as Action.seconds(10)`
	)

	local contexts = v3.contexts or { "Game" }
	assert(#contexts > 0, `Live event action "{id}" needs at least one context`)

	for _, context in contexts do
		assert(v2[context], `Live event action "{id}" has unknown context "{context}"`)
	end

	local set = {}
	local durationField = nil

	for _, item in fields do
		assert(not set[item.key], `Live event action "{id}" declares field "{item.key}" twice`)
		set[item.key] = true

		if item.key == "duration" then
			durationField = "duration"
		end
	end

	assert(
		durationField ~= nil or v3.finishOnApply ~= nil or v3.lifetime ~= nil,
		`Live event action "{id}" has no duration field. Set finishOnApply = true if it ends once` .. " applied, or lifetime if it keeps running."
	)

	return {
		id = id,
		version = v3.version or 1,
		label = label,
		description = description,
		category = category,
		contexts = contexts,
		fields = fields,
		durationField = durationField,
		lifetime = v3.lifetime,
		conflictGroups = v3.conflicts or {},
		chaosEligible = v3.chaos == true,
		destructive = v3.destructive == true,
		confirmation = v3.confirmation,
		defaultTarget = v3.defaultTarget,
		stops = v3.stops,
		replaces = v3.replaces,
		finishOnApply = v3.finishOnApply,
		rehearsable = v3.rehearsable ~= false,
		repeatable = v3.repeatable,
		allowConcurrent = v3.allowConcurrent
	}
end

return ActionBuilder