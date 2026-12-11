local function readPathSegments(value: string)
	local result = {}
	local total = 1
	local count = #value

	local function skipWhitespace()
		while total <= count and value:sub(total, total):match("%s") do
			total += 1
		end
	end

	local function readIdentifier()
		local v = total

		if not value:sub(total, total):match("[%a_]") then
			return nil
		end

		total += 1

		while total <= count and value:sub(total, total):match("[%w_]") do
			total += 1
		end

		return value:sub(v, total - 1)
	end

	local function readStringLiteral()
		local v = value:sub(total, total)

		if v ~= "\"" and v ~= "'" then
			return nil
		end

		total += 1

		local v2 = {}

		while total <= count do
			local v3 = value:sub(total, total)

			if v3 == "\\" then
				local v4 = value:sub(total + 1, total + 1)

				if v4 == "" then
					return nil
				end

				table.insert(v2, v4)
				total += 2
			elseif v3 == v then
				total += 1
				return table.concat(v2)
			else
				table.insert(v2, v3)
				total += 1
			end
		end

		return nil
	end

	skipWhitespace()

	local v = readIdentifier()

	if not v then
		return nil
	end

	table.insert(result, v)

	while total <= count do
		skipWhitespace()

		local v2 = value:sub(total, total)

		if v2 == "." then
			total += 1

			local v3 = readIdentifier()

			if not v3 then
				return nil
			end

			table.insert(result, v3)
		else
			if v2 ~= "[" then
				break
			end

			total += 1
			skipWhitespace()

			local v3 = readStringLiteral()

			if not v3 then
				return nil
			end

			skipWhitespace()

			if value:sub(total, total) ~= "]" then
				return nil
			end

			total += 1
			table.insert(result, v3)
		end
	end

	skipWhitespace()
	return if not (total <= count) then result else nil
end

local function getRelativeCutscenePath(p: string)
	local v = readPathSegments(p)

	if not v then
		return nil
	end

	for k, v2 in v do
		if v2 ~= "CutScenes" then
			continue
		end

		local v3 = v[k - 1]

		if v3 == "workspace" or v3 == "Workspace" then
			local v4 = {}

			for i = k + 2, #v do
				table.insert(v4, v[i])
			end

			if #v4 == 0 then
				return nil
			end

			return table.concat(v4, "/")
		end
	end

	if v[1] == "workspace" or v[1] == "Workspace" or v[1] == "game" or #v <= 1 then
		return nil
	end

	return table.concat(v, "/")
end

local function splitEmitArguments(value: string)
	local v = nil
	local flag = false
	local v2 = 0
	local result = {}
	local v3 = 1

	for i = 1, #value do
		local v4 = value:sub(i, i)

		if v then
			if flag then
				flag = false
			elseif v4 == "\\" then
				flag = true
			elseif v4 == v then
				v = nil
			end
		elseif v4 == "\"" or v4 == "'" then
			v = v4
		elseif v4 == "[" then
			v2 += 1
		elseif v4 == "]" then
			v2 = math.max(v2 - 1, 0)
		elseif v4 == "," and v2 == 0 then
			table.insert(result, value:sub(v3, i - 1))
			v3 = i + 1
		end
	end

	table.insert(result, value:sub(v3))
	return result
end

local function readCodeBeginEvents(instance, list, result)
	local codeBegin = instance:FindFirstChild("codeBegin")

	if not (codeBegin and codeBegin:IsA("StringValue")) then
		return
	end

	for k in codeBegin.Value:gmatch("shared%.vfx%.emit%s*%((.-)%)") do
		for _, v in splitEmitArguments(k) do
			local relativeCutscenePath = getRelativeCutscenePath(v)

			if not relativeCutscenePath then
				continue
			end

			table.insert(list, { Name = "VFX", Parameter = relativeCutscenePath })

			result.VFX = relativeCutscenePath
		end
	end
end

return {
	Read = function(instance)
		local result = {}
		local result2 = {}
		local kfMarkers = instance:FindFirstChild("KFMarkers")

		if not kfMarkers then
			readCodeBeginEvents(instance, result, result2)
			return result, result2
		end

		local children = kfMarkers:GetChildren()
		table.sort(children, function(a, b): boolean
			return (tonumber(a.Name) or 1e999) < (tonumber(b.Name) or 1e999)
		end)

		for _, stringValue in children do
			local val = stringValue:FindFirstChild("Val")

			if not (tonumber(stringValue.Name) and stringValue:IsA("StringValue") and stringValue.Value ~= "" and val) then
				continue
			end

			if not val:IsA("StringValue") then
				continue
			end

			table.insert(result, { Name = stringValue.Value, Parameter = val.Value })

			result2[stringValue.Value] = val.Value
		end

		readCodeBeginEvents(instance, result, result2)

		return result, result2
	end
}