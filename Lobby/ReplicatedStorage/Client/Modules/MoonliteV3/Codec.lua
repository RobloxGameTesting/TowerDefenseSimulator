local Document = require(script.Parent.Document)
require(script.Parent.Types)

local Codec = {}
Codec.WireVersion = 1
local frozen = table.freeze({
	Nil = 0,
	False = 1,
	True = 2,
	Number = 3,
	String = 4,
	StringReference = 5,
	Array = 6,
	Map = 7,
	CFrame = 8,
	Vector2 = 9,
	Vector3 = 10,
	Color3 = 11,
	UDim = 12,
	UDim2 = 13,
	Rect = 14,
	NumberRange = 15,
	NumberSequence = 16,
	ColorSequence = 17,
	EnumItem = 18,
	Ray = 19
})

local function validationError(list)
	local v = {}

	for i = 1, math.min(#list, 8) do
		local item = list[i]
		table.insert(v, item.Code .. " at " .. (item.Path or "Document") .. ": " .. item.Message)
	end

	return table.concat(v, "\n")
end

local function sortedKeys(cframe)
	local result = {}

	for k in cframe do
		table.insert(result, k)
	end

	table.sort(result, function(a, b): boolean
		if type(a) == type(b) then
			return a < b
		end

		return type(a) < type(b)
	end)

	return result
end

local function isArray(cframe): boolean
	local count = #cframe
	local count2 = 0

	for k in cframe do
		if type(k) ~= "number" or k % 1 ~= 0 or k < 1 or count < k then
			return false
		end

		count2 += 1
	end

	return count2 == count
end

function Codec.Encode(p)
	local v, v2 = Document.Validate(p)
	assert(v, "Cannot encode Moonlite v3 save:\n" .. validationError(v2))
	local v3 = buffer.create(1024)
	local total = 12
	local v4 = {}
	local count = 0
	local total2 = 0
	local function reserve(p2: number)
		local v5 = total + p2
		assert(v5 <= 134217728, "Moonlite v3 save exceeds the 128 MB codec limit.")

		if buffer.len(v3) < v5 then
			local buf = buffer.create((math.min(134217728, (math.max(v5, buffer.len(v3) * 2)))))
			buffer.copy(buf, 0, v3, 0, total)
			v3 = buf
		end
	end
	local function byte(value: number) -- 20 equivalent calls inferred from this helper
		reserve(1)
		buffer.writeu8(v3, total, value)
		total += 1
	end
	local function count2(p2: number)
		repeat
			local v5 = p2 % 128
			p2 = math.floor(p2 / 128)
			byte(v5 + (p2 > 0 and 128 or 0)) -- inferred equivalent call
		until p2 == 0
	end
	local function number(value: number) -- 2 equivalent calls inferred from this helper
		reserve(8)
		buffer.writef64(v3, total, value)
		total += 8
	end
	local function numbers(...)
		for _, v5 in { ... } do
			number(v5) -- inferred equivalent call
		end
	end
	local function stringValue(str: string)
		local v5 = v4[str]

		if v5 then
			byte(frozen.StringReference) -- inferred equivalent call
			count2(v5)
		else
			count += 1
			v4[str] = count
			byte(frozen.String) -- inferred equivalent call
			count2(#str)
			reserve(#str)
			buffer.writestring(v3, total, str)
			total += #str
		end
	end

	local function write(cframe)
		total2 += 1
		assert(total2 <= 8388608, "Moonlite v3 save contains too many values.")
		local typeName = typeof(cframe)

		if cframe == nil then
			byte(frozen.Nil) -- inferred equivalent call
		elseif typeName == "boolean" then
			local v5 = if cframe then frozen.True else frozen.False
			byte(v5) -- inferred equivalent call
		elseif typeName == "number" then
			byte(frozen.Number) -- inferred equivalent call
			number(cframe) -- inferred equivalent call
		elseif typeName == "string" then
			stringValue(cframe)
		elseif typeName == "table" then
			if isArray(cframe) then
				byte(frozen.Array) -- inferred equivalent call
				count2(#cframe)

				for _, v5 in cframe do
					write(v5)
				end
			else
				byte(frozen.Map) -- inferred equivalent call
				local v5 = sortedKeys(cframe)
				count2(#v5)

				for _, v6 in v5 do
					write(v6)
					write(cframe[v6])
				end
			end
		elseif typeName == "CFrame" then
			byte(frozen.CFrame) -- inferred equivalent call
			numbers(cframe:GetComponents())
		elseif typeName == "Vector2" then
			byte(frozen.Vector2) -- inferred equivalent call
			numbers(cframe.X, cframe.Y)
		elseif typeName == "Vector3" then
			byte(frozen.Vector3) -- inferred equivalent call
			numbers(cframe.X, cframe.Y, cframe.Z)
		elseif typeName == "Color3" then
			byte(frozen.Color3) -- inferred equivalent call
			numbers(cframe.R, cframe.G, cframe.B)
		elseif typeName == "UDim" then
			byte(frozen.UDim) -- inferred equivalent call
			numbers(cframe.Scale, cframe.Offset)
		elseif typeName == "UDim2" then
			byte(frozen.UDim2) -- inferred equivalent call
			numbers(cframe.X.Scale, cframe.X.Offset, cframe.Y.Scale, cframe.Y.Offset)
		elseif typeName == "Rect" then
			byte(frozen.Rect) -- inferred equivalent call
			numbers(cframe.Min.X, cframe.Min.Y, cframe.Max.X, cframe.Max.Y)
		elseif typeName == "NumberRange" then
			byte(frozen.NumberRange) -- inferred equivalent call
			numbers(cframe.Min, cframe.Max)
		elseif typeName == "NumberSequence" then
			byte(frozen.NumberSequence) -- inferred equivalent call
			count2(#cframe.Keypoints)

			for _, keypoint in cframe.Keypoints do
				numbers(keypoint.Time, keypoint.Value, keypoint.Envelope)
			end
		elseif typeName == "ColorSequence" then
			byte(frozen.ColorSequence) -- inferred equivalent call
			count2(#cframe.Keypoints)

			for _, keypoint in cframe.Keypoints do
				numbers(keypoint.Time, keypoint.Value.R, keypoint.Value.G, keypoint.Value.B)
			end
		elseif typeName == "EnumItem" then
			total2 += 2
			assert(total2 <= 8388608, "Moonlite v3 save contains too many values.")
			byte(frozen.EnumItem) -- inferred equivalent call
			stringValue(tostring(cframe.EnumType):gsub("^Enum%.", ""))
			stringValue(cframe.Name)
		else
			if typeName ~= "Ray" then
				error("Unsupported Moonlite v3 codec value: " .. typeName)

				return
			end

			byte(frozen.Ray) -- inferred equivalent call
			numbers(
				cframe.Origin.X,
				cframe.Origin.Y,
				cframe.Origin.Z,
				cframe.Direction.X,
				cframe.Direction.Y,
				cframe.Direction.Z
			)
		end
	end
	write(p)
	buffer.writestring(v3, 0, "MLV3")
	local wireVersion = Codec.WireVersion
	buffer.writeu16(v3, 4, wireVersion)
	buffer.writeu16(v3, 6, 0)
	local v5 = total - 12
	buffer.writeu32(v3, 8, v5)
	local buf = buffer.create(total)
	buffer.copy(buf, 0, v3, 0, total)
	return buf
end

function Codec.Decode(buf: buffer)
	assert(typeof(buf) == "buffer", "Moonlite v3 Decode expects a buffer.")
	local v = buffer.len(buf)

	local v2 = v >= 12 and v <= 134217728
	assert(v2, "Moonlite v3 buffer has an invalid length.")

	assert(buffer.readstring(buf, 0, 4) == "MLV3", "Missing MLV3 save header.")
	assert(buffer.readu16(buf, 4) == Codec.WireVersion, "Unsupported Moonlite v3 wire version; update the reader.")

	assert(buffer.readu16(buf, 6) == 0, "Unsupported Moonlite v3 header flags.")
	assert(buffer.readu32(buf, 8) == v - 12, "Moonlite v3 payload length does not match the buffer.")

	local total = 12
	local v3 = {}
	local count = 0
	local function available(p: number) -- 1 equivalent call inferred from this helper
		if not (p >= 0 and total + p <= v) then
			error("Truncated Moonlite v3 save at byte " .. total .. ".")
		end
	end
	local function byte() -- 2 equivalent calls inferred from this helper
		if not (total + 1 <= v) then
			error("Truncated Moonlite v3 save at byte " .. total .. ".")
		end

		local v4 = buffer.readu8(buf, total)
		total += 1
		return v4
	end

	local function count2()
		local v4 = 1
		local total2 = 0

		for _ = 1, 5 do
			local v5 = byte() -- inferred equivalent call
			total2 += v5 % 128 * v4
			assert(total2 <= 4294967295, "Moonlite v3 count exceeds uint32.")

			if v5 < 128 then
				return total2
			end

			v4 *= 128
		end

		error("Invalid Moonlite v3 variable-length count.")
	end
	local function number() -- 46 equivalent calls inferred from this helper
		if not (total + 8 <= v) then
			error("Truncated Moonlite v3 save at byte " .. total .. ".")
		end

		local v4 = buffer.readf64(buf, total)
		total += 8

		local v5 = v4 == v4 and math.abs(v4) < 1e999
		assert(v5, "Non-finite number in Moonlite v3 save.")

		return v4
	end

	local function collectionCount() -- 4 equivalent calls inferred from this helper
		local v4 = count2()

		local v5 = v4 <= 8388608 and v4 <= v - total
		assert(v5, "Moonlite v3 collection count exceeds remaining data.")

		return v4
	end

	local function fn(p: number)
		assert(p <= 128, "Moonlite v3 save exceeds the maximum data nesting depth.")
		count += 1
		assert(count <= 8388608, "Moonlite v3 save contains too many values.")
		local v4 = byte() -- inferred equivalent call

		if v4 == frozen.Nil then
			return nil
		end

		if v4 == frozen.False then
			return false
		end

		if v4 == frozen.True then
			return true
		end

		if v4 == frozen.Number then
			return number() -- inferred equivalent call
		elseif v4 == frozen.String then
			local v5 = count2()
			available(v5) -- inferred equivalent call
			local v6 = buffer.readstring(buf, total, v5)
			total += v5
			table.insert(v3, v6)
			return v6
		elseif v4 == frozen.StringReference then
			local v5 = count2()
			local v6 = v5 > 0 and v5 <= #v3
			assert(v6, "Invalid Moonlite v3 string reference.")
			return v3[v5]
		elseif v4 == frozen.Array then
			local v5 = collectionCount() -- inferred equivalent call
			local result = table.create(v5)

			for i = 1, v5 do
				local v6 = fn(p + 1)
				assert(v6 ~= nil, "Moonlite v3 arrays cannot contain missing entries.")
				result[i] = v6
			end

			return result
		elseif v4 == frozen.Map then
			local v5 = collectionCount() -- inferred equivalent call
			local result = {}

			for _ = 1, v5 do
				local v6 = fn(p + 1)
				assert(type(v6) == "string" or type(v6) == "number", "Invalid Moonlite v3 map key.")

				assert(result[v6] == nil, "Duplicate map key in Moonlite v3 save.")
				local v7 = fn(p + 1)
				assert(v7 ~= nil, "Moonlite v3 maps cannot contain missing values.")
				result[v6] = v7
			end

			return result
		elseif v4 == frozen.CFrame then
			if not (total + 96 <= v) then
				error("Truncated Moonlite v3 save at byte " .. total .. ".")
			end

			return CFrame.new(
				number(), -- inferred equivalent call
				number(), -- inferred equivalent call
				number(), -- inferred equivalent call
				number(), -- inferred equivalent call
				number(), -- inferred equivalent call
				number(), -- inferred equivalent call
				number(), -- inferred equivalent call
				number(), -- inferred equivalent call
				number(), -- inferred equivalent call
				number(), -- inferred equivalent call
				number(), -- inferred equivalent call
				number() -- inferred equivalent call
			)
		elseif v4 == frozen.Vector2 then
			return Vector2.new(number(), number()) -- inferred equivalent call
		elseif v4 == frozen.Vector3 then
			return (Vector3.new(number(), number(), number())) -- inferred equivalent call
		elseif v4 == frozen.Color3 then
			return Color3.new(number(), number(), number()) -- inferred equivalent call
		elseif v4 == frozen.UDim then
			return UDim.new(number(), number()) -- inferred equivalent call
		elseif v4 == frozen.UDim2 then
			return UDim2.new(number(), number(), number(), number()) -- inferred equivalent call
		elseif v4 == frozen.Rect then
			return Rect.new(number(), number(), number(), number()) -- inferred equivalent call
		elseif v4 == frozen.NumberRange then
			return NumberRange.new(number(), number()) -- inferred equivalent call
		elseif v4 == frozen.NumberSequence then
			local v5 = collectionCount() -- inferred equivalent call
			local v6 = table.create(v5)

			for i = 1, v5 do
				v6[i] = NumberSequenceKeypoint.new(number(), number(), number()) -- inferred equivalent call
			end

			return NumberSequence.new(v6)
		elseif v4 == frozen.ColorSequence then
			local v5 = collectionCount() -- inferred equivalent call
			local v6 = table.create(v5)

			for i = 1, v5 do
				local v7 = number() -- inferred equivalent call
				v6[i] = ColorSequenceKeypoint.new(v7, Color3.new(number(), number(), number())) -- inferred equivalent call
			end

			return ColorSequence.new(v6)
		elseif v4 == frozen.EnumItem then
			local v5 = fn(p)
			local v6 = fn(p)

			local v7 = type(v5) == "string" and type(v6) == "string"
			assert(v7, "Invalid Moonlite v3 enum fields.")

			local enum = Enum
			local success, result = pcall(function()
				return enum[v5][v6]
			end)

			assert(success and typeof(result) == "EnumItem", "Unknown Roblox enum " .. v5 .. "." .. v6 .. ".")

			return result
		else
			if v4 ~= frozen.Ray then
				error("Unknown Moonlite v3 value tag " .. v4 .. " at byte " .. total - 1 .. ".")
				return
			end

			local vector3 = Vector3.new(number(), number(), number()) -- inferred equivalent call
			local vector3_2 = Vector3.new(number(), number(), number()) -- inferred equivalent call
			return Ray.new(vector3, vector3_2)
		end
	end
	local v4 = fn(1)
	assert(total == v, "Trailing bytes after Moonlite v3 document.")
	local v5, v6 = Document.Validate(v4)
	assert(v5, "Invalid decoded Moonlite v3 save:\n" .. validationError(v6))
	return v4
end

return Codec