local frozen = table.freeze({
	MeshPart = "Mesh",
	FileMesh = "Mesh",
	SpecialMesh = "Mesh",
	CharacterMesh = "Mesh",
	WrapLayer = "Mesh",
	WrapTarget = "Mesh",
	Decal = "Image",
	Texture = "Image",
	ImageLabel = "Image",
	ImageButton = "Image",
	ParticleEmitter = "Image",
	Beam = "Image",
	Trail = "Image",
	Shirt = "Image",
	Pants = "Image",
	ShirtGraphic = "Image",
	Sky = "Image",
	Sound = "Sound",
	Animation = "Animation",
	VideoFrame = "Video"
})

local function preloadKey(instance)
	if instance:IsA("MeshPart") and instance.MeshId ~= "" then
		return `MeshPart:{instance.MeshId}:{instance.TextureID}`
	end

	if instance:IsA("Decal") and instance.Texture ~= "" then
		return `{instance.ClassName}:{instance.Texture}`
	end

	return nil
end

return table.freeze({
	Collect = function(items)
		local instances = {}
		local v = {
			Mesh = 0,
			Image = 0,
			Sound = 0,
			Animation = 0,
			Video = 0,
			UnsupportedPbr = 0
		}
		local set = {}

		local function inspect(instance)
			local v2 = frozen[instance.ClassName]

			if v2 then
				v[v2] += 1
				local v3 = preloadKey(instance)

				if v3 == nil or not set[v3] then
					if v3 then
						set[v3] = true
					end

					table.insert(instances, instance)
				end
			elseif instance:IsA("SurfaceAppearance") or instance:IsA("MaterialVariant") then
				v.UnsupportedPbr += 1
			end
		end

		for _, folder in items do
			inspect(folder)

			for _, descendant in folder:GetDescendants() do
				inspect(descendant)
			end
		end

		return instances, v
	end
})