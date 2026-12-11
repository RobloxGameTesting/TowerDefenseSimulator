local v = {}
local Commands = {}

function Commands.register(p: string, callback)
	v[p] = callback
end

function Commands.execute(p: string)
	local v2 = v[p]

	if v2 == nil then
		warn(`[Quill.Commands] No handler registered for action "{p}"`)
		return false
	end

	local success, result = pcall(v2)

	if not success then
		warn(`[Quill.Commands] Action "{p}" failed: {result}`)
	end

	return success
end

function Commands.evaluate(p: string): boolean
	local v2 = v[p]

	if v2 == nil then
		warn(`[Quill.Commands] No handler registered for predicate "{p}"`)
		return false
	end

	local success, result = pcall(v2)

	if not success then
		warn(`[Quill.Commands] Predicate "{p}" failed: {result}`)
		return false
	end

	return result ~= false and result ~= nil
end

return Commands