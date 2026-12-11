require(script.Parent.Log)
local Promise = require(script.Parent.Promise)
local Tables = require(script.Parent.Tables)
require(script.Parent.Types)
local Migrations = {}

function Migrations.makeAddFieldsStep(name: string, p)
	return {
		name = name,
		apply = function(p2)
			return Tables.mergeDeep(p, p2)
		end
	}
end

function Migrations.makeTransformStep(name: string, apply)
	return { name = name, apply = apply }
end

function Migrations.validate(items)
	assert(typeof(items) == "table", "steps must be a table")

	for _, item in items do
		assert(typeof(item) == "table", "step must be a table")
		assert(typeof(item.name) == "string", "step.name must be a string")
		assert(typeof(item.apply) == "function", "step.apply must be a function")
	end
end

function Migrations.apply(data)
	local logger = data.logger
	local v = data.data

	local clone = table.clone(data.appliedMigrations)

	local set = {}

	for _, v2 in clone do
		set[v2] = true
	end

	return Promise.new(function(callback, callback2)
		for _, step in data.steps do
			if set[step.name] then
				continue
			end

			logger:log("trace", "applying migration step", { stepName = step.name })

			local copyDeep = Tables.copyDeep(v)

			local success, result = pcall(step.apply, copyDeep)

			if not success then
				logger:log("error", "failed to apply migration step", {
					stepName = step.name,
					error = result
				})
				return callback2(`Failed migration step '{step.name}': {result}`)
			end

			v = Tables.copyDeep(result)

			table.insert(clone, step.name)

			set[step.name] = true
		end

		return callback({ data = v, appliedMigrations = clone })
	end)
end

function Migrations.getStepNames(items)
	local names = {}

	for _, item in items do
		table.insert(names, item.name)
	end

	return names
end

return Migrations