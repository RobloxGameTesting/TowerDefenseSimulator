local AssetService = game:GetService("AssetService")
local RunService = game:GetService("RunService")

local v = { CombineType = Enum.ImageCombineType.Overwrite }
local v2 = {
	CombineType = Enum.ImageCombineType.Overwrite,
	SamplingMode = Enum.ResamplerMode.Pixelated
}

local random = Random.new()

local function between(list) -- 11 equivalent calls inferred from this helper
	return random:NextNumber(list[1], list[2])
end

local function count(list) -- 5 equivalent calls inferred from this helper
	return random:NextInteger(list[1], list[2])
end

local function pick(list) -- 3 equivalent calls inferred from this helper
	return list[random:NextInteger(1, #list)]
end

local function createImage(p: number) -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return AssetService:CreateEditableImage({ Size = Vector2.new(p, p) })
	end)
	return if success then result else nil
end

local function destroyLayer(data) -- 2 equivalent calls inferred from this helper
	data.base:Destroy()
	data.output:Destroy()

	for _, v3 in data.blurred do
		v3:Destroy()
	end
end

local function loadLayer(p, data)
	local success, result = pcall(function()
		return AssetService:CreateEditableImageAsync(p)
	end)

	if not (success and result) then
		warn(`GlitchSurface: could not load {p.Uri}: {result}`)
		return nil
	end

	local v3 = { data.resolution, data.resolution }

	for _, blurDivisor in data.blurDivisors do
		table.insert(v3, data.resolution // blurDivisor)
	end

	local images = {}

	for _, v4 in v3 do
		local image = createImage(v4) -- inferred equivalent call

		if image then
			table.insert(images, image)
		else
			result:Destroy()

			for _, v5 in images do
				v5:Destroy()
			end

			warn("GlitchSurface: out of editable image memory")
			return nil
		end
	end

	local base = images[1]
	base:DrawImageTransformed(
		Vector2.one * data.resolution / 2,
		Vector2.one * data.resolution / result.Size,
		0,
		result,
		v
	)

	result:Destroy()

	return {
		base = base,
		output = images[2],
		blurred = table.move(images, 3, #images, 1, {})
	}
end

local function drawTiled(object, base, data)
	local size = object.Size
	local vector2 = Vector2.new(
		math.max(1, (math.floor(size.X / data.tiles.X))),
		(math.max(1, (math.floor(size.Y / data.tiles.Y))))
	)

	local v3 = vector2 / base.Size
	local v4 = data.offset * (size.X / base.Size.X)
	local v5 = math.floor(v4.X) % vector2.X - vector2.X
	local v6 = math.floor(v4.Y) % vector2.Y - vector2.Y

	for i = v5, size.X - 1, vector2.X do
		for j = v6, size.Y - 1, vector2.Y do
			object:DrawImageTransformed(Vector2.new(i, j) + vector2 / 2, v3, 0, base, v)
		end
	end
end

local function shiftRows(output, tear)
	local x = output.Size.X
	local vector2 = Vector2.new(x - tear.shift, tear.height)
	local vector2_2 = Vector2.new(tear.shift, tear.height)

	local pixelsBuffer = output:ReadPixelsBuffer(Vector2.new(0, tear.y), vector2)
	local pixelsBuffer2 = output:ReadPixelsBuffer(Vector2.new(x - tear.shift, tear.y), vector2_2)

	output:WritePixelsBuffer(Vector2.new(tear.shift, tear.y), vector2, pixelsBuffer)
	output:WritePixelsBuffer(Vector2.new(0, tear.y), vector2_2, pixelsBuffer2)
end

local function splitChannels(output, split)
	local x = output.Size.X
	local vector2 = Vector2.new(0, split.y)
	local vector2_2 = Vector2.new(x, split.height)

	local pixelsBuffer = output:ReadPixelsBuffer(vector2, vector2_2)
	local buf = buffer.create(buffer.len(pixelsBuffer))
	buffer.copy(buf, 0, pixelsBuffer)

	for i = 0, split.height - 1 do
		local v3 = i * x * 4

		for j = 0, x - 1 do
			local v4 = v3 + j * 4
			local v5 = v3 + (j + split.shift) % x * 4
			local v6 = v3 + (j - split.shift) % x * 4 + 2
			buffer.writeu8(pixelsBuffer, v4, (buffer.readu8(buf, v5)))
			buffer.writeu8(pixelsBuffer, v4 + 2, (buffer.readu8(buf, v6)))
		end
	end

	output:WritePixelsBuffer(vector2, vector2_2, pixelsBuffer)
end

local function renderLayer(data, data2, flag: boolean)
	local output = data.output

	local v3 = data.blurred[data2.blur]

	if v3 then
		drawTiled(v3, data.base, data2)

		local halfSize = output.Size / 2
		local v4 = output.Size / v3.Size

		local v5 = if data2.pixelated then v2 else v
		output:DrawImageTransformed(halfSize, v4, 0, v3, v5)
	else
		drawTiled(output, data.base, data2)
	end

	for _, block in data2.blocks do
		output:WritePixelsBuffer(block.to, block.size, output:ReadPixelsBuffer(block.from, block.size))
	end

	for _, tear in data2.tears do
		shiftRows(output, tear)
	end

	if flag then
		for _, split in data2.splits do
			splitChannels(output, split)
		end
	end

	for _, bar in data2.bars do
		local vector2 = Vector2.new(0, bar.y)
		local vector2_2 = Vector2.new(output.Size.X, bar.height)
		local v4

		if bar.lit then
			v4 = Color3.new(1, 1, 1)
		else
			v4 = Color3.new()
		end

		output:DrawRectangle(vector2, vector2_2, v4, 0, Enum.ImageCombineType.Overwrite)
	end
end

local function randomRows(resolution: number, p: number, p2: number)
	local integer = random:NextInteger(2, p)

	return {
		y = random:NextInteger(0, resolution - integer),
		height = integer,
		shift = random:NextInteger(1, p2)
	}
end

local function randomBlock(resolution: number)
	local vector2 = Vector2.new(random:NextInteger(12, 80), random:NextInteger(6, 48))
	local function corner() -- 2 equivalent calls inferred from this helper
		return Vector2.new(random:NextInteger(0, resolution - vector2.X), random:NextInteger(0, resolution - vector2.Y))
	end

	return { from = corner(), to = corner(), size = vector2 } -- inferred equivalent call
end

local function randomDrift(driftSpeed) -- 2 equivalent calls inferred from this helper
	local number = random:NextNumber(0, 6.283185307179586)
	return Vector2.new(math.cos(number), (math.sin(number))) * between(driftSpeed) -- inferred equivalent call
end

local function isEmpty(emissiveMaskContent): boolean -- 3 equivalent calls inferred from this helper
	return emissiveMaskContent.SourceType == Enum.ContentSourceType.None
end

local function createReplacement(instance, contents)
	local success, result = pcall(function()
		return AssetService:CreateSurfaceAppearanceAsync(contents)
	end)

	if not (success and result) then
		warn(`GlitchSurface: could not rebuild {instance:GetFullName()}: {result}`)
		return nil
	end

	result.Name = instance.Name
	result.AlphaMode = instance.AlphaMode
	result.Color = instance.Color
	result.EmissiveStrength = instance.EmissiveStrength
	result.EmissiveTint = instance.EmissiveTint

	return result
end

return {
	start = function(list, data)
		local item = list[1]

		if not item or isEmpty(item.ColorMapContent) then -- inferred equivalent call
			return nil
		end

		local v3 = loadLayer(item.ColorMapContent, data)

		if not v3 then
			return nil
		end

		local v4

		if isEmpty(item.EmissiveMaskContent) then -- inferred equivalent call
			v4 = nil
		else
			v4 = loadLayer(item.EmissiveMaskContent, data)
		end

		local v5 = {
			tiles = Vector2.one,
			offset = Vector2.zero,
			blur = 0,
			pixelated = false,
			tears = {},
			blocks = {},
			bars = {},
			splits = {}
		}

		local function render(p) -- 2 equivalent calls inferred from this helper
			renderLayer(v3, p, true)

			if v4 then
				renderLayer(v4, p, false)
			end
		end

		render(v5) -- inferred equivalent call
		local v6 = {}
		local contents = { ColorMap = Content.fromObject(v3.output), EmissiveMask = 0 }
		local emissiveMask

		if v4 then
			emissiveMask = Content.fromObject(v4.output)
		end

		contents.EmissiveMask = emissiveMask

		for _, v7 in { "MetalnessMap", "NormalMap", "RoughnessMap" } do
			local v8 = item[`{v7}Content`]

			if isEmpty(v8) then -- inferred equivalent call
				continue
			end

			local success, result = pcall(function()
				return AssetService:CreateEditableImageAsync(v8)
			end)

			if success and result then
				table.insert(v6, result)
				contents[v7] = Content.fromObject(result)
			else
				warn(`GlitchSurface: could not load {v8.Uri}: {result}`)
			end
		end

		local function destroyImages() -- 2 equivalent calls inferred from this helper
			destroyLayer(v3) -- inferred equivalent call

			if v4 then
				destroyLayer(v4) -- inferred equivalent call
			end

			for _, v7 in v6 do
				v7:Destroy()
			end
		end

		local v7 = {}

		for _, item2 in list do
			local replacement = createReplacement(item2, contents)

			if not replacement then
				continue
			end

			v7[replacement] = {
				color = item2.Color,
				strength = item2.EmissiveStrength,
				tint = item2.EmissiveTint,
				source = item2,
				parent = item2.Parent
			}

			replacement.Parent = item2.Parent
			item2.Parent = nil
		end

		if next(v7) then
			local total = 0
			local v8 = 0
			local total2 = Vector2.zero
			local v9 = randomDrift(data.driftSpeed) -- inferred equivalent call
			local tiles = Vector2.one

			local v10 = between(data.burstGap) -- inferred equivalent call
			local burstLength = data.burstLength
			local v11 = v10 + between(burstLength) -- inferred equivalent call

			local v12 = false
			local v13 = -1e999
			local v14 = between(data.focusGap) -- inferred equivalent call
			local focusLength = data.focusLength
			local v15 = v14 + between(focusLength) -- inferred equivalent call

			local v16 = 0
			local tiles2 = Vector2.one
			local blur = 0
			local pixelated = false
			local v17 = 1
			local total3 = 1
			local v18 = 0

			local v19 = v5
			local v20 = 0
			local v21 = false
			local v22 = nil
			local v23 = false
			local v24 = false

			local function rollLook()
				tiles2 = Vector2.one * pick(data.burstTiles) -- inferred equivalent call

				if random:NextNumber() < data.stretchChance then
					local v25 = between(data.stretchTiles) -- inferred equivalent call
					local v26

					if random:NextNumber() < 0.5 then
						v26 = Vector2.new(1, v25)
					else
						v26 = Vector2.new(v25, 1)
					end

					tiles2 = v26
				end

				blur = 0
				pixelated = false

				if random:NextNumber() < data.blurChance then
					blur = random:NextInteger(1, #data.blurDivisors)
					pixelated = random:NextNumber() < data.pixelateChance
				end
			end

			local function addStatic(p, list2)
				for _ = 1, count(list2) do -- inferred equivalent call
					local integer = random:NextInteger(1, 2)
					table.insert(p.bars, {
						y = random:NextInteger(0, data.resolution - integer),
						height = integer,
						lit = random:NextNumber() < data.litBarChance
					})
				end
			end

			local function burstFrame()
				local v25 = {
					tiles = tiles2,
					offset = Vector2.new(
						random:NextNumber(-data.shake, data.shake),
						random:NextNumber(-data.shake, data.shake)
					),
					blur = blur,
					pixelated = pixelated,
					tears = {},
					blocks = {},
					bars = {},
					splits = {}
				}

				for _ = 1, count(data.burstTears) do -- inferred equivalent call
					table.insert(v25.tears, randomRows(data.resolution, 32, data.resolution - 1))
				end

				for _ = 1, count(data.burstBlocks) do -- inferred equivalent call
					table.insert(v25.blocks, randomBlock(data.resolution))
				end

				for _ = 1, count(data.burstSplits) do -- inferred equivalent call
					table.insert(v25.splits, randomRows(data.resolution, 14, 7))
				end

				for _ = 1, count(data.burstBars) do -- inferred equivalent call
					local v26 = randomRows(data.resolution, 5, 1)
					table.insert(v25.bars, {
						y = v26.y,
						height = v26.height,
						lit = random:NextNumber() < data.litBarChance
					})
				end

				addStatic(v25, data.burstLines)

				return v25
			end

			local function idleFrame()
				local clone = table.clone(v5)
				clone.tiles = tiles
				clone.tears = {}
				clone.bars = {}

				if random:NextNumber() < data.idleTearChance then
					table.insert(clone.tears, randomRows(data.resolution, 12, 20))
				end

				addStatic(clone, data.idleLines)

				return clone
			end

			local function resetFlicker() -- 1 equivalent call inferred from this helper
				v17 = 1
				v22 = nil

				if v24 or v23 then
					v24 = false
					v23 = false

					for k, v25 in v7 do
						k.EmissiveTint = v25.tint
						k.Color = v25.color
					end
				end
			end

			local function rollFlicker()
				v17 = between(data.flicker) * (not v12 and 1 or data.surgeGlow) -- inferred equivalent call
				local v25

				if random:NextNumber() < data.tintChance then
					v25 = pick(data.flickerTints) -- inferred equivalent call
				end

				v22 = v25

				local v26 = random:NextNumber() < data.dimChance

				if not (v22 or v24 or v26 or v23) then
					return
				end

				v24 = v22 ~= nil
				v23 = v26

				for k, v27 in v7 do
					local emissiveTint

					if v22 then
						emissiveTint = v27.tint:Lerp(v22, data.tintAmount)
					else
						emissiveTint = v27.tint
					end

					k.EmissiveTint = emissiveTint
					local color

					if v26 then
						color = v27.color:Lerp(Color3.new(), data.dimAmount)
					else
						color = v27.color
					end

					k.Color = color
				end
			end

			local function scheduleBurst() -- 1 equivalent call inferred from this helper
				v12 = random:NextNumber() < data.surgeChance
				local v25 = between(data.burstGap) + (not v12 and 0 or data.surgeChargeTime) -- inferred equivalent call
				v10 = total + v25
				v11 = v10 + between(data.burstLength) * (not v12 and 1 or data.surgeLengthScale) -- inferred equivalent call
			end

			local heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
				total += dt
				total2 += v9 * dt

				local v25 = v10 <= total

				if v25 and v11 <= total then
					v25 = false

					if v12 then
						v13 = total
					end

					tiles = Vector2.one * pick(data.restTiles) -- inferred equivalent call
					v9 = randomDrift(data.driftSpeed) -- inferred equivalent call
					resetFlicker() -- inferred equivalent call
					scheduleBurst() -- inferred equivalent call
					v8 = total
				end

				if v15 <= total then
					v14 = total + between(data.focusGap) -- inferred equivalent call
					v15 = v14 + between(data.focusLength) -- inferred equivalent call
				end

				if total < v8 then
					return
				end

				v8 = total + 1 / data.redrawRate

				if v20 <= total or v25 ~= v21 then
					local v26 = total
					local v27

					if v25 then
						v27 = data.burstRate
					else
						v27 = data.idleRate
					end

					v20 = v26 + 1 / v27
					v21 = v25

					if v25 and v16 <= total then
						v16 = total + 1 / data.lookRate
						rollFlicker()
						rollLook()
					end

					local v28

					if v25 then
						v28 = burstFrame()
					else
						v28 = idleFrame()
					end

					v19 = v28
				end

				local clone = table.clone(v19)
				clone.offset = total2 + v19.offset
				clone.tears = table.clone(v19.tears)
				table.insert(clone.tears, {
					y = math.floor(total * data.rollSpeed) % (data.resolution - data.rollHeight),
					height = data.rollHeight,
					shift = data.rollShift
				})

				if not v25 and v14 <= total then
					clone.blur = math.round((1 - math.abs((total - v14) / (v15 - v14) * 2 - 1)) * #data.blurDivisors)
				end

				render(clone) -- inferred equivalent call
				local v26 = v17

				if not v25 then
					local v27 = math.sin(total * data.breatheSpeed) * data.breatheDepth + 1

					if v12 and total >= v10 - data.surgeChargeTime then
						local v28 = 1 - (v10 - total) / data.surgeChargeTime
						v27 += (data.surgeGlow - 1) * v28 * v28
					end

					v26 = v27 + (data.surgeGlow - 1) * math.exp((v13 - total) * data.surgeFadeRate)
				end

				total3 += (v26 - total3) * math.min(1, (total - v18) * data.glowSmoothing)
				v18 = total

				for k, v27 in v7 do
					k.EmissiveStrength = v27.strength * total3
				end
			end)

			return function()
				heartbeatConnection:Disconnect()

				for k, v25 in v7 do
					k:Destroy()

					local parent = v25.parent

					if parent and parent:IsDescendantOf(game) then
						v25.source.Parent = parent
					else
						v25.source:Destroy()
					end
				end

				destroyImages() -- inferred equivalent call
			end
		end

		destroyImages() -- inferred equivalent call
		return nil
	end
}