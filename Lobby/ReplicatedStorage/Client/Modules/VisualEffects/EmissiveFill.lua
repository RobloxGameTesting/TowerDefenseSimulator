local AssetService = game:GetService("AssetService")

local EmissiveFill = {}
EmissiveFill.__index = EmissiveFill

function EmissiveFill.newCache()
	return { images = {}, masks = {}, destroyed = false }
end

function EmissiveFill:destroyCache()
	if self.destroyed then
		return
	end

	self.destroyed = true

	for _, mask in self.masks do
		mask.output:Destroy()
	end

	for _, image in self.images do
		image:Destroy()
	end

	self.masks = {}
	self.images = {}
end

local function loadImage(p, p2, current)
	if p.destroyed or not current() then
		return nil
	end

	local v

	if p2.SourceType == Enum.ContentSourceType.Uri then
		v = p2.Uri
	else
		v = p2
	end

	if p.images[v] then
		return p.images[v]
	end

	local editableImageAsync = AssetService:CreateEditableImageAsync(p2)

	if not editableImageAsync then
		return nil
	end

	if p.destroyed or not current() then
		editableImageAsync:Destroy()
		return nil
	end

	if p.images[v] then
		editableImageAsync:Destroy()
		return p.images[v]
	end

	p.images[v] = editableImageAsync
	return editableImageAsync
end

function EmissiveFill.setCharge(data, value: number)
	if data.destroyed then
		return
	end

	local v = math.clamp(value, 0, 1)
	local size = data.output.Size
	local row2

	if v <= 0 then
		row2 = size.Y
	else
		row2 = v >= 1 and 0
			or math.clamp(
				math.round((data.bounds.bottom + (data.bounds.top - data.bounds.bottom) * v) * size.Y),
				0,
				size.Y
			)
	end

	local row = data.mask.row

	if row2 == row then
		return
	end

	if row2 < row then
		local vector2 = Vector2.new(0, row2)
		local vector2_2 = Vector2.new(size.X, row - row2)
		data.output:WritePixelsBuffer(vector2, vector2_2, data.base:ReadPixelsBuffer(vector2, vector2_2))
	else
		data.output:DrawRectangle(
			Vector2.new(0, row),
			Vector2.new(size.X, row2 - row),
			Color3.new(0, 0, 0),
			0,
			Enum.ImageCombineType.Overwrite
		)
	end

	data.mask.row = row2
end

function EmissiveFill:destroy()
	if self.destroyed then
		return
	end

	self.destroyed = true
	local v = self.appearance.Parent == self.parent
	self.appearance:Destroy()

	if self.source.Parent == nil then
		if v and self.parent:IsDescendantOf(game) then
			self.source.EmissiveStrength = self.strength
			self.source.Parent = self.parent
		else
			self.source:Destroy()
		end
	end

	if self.ownsCache then
		EmissiveFill.destroyCache(self.cache)
	end
end

function EmissiveFill:create(bounds, callback, emissiveStrength: number?, p)
	local parent = self.Parent

	if not parent or self.EmissiveMaskContent.SourceType == Enum.ContentSourceType.None then
		return nil
	end

	if emissiveStrength == nil then
		emissiveStrength = self.EmissiveStrength
	end

	local cache = p or EmissiveFill.newCache()
	local ownsCache = p == nil
	local v = nil
	local function current() -- 4 equivalent calls inferred from this helper
		local v2 = not cache.destroyed and callback()

		if v2 then
			if self.Parent == parent then
				return (parent:IsDescendantOf(game))
			end

			return false
		end

		return v2
	end

	local function release() -- 1 equivalent call inferred from this helper
		if v then
			v:Destroy()
		end

		if ownsCache then
			EmissiveFill.destroyCache(cache)
		end
	end

	local success, result = pcall(function()
		local base = loadImage(cache, self.EmissiveMaskContent, current)

		if not current() then -- inferred equivalent call
			return nil
		end

		assert(base, "could not load the emissive mask (editable image memory exhausted)")

		local mask = cache.masks[base]

		if not mask then
			local editableImage = AssetService:CreateEditableImage({ Size = base.Size })
			assert(editableImage, "could not allocate the fill mask (editable image memory exhausted)")
			mask = { base = base, output = editableImage, row = editableImage.Size.Y }
			cache.masks[base] = mask
			editableImage:DrawRectangle(
				Vector2.zero,
				editableImage.Size,
				Color3.new(0, 0, 0),
				0,
				Enum.ImageCombineType.Overwrite
			)
		end

		local output = mask.output

		local contents = { EmissiveMask = Content.fromObject(output) }

		for _, v2 in { "ColorMap", "MetalnessMap", "NormalMap", "RoughnessMap" } do
			local v3 = self[`{v2}Content`]

			if v3.SourceType == Enum.ContentSourceType.None then
				continue
			end

			local v4 = loadImage(cache, v3, current)

			if not current() then -- inferred equivalent call
				return nil
			end

			assert(v4, `could not load {v2} (editable image memory exhausted)`)
			contents[v2] = Content.fromObject(v4)
		end

		local surfaceAppearanceAsync = AssetService:CreateSurfaceAppearanceAsync(contents)
		assert(surfaceAppearanceAsync, "could not rebuild the surface appearance")
		v = surfaceAppearanceAsync

		if not current() then -- inferred equivalent call
			return nil
		end

		surfaceAppearanceAsync.Name = self.Name
		surfaceAppearanceAsync.AlphaMode = self.AlphaMode
		surfaceAppearanceAsync.Color = self.Color
		surfaceAppearanceAsync.EmissiveStrength = emissiveStrength
		surfaceAppearanceAsync.EmissiveTint = self.EmissiveTint
		surfaceAppearanceAsync.ResampleMode = self.ResampleMode

		for k, v2 in self:GetAttributes() do
			surfaceAppearanceAsync:SetAttribute(k, v2)
		end

		surfaceAppearanceAsync.Parent = parent
		self.Parent = nil
		return (setmetatable({
			appearance = surfaceAppearanceAsync,
			source = self,
			parent = parent,
			base = base,
			output = output,
			mask = mask,
			cache = cache,
			ownsCache = ownsCache,
			strength = emissiveStrength,
			bounds = bounds,
			destroyed = false
		}, EmissiveFill))
	end)

	if success and result then
		return result
	end

	release() -- inferred equivalent call

	if not success and current() then -- inferred equivalent call
		warn(`EmissiveFill: could not prepare {parent:GetFullName()}: {result}`)
	end

	return nil
end

return EmissiveFill