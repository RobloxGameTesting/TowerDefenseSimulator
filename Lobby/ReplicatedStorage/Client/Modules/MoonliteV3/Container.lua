local HttpService = game:GetService("HttpService")
local Base64 = require(script.Parent.Base64)
local Codec = require(script.Parent.Codec)
require(script.Parent.Types)

local v = { Version = 2 }

local success, result = pcall(function()
	local EncodingService = game:GetService("EncodingService")
	assert(EncodingService.CompressBuffer and EncodingService.DecompressBuffer and EncodingService.GetDecompressedBufferSize)

	return EncodingService
end)

if not success then
	result = nil
end

local function finite(value): boolean -- 5 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and math.abs(value) < 1e999
end

local function integer(value, p: number, chunkCount: number) -- 4 equivalent calls inferred from this helper
	local v2 = finite(value) -- inferred equivalent call

	if v2 then
		if value % 1 == 0 and p <= value then
			return value <= chunkCount
		end

		return false
	end

	return v2
end

function v.IsContainer(stringValue)
	return stringValue:IsA("StringValue") and stringValue.Value:sub(1, 5) == "MLV3\n"
end

function v.GetMetadata(p)
	assert(v.IsContainer(p), "Scene is not a Moonlite v3 container.")
	local value = p.Value
	assert(#value <= 16384, "Moonlite v3 container header is too large.")
	local jsonDecode = HttpService:JSONDecode(value:sub(6))
	assert(type(jsonDecode) == "table", "Invalid Moonlite v3 container header.")
	assert(
		jsonDecode.ContainerVersion == 1 or jsonDecode.ContainerVersion == v.Version,
		"Unsupported Moonlite v3 container version."
	)

	assert(jsonDecode.CodecVersion == Codec.WireVersion, "Unsupported Moonlite v3 container codec version.")

	assert(type(jsonDecode.Name) == "string", "Invalid Moonlite v3 container name.")
	assert(jsonDecode.Profile == "Moon34000" or jsonDecode.Profile == "Moonlite2", "Invalid container profile.")

	assert(finite(jsonDecode.FrameRate) and jsonDecode.FrameRate > 0, "Invalid container frame rate.") -- inferred equivalent call
	assert(finite(jsonDecode.Frames) and jsonDecode.Frames >= 0, "Invalid container duration.") -- inferred equivalent call
	assert(type(jsonDecode.Looped) == "boolean", "Invalid container loop flag.")
	local loopRegionStart = jsonDecode.LoopRegionStart
	local loopRegionEnd = jsonDecode.LoopRegionEnd
	local v2

	if loopRegionStart == nil and loopRegionEnd == nil then
		v2 = true
	else
		v2 = finite(loopRegionStart) -- inferred equivalent call

		if v2 then
			v2 = finite(loopRegionEnd) -- inferred equivalent call

			if v2 then
				if loopRegionStart >= 0 and loopRegionStart <= loopRegionEnd then
					v2 = loopRegionEnd <= jsonDecode.Frames
				else
					v2 = false
				end
			end
		end
	end

	assert(v2, "Invalid container playback region.")

	assert(integer(jsonDecode.ByteLength, 12, 134217728), "Invalid container byte length.") -- inferred equivalent call
	local v3 = jsonDecode.ByteLength

	if jsonDecode.ContainerVersion == v.Version then
		assert(jsonDecode.Compression == "Zstd", "Unsupported Moonlite v3 container compression.")

		assert(integer(jsonDecode.PayloadByteLength, 1, 134217728), "Invalid compressed container payload byte length.") -- inferred equivalent call

		v3 = jsonDecode.PayloadByteLength
	end

	assert(jsonDecode.EncodedLength == math.ceil(v3 / 3) * 4, "Invalid container encoded length.")

	assert(jsonDecode.ChunkCount == math.ceil(jsonDecode.EncodedLength / 196608), "Invalid container chunk count.")

	return table.freeze(jsonDecode)
end

local function chunks(instance, p)
	local v2 = nil

	for _, folder in instance:GetChildren() do
		if folder.Name ~= "_MoonliteV3Data" then
			continue
		end

		local v3 = v2 == nil and folder:IsA("Folder")
		assert(v3, "Duplicate or invalid container data folder.")
		v2 = folder
	end

	assert(v2 ~= nil, "Moonlite v3 container data has not arrived.")
	local result2 = table.create(p.ChunkCount)
	local count = 0

	for _, stringValue in v2:GetChildren() do
		local name = tonumber(stringValue.Name)
		assert(integer(name, 1, p.ChunkCount) and stringValue.Name == tostring(name), "Invalid Moonlite v3 chunk name.") -- inferred equivalent call

		assert(stringValue:IsA("StringValue") and result2[name] == nil, "Duplicate or invalid container chunk.")

		local v3 = name ~= p.ChunkCount and 196608 or p.EncodedLength - (name - 1) * 196608

		assert(#stringValue.Value == v3, "Incomplete Moonlite v3 container chunk.")
		result2[name] = stringValue.Value
		count += 1
	end

	assert(count == p.ChunkCount, "Moonlite v3 container chunks have not all arrived.")
	return result2
end

function v.IsReady(p)
	return (pcall(function()
		chunks(p, v.GetMetadata(p))
	end))
end

function v.Read(p, p2)
	local metadata = v.GetMetadata(p)
	local joined = table.concat(chunks(p, metadata))
	local v2

	if metadata.ContainerVersion == 1 then
		v2 = metadata.ByteLength
	else
		v2 = metadata.PayloadByteLength
	end

	local decoded = Base64.Decode(joined, v2)
	assert(buffer.len(decoded) == v2, "Container decoded byte length does not match its header.")

	if metadata.ContainerVersion == v.Version then
		local getDecompressedSize = p2 and p2.GetDecompressedSize
		local decompress = p2 and p2.Decompress
		assert(
			getDecompressedSize and decompress or result,
			"Zstd container requires EncodingService or a decompression adapter."
		)
		local v3

		if getDecompressedSize then
			v3 = getDecompressedSize(decoded)
		else
			v3 = result:GetDecompressedBufferSize(decoded, Enum.CompressionAlgorithm.Zstd)
		end

		assert(
			integer(v3, 12, 134217728) and v3 == metadata.ByteLength, -- inferred equivalent call
			"Compressed container size disagrees with its header or exceeds the 128 MiB limit."
		)

		if decompress then
			decoded = decompress(decoded)
		else
			decoded = result:DecompressBuffer(decoded, Enum.CompressionAlgorithm.Zstd)
		end

		assert(typeof(decoded) == "buffer", "Container decompression must return a buffer.")
		assert(
			buffer.len(decoded) == metadata.ByteLength,
			"Container decompressed byte length does not match its header."
		)
	end

	local decoded2 = Codec.Decode(decoded)

	for _, v3 in {
		"Name",
		"Profile",
		"FrameRate",
		"Frames",
		"Looped",
		"LoopRegionStart",
		"LoopRegionEnd"
	} do
		assert(decoded2[v3] == metadata[v3], "Container document disagrees with header field " .. v3 .. ".")
	end

	return decoded2
end

function v.Create(data, data2)
	local encoded = Codec.Encode(data)

	local compress = data2 and data2.Compress
	local v2

	if compress then
		v2 = compress(encoded)
		assert(typeof(v2) == "buffer", "Container compression must return a buffer.")

		if buffer.len(v2) < buffer.len(encoded) then
			assert(
				data2 and data2.GetDecompressedSize and data2.Decompress,
				"Compression adapter must also provide decompression and a size check."
			)

			assert(
				data2.GetDecompressedSize(v2) == buffer.len(encoded),
				"Compression adapter produced a payload with the wrong declared size."
			)

			local decompressed = data2.Decompress(v2)

			local v3 = typeof(decompressed) == "buffer" and buffer.tostring(decompressed) == buffer.tostring(encoded)
			assert(v3, "Compression adapter did not round-trip the document bytes.")
		else
			v2 = encoded
		end
	elseif result then
		v2 = result:CompressBuffer(encoded, Enum.CompressionAlgorithm.Zstd, 1)

		if not (buffer.len(v2) < buffer.len(encoded)) then
			v2 = encoded
		end
	else
		v2 = encoded
	end

	local v3 = v2 ~= encoded
	local encoded2 = Base64.Encode(v2)
	local v4 = {
		ContainerVersion = not v3 and 1 or v.Version,
		CodecVersion = Codec.WireVersion,
		Name = data.Name,
		Profile = data.Profile,
		FrameRate = data.FrameRate,
		Frames = data.Frames,
		Looped = data.Looped,
		LoopRegionStart = data.LoopRegionStart,
		LoopRegionEnd = data.LoopRegionEnd,
		ByteLength = buffer.len(encoded),
		Compression = v3 and "Zstd" or nil,
		PayloadByteLength = 0,
		EncodedLength = 0,
		ChunkCount = 0
	}
	local payloadByteLength

	if v3 then
		payloadByteLength = buffer.len(v2)
	end

	v4.PayloadByteLength = payloadByteLength
	v4.EncodedLength = #encoded2
	v4.ChunkCount = math.ceil(#encoded2 / 196608)

	local v5 = "MLV3\n" .. HttpService:JSONEncode(v4)
	assert(#v5 <= 16384, "Moonlite v3 container header is too large.")
	local scene = Instance.new("StringValue")
	scene.Name = "Scene"
	scene.Value = v5
	local moonliteV3Data = Instance.new("Folder")
	moonliteV3Data.Name = "_MoonliteV3Data"
	moonliteV3Data.Parent = scene

	for i = 1, v4.ChunkCount do
		local stringValue = Instance.new("StringValue")
		stringValue.Name = tostring(i)
		stringValue.Value = encoded2:sub((i - 1) * 196608 + 1, i * 196608)
		stringValue.Parent = moonliteV3Data
	end

	return scene
end

return table.freeze(v)