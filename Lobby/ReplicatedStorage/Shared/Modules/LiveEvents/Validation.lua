local Definitions = require(script.Parent.Definitions)
local LegacyParameters = require(script.Parent.LegacyParameters)

local Validation = {}

function Validation.finite(value): boolean
	return type(value) == "number" and value == value and math.abs(value) < 1e999
end

local function boundedString(value, p: number, flag: boolean?): boolean
	return type(value) == "string" and #value <= p and (flag == true or string.find(value, "%S") ~= nil)
end

local function exactKeys(items, p): boolean -- 1 equivalent call inferred from this helper
	for k in items do
		if type(k) ~= "string" or not p[k] then
			return false
		end
	end

	return true
end

function Validation.parameters(p: string, items)
	local v = Definitions.ById[p]

	if not v then
		return nil, "This action is not supported by this server."
	end

	if type(items) ~= "table" then
		return nil, "Action settings must be a table."
	end

	local v2 = {}
	local result = {}

	for _, field in v.fields do
		v2[field.key] = true
		local v3 = items[field.key]

		if v3 == nil then
			v3 = field.default
		end

		if field.kind == "number" then
			if
				not Validation.finite(v3)
				or v3 < (field.min or -1e999)
				or (field.max or 1e999) < v3
				or field.integer and v3 % 1 ~= 0
			then
				return nil, field.label .. " is outside its permitted range."
			end
		elseif field.kind == "select" then
			if type(v3) ~= "string" or not table.find(field.options or {}, v3) then
				return nil, "Choose a supported " .. string.lower(field.label) .. "."
			end
		elseif field.kind == "text" or field.kind == "content" then
			local max = field.max or 180
			local v4

			if type(v3) == "string" and #v3 <= max then
				v4 = string.find(v3, "%S") ~= nil
			else
				v4 = false
			end

			if not v4 then
				return nil, field.label .. " is empty or too long."
			end
		elseif type(v3) ~= "boolean" then
			return nil, field.label .. " must be on or off."
		end

		result[field.key] = v3
	end

	if p == "spawn-slop-army" then
		v2.minProgress = true
		v2.maxProgress = true
	end

	if not exactKeys(items, v2) then -- inferred equivalent call
		return nil, "Action settings contain an unknown field."
	end

	if p == "randomize-tower-sizes" and result.minScale > result.maxScale then
		return nil, "Smallest scale must not exceed largest scale."
	end

	local v3 = LegacyParameters.validate(p, result)

	if v3 then
		return nil, v3
	end

	return result, nil
end

return Validation