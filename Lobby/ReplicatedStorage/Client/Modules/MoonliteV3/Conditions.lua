require(script.Parent.Types)

local Conditions = {}

local function issue(list, code: string, message: string, path: string) -- 12 equivalent calls inferred from this helper
	table.insert(list, { Severity = "Error", Code = code, Message = message, Path = path })
end

function Conditions.Validate(p, value: string?)
	local v = {}
	local v2 = {}
	local function visit(value2, path: string, p2: number)
		if p2 > 64 then
			issue(v, "ConditionDepth", "Condition trees must be no deeper than 64 levels.", path) -- inferred equivalent call
			return
		end

		if value2 == nil or type(value2) == "boolean" then
			return
		end

		if type(value2) ~= "table" then
			issue(v, "InvalidCondition", "Use a boolean or a Flag/And/Or/Not condition.", path) -- inferred equivalent call
			return
		end

		if v2[value2] then
			issue(v, "ConditionCycle", "Condition trees must be acyclic and no deeper than 64 levels.", path) -- inferred equivalent call
			return
		end

		if getmetatable(value2) ~= nil then
			issue(v, "ConditionMetatable", "Conditions must contain plain data tables.", path) -- inferred equivalent call
			return
		end

		v2[value2] = true
		local op = value2.Op

		if op == "Flag" then
			if type(value2.Name) ~= "string" or value2.Name == "" then
				issue(v, "InvalidFlagName", "Flag conditions require a nonempty Name.", path .. ".Name") -- inferred equivalent call
			end

			if value2.Operands ~= nil then
				issue(v, "UnexpectedOperands", "Flag conditions use Name, not Operands.", path .. ".Operands") -- inferred equivalent call
			end
		elseif op == "And" or op == "Or" or op == "Not" then
			if value2.Name ~= nil then
				issue(v, "UnexpectedFlagName", op .. " conditions use Operands, not Name.", path .. ".Name") -- inferred equivalent call
			end

			local operands = value2.Operands

			if type(operands) == "table" then
				local count = #operands
				local v3 = true

				for k in operands do
					if not (type(k) ~= "number" or k % 1 ~= 0 or k < 1 or count < k) then
						continue
					end

					v3 = false
				end

				for i = 1, count do
					if operands[i] == nil then
						v3 = false
					end
				end

				if v3 and count ~= 0 and (op ~= "Not" or count == 1) then
					for k, operand in operands do
						visit(operand, path .. ".Operands[" .. k .. "]", p2 + 1)
					end
				else
					issue( -- inferred equivalent call
						v,
						"InvalidOperands",
						op == "Not" and "Not requires exactly one operand." or op .. " requires a nonempty, dense operand array.",
						path .. ".Operands"
					)
				end
			else
				issue(v, "InvalidOperands", op .. " requires an array of conditions.", path .. ".Operands") -- inferred equivalent call
			end
		else
			issue( -- inferred equivalent call
				v,
				"UnknownConditionOperator",
				"Supported condition operators are Flag, And, Or, and Not.",
				path .. ".Op"
			)
		end

		local v3 = {}

		for k in value2 do
			if k ~= "Op" and k ~= "Name" and k ~= "Operands" then
				table.insert(v3, (tostring(k)))
			end
		end

		table.sort(v3)

		for _, v4 in v3 do
			issue(v, "UnknownConditionField", "Remove the unsupported condition field " .. v4 .. ".", path .. "." .. v4) -- inferred equivalent call
		end

		v2[value2] = nil
	end
	visit(p, value or "When", 1)
	return #v == 0, v
end

function Conditions.Evaluate(p, options)
	local v, v2 = Conditions.Validate(p)

	if not v then
		return false, v2
	end

	local nameSet = {}
	local v3 = options or {}
	local function evaluate(data)
		if data == nil then
			return true
		end

		if type(data) == "boolean" then
			return data
		end

		if data.Op == "Flag" then
			local v4 = v3[data.Name]

			if type(v4) == "boolean" then
				return v4
			end

			nameSet[data.Name] = true
			return false
		else
			if data.Op == "Not" then
				return not evaluate(data.Operands[1])
			end

			local v4 = data.Op == "And"

			for _, operand in data.Operands do
				local v5 = evaluate(operand)

				if data.Op == "And" then
					v4 = v4 and v5
				else
					v4 = v4 or v5
				end
			end

			return v4
		end
	end

	local v4 = evaluate(p)
	local v5 = {}

	for k in nameSet do
		table.insert(v5, k)
	end

	table.sort(v5)

	for _, v6 in v5 do
		issue( -- inferred equivalent call
			v2,
			"UnknownFlag",
			"Provide a boolean host flag named '" .. v6 .. "' before starting this clip.",
			"Flags." .. v6
		)
	end

	return v4 and #v2 == 0, v2
end

return Conditions