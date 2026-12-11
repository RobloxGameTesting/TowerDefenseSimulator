local v = {}
local v2 = {}

for i = 1, 64 do
	v[i - 1] = string.byte("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/", i, i)
	v2[string.byte("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/", i, i)] = i - 1
end

local v3 = {}
local v4 = {
	["0"] = "0000",
	["1"] = "0001",
	["2"] = "0010",
	["3"] = "0011",
	["4"] = "0100",
	["5"] = "0101",
	["6"] = "0110",
	["7"] = "0111",
	["8"] = "1000",
	["9"] = "1001",
	a = "1010",
	b = "1011",
	c = "1100",
	d = "1101",
	e = "1110",
	f = "1111"
}

local v5 = { [true] = 1, [false] = 0 }
local v6 = {
	[0] = Vector3.new(1, 0, 0),
	[1] = Vector3.new(0, 1, 0),
	[2] = Vector3.new(0, 0, 1),
	[3] = Vector3.new(-1, 0, 0),
	[4] = Vector3.new(0, -1, 0),
	[5] = Vector3.new(0, 0, -1)
}

for i = 0, 255 do
	local v7 = i

	for _ = 1, 8 do
		local v8 = -bit32.band(v7, 1)
		v7 = bit32.bxor(bit32.rshift(v7, 1), (bit32.band(3988292384, v8)))
	end

	v3[i] = v7
end

local v7 = {}

for i = 0, 64 do
	v7[i] = 2 ^ i
end

local v8 = {}

for i = 0, 255 do
	v8[i] = string.format("%02x", i)
end

local function bitBuffer(value)
	if value ~= nil then
		assert(type(value) == "string", "argument to BitBuffer constructor must be either nil or a string")
	end

	local count = 0

	local v9 = 0

	local pointer = 0
	local pointerByte = 1
	local byteLength, length, v10

	if value then
		byteLength = #value
		length = byteLength * 8

		v10 = table.create(#value)

		for i = 1, byteLength do
			v10[i] = string.byte(value, i, i)
		end
	else
		byteLength = 0
		v10 = {}
		length = 0
	end

	local function writeBits(...)
		local v11 = select("#", ...)

		if v11 == 0 then
			return
		end

		length += v11
		local v12 = table.pack(...)

		for _, v13 in ipairs(v12) do
			assert(v13 == 1 or v13 == 0, "arguments to BitBuffer.writeBits should be either 1 or 0")

			if count == 0 then
				byteLength += 1
			end

			v9 += v13 == 1 and v7[7 - count] or 0
			count += 1

			if count ~= 8 then
				continue
			end

			count = 0
			v10[byteLength] = v9
			v9 = 0
		end

		if count ~= 0 then
			v10[byteLength] = v9
		end
	end

	local function writeByte(value2)
		assert(type(value2) == "number", "argument #1 to BitBuffer.writeByte should be a number")

		local v11 = value2 >= 0 and value2 <= 255
		assert(v11, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

		assert(value2 % 1 == 0, "argument #1 to BitBuffer.writeByte should be an integer")

		if count == 0 then
			byteLength += 1
			v10[byteLength] = value2
		else
			local v12 = bit32.rshift(value2, count)
			v10[byteLength] = v9 + v12
			byteLength += 1
			v9 = bit32.band(bit32.lshift(value2, 8 - count), 255)
			v10[byteLength] = v9
		end

		length += 8
	end

	local function writeUnsigned(value2, value3)
		assert(type(value2) == "number", "argument #1 to BitBuffer.writeUnsigned should be a number")

		local v11 = value2 >= 1 and value2 <= 64
		assert(v11, "argument #1 to BitBuffer.writeUnsigned should be in the range [1, 64]")

		assert(value2 % 1 == 0, "argument #1 to BitBuffer.writeUnsigned should be an integer")

		assert((type)(value3) == "number", "argument #2 to BitBuffer.writeUnsigned should be a number")

		local v12 = value3 >= 0 and value3 <= v7[value2] - 1
		assert(v12, "argument #2 to BitBuffer.writeUnsigned is out of range")

		assert(value3 % 1 == 0, "argument #2 to BitBuffer.writeUnsigned should be an integer")

		local v13 = math.floor(value2 / 8)
		local v14 = value2 % 8
		local v15 = table.create(v14)

		if value2 <= 32 then
			for _ = 1, v13 do
				value2 -= 8
				writeByte(bit32.extract(value3, value2, 8))
			end

			for i = v14 - 1, 0, -1 do
				v15[v14 - i] = v5[bit32.btest(value3, v7[i])]
			end

			writeBits(table.unpack(v15))
		else
			local v16 = value3 % 4294967296
			local v17 = (math.floor)(value3 / 4294967296)

			local v18 = value2 - 32

			for _ = 1, v13 - 4 do
				v18 -= 8
				writeByte(bit32.extract(v17, v18, 8))
			end

			for i = v14 - 1, 0, -1 do
				v15[v14 - i] = v5[bit32.btest(v17, v7[i])]
			end

			writeBits(table.unpack(v15))

			writeByte((bit32.extract)(v16, 24, 8))
			writeByte((bit32.extract)(v16, 16, 8))
			writeByte((bit32.extract)(v16, 8, 8))
			writeByte((bit32.extract)(v16, 0, 8))
		end
	end

	local function writeTerminatedString(enumType)
		assert(type(enumType) == "string", "argument #1 to BitBuffer.writeTerminatedString should be a string")

		for i = 1, #enumType do
			writeByte(string.byte(enumType, i, i))
		end

		assert(true, "argument #1 to BitBuffer.writeByte should be a number")
		assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

		assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

		if count == 0 then
			byteLength += 1
			v10[byteLength] = 0
		else
			local v11 = bit32.rshift(0, count)
			v10[byteLength] = v9 + v11
			byteLength += 1
			v9 = bit32.band(bit32.lshift(0, 8 - count), 255)
			v10[byteLength] = v9
		end

		length += 8
	end

	local function writeUInt16(value2) -- 2 equivalent calls inferred from this helper
		assert(type(value2) == "number", "argument #1 to BitBuffer.writeUInt16 should be a number")

		local v11 = value2 >= 0 and value2 <= 65535
		assert(v11, "argument #1 to BitBuffer.writeInt16 should be in the range [0, 65535]")

		assert(value2 % 1 == 0, "argument #1 to BitBuffer.writeUInt16 should be an integer")

		writeByte(bit32.rshift(value2, 8))
		writeByte(bit32.band(value2, 255))
	end

	local function writeUInt32(value2)
		assert(type(value2) == "number", "argument #1 to BitBuffer.writeUInt32 should be a number")

		local v11 = value2 >= 0 and value2 <= 4294967295
		assert(v11, "argument #1 to BitBuffer.writeUInt32 should be in the range [0, 4294967295]")

		assert(value2 % 1 == 0, "argument #1 to BitBuffer.writeUInt32 should be an integer")

		writeByte(bit32.rshift(value2, 24))
		writeByte(bit32.band(bit32.rshift(value2, 16), 255))
		writeByte(bit32.band(bit32.rshift(value2, 8), 255))
		writeByte(bit32.band(value2, 255))
	end

	local function writeInt32(offset)
		assert(type(offset) == "number", "argument #1 to BitBuffer.writeInt32 should be a number")

		local v11 = offset >= -2147483648 and offset <= 2147483647
		assert(v11, "argument #1 to BitBuffer.writeInt32 should be in the range [-2147483648, 2147483647]")

		assert(offset % 1 == 0, "argument #1 to BitBuffer.writeInt32 should be an integer")

		if offset < 0 then
			offset = 2147483648 + offset + 2147483648
		end

		writeByte(bit32.rshift(offset, 24))
		writeByte(bit32.band(bit32.rshift(offset, 16), 255))
		writeByte(bit32.band(bit32.rshift(offset, 8), 255))
		writeByte(bit32.band(offset, 255))
	end

	local function writeFloat32(value2)
		assert(type(value2) == "number", "argument #1 to BitBuffer.writeFloat32 should be a number")

		local v11 = value2 < 0
		local v12 = math.abs(value2)

		local v13, v14 = math.frexp(v12)

		if v12 == 1e999 then
			if v11 then
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 255
				else
					local v15 = bit32.rshift(255, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(255, 8 - count), 255)
					v10[byteLength] = v9
				end
			else
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 127
				else
					local v15 = bit32.rshift(127, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(127, 8 - count), 255)
					v10[byteLength] = v9
				end
			end

			length += 8
			assert(true, "argument #1 to BitBuffer.writeByte should be a number")
			assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

			assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

			if count == 0 then
				byteLength += 1
				v10[byteLength] = 128
			else
				local v15 = bit32.rshift(128, count)
				v10[byteLength] = v9 + v15
				byteLength += 1
				v9 = bit32.band(bit32.lshift(128, 8 - count), 255)
				v10[byteLength] = v9
			end

			length += 8
			assert(true, "argument #1 to BitBuffer.writeByte should be a number")
			assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

			assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

			if count == 0 then
				byteLength += 1
				v10[byteLength] = 0
			else
				local v15 = bit32.rshift(0, count)
				v10[byteLength] = v9 + v15
				byteLength += 1
				v9 = bit32.band(bit32.lshift(0, 8 - count), 255)
				v10[byteLength] = v9
			end

			length += 8
			assert(true, "argument #1 to BitBuffer.writeByte should be a number")
			assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

			assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

			if count == 0 then
				byteLength += 1
				v10[byteLength] = 0
			else
				local v15 = bit32.rshift(0, count)
				v10[byteLength] = v9 + v15
				byteLength += 1
				v9 = bit32.band(bit32.lshift(0, 8 - count), 255)
				v10[byteLength] = v9
			end

			length += 8
		elseif v12 == v12 then
			if v12 == 0 then
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 0
				else
					local v15 = bit32.rshift(0, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(0, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 0
				else
					local v15 = bit32.rshift(0, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(0, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 0
				else
					local v15 = bit32.rshift(0, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(0, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 0
				else
					local v15 = bit32.rshift(0, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(0, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8
			elseif v14 + 127 <= 1 then
				local v15 = math.floor(v13 * 8388608 + 0.5)

				if v11 then
					assert(true, "argument #1 to BitBuffer.writeByte should be a number")
					assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

					assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

					if count == 0 then
						byteLength += 1
						v10[byteLength] = 128
					else
						local v16 = bit32.rshift(128, count)
						v10[byteLength] = v9 + v16
						byteLength += 1
						v9 = bit32.band(bit32.lshift(128, 8 - count), 255)
						v10[byteLength] = v9
					end
				else
					assert(true, "argument #1 to BitBuffer.writeByte should be a number")
					assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

					assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

					if count == 0 then
						byteLength += 1
						v10[byteLength] = 0
					else
						local v16 = bit32.rshift(0, count)
						v10[byteLength] = v9 + v16
						byteLength += 1
						v9 = bit32.band(bit32.lshift(0, 8 - count), 255)
						v10[byteLength] = v9
					end
				end

				length += 8

				writeByte(bit32.rshift(v15, 16))
				writeByte(bit32.band(bit32.rshift(v15, 8), 255))
				writeByte(bit32.band(v15, 255))
			else
				local v15 = math.floor((v13 - 0.5) * 16777216 + 0.5)

				if v11 then
					writeByte(bit32.rshift(v14 + 126, 1) + 128)
				else
					writeByte(bit32.rshift(v14 + 126, 1))
				end

				writeByte(bit32.band(bit32.lshift(v14 + 126, 7), 255) + bit32.rshift(v15, 16))
				writeByte(bit32.band(bit32.rshift(v15, 8), 255))
				writeByte(bit32.band(v15, 255))
			end
		else
			assert(true, "argument #1 to BitBuffer.writeByte should be a number")
			assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

			assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

			if count == 0 then
				byteLength += 1
				v10[byteLength] = 127
			else
				local v15 = bit32.rshift(127, count)
				v10[byteLength] = v9 + v15
				byteLength += 1
				v9 = bit32.band(bit32.lshift(127, 8 - count), 255)
				v10[byteLength] = v9
			end

			length += 8
			assert(true, "argument #1 to BitBuffer.writeByte should be a number")
			assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

			assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

			if count == 0 then
				byteLength += 1
				v10[byteLength] = 255
			else
				local v15 = bit32.rshift(255, count)
				v10[byteLength] = v9 + v15
				byteLength += 1
				v9 = bit32.band(bit32.lshift(255, 8 - count), 255)
				v10[byteLength] = v9
			end

			length += 8
			assert(true, "argument #1 to BitBuffer.writeByte should be a number")
			assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

			assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

			if count == 0 then
				byteLength += 1
				v10[byteLength] = 255
			else
				local v15 = bit32.rshift(255, count)
				v10[byteLength] = v9 + v15
				byteLength += 1
				v9 = bit32.band(bit32.lshift(255, 8 - count), 255)
				v10[byteLength] = v9
			end

			length += 8
			assert(true, "argument #1 to BitBuffer.writeByte should be a number")
			assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

			assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

			if count == 0 then
				byteLength += 1
				v10[byteLength] = 255
			else
				local v15 = bit32.rshift(255, count)
				v10[byteLength] = v9 + v15
				byteLength += 1
				v9 = bit32.band(bit32.lshift(255, 8 - count), 255)
				v10[byteLength] = v9
			end

			length += 8
		end
	end

	local function readBits(value2)
		assert(type(value2) == "number", "argument #1 to BitBuffer.readBits should be a number")
		assert(value2 > 0, "argument #1 to BitBuffer.readBits should be greater than zero")
		assert(value2 % 1 == 0, "argument #1 to BitBuffer.readBits should be an integer")

		assert(pointer + value2 <= length, "BitBuffer.readBits cannot read past the end of the stream")

		local bits = table.create(value2)
		local v11 = v10[pointerByte]
		local v12 = pointer % 8

		for i = 1, value2 do
			local v13 = v7[7 - v12]
			bits[i] = v5[bit32.btest(v11, v13)]
			v12 += 1

			if v12 ~= 8 then
				continue
			end

			pointerByte += 1
			v11 = v10[pointerByte]
			v12 = 0
		end

		pointer += value2
		return bits
	end

	local function readByte() -- 42 equivalent calls inferred from this helper
		assert(pointer + 8 <= length, "BitBuffer.readByte cannot read past the end of the stream")

		local v11 = pointer % 8
		local v12 = v10[pointerByte]
		pointer += 8

		if v11 == 0 then
			pointerByte += 1
			return v12
		end

		pointerByte += 1

		return bit32.band(bit32.lshift(v12, v11), 255) + bit32.rshift(v10[pointerByte], 8 - v11)
	end

	local function readUnsigned(value2)
		assert(type(value2) == "number", "argument #1 to BitBuffer.readUnsigned should be a number")

		local v11 = value2 >= 1 and value2 <= 64
		assert(v11, "argument #1 to BitBuffer.readUnsigned should be in the range [1, 64]")

		assert(value2 % 1 == 0, "argument #1 to BitBuffer.readUnsigned should be an integer")

		assert(pointer + value2 <= length, "BitBuffer.readUnsigned cannot read past the end of the stream")

		local v12 = math.floor(value2 / 8)
		local v13 = value2 % 8
		local unsigned = 0

		for _ = 1, v12 do
			unsigned = unsigned * 256 + readByte() -- inferred equivalent call
		end

		if v13 ~= 0 then
			for _, v14 in ipairs(readBits(value2 % 8)) do
				unsigned = unsigned * 2 + v14
			end
		end

		return unsigned
	end

	local function readTerminatedString()
		local count2 = 0
		local v11 = {}

		while true do
			local byte = readByte() -- inferred equivalent call

			if byte then
				if byte == 0 then
					break
				end

				count2 += 1
				v11[count2] = byte
			else
				error("BitBuffer.readTerminatedString cannot read past the end of the stream", 2)
			end
		end

		local v12 = table.create((math.ceil(count2 / 4096)))
		local v13 = 1

		for i = 1, count2, 4096 do
			v12[v13] = string.char(table.unpack(v11, i, (math.min(count2, i + 4095))))
			v13 += 1
		end

		return table.concat(v12)
	end

	local function readUInt16() -- 2 equivalent calls inferred from this helper
		assert(pointer + 16 <= length, "BitBuffer.readUInt16 cannot read past the end of the stream")
		return bit32.lshift(readByte(), 8) + readByte() -- inferred equivalent call
	end

	local function readUInt32() -- 2 equivalent calls inferred from this helper
		assert(pointer + 32 <= length, "BitBuffer.readUInt32 cannot read past the end of the stream")
		return bit32.lshift(readByte(), 24) + bit32.lshift(readByte(), 16) + bit32.lshift(readByte(), 8) + readByte() -- inferred equivalent call
	end

	local function readInt32()
		assert(pointer + 32 <= length, "BitBuffer.readInt32 cannot read past the end of the stream")
		local v11 = bit32.lshift(readByte(), 24) + bit32.lshift(readByte(), 16) + bit32.lshift(readByte(), 8) + readByte() -- inferred equivalent call

		local v12 = bit32.btest(v11, 2147483648)
		local v13 = bit32.band(v11, 2147483647)

		if v12 then
			return v13 - 2147483648
		end

		return v13
	end

	local function readFloat32()
		assert(pointer + 32 <= length, "BitBuffer.readFloat32 cannot read past the end of the stream")
		local byte = readByte() -- inferred equivalent call
		local byte2 = readByte() -- inferred equivalent call
		local v11 = bit32.btest(byte, 128)
		local v12 = bit32.band(bit32.lshift(byte, 1), 255) + bit32.rshift(byte2, 7)
		local v13 = bit32.lshift(bit32.band(byte2, 127), 16) + bit32.lshift(readByte(), 8) + bit32.lshift(readByte(), 0) -- inferred equivalent call

		if v12 == 255 then
			if v13 ~= 0 then
				return (0 / 0)
			end

			return if v11 then -1e999 else 1e999
		end

		if v12 ~= 0 then
			local v14 = v13 / 8388608 + 1

			return v11 and -math.ldexp(v14, v12 - 127) or math.ldexp(v14, v12 - 127)
		end

		if v13 == 0 then
			return 0
		end

		return v11 and -math.ldexp(v13 / 8388608, -126) or math.ldexp(v13 / 8388608, -126)
	end

	return {
		dumpBinary = function()
			local v11 = table.create(byteLength)

			for i, v12 in ipairs(v10) do
				v11[i] = string.gsub(v8[v12], "%x", v4)
			end

			if count ~= 0 then
				v11[byteLength] = string.sub(v11[byteLength], 1, count)
			end

			return table.concat(v11, " ")
		end,
		dumpString = function()
			local v11 = table.create((math.ceil(byteLength / 4096)))
			local v12 = 1

			for i = 1, byteLength, 4096 do
				v11[v12] = string.char(table.unpack(v10, i, (math.min(byteLength, i + 4095))))
				v12 += 1
			end

			return table.concat(v11, "")
		end,
		dumpHex = function()
			local v11 = table.create(byteLength)

			for i, v12 in ipairs(v10) do
				v11[i] = v8[v12]
			end

			return table.concat(v11, "")
		end,
		dumpBase64 = function()
			local v11 = table.create((math.ceil(byteLength * 1.333)))
			local total = 1

			for i = 1, byteLength, 3 do
				local v12 = v10[i]
				local v13 = v10[i + 1]
				local v14 = v10[i + 2]
				local v15 = bit32.bor(bit32.lshift(v12, 16), bit32.lshift(v13 or 0, 8), v14 or 0)

				v11[total] = v[bit32.rshift(bit32.band(v15, 16515072), 18)]
				v11[total + 1] = v[bit32.rshift(bit32.band(v15, 258048), 12)]
				v11[total + 2] = v13 and v[bit32.rshift(bit32.band(v15, 4032), 6)] or 61

				v11[total + 3] = v14 and v[bit32.band(v15, 63)] or 61

				total += 4
			end

			local v12 = total - 1

			local v13 = table.create((math.ceil(v12 / 4096)))
			local v14 = 1

			for i = 1, byteLength, 4096 do
				v13[v14] = string.char(table.unpack(v11, i, (math.min(v12, i + 4095))))
				v14 += 1
			end

			return table.concat(v13, "")
		end,
		exportChunk = function(value2)
			assert(type(value2) == "number", "argument #1 to BitBuffer.exportChunk should be a number")

			assert(value2 > 0, "argument #1 to BitBuffer.exportChunk should be above zero")
			assert(value2 % 1 == 0, "argument #1 to BitBuffer.exportChunk should be an integer")

			return coroutine.wrap(function()
				local v11 = value2 - 1

				for i = 1, byteLength, value2 do
					local v12 = string.char(table.unpack(v10, i, (math.min(byteLength, i + v11))))
					coroutine.yield(i, v12)
				end
			end)
		end,
		exportBase64Chunk = function(value2)
			local v11 = value2 or 76
			assert(type(v11) == "number", "argument #1 to BitBuffer.exportBase64Chunk should be a number")

			assert(v11 > 0, "argument #1 to BitBuffer.exportBase64Chunk should be above zero")
			assert(v11 % 1 == 0, "argument #1 to BitBuffer.exportBase64Chunk should be an integer")

			local v12 = table.create((math.ceil(byteLength * 0.333)))
			local total = 1

			for i = 1, byteLength, 3 do
				local v13 = v10[i]
				local v14 = v10[i + 1]
				local v15 = v10[i + 2]
				local v16 = bit32.bor(bit32.lshift(v13, 16), bit32.lshift(v14 or 0, 8), v15 or 0)

				v12[total] = v[bit32.rshift(bit32.band(v16, 16515072), 18)]
				v12[total + 1] = v[bit32.rshift(bit32.band(v16, 258048), 12)]
				v12[total + 2] = v14 and v[bit32.rshift(bit32.band(v16, 4032), 6)] or 61

				v12[total + 3] = v15 and v[bit32.band(v16, 63)] or 61

				total += 4
			end

			local v13 = total - 1

			return coroutine.wrap(function()
				local v14 = v11 - 1

				for i = 1, v13, v11 do
					local v15 = string.char(table.unpack(v12, i, (math.min(v13, i + v14))))
					coroutine.yield(v15)
				end
			end)
		end,
		exportHexChunk = function(value2)
			assert(type(value2) == "number", "argument #1 to BitBuffer.exportHexChunk should be a number")

			assert(value2 > 0, "argument #1 to BitBuffer.exportHexChunk should be above zero")
			assert(value2 % 1 == 0, "argument #1 to BitBuffer.exportHexChunk should be an integer")

			local v11 = math.floor(value2 / 2)

			if value2 % 2 == 0 then
				return coroutine.wrap(function()
					local v12 = {}

					for i = 1, byteLength, v11 do
						for j = 0, v11 - 1 do
							v12[j] = v8[v10[i + j]]
						end

						coroutine.yield(table.concat(v12, "", 0))
					end
				end)
			end

			return coroutine.wrap(function()
				local total = 1
				local v12 = ""
				local v13 = { [0] = "" }

				while total <= byteLength do
					if v12 == "" then
						v13[0] = ""

						for i = 0, v11 - 1 do
							v13[i + 1] = v8[v10[total + i]]
						end

						local v14 = v8[v10[total + v11]]

						if v14 then
							v13[v11 + 1] = string.sub(v14, 1, 1)
							v12 = string.sub(v14, 2, 2)
						end

						total += 1
					else
						v13[0] = v12

						for i = 0, v11 - 1 do
							v13[i + 1] = v8[v10[total + i]]
						end

						v13[v11 + 1] = ""
						v12 = ""
					end

					coroutine.yield(table.concat(v13, "", 0))
					total += v11
				end
			end)
		end,
		crc32 = function()
			local v11 = 4294967295

			for _, v12 in ipairs(v10) do
				local v13 = v3[bit32.band(bit32.bxor(v11, v12), 255)]
				v11 = bit32.bxor(bit32.rshift(v11, 8), v13)
			end

			return bit32.bnot(v11) % 4294967295
		end,
		getLength = function()
			return length
		end,
		getByteLength = function()
			return byteLength
		end,
		getPointer = function()
			return pointer
		end,
		setPointer = function(value2)
			assert(type(value2) == "number", "argument #1 to BitBuffer.setPointer should be a number")
			assert(value2 >= 0, "argument #1 to BitBuffer.setPointer should be zero or higher")
			assert(value2 % 1 == 0, "argument #1 to BitBuffer.setPointer should be an integer")
			assert(value2 <= length, "argument #1 to BitBuffer.setPointerByte should within range of the buffer")

			pointer = value2
			pointerByte = math.floor(value2 / 8) + 1
		end,
		setPointerFromEnd = function(value2)
			assert(type(value2) == "number", "argument #1 to BitBuffer.setPointerFromEnd should be a number")
			assert(value2 >= 0, "argument #1 to BitBuffer.setPointerFromEnd should be zero or higher")
			assert(value2 % 1 == 0, "argument #1 to BitBuffer.setPointerFromEnd should be an integer")
			assert(value2 <= length, "argument #1 to BitBuffer.setPointerFromEnd should within range of the buffer")

			pointer = length - value2
			pointerByte = math.floor(pointer / 8 + 1)
		end,
		getPointerByte = function()
			return pointerByte
		end,
		setPointerByte = function(value2)
			assert(type(value2) == "number", "argument #1 to BitBuffer.setPointerByte should be a number")
			assert(value2 > 0, "argument #1 to BitBuffer.setPointerByte should be positive")
			assert(value2 % 1 == 0, "argument #1 to BitBuffer.setPointerByte should be an integer")
			assert(value2 <= byteLength, "argument #1 to BitBuffer.setPointerByte should be within range of the buffer")

			pointer = value2 * 8
			pointerByte = value2
		end,
		setPointerByteFromEnd = function(value2)
			assert(type(value2) == "number", "argument #1 to BitBuffer.setPointerByteFromEnd should be a number")

			assert(value2 >= 0, "argument #1 to BitBuffer.setPointerByteFromEnd should be zero or higher")
			assert(value2 % 1 == 0, "argument #1 to BitBuffer.setPointerByteFromEnd should be an integer")
			assert(
				value2 <= byteLength,
				"argument #1 to BitBuffer.setPointerByteFromEnd should be within range of the buffer"
			)

			pointerByte = byteLength - value2
			pointer = pointerByte * 8
		end,
		isFinished = function(): boolean
			return pointer == length
		end,
		writeBits = writeBits,
		writeByte = writeByte,
		writeUnsigned = writeUnsigned,
		writeSigned = function(value2, value3)
			assert(type(value2) == "number", "argument #1 to BitBuffer.writeSigned should be a number")

			local v11 = value2 >= 2 and value2 <= 64
			assert(v11, "argument #1 to BitBuffer.writeSigned should be in the range [2, 64]")

			assert(value2 % 1 == 0, "argument #1 to BitBuffer.writeSigned should be an integer")

			assert(type(value3) == "number", "argument #2 to BitBuffer.writeSigned should be a number")

			local v12 = -v7[value2 - 1] <= value3 and value3 <= v7[value2 - 1] - 1
			assert(v12, "argument #2 to BitBuffer.writeSigned is out of range")

			assert(value3 % 1 == 0, "argument #2 to BitBuffer.writeSigned should be an integer")

			if value3 >= 0 then
				writeBits(0)
				writeUnsigned(value2 - 1, value3)
			else
				writeBits(1)
				writeUnsigned(value2 - 1, v7[value2 - 1] + value3)
			end
		end,
		writeFloat = function(value2, value3, value4)
			assert(type(value2) == "number", "argument #1 to BitBuffer.writeFloat should be a number")

			local v11 = value2 >= 1 and value2 <= 64
			assert(v11, "argument #1 to BitBuffer.writeFloat should be in the range [1, 64]")

			assert(value2 % 1 == 0, "argument #1 to BitBuffer.writeFloat should be an integer")

			assert(type(value3) == "number", "argument #2 to BitBuffer.writeFloat should be a number")

			local v12 = value3 >= 1 and value3 <= 64
			assert(v12, "argument #2 to BitBuffer.writeFloat should be in the range [1, 64]")

			assert(value3 % 1 == 0, "argument #2 to BitBuffer.writeFloat should be an integer")

			assert(type(value4) == "number", "argument #3 to BitBuffer.writeFloat should be a number")

			local v13 = v7[value2 - 1] - 1

			local v14 = value4 < 0

			local v15 = math.abs(value4)

			local v16, v17 = math.frexp(v15)

			if v15 == 1e999 then
				writeBits(v5[v14])
				writeUnsigned(value2, v7[value2] - 1)
				writeUnsigned(value3, 0)
			elseif v15 == v15 then
				if v15 == 0 then
					writeUnsigned(value2 + value3 + 1, 0)
				elseif v17 + v13 <= 1 then
					local v18 = math.floor(v16 * v7[value3] + 0.5)

					writeBits(v5[v14])
					writeUnsigned(value2, 0)
					writeUnsigned(value3, v18)
				else
					local v18 = math.floor((v16 - 0.5) * 2 * v7[value3] + 0.5)

					writeBits(v5[v14])
					writeUnsigned(value2, v17 + v13 - 1)

					writeUnsigned(value3, v18)
				end
			else
				writeBits(v5[v14])
				writeUnsigned(value2, v7[value2] - 1)
				writeUnsigned(value3, 10)
			end
		end,
		writeBase64 = function(value2)
			assert(type(value2) == "string", "argument #1 to BitBuffer.writeBase64 should be a string")
			assert(
				not string.find(value2, "[^%w%+/=]"),
				"argument #1 to BitBuffer.writeBase64 should only contain valid base64 characters"
			)

			for i = 1, #value2, 4 do
				local v11, v12, v13, v14 = string.byte(value2, i, i + 3)

				local v15 = v2[v11]
				local v16 = v2[v12]
				local v17 = v2[v13]
				local v18 = v2[v14]

				local v19 = bit32.bor(bit32.lshift(v15, 18), bit32.lshift(v16, 12), bit32.lshift(v17 or 0, 6), v18 or 0)

				writeByte(bit32.rshift(v19, 16))

				if not v17 then
					break
				end

				writeByte(bit32.band(bit32.rshift(v19, 8), 255))

				if not v18 then
					break
				end

				writeByte(bit32.band(v19, 255))
			end
		end,
		writeString = function(value2)
			assert(type(value2) == "string", "argument #1 to BitBuffer.writeString  should be a string")

			local count2 = #value2
			assert(true, "argument #1 to BitBuffer.writeUnsigned should be a number")
			assert(true, "argument #1 to BitBuffer.writeUnsigned should be in the range [1, 64]")

			assert(true, "argument #1 to BitBuffer.writeUnsigned should be an integer")

			assert(type(count2) == "number", "argument #2 to BitBuffer.writeUnsigned should be a number")

			local v11 = count2 >= 0 and count2 <= v7[24] - 1
			assert(v11, "argument #2 to BitBuffer.writeUnsigned is out of range")

			assert(count2 % 1 == 0, "argument #2 to BitBuffer.writeUnsigned should be an integer")

			local v12 = table.create(0)

			local v13 = 24 - 8
			writeByte(bit32.extract(count2, v13, 8))
			local v14 = v13 - 8
			writeByte(bit32.extract(count2, v14, 8))
			writeByte(bit32.extract(count2, v14 - 8, 8))

			writeBits(table.unpack(v12))

			for i = 1, #value2 do
				writeByte(string.byte(value2, i, i))
			end
		end,
		writeTerminatedString = writeTerminatedString,
		writeSetLengthString = function(value2)
			assert(type(value2) == "string", "argument #1 to BitBuffer.writeSetLengthString should be a string")

			for i = 1, #value2 do
				writeByte(string.byte(value2, i, i))
			end
		end,
		writeField = function(...)
			local v11 = table.pack(...)
			local v12 = 0

			for i = 1, v11.n do
				v12 *= 2

				if v11[i] then
					v12 += 1
				end
			end

			writeUnsigned(v11.n, v12)
		end,
		writeUInt8 = function(value2)
			assert(type(value2) == "number", "argument #1 to BitBuffer.writeUInt8 should be a number")

			local v11 = value2 >= 0 and value2 <= 255
			assert(v11, "argument #1 to BitBuffer.writeUInt8 should be in the range [0, 255]")

			assert(value2 % 1 == 0, "argument #1 to BitBuffer.writeUInt8 should be an integer")

			writeByte(value2)
		end,
		writeUInt16 = writeUInt16,
		writeUInt32 = writeUInt32,
		writeInt8 = function(value2)
			assert(type(value2) == "number", "argument #1 to BitBuffer.writeInt8 should be a number")

			local v11 = value2 >= -128 and value2 <= 127
			assert(v11, "argument #1 to BitBuffer.writeInt8 should be in the range [-128, 127]")

			assert(value2 % 1 == 0, "argument #1 to BitBuffer.writeInt8 should be an integer")

			if value2 < 0 then
				value2 = 128 + value2 + 128
			end

			writeByte(value2)
		end,
		writeInt16 = function(value2)
			assert(type(value2) == "number", "argument #1 to BitBuffer.writeInt16 should be a number")

			local v11 = value2 >= -32768 and value2 <= 32767
			assert(v11, "argument #1 to BitBuffer.writeInt16 should be in the range [-32768, 32767]")

			assert(value2 % 1 == 0, "argument #1 to BitBuffer.writeInt16 should be an integer")

			if value2 < 0 then
				value2 = 32768 + value2 + 32768
			end

			writeByte(bit32.rshift(value2, 8))
			writeByte(bit32.band(value2, 255))
		end,
		writeInt32 = writeInt32,
		writeFloat16 = function(value2)
			assert(type(value2) == "number", "argument #1 to BitBuffer.writeFloat16 should be a number")

			local v11 = value2 < 0
			local v12 = math.abs(value2)

			local v13, v14 = math.frexp(v12)

			if v12 == 1e999 then
				if v11 then
					assert(true, "argument #1 to BitBuffer.writeByte should be a number")
					assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

					assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

					if count == 0 then
						byteLength += 1
						v10[byteLength] = 252
					else
						local v15 = bit32.rshift(252, count)
						v10[byteLength] = v9 + v15
						byteLength += 1
						v9 = bit32.band(bit32.lshift(252, 8 - count), 255)
						v10[byteLength] = v9
					end
				else
					assert(true, "argument #1 to BitBuffer.writeByte should be a number")
					assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

					assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

					if count == 0 then
						byteLength += 1
						v10[byteLength] = 124
					else
						local v15 = bit32.rshift(124, count)
						v10[byteLength] = v9 + v15
						byteLength += 1
						v9 = bit32.band(bit32.lshift(124, 8 - count), 255)
						v10[byteLength] = v9
					end
				end

				length += 8
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 0
				else
					local v15 = bit32.rshift(0, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(0, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8
			elseif v12 == v12 then
				if v12 == 0 then
					assert(true, "argument #1 to BitBuffer.writeByte should be a number")
					assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

					assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

					if count == 0 then
						byteLength += 1
						v10[byteLength] = 0
					else
						local v15 = bit32.rshift(0, count)
						v10[byteLength] = v9 + v15
						byteLength += 1
						v9 = bit32.band(bit32.lshift(0, 8 - count), 255)
						v10[byteLength] = v9
					end

					length += 8
					assert(true, "argument #1 to BitBuffer.writeByte should be a number")
					assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

					assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

					if count == 0 then
						byteLength += 1
						v10[byteLength] = 0
					else
						local v15 = bit32.rshift(0, count)
						v10[byteLength] = v9 + v15
						byteLength += 1
						v9 = bit32.band(bit32.lshift(0, 8 - count), 255)
						v10[byteLength] = v9
					end

					length += 8
				elseif v14 + 15 <= 1 then
					local v15 = math.floor(v13 * 1024 + 0.5)

					if v11 then
						writeByte(bit32.rshift(v15, 8) + 128)
					else
						writeByte(bit32.rshift(v15, 8))
					end

					writeByte(bit32.band(v15, 255))
				else
					local v15 = math.floor((v13 - 0.5) * 2048 + 0.5)

					if v11 then
						writeByte(bit32.lshift(v14 + 14, 2) + 128 + bit32.rshift(v15, 8))
					else
						writeByte(bit32.lshift(v14 + 14, 2) + bit32.rshift(v15, 8))
					end

					writeByte(bit32.band(v15, 255))
				end
			else
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 127
				else
					local v15 = bit32.rshift(127, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(127, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 255
				else
					local v15 = bit32.rshift(255, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(255, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8
			end
		end,
		writeFloat32 = writeFloat32,
		writeFloat64 = function(value2)
			assert(type(value2) == "number", "argument #1 to BitBuffer.writeFloat64 should be a number")

			local v11 = value2 < 0
			local v12 = math.abs(value2)

			local v13, v14 = math.frexp(v12)

			if v12 == 1e999 then
				if v11 then
					assert(true, "argument #1 to BitBuffer.writeByte should be a number")
					assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

					assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

					if count == 0 then
						byteLength += 1
						v10[byteLength] = 255
					else
						local v15 = bit32.rshift(255, count)
						v10[byteLength] = v9 + v15
						byteLength += 1
						v9 = bit32.band(bit32.lshift(255, 8 - count), 255)
						v10[byteLength] = v9
					end
				else
					assert(true, "argument #1 to BitBuffer.writeByte should be a number")
					assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

					assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

					if count == 0 then
						byteLength += 1
						v10[byteLength] = 127
					else
						local v15 = bit32.rshift(127, count)
						v10[byteLength] = v9 + v15
						byteLength += 1
						v9 = bit32.band(bit32.lshift(127, 8 - count), 255)
						v10[byteLength] = v9
					end
				end

				length += 8
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 240
				else
					local v15 = bit32.rshift(240, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(240, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 0
				else
					local v15 = bit32.rshift(0, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(0, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 0
				else
					local v15 = bit32.rshift(0, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(0, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 0
				else
					local v15 = bit32.rshift(0, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(0, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 0
				else
					local v15 = bit32.rshift(0, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(0, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 0
				else
					local v15 = bit32.rshift(0, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(0, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 0
				else
					local v15 = bit32.rshift(0, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(0, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8
			elseif v12 == v12 then
				if v12 == 0 then
					assert(true, "argument #1 to BitBuffer.writeByte should be a number")
					assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

					assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

					if count == 0 then
						byteLength += 1
						v10[byteLength] = 0
					else
						local v15 = bit32.rshift(0, count)
						v10[byteLength] = v9 + v15
						byteLength += 1
						v9 = bit32.band(bit32.lshift(0, 8 - count), 255)
						v10[byteLength] = v9
					end

					length += 8
				elseif v14 + 1023 <= 1 then
					local v15 = math.floor(v13 * 4503599627370496 + 0.5)

					if v11 then
						assert(true, "argument #1 to BitBuffer.writeByte should be a number")
						assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

						assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

						if count == 0 then
							byteLength += 1
							v10[byteLength] = 128
						else
							local v16 = bit32.rshift(128, count)
							v10[byteLength] = v9 + v16
							byteLength += 1
							v9 = bit32.band(bit32.lshift(128, 8 - count), 255)
							v10[byteLength] = v9
						end
					else
						assert(true, "argument #1 to BitBuffer.writeByte should be a number")
						assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

						assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

						if count == 0 then
							byteLength += 1
							v10[byteLength] = 0
						else
							local v16 = bit32.rshift(0, count)
							v10[byteLength] = v9 + v16
							byteLength += 1
							v9 = bit32.band(bit32.lshift(0, 8 - count), 255)
							v10[byteLength] = v9
						end
					end

					length += 8

					local v16 = v15 % 4294967296
					local v17 = math.floor(v15 / 4294967296)

					writeByte(bit32.rshift(v17, 16))
					writeByte(bit32.band(bit32.rshift(v17, 8), 255))
					writeByte(bit32.band(v17, 255))
					writeByte(bit32.rshift(v16, 24))
					writeByte(bit32.band(bit32.rshift(v16, 16), 255))
					writeByte(bit32.band(bit32.rshift(v16, 8), 255))
					writeByte(bit32.band(v16, 255))
				else
					local v15 = math.floor((v13 - 0.5) * 9007199254740992 + 0.5)

					if v11 then
						writeByte(bit32.rshift(v14 + 1022, 4) + 128)
					else
						writeByte(bit32.rshift(v14 + 1022, 4))
					end

					local v16 = v15 % 4294967296
					local v17 = math.floor(v15 / 4294967296)

					writeByte(bit32.band(bit32.lshift(v14 + 1022, 4), 255) + bit32.rshift(v17, 16))

					writeByte(bit32.band(bit32.rshift(v17, 8), 255))
					writeByte(bit32.band(v17, 255))

					writeByte(bit32.rshift(v16, 24))
					writeByte(bit32.band(bit32.rshift(v16, 16), 255))
					writeByte(bit32.band(bit32.rshift(v16, 8), 255))
					writeByte(bit32.band(v16, 255))
				end
			else
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 127
				else
					local v15 = bit32.rshift(127, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(127, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 255
				else
					local v15 = bit32.rshift(255, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(255, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 255
				else
					local v15 = bit32.rshift(255, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(255, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 255
				else
					local v15 = bit32.rshift(255, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(255, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 255
				else
					local v15 = bit32.rshift(255, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(255, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 255
				else
					local v15 = bit32.rshift(255, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(255, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 255
				else
					local v15 = bit32.rshift(255, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(255, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 255
				else
					local v15 = bit32.rshift(255, count)
					v10[byteLength] = v9 + v15
					byteLength += 1
					v9 = bit32.band(bit32.lshift(255, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8
			end
		end,
		writeBrickColor = function(p)
			assert(typeof(p) == "BrickColor", "argument #1 to BitBuffer.writeBrickColor should be a BrickColor")

			writeUInt16(p.Number) -- inferred equivalent call
		end,
		writeColor3 = function(data)
			assert(typeof(data) == "Color3", "argument #1 to BitBuffer.writeColor3 should be a Color3")

			writeByte(math.floor(data.R * 255 + 0.5))
			writeByte(math.floor(data.G * 255 + 0.5))
			writeByte(math.floor(data.B * 255 + 0.5))
		end,
		writeCFrame = function(cframe)
			assert(typeof(cframe) == "CFrame", "argument #1 to BitBuffer.writeCFrame should be a CFrame")

			local upVector = cframe.UpVector
			local rightVector = cframe.RightVector

			local v11 = math.abs((rightVector:Dot(Vector3.new(1, 1, 1))))
			local v12 = math.abs((upVector:Dot(Vector3.new(1, 1, 1))))
			local v13

			if math.abs(1 - v11) < 0.00001 or v11 == 0 then
				v13 = math.abs(1 - v12) < 0.00001 or v12 == 0
			else
				v13 = false
			end

			if v13 then
				local position = cframe.Position
				local v14 = nil
				local v15 = nil

				for i = 0, 5 do
					local vector = v6[i]

					if 1 - vector:Dot(rightVector) < 0.00001 then
						v14 = i
					end

					if 1 - vector:Dot(upVector) < 0.00001 then
						v15 = i
					end
				end

				writeByte(v14 * 6 + v15)
				writeFloat32(position.X)
				writeFloat32(position.Y)
				writeFloat32(position.Z)
			else
				assert(true, "argument #1 to BitBuffer.writeByte should be a number")
				assert(true, "argument #1 to BitBuffer.writeByte should be in the range [0, 255]")

				assert(true, "argument #1 to BitBuffer.writeByte should be an integer")

				if count == 0 then
					byteLength += 1
					v10[byteLength] = 0
				else
					local v14 = bit32.rshift(0, count)
					v10[byteLength] = v9 + v14
					byteLength += 1
					v9 = bit32.band(bit32.lshift(0, 8 - count), 255)
					v10[byteLength] = v9
				end

				length += 8

				local components, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24 = cframe:GetComponents()
				writeFloat32(components)
				writeFloat32(v14)
				writeFloat32(v15)
				writeFloat32(v16)
				writeFloat32(v17)
				writeFloat32(v18)
				writeFloat32(v19)
				writeFloat32(v20)
				writeFloat32(v21)
				writeFloat32(v22)
				writeFloat32(v23)
				writeFloat32(v24)
			end
		end,
		writeVector3 = function(data)
			assert(typeof(data) == "Vector3", "argument #1 to BitBuffer.writeVector3 should be a Vector3")

			writeFloat32(data.X)
			writeFloat32(data.Y)
			writeFloat32(data.Z)
		end,
		writeVector2 = function(p)
			assert(typeof(p) == "Vector2", "argument #1 to BitBuffer.writeVector2 should be a Vector2")

			writeFloat32(p.X)
			writeFloat32(p.Y)
		end,
		writeUDim2 = function(p)
			assert(typeof(p) == "UDim2", "argument #1 to BitBuffer.writeUDim2 should be a UDim2")

			writeFloat32(p.X.Scale)
			writeInt32(p.X.Offset)
			writeFloat32(p.Y.Scale)
			writeInt32(p.Y.Offset)
		end,
		writeUDim = function(p)
			assert(typeof(p) == "UDim", "argument #1 to BitBuffer.writeUDim should be a UDim")

			writeFloat32(p.Scale)
			writeInt32(p.Offset)
		end,
		writeRay = function(p)
			assert(typeof(p) == "Ray", "argument #1 to BitBuffer.writeRay should be a Ray")

			writeFloat32(p.Origin.X)
			writeFloat32(p.Origin.Y)
			writeFloat32(p.Origin.Z)

			writeFloat32(p.Direction.X)
			writeFloat32(p.Direction.Y)
			writeFloat32(p.Direction.Z)
		end,
		writeRect = function(p)
			assert(typeof(p) == "Rect", "argument #1 to BitBuffer.writeRect should be a Rect")

			writeFloat32(p.Min.X)
			writeFloat32(p.Min.Y)

			writeFloat32(p.Max.X)
			writeFloat32(p.Max.Y)
		end,
		writeRegion3 = function(instance)
			assert(typeof(instance) == "Region3", "argument #1 to BitBuffer.writeRegion3 should be a Region3")

			local v11 = instance.CFrame.Position - instance.Size / 2
			local v12 = instance.CFrame.Position + instance.Size / 2

			writeFloat32(v11.X)
			writeFloat32(v11.Y)
			writeFloat32(v11.Z)

			writeFloat32(v12.X)
			writeFloat32(v12.Y)
			writeFloat32(v12.Z)
		end,
		writeEnum = function(p)
			assert(typeof(p) == "EnumItem", "argument #1 to BitBuffer.writeEnum should be an EnumItem")

			writeTerminatedString(tostring(p.EnumType))
			writeUInt16(p.Value) -- inferred equivalent call
		end,
		writeNumberRange = function(p)
			assert(typeof(p) == "NumberRange", "argument #1 to BitBuffer.writeNumberRange should be a NumberRange")

			writeFloat32(p.Min)
			writeFloat32(p.Max)
		end,
		writeNumberSequence = function(sequence)
			assert(
				typeof(sequence) == "NumberSequence",
				"argument #1 to BitBuffer.writeNumberSequence should be a NumberSequence"
			)

			writeUInt32(#sequence.Keypoints)

			for _, keypoint in ipairs(sequence.Keypoints) do
				writeFloat32(keypoint.Time)
				writeFloat32(keypoint.Value)
				writeFloat32(keypoint.Envelope)
			end
		end,
		writeColorSequence = function(sequence)
			assert(
				typeof(sequence) == "ColorSequence",
				"argument #1 to BitBuffer.writeColorSequence should be a ColorSequence"
			)

			writeUInt32(#sequence.Keypoints)

			for _, keypoint in ipairs(sequence.Keypoints) do
				local value2 = keypoint.Value
				writeFloat32(keypoint.Time)
				writeByte(math.floor(value2.R * 255 + 0.5))
				writeByte(math.floor(value2.G * 255 + 0.5))
				writeByte(math.floor(value2.B * 255 + 0.5))
			end
		end,
		readBits = readBits,
		readByte = readByte,
		readUnsigned = readUnsigned,
		readSigned = function(value2)
			assert(type(value2) == "number", "argument #1 to BitBuffer.readSigned should be a number")

			local v11 = value2 >= 2 and value2 <= 64
			assert(v11, "argument #1 to BitBuffer.readSigned should be in the range [2, 64]")

			assert(value2 % 1 == 0, "argument #1 to BitBuffer.readSigned should be an integer")

			assert(pointer + 8 <= length, "BitBuffer.readSigned cannot read past the end of the stream")
			assert(true, "argument #1 to BitBuffer.readBits should be a number")
			assert(true, "argument #1 to BitBuffer.readBits should be greater than zero")
			assert(true, "argument #1 to BitBuffer.readBits should be an integer")

			assert(pointer + 1 <= length, "BitBuffer.readBits cannot read past the end of the stream")

			local v12 = table.create(1)
			local v13 = v10[pointerByte]
			local v14 = pointer % 8

			local v15 = v7[7 - v14]
			v12[1] = v5[bit32.btest(v13, v15)]

			if v14 + 1 == 8 then
				pointerByte += 1
				local _ = v10[pointerByte]
			end

			pointer += 1

			local v16 = v12[1]
			local v17 = readUnsigned(value2 - 1)

			if v16 == 0 then
				return v17
			end

			return v17 - v7[value2 - 1]
		end,
		readFloat = function(value2, value3)
			assert(type(value2) == "number", "argument #1 to BitBuffer.readFloat should be a number")

			local v11 = value2 >= 1 and value2 <= 64
			assert(v11, "argument #1 to BitBuffer.readFloat should be in the range [1, 64]")

			assert(value2 % 1 == 0, "argument #1 to BitBuffer.readFloat should be an integer")

			assert(type(value3) == "number", "argument #2 to BitBuffer.readFloat should be a number")

			local v12 = value3 >= 1 and value3 <= 64
			assert(v12, "argument #2 to BitBuffer.readFloat should be in the range [1, 64]")

			assert(value3 % 1 == 0, "argument #2 to BitBuffer.readFloat should be an integer")

			assert(
				pointer + value2 + value3 + 1 <= length,
				"BitBuffer.readFloat cannot read past the end of the stream"
			)

			local v13 = v7[value2 - 1] - 1
			assert(true, "argument #1 to BitBuffer.readBits should be a number")
			assert(true, "argument #1 to BitBuffer.readBits should be greater than zero")
			assert(true, "argument #1 to BitBuffer.readBits should be an integer")

			assert(pointer + 1 <= length, "BitBuffer.readBits cannot read past the end of the stream")

			local v14 = table.create(1)
			local v15 = v10[pointerByte]
			local v16 = pointer % 8

			local v17 = v7[7 - v16]
			v14[1] = v5[bit32.btest(v15, v17)]

			if v16 + 1 == 8 then
				pointerByte += 1
				local _ = v10[pointerByte]
			end

			pointer += 1

			local v18 = v14[1]
			local v19 = readUnsigned(value2)
			local v20 = readUnsigned(value3)

			if v19 == v7[value2] - 1 then
				if v20 ~= 0 then
					return (0 / 0)
				end

				return if v18 == 0 then 1e999 else -1e999
			else
				if v19 ~= 0 then
					local v21 = v20 / v7[value3] + 1

					return v18 == 1 and -math.ldexp(v21, v19 - v13) or math.ldexp(v21, v19 - v13)
				end

				if v20 == 0 then
					return 0
				end

				local v21 = v20 / v7[value3]

				return v18 == 1 and -math.ldexp(v21, -v13 + 1) or math.ldexp(v21, -v13 + 1)
			end
		end,
		readString = function()
			assert(pointer + 24 <= length, "BitBuffer.readString cannot read past the end of the stream")
			assert(true, "argument #1 to BitBuffer.readUnsigned should be a number")
			assert(true, "argument #1 to BitBuffer.readUnsigned should be in the range [1, 64]")

			assert(true, "argument #1 to BitBuffer.readUnsigned should be an integer")

			assert(pointer + 24 <= length, "BitBuffer.readUnsigned cannot read past the end of the stream")
			local v11 = ((0 * 256 + readByte()) * 256 + readByte()) * 256 + readByte() -- inferred equivalent call

			assert(pointer + v11 * 8 <= length, "BitBuffer.readString cannot read past the end of the stream")

			local v12 = table.create(v11)

			for i = 1, v11 do
				v12[i] = readByte() -- inferred equivalent call
			end

			local v13 = table.create((math.ceil(v11 / 4096)))
			local v14 = 1

			for i = 1, v11, 4096 do
				v13[v14] = string.char(table.unpack(v12, i, (math.min(v11, i + 4095))))
				v14 += 1
			end

			return table.concat(v13)
		end,
		readTerminatedString = readTerminatedString,
		readSetLengthString = function(value2)
			assert(type(value2) == "number", "argument #1 to BitBuffer.readSetLengthString should be a number")

			assert(value2 >= 0, "argument #1 to BitBuffer.readSetLengthString should be zero or higher.")

			assert(value2 % 1 == 0, "argument #1 to BitBuffer.readSetLengthString should be an integer")

			assert(
				pointer + value2 * 8 <= length,
				"BitBuffer.readSetLengthString cannot read past the end of the stream"
			)

			local v11 = table.create(value2)

			for i = 1, value2 do
				v11[i] = readByte() -- inferred equivalent call
			end

			local v12 = table.create((math.ceil(value2 / 4096)))
			local v13 = 1

			for i = 1, value2, 4096 do
				v12[v13] = string.char(table.unpack(v11, i, (math.min(value2, i + 4095))))
				v13 += 1
			end

			return table.concat(v12)
		end,
		readField = function(value2)
			assert(type(value2) == "number", "argument #1 to BitBuffer.readField should be a number")
			assert(value2 > 0, "argument #1 to BitBuffer.readField should be above 0")
			assert(value2 % 1 == 0, "argument #1 to BitBuffer.readField should be an integer")

			assert(pointer + value2 <= length, "BitBuffer.readField cannot read past the end of the stream")

			local v11 = readUnsigned(value2)
			local field = table.create(value2)

			for i = value2, 1, -1 do
				field[i] = v11 % 2 == 1
				v11 = math.floor(v11 / 2)
			end

			return field
		end,
		readUInt8 = function()
			assert(pointer + 8 <= length, "BitBuffer.readUInt8 cannot read past the end of the stream")
			return readByte() -- inferred equivalent call
		end,
		readUInt16 = readUInt16,
		readUInt32 = readUInt32,
		readInt8 = function()
			assert(pointer + 8 <= length, "BitBuffer.readInt8 cannot read past the end of the stream")
			local byte = readByte() -- inferred equivalent call
			local v11 = bit32.btest(byte, 128)
			local v12 = bit32.band(byte, 127)

			if v11 then
				return v12 - 128
			end

			return v12
		end,
		readInt16 = function()
			assert(pointer + 16 <= length, "BitBuffer.readInt16 cannot read past the end of the stream")
			local v11 = bit32.lshift(readByte(), 8) + readByte() -- inferred equivalent call
			local v12 = bit32.btest(v11, 32768)
			local v13 = bit32.band(v11, 32767)

			if v12 then
				return v13 - 32768
			end

			return v13
		end,
		readInt32 = readInt32,
		readFloat16 = function()
			assert(pointer + 16 <= length, "BitBuffer.readFloat16 cannot read past the end of the stream")
			local byte = readByte() -- inferred equivalent call
			local v11 = bit32.btest(byte, 128)
			local v12 = bit32.rshift(bit32.band(byte, 127), 2)
			local v13 = bit32.lshift(bit32.band(byte, 3), 8) + readByte() -- inferred equivalent call

			if v12 == 31 then
				if v13 ~= 0 then
					return (0 / 0)
				end

				return if v11 then -1e999 else 1e999
			end

			if v12 ~= 0 then
				local v14 = v13 / 1024 + 1

				return v11 and -math.ldexp(v14, v12 - 15) or math.ldexp(v14, v12 - 15)
			end

			if v13 == 0 then
				return 0
			end

			return v11 and -math.ldexp(v13 / 1024, -14) or math.ldexp(v13 / 1024, -14)
		end,
		readFloat32 = readFloat32,
		readFloat64 = function()
			assert(pointer + 64 <= length, "BitBuffer.readFloat64 cannot read past the end of the stream")
			local byte = readByte() -- inferred equivalent call
			local byte2 = readByte() -- inferred equivalent call
			local v11 = bit32.btest(byte, 128)
			local v12 = bit32.lshift(bit32.band(byte, 127), 4) + bit32.rshift(byte2, 4)
			local v13 = bit32.lshift(bit32.band(byte2, 15), 16) + bit32.lshift(readByte(), 8) + readByte() -- inferred equivalent call
			local v14 = bit32.lshift(readByte(), 24) + bit32.lshift(readByte(), 16) + bit32.lshift(readByte(), 8) + readByte() -- inferred equivalent call

			local v15 = v13 * 4294967296 + v14

			if v12 == 2047 then
				if v15 ~= 0 then
					return (0 / 0)
				end

				return if v11 then -1e999 else 1e999
			end

			if v12 ~= 0 then
				local v16 = v15 / 4503599627370496 + 1

				return v11 and -math.ldexp(v16, v12 - 1023) or math.ldexp(v16, v12 - 1023)
			end

			if v15 == 0 then
				return 0
			end

			return v11 and -math.ldexp(v15 / 4503599627370496, -1022) or math.ldexp(v15 / 4503599627370496, -1022)
		end,
		readBrickColor = function()
			assert(pointer + 16 <= length, "BitBuffer.readBrickColor cannot read past the end of the stream")

			return BrickColor.new(readUInt16()) -- inferred equivalent call
		end,
		readColor3 = function()
			assert(pointer + 24 <= length, "BitBuffer.readColor3 cannot read past the end of the stream")

			return Color3.fromRGB(readByte(), readByte(), readByte()) -- inferred equivalent call
		end,
		readCFrame = function()
			assert(pointer + 8 <= length, "BitBuffer.readCFrame cannot read past the end of the stream")
			local byte = readByte() -- inferred equivalent call

			if byte == 0 then
				assert(pointer + 384 <= length, "BitBuffer.readCFrame cannot read past the end of the stream")

				return CFrame.new(
					readFloat32(),
					readFloat32(),
					readFloat32(),
					readFloat32(),
					readFloat32(),
					readFloat32(),
					readFloat32(),
					readFloat32(),
					readFloat32(),
					readFloat32(),
					readFloat32(),
					readFloat32()
				)
			end

			assert(pointer + 96 <= length, "BitBuffer.readCFrame cannot read past the end of the stream")

			local vector = v6[math.floor(byte / 6)]
			local v11 = v6[byte % 6]
			local cross = vector:Cross(v11)

			return CFrame.new(
				readFloat32(),
				readFloat32(),
				readFloat32(),
				vector.X,
				v11.X,
				cross.X,
				vector.Y,
				v11.Y,
				cross.Y,
				vector.Z,
				v11.Z,
				cross.Z
			)
		end,
		readVector3 = function()
			assert(pointer + 96 <= length, "BitBuffer.readVector3 cannot read past the end of the stream")

			return (Vector3.new(readFloat32(), readFloat32(), readFloat32()))
		end,
		readVector2 = function()
			assert(pointer + 64 <= length, "BitBuffer.readVector2 cannot read past the end of the stream")

			return Vector2.new(readFloat32(), readFloat32())
		end,
		readUDim2 = function()
			assert(pointer + 128 <= length, "BitBuffer.readUDim2 cannot read past the end of the stream")

			return UDim2.new(readFloat32(), readInt32(), readFloat32(), readInt32())
		end,
		readUDim = function()
			assert(pointer + 64 <= length, "BitBuffer.readUDim cannot read past the end of the stream")

			return UDim.new(readFloat32(), readInt32())
		end,
		readRay = function()
			assert(pointer + 192 <= length, "BitBuffer.readRay cannot read past the end of the stream")

			return Ray.new(
				Vector3.new(readFloat32(), readFloat32(), readFloat32()),
				(Vector3.new(readFloat32(), readFloat32(), readFloat32()))
			)
		end,
		readRect = function()
			assert(pointer + 128 <= length, "BitBuffer.readRect cannot read past the end of the stream")

			return Rect.new(readFloat32(), readFloat32(), readFloat32(), readFloat32())
		end,
		readRegion3 = function()
			assert(pointer + 192 <= length, "BitBuffer.readRegion3 cannot read past the end of the stream")

			return Region3.new(
				Vector3.new(readFloat32(), readFloat32(), readFloat32()),
				(Vector3.new(readFloat32(), readFloat32(), readFloat32()))
			)
		end,
		readEnum = function()
			assert(pointer + 8 <= length, "BitBuffer.readEnum cannot read past the end of the stream")

			local v11 = readTerminatedString()

			assert(pointer + 16 <= length, "BitBuffer.readEnum cannot read past the end of the stream")
			local uInt16 = readUInt16() -- inferred equivalent call

			for _, enum in ipairs(Enum[v11]:GetEnumItems()) do
				if enum.Value == uInt16 then
					return enum
				end
			end

			error(
				"BitBuffer.readEnum could not get value: `" .. tostring(uInt16) .. "` is not a valid member of `" .. v11 .. "`",
				2
			)
		end,
		readNumberRange = function()
			assert(pointer + 64 <= length, "BitBuffer.readNumberRange cannot read past the end of the stream")

			return NumberRange.new(readFloat32(), readFloat32())
		end,
		readNumberSequence = function()
			assert(pointer + 32 <= length, "BitBuffer.readNumberSequence cannot read past the end of the stream")
			local uInt32 = readUInt32() -- inferred equivalent call
			assert(pointer + uInt32 * 96, "BitBuffer.readColorSequence cannot read past the end of the stream")

			local numberSequenceKeypoints = table.create(uInt32)

			for i = 1, uInt32 do
				local v11 = readFloat32()
				local v12 = readFloat32()
				local v13 = readFloat32()

				if v12 < 0 then
					v13 = nil
				end

				numberSequenceKeypoints[i] = NumberSequenceKeypoint.new(v11, v12, v13)
			end

			return NumberSequence.new(numberSequenceKeypoints)
		end,
		readColorSequence = function()
			assert(pointer + 32 <= length, "BitBuffer.readColorSequence cannot read past the end of the stream")
			local uInt32 = readUInt32() -- inferred equivalent call
			assert(pointer + uInt32 * 56, "BitBuffer.readColorSequence cannot read past the end of the stream")

			local v11 = table.create(uInt32)

			for i = 1, uInt32 do
				v11[i] = ColorSequenceKeypoint.new(readFloat32(), Color3.fromRGB(readByte(), readByte(), readByte())) -- inferred equivalent call
			end

			return ColorSequence.new(v11)
		end
	}
end

return bitBuffer