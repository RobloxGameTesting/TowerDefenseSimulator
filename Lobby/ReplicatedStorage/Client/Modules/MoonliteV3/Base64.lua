local Base64 = {}

local buf = buffer.fromstring("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/")

local v = {}

local success, result = pcall(function()
	return game:GetService("EncodingService")
end)

if not success then
	result = nil
end

for i = 0, 63 do
	v[buffer.readu8(buf, i)] = i
end

function Base64.Encode(buf2: buffer)
	assert(typeof(buf2) == "buffer", "Base64.Encode expects a buffer.")
	local v2 = buffer.len(buf2)
	assert(v2 <= 134217728, "Base64 input exceeds the 128 MiB limit.")
	local v3 = table.create((math.ceil(v2 / 49152)))

	for i = 0, v2 - 1, 49152 do
		local v4 = math.min(49152, v2 - i)
		local buf3 = buffer.create(math.ceil(v4 / 3) * 4)

		local v5 = v4 - v4 % 3
		local total = 0

		for j = i, i + v5 - 1, 3 do
			local v6 = buffer.readu8(buf2, j)
			local v7 = buffer.readu8(buf2, j + 1)
			local v8 = buffer.readu8(buf2, j + 2)
			buffer.writeu8(buf3, total, (buffer.readu8(buf, (math.floor(v6 / 4)))))
			buffer.writeu8(buf3, total + 1, (buffer.readu8(buf, v6 % 4 * 16 + math.floor(v7 / 16))))

			buffer.writeu8(buf3, total + 2, (buffer.readu8(buf, v7 % 16 * 4 + math.floor(v8 / 64))))

			buffer.writeu8(buf3, total + 3, (buffer.readu8(buf, v8 % 64)))
			total += 4
		end

		local v6 = v4 - v5

		if v6 > 0 then
			local v7 = buffer.readu8(buf2, i + v5)
			local v8 = v6 ~= 2 and 0 or buffer.readu8(buf2, i + v5 + 1)
			buffer.writeu8(buf3, total, (buffer.readu8(buf, (math.floor(v7 / 4)))))
			buffer.writeu8(buf3, total + 1, (buffer.readu8(buf, v7 % 4 * 16 + math.floor(v8 / 16))))

			buffer.writeu8(buf3, total + 2, v6 ~= 2 and 61 or buffer.readu8(buf, v8 % 16 * 4))

			buffer.writeu8(buf3, total + 3, 61)
		end

		table.insert(v3, buffer.tostring(buf3))
	end

	return table.concat(v3)
end

function Base64.Decode(str: string, p: number?)
	assert(type(str) == "string", "Base64.Decode expects a string.")
	local v2 = p == nil and 134217728 or p

	local v3 = type(v2) == "number" and v2 == v2 and v2 >= 0 and v2 <= 134217728 and v2 % 1 == 0
	assert(v3, "Base64 decoded byte limit must be an integer between 0 and 128 MiB.")

	local count = #str
	assert(count % 4 == 0, "Base64 length must be a multiple of four; padding is required.")
	local v4 = str:sub(-2) == "==" and 2 or str:sub(-1) == "=" and 1 or 0
	local v5 = count / 4 * 3 - v4
	assert(v5 <= v2, "Base64 decoded data exceeds its byte limit.")

	if v4 > 0 then
		local v6 = v[string.byte(str, count - v4)]
		assert(v6 ~= nil, "Invalid Base64 alphabet or padding.")
		assert(v6 % (v4 == 2 and 16 or 4) == 0, "Noncanonical Base64 trailing bits.")
	end

	if result and count > 0 then
		local base64Decode = result:Base64Decode(buffer.fromstring(str))
		assert(buffer.len(base64Decode) == v5, "Base64 decoded length does not match input.")
		return base64Decode
	else
		local buf2 = buffer.create(v5)
		local total = 0

		for i = 1, count, 4 do
			local v6 = v[string.byte(str, i)]
			local v7 = v[string.byte(str, i + 1)]
			local v8 = string.byte(str, i + 2)
			local v9 = string.byte(str, i + 3)
			local v10 = v6 ~= nil and v7 ~= nil
			assert(v10, "Invalid Base64 alphabet or padding.")
			local v11 = i + 3 == count

			if v8 == 61 then
				assert(v11 and v9 == 61, "Base64 padding is only allowed at the end.")
				assert(v7 % 16 == 0, "Noncanonical Base64 trailing bits.")
				buffer.writeu8(buf2, total, v6 * 4 + math.floor(v7 / 16))
			else
				local v12 = v[v8]
				assert(v12 ~= nil, "Invalid Base64 alphabet.")

				if v9 == 61 then
					assert(v11, "Base64 padding is only allowed at the end.")
					assert(v12 % 4 == 0, "Noncanonical Base64 trailing bits.")
					buffer.writeu8(buf2, total, v6 * 4 + math.floor(v7 / 16))
					buffer.writeu8(buf2, total + 1, v7 % 16 * 16 + math.floor(v12 / 4))
				else
					local v13 = v[v9]
					assert(v13 ~= nil, "Invalid Base64 alphabet.")
					buffer.writeu8(buf2, total, v6 * 4 + math.floor(v7 / 16))
					buffer.writeu8(buf2, total + 1, v7 % 16 * 16 + math.floor(v12 / 4))
					buffer.writeu8(buf2, total + 2, v12 % 4 * 64 + v13)
				end
			end

			total += 3
		end

		return buf2
	end
end

return Base64