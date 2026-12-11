local Definitions = require(script.Parent.Definitions)
local Selection = {}

function Selection.seed(p: number, value: string)
	for i = 1, #value do
		p = (p * 31 + string.byte(value, i)) % 2147483646
	end

	return (math.max(p, 1))
end

function Selection.chaos(p: number, options)
	local random = Random.new(p)
	local v = {}

	for _, action in Definitions.Actions do
		if not action.chaosEligible or action.destructive or not table.find(action.contexts, "Game") then
			continue
		end

		table.insert(v, action)
	end

	for i = #v, 2, -1 do
		local integer = random:NextInteger(1, i)
		local v2 = v[integer]
		local v3 = v[i]
		v[i] = v2
		v[integer] = v3
	end

	local clone = table.clone(options or {})
	local ids = {}

	for _, v2 in v do
		local flag = true

		for _, conflictGroup in v2.conflictGroups do
			if clone[conflictGroup] then
				flag = false
				break
			end
		end

		if not flag then
			continue
		end

		table.insert(ids, v2.id)

		for _, conflictGroup in v2.conflictGroups do
			if conflictGroup ~= "tower-upgrades" then
				clone[conflictGroup] = true
			end
		end

		if #ids == 10 then
			return ids, nil
		end
	end

	return nil, "Chaos needs ten compatible actions. Stop conflicting effects and try again."
end

return Selection