--!native
local Msgpack = {}

local band = bit32.band
local bor = bit32.bor
local createBuffer = buffer.create
local len = buffer.len
local copy = buffer.copy
local readstring = buffer.readstring
local writestring = buffer.writestring
local readu8 = buffer.readu8
local readi8 = buffer.readi8
local writeu8 = buffer.writeu8
local writei8 = buffer.writei8
local lshift = bit32.lshift
local extract = bit32.extract
local floor = math.floor
local modf = math.modf
local sign = math.sign
local byte = string.byte
local createTable = table.create

local function reverse(buf: buffer, offset: number, p: number) -- 5 equivalent calls inferred from this helper
	for i = 1, p // 2 do
		local v = readu8(buf, offset + i - 1)
		copy(buf, offset + i - 1, buf, offset + p - i, 1)
		writeu8(buf, offset + p - i, v)
	end
end

local function writeu16(buf: buffer, offset: number, value: number) -- 6 equivalent calls inferred from this helper
	buffer.writeu16(buf, offset, value)
	local v = readu8(buf, offset + 1 - 1)
	copy(buf, offset + 1 - 1, buf, offset + 2 - 1, 1)
	writeu8(buf, offset + 2 - 1, v)
end

local function writei16(buf: buffer, offset: number, value: number) -- 1 equivalent call inferred from this helper
	buffer.writei16(buf, offset, value)
	local v = readu8(buf, offset + 1 - 1)
	copy(buf, offset + 1 - 1, buf, offset + 2 - 1, 1)
	writeu8(buf, offset + 2 - 1, v)
end

local function writeu32(buf: buffer, offset: number, value: number) -- 8 equivalent calls inferred from this helper
	buffer.writeu32(buf, offset, value)
	reverse(buf, offset, 4) -- inferred equivalent call
end

local function writei32(buf: buffer, offset: number, value: number) -- 1 equivalent call inferred from this helper
	buffer.writei32(buf, offset, value)
	reverse(buf, offset, 4) -- inferred equivalent call
end

local function writef64(buf: buffer, offset: number, value: number) -- 1 equivalent call inferred from this helper
	buffer.writef64(buf, offset, value)
	reverse(buf, offset, 8)
end

local function readu16(buf: buffer, offset: number) -- 6 equivalent calls inferred from this helper
	local v = readu8(buf, offset + 1 - 1)
	copy(buf, offset + 1 - 1, buf, offset + 2 - 1, 1)
	writeu8(buf, offset + 2 - 1, v)

	return (buffer.readu16(buf, offset))
end

local function readi16(buf: buffer, offset: number) -- 1 equivalent call inferred from this helper
	local v = readu8(buf, offset + 1 - 1)
	copy(buf, offset + 1 - 1, buf, offset + 2 - 1, 1)
	writeu8(buf, offset + 2 - 1, v)

	return (buffer.readi16(buf, offset))
end

local function readu32(buf: buffer, offset: number) -- 10 equivalent calls inferred from this helper
	reverse(buf, offset, 4) -- inferred equivalent call
	return (buffer.readu32(buf, offset))
end

local function readi32(buf: buffer, offset: number) -- 1 equivalent call inferred from this helper
	reverse(buf, offset, 4) -- inferred equivalent call
	return (buffer.readi32(buf, offset))
end

local function readf32(buf: buffer, offset: number) -- 1 equivalent call inferred from this helper
	reverse(buf, offset, 4) -- inferred equivalent call
	return (buffer.readf32(buf, offset))
end

local function readf64(buf: buffer, offset: number) -- 1 equivalent call inferred from this helper
	reverse(buf, offset, 8)
	return (buffer.readf64(buf, offset))
end

local function parse(buf: buffer, offset: number)
	local v = readu8(buf, offset)

	if v == 192 then
		return nil, offset + 1
	elseif v == 194 then
		return false, offset + 1
	elseif v == 195 then
		return true, offset + 1
	end

	if v == 196 then
		local v2 = readu8(buf, offset + 1)
		local buf2 = createBuffer(v2)
		copy(buf2, 0, buf, offset + 2, v2)
		return buf2, offset + 2 + v2
	elseif v == 197 then
		local v2 = readu16(buf, offset + 1) -- inferred equivalent call
		local buf2 = createBuffer(v2)
		copy(buf2, 0, buf, offset + 3, v2)
		return buf2, offset + 3 + v2
	elseif v == 198 then
		local v2 = readu32(buf, offset + 1) -- inferred equivalent call
		local buf2 = createBuffer(v2)
		copy(buf2, 0, buf, offset + 5, v2)
		return buf2, offset + 5 + v2
	elseif v == 199 then
		local v2 = readu8(buf, offset + 1)
		local buf2 = createBuffer(v2)
		copy(buf2, 0, buf, offset + 3, v2)
		return Msgpack.Extension.new(readu8(buf, offset + 2), buf2), offset + 2 + v2
	elseif v == 200 then
		local v2 = readu16(buf, offset + 1) -- inferred equivalent call
		local buf2 = createBuffer(v2)
		copy(buf2, 0, buf, offset + 4, v2)
		return Msgpack.Extension.new(readu8(buf, offset + 3), buf2), offset + 3 + v2
	elseif v == 201 then
		local v2 = readu32(buf, offset + 1) -- inferred equivalent call
		local buf2 = createBuffer(v2)
		copy(buf2, 0, buf, offset + 6, v2)
		return Msgpack.Extension.new(readu8(buf, offset + 5), buf2), offset + 5 + v2
	elseif v == 202 then
		return readf32(buf, offset + 1), offset + 5 -- inferred equivalent call
	elseif v == 203 then
		return readf64(buf, offset + 1), offset + 9 -- inferred equivalent call
	else
		if v == 204 then
			return readu8(buf, offset + 1), offset + 2
		end

		if v == 205 then
			return readu16(buf, offset + 1), offset + 3 -- inferred equivalent call
		elseif v == 206 then
			return readu32(buf, offset + 1), offset + 5 -- inferred equivalent call
		elseif v == 207 then
			return Msgpack.UInt64.new(readu32(buf, offset + 1), readu32(buf, offset + 5)), offset + 9 -- inferred equivalent call
		else
			if v == 208 then
				return readi8(buf, offset + 1), offset + 2
			end

			if v == 209 then
				return readi16(buf, offset + 1), offset + 3 -- inferred equivalent call
			elseif v == 210 then
				return readi32(buf, offset + 1), offset + 5 -- inferred equivalent call
			elseif v == 211 then
				return Msgpack.Int64.new(readu32(buf, offset + 1), readu32(buf, offset + 5)), offset + 9 -- inferred equivalent call
			elseif v == 212 then
				local buf2 = createBuffer(1)
				copy(buf2, 0, buf, offset + 2, 1)
				return Msgpack.Extension.new(readu8(buf, offset + 1), buf2), offset + 3
			elseif v == 213 then
				local buf2 = createBuffer(2)
				copy(buf2, 0, buf, offset + 2, 2)
				return Msgpack.Extension.new(readu8(buf, offset + 1), buf2), offset + 4
			elseif v == 214 then
				local buf2 = createBuffer(4)
				copy(buf2, 0, buf, offset + 2, 4)
				return Msgpack.Extension.new(readu8(buf, offset + 1), buf2), offset + 6
			elseif v == 215 then
				local buf2 = createBuffer(8)
				copy(buf2, 0, buf, offset + 2, 8)
				return Msgpack.Extension.new(readu8(buf, offset + 1), buf2), offset + 10
			elseif v == 216 then
				local buf2 = createBuffer(16)
				copy(buf2, 0, buf, offset + 2, 16)
				return Msgpack.Extension.new(readu8(buf, offset + 1), buf2), offset + 18
			elseif v == 217 then
				local v2 = readu8(buf, offset + 1)
				return readstring(buf, offset + 2, v2), offset + 2 + v2
			elseif v == 218 then
				local v2 = readu16(buf, offset + 1) -- inferred equivalent call
				return readstring(buf, offset + 3, v2), offset + 3 + v2
			elseif v == 219 then
				local v2 = readu32(buf, offset + 1) -- inferred equivalent call
				return readstring(buf, offset + 5, v2), offset + 5 + v2
			elseif v == 220 then
				local v2 = readu16(buf, offset + 1) -- inferred equivalent call
				local tbl = createTable(v2)
				local v3 = offset + 3

				for i = 1, v2 do
					local v4
					v4, v3 = parse(buf, v3)
					tbl[i] = v4
				end

				return tbl, v3
			elseif v == 221 then
				local v2 = readu32(buf, offset + 1) -- inferred equivalent call
				local tbl = createTable(v2)
				local v3 = offset + 5

				for i = 1, v2 do
					local v4
					v4, v3 = parse(buf, v3)
					tbl[i] = v4
				end

				return tbl, v3
			elseif v == 222 then
				local v2 = readu16(buf, offset + 1) -- inferred equivalent call

				local v3 = offset + 3
				local result = {}

				for _ = 1, v2 do
					local v4, v5 = parse(buf, v3)
					local v6
					v6, v3 = parse(buf, v5)
					result[v4] = v6
				end

				return result, v3
			elseif v == 223 then
				local v2 = readu32(buf, offset + 1) -- inferred equivalent call

				local v3 = offset + 5
				local result = {}

				for _ = 1, v2 do
					local v4, v5 = parse(buf, v3)
					local v6
					v6, v3 = parse(buf, v5)
					result[v4] = v6
				end

				return result, v3
			else
				if v >= 224 then
					return v - 256, offset + 1
				end

				if v <= 127 then
					return v, offset + 1
				end

				if v - 128 <= 15 then
					local v2 = band(v, 15)

					local v3 = offset + 1
					local result = {}

					for _ = 1, v2 do
						local v4, v5 = parse(buf, v3)
						local v6
						v6, v3 = parse(buf, v5)
						result[v4] = v6
					end

					return result, v3
				elseif v - 144 <= 15 then
					local v2 = band(v, 15)
					local tbl = createTable(v2)
					local v3 = offset + 1

					for i = 1, v2 do
						local v4
						v4, v3 = parse(buf, v3)
						tbl[i] = v4
					end

					return tbl, v3
				elseif v - 160 <= 31 then
					local v2 = v - 160
					return readstring(buf, offset + 1, v2), offset + 1 + v2
				else
					error("Not all decoder cases are handled, report as bug to msgpack-luau maintainer")
				end
			end
		end
	end
end

local function computeLength(p, p2)
	local typeName = type(p)

	if not (p ~= nil and typeName ~= "boolean") then
		return 1
	end

	if typeName == "string" then
		local count = #p

		if count <= 31 then
			return count + 1
		end

		if count <= 255 then
			return count + 2
		end

		if count <= 65535 then
			return count + 3
		end

		if count <= 4294967295 then
			return count + 5
		end

		error("Could not encode - too long string")
	elseif typeName == "buffer" then
		local v = len(p)

		if v <= 255 then
			return 2 + v
		end

		if v <= 65535 then
			return 3 + v
		end

		if v <= 4294967295 then
			return 5 + v
		end

		error("Could not encode - too long binary buffer")
	elseif typeName == "number" then
		if p == 0 then
			return 1
		end

		if p ~= p then
			return 5
		end

		if p == 1e999 then
			return 5
		elseif p == -1e999 then
			return 5
		end

		local v, v2 = modf(p)
		local v3 = sign(p)

		if v2 ~= 0 or v > 4294967295 or v < -2147483648 then
			return 9
		end

		if v3 > 0 then
			if v <= 127 then
				return 1
			end

			if v <= 255 then
				return 2
			end

			if v <= 65535 then
				return 3
			end

			if v <= 4294967295 then
				return 5
			end
		else
			if v >= -32 then
				return 1
			end

			if v >= -128 then
				return 2
			end

			if v >= -32768 then
				return 3
			end

			if v >= -2147483648 then
				return 5
			end
		end

		error(string.format("Could not encode - unhandled number \"%s\"", (typeof(p))))
	elseif typeName == "table" then
		local msgpackType = p._msgpackType

		if msgpackType then
			if msgpackType == Msgpack.Int64 or msgpackType == Msgpack.UInt64 then
				return 9
			end

			if msgpackType == Msgpack.Extension then
				local v = len(p.data)

				if v == 1 then
					return 3
				elseif v == 2 then
					return 4
				elseif v == 4 then
					return 6
				elseif v == 8 then
					return 10
				elseif v == 16 then
					return 18
				end

				if v <= 255 then
					return 3 + v
				end

				if v <= 65535 then
					return 4 + v
				end

				if v <= 4294967295 then
					return 6 + v
				end

				error("Could not encode - too long extension data")
			end
		end

		if p2[p] then
			error("Can not serialize cyclic table")
		else
			p2[p] = true
		end

		local count = #p
		local count2 = 0

		for _, _ in pairs(p) do
			count2 += 1
		end

		local v = nil

		if count2 <= 15 then
			v = 1
		elseif count2 <= 65535 then
			v = 3
		elseif count2 <= 4294967295 then
			v = 5
		elseif count == count2 then
			error("Could not encode - too long array")
		else
			error("Could not encode - too long map")
		end

		if count == count2 then
			local total = 0

			for _, v2 in ipairs(p) do
				total += computeLength(v2, p2)
			end

			return v + total
		else
			local v2 = 0

			for k, v3 in pairs(p) do
				v2 = v2 + computeLength(k, p2) + computeLength(v3, p2)
			end

			return v + v2
		end
	end

	error(string.format("Could not encode - unsupported datatype \"%s\"", (typeof(p))))
end

local v = {
	[1] = 212,
	[2] = 213,
	[4] = 214,
	[8] = 215,
	[16] = 216
}
local function encode(buf: buffer, offset: number, value)
	local typeName = type(value)

	if value == nil then
		writestring(buf, offset, "\192")
		return offset + 1
	elseif value == false then
		writestring(buf, offset, "\194")
		return offset + 1
	elseif value == true then
		writestring(buf, offset, "\195")
		return offset + 1
	end

	if typeName == "string" then
		local count = #value

		if count <= 31 then
			writeu8(buf, offset, (bor(160, count)))
			writestring(buf, offset + 1, value)
			return offset + 1 + count
		elseif count <= 255 then
			writeu8(buf, offset, 217)
			writeu8(buf, offset + 1, count)
			writestring(buf, offset + 2, value)
			return offset + 2 + count
		elseif count <= 65535 then
			writeu8(buf, offset, 218)
			writeu16(buf, offset + 1, count) -- inferred equivalent call
			writestring(buf, offset + 3, value)
			return offset + 3 + count
		elseif count <= 4294967295 then
			writeu8(buf, offset, 219)
			writeu32(buf, offset + 1, count) -- inferred equivalent call
			writestring(buf, offset + 5, value)
			return offset + 5 + count
		else
			error("Could not encode - too long string")
		end
	elseif typeName == "buffer" then
		local v2 = len(value)

		if v2 <= 255 then
			writeu8(buf, offset, 196)
			writeu8(buf, offset + 1, v2)
			copy(buf, offset + 2, value)
			return offset + 2 + v2
		elseif v2 <= 65535 then
			writeu8(buf, offset, 197)
			writeu16(buf, offset + 1, v2) -- inferred equivalent call
			copy(buf, offset + 3, value)
			return offset + 3 + v2
		elseif v2 <= 4294967295 then
			writeu8(buf, offset, 198)
			writeu32(buf, offset + 1, v2) -- inferred equivalent call
			copy(buf, offset + 5, value)
			return offset + 5 + v2
		else
			error("Could not encode - too long binary buffer")
		end
	elseif typeName == "number" then
		if value == 0 then
			writeu8(buf, offset, 0)
			return offset + 1
		end

		if value ~= value then
			writestring(buf, offset, "\202\127\128\0\1")
			return offset + 5
		end

		if value == 1e999 then
			writestring(buf, offset, "\202\127\128\0\0")
			return offset + 5
		elseif value == -1e999 then
			writestring(buf, offset, "\202\255\128\0\0")
			return offset + 5
		end

		local v2, v3 = modf(value)
		local v4 = sign(value)

		if v3 == 0 and not (v2 > 4294967295 or v2 < -2147483648) then
			if v4 > 0 then
				if v2 <= 127 then
					writeu8(buf, offset, v2)
					return offset + 1
				end

				if v2 <= 255 then
					writeu8(buf, offset, 204)
					writeu8(buf, offset + 1, v2)
					return offset + 2
				elseif v2 <= 65535 then
					writeu8(buf, offset, 205)
					writeu16(buf, offset + 1, v2) -- inferred equivalent call
					return offset + 3
				elseif v2 <= 4294967295 then
					writeu8(buf, offset, 206)
					writeu32(buf, offset + 1, v2) -- inferred equivalent call
					return offset + 5
				end
			elseif v2 >= -32 then
				writeu8(buf, offset, (bor(224, (extract(v2, 0, 5)))))
				return offset + 1
			elseif v2 >= -128 then
				writeu8(buf, offset, 208)
				writei8(buf, offset + 1, v2)
				return offset + 2
			elseif v2 >= -32768 then
				writeu8(buf, offset, 209)
				writei16(buf, offset + 1, v2) -- inferred equivalent call
				return offset + 3
			elseif v2 >= -2147483648 then
				writeu8(buf, offset, 210)
				writei32(buf, offset + 1, v2) -- inferred equivalent call
				return offset + 5
			end

			error(string.format("Could not encode - unhandled number \"%s\"", (typeof(value))))
		else
			writeu8(buf, offset, 203)
			writef64(buf, offset + 1, value) -- inferred equivalent call
			return offset + 9
		end
	elseif typeName == "table" then
		local msgpackType = value._msgpackType

		if msgpackType then
			if msgpackType == Msgpack.Int64 or msgpackType == Msgpack.UInt64 then
				writeu8(buf, offset, msgpackType == Msgpack.UInt64 and 207 or 211)
				writeu32(buf, offset + 1, value.mostSignificantPart) -- inferred equivalent call
				writeu32(buf, offset + 5, value.leastSignificantPart) -- inferred equivalent call
				return offset + 9
			elseif msgpackType == Msgpack.Extension then
				local v2 = len(value.data)
				local v3 = v[v2]

				if v3 then
					writeu8(buf, offset, v3)
					writeu8(buf, offset + 1, value.type)
					copy(buf, offset + 2, value.data)
					return offset + 2 + v2
				elseif v2 <= 255 then
					writeu8(buf, offset, 199)
					writeu8(buf, offset + 1, v2)
					writeu8(buf, offset + 2, value.type)
					copy(buf, offset + 3, value.data)
					return offset + 3 + v2
				elseif v2 <= 65535 then
					writeu8(buf, offset, 200)
					writeu16(buf, offset + 1, v2) -- inferred equivalent call
					writeu8(buf, offset + 3, value.type)
					copy(buf, offset + 4, value.data)
					return offset + 4 + v2
				elseif v2 <= 4294967295 then
					writeu8(buf, offset, 201)
					writeu32(buf, offset + 1, v2) -- inferred equivalent call
					writeu8(buf, offset + 5, value.type)
					copy(buf, offset + 6, value.data)
					return offset + 6 + v2
				else
					error("Could not encode - too long extension data")
				end
			end
		end

		local count = #value
		local count2 = 0

		for _, _ in pairs(value) do
			count2 += 1
		end

		if count == count2 then
			if count <= 15 then
				writeu8(buf, offset, (bor(144, count2)))
				offset += 1
			elseif count <= 65535 then
				writeu8(buf, offset, 220)
				writeu16(buf, offset + 1, count) -- inferred equivalent call
				offset += 3
			elseif count <= 4294967295 then
				writeu8(buf, offset, 221)
				writeu32(buf, offset + 1, count) -- inferred equivalent call
				offset += 5
			else
				error("Could not encode - too long array")
			end

			for _, v2 in ipairs(value) do
				offset = encode(buf, offset, v2)
			end
		else
			if count2 <= 15 then
				writeu8(buf, offset, (bor(128, count2)))
				offset += 1
			elseif count2 <= 65535 then
				writeu8(buf, offset, 222)
				writeu16(buf, offset + 1, count2) -- inferred equivalent call
				offset += 3
			elseif count2 <= 4294967295 then
				writeu8(buf, offset, 223)
				writeu32(buf, offset + 1, count2) -- inferred equivalent call
				offset += 5
			else
				error("Could not encode - too long map")
			end

			for k, v2 in pairs(value) do
				offset = encode(buf, encode(buf, offset, k), v2)
			end
		end

		return offset
	end

	error(string.format("Could not encode - unsupported datatype \"%s\"", (typeof(value))))
end

Msgpack.Int64 = {}

function Msgpack.Int64.new(mostSignificantPart: number, leastSignificantPart: number)
	return {
		_msgpackType = Msgpack.Int64,
		mostSignificantPart = mostSignificantPart,
		leastSignificantPart = leastSignificantPart
	}
end

Msgpack.UInt64 = {}

function Msgpack.UInt64.new(mostSignificantPart: number, leastSignificantPart: number)
	return {
		_msgpackType = Msgpack.UInt64,
		mostSignificantPart = mostSignificantPart,
		leastSignificantPart = leastSignificantPart
	}
end

Msgpack.Extension = {}

function Msgpack.Extension.new(p: number, buf: buffer)
	return { _msgpackType = Msgpack.Extension, type = p, data = buf }
end

function Msgpack.utf8Encode(value: string)
	local v2 = math.ceil(#value * (8 / 7))
	local buf = createBuffer(v2)
	local total = 0

	for i = 1, v2 do
		local v3 = floor(total / 8) + 1
		local v4 = total % 8
		local v5 = byte(value, v3)

		if v4 == 0 then
			local v6 = extract(v5, 1, 7)
			writeu8(buf, i - 1, v6)
		elseif v4 == 1 then
			local v6 = extract(v5, 0, 7)
			writeu8(buf, i - 1, v6)
		else
			local v6 = byte(value, v3 + 1) or 0

			local v7 = bor(lshift(extract(v5, 0, 8 - v4), v4 - 1), (extract(v6, 9 - v4, v4 - 1)))
			writeu8(buf, i - 1, v7)
		end

		total += 7
	end

	return buffer.tostring(buf)
end

function Msgpack.utf8Decode(value: string)
	local v2 = floor(#value * 7 / 8)
	local buf = createBuffer(v2)
	local total = 0

	for i = 1, v2 do
		local v3 = total % 7
		local v4 = byte(value, floor(total / 7) + 1)
		local v5 = byte(value, floor(total / 7) + 2)

		local v6 = bor(lshift(extract(v4, 0, 7 - v3), v3 + 1), (extract(v5, 6 - v3, v3 + 1)))
		writeu8(buf, i - 1, v6)

		total += 8
	end

	return buffer.tostring(buf)
end

function Msgpack.decode(str: string)
	if str == "" then
		error("Could not decode - input string is too short")
	end

	return (parse(buffer.fromstring(str), 0))
end

function Msgpack.encode(p)
	local buf = createBuffer((computeLength(p, {})))
	encode(buf, 0, p)
	return buffer.tostring(buf)
end

return Msgpack