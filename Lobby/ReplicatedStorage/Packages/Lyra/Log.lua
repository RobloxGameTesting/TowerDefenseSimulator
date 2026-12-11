local v = { "fatal", "error", "warn", "info", "debug", "trace" }

local Log = { level = "info" }

function Log.setLevel(level: string)
	if table.find(v, level) == nil then
		error(`Invalid log level: '{level}'`)
	end

	Log.level = level
end

local class = {}
class.__index = class

function class:log(level: string, message: string, items)
	if table.find(v, level) > table.find(v, Log.level) then
		return
	end

	local clone = table.clone(self._context)

	if items then
		for k, item in items do
			clone[k] = item
		end
	end

	local success, result = pcall(function()
		self._logCallback({ level = level, message = message, context = clone })
	end)

	if not success then
		warn(`Error in log callback: {result}`)
	end
end

function class:extend(items)
	local clone = table.clone(self._context)

	for k, item in items do
		clone[k] = item
	end

	return (setmetatable({ _logCallback = self._logCallback, _context = clone }, class))
end

function Log.createLogger(logCallback, options)
	return (setmetatable({
		_logCallback = logCallback,
		_context = options or {}
	}, class))
end

return Log