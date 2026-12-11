local v = {
	ImageLabel = { "BackgroundTransparency", "ImageTransparency" },
	TextLabel = { "BackgroundTransparency", "TextTransparency" },
	TextButton = { "BackgroundTransparency", "TextTransparency" },
	ImageButton = { "BackgroundTransparency", "ImageTransparency" },
	Frame = { "BackgroundTransparency" },
	TextBox = { "BackgroundTransparency", "TextTransparency" },
	ScrollingFrame = { "BackgroundTransparency" },
	ViewportFrame = { "BackgroundTransparency", "ImageTransparency" },
	UIStroke = { "Transparency" }
}

local function getBaseValue(instance, p) -- 1 equivalent call inferred from this helper
	local v2 = "Base" .. p
	local baseValue = instance:GetAttribute(v2)

	if baseValue == nil then
		baseValue = instance[p]

		if baseValue ~= 1 then
			instance:SetAttribute(v2, baseValue)
		end
	end

	return baseValue
end

return function(instance, p, callback)
	local v2 = v[instance.ClassName]

	if not v2 then
		return
	end

	for _, v3 in ipairs(v2) do
		local baseValue = getBaseValue(instance, v3) -- inferred equivalent call

		if baseValue == 1 then
			continue
		end

		local v4 = p and 1 or baseValue
		local v5 = p and baseValue or 1

		if v4 ~= v5 then
			callback(v3, v4, v5)
		end
	end
end