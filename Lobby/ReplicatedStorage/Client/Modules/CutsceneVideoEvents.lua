local CutsceneVideoEvents = {}

local function assetId(value)
	if type(value) == "number" then
		if value > 0 and value % 1 == 0 then
			return `rbxassetid://{value}`
		end

		return nil
	else
		if type(value) ~= "string" then
			return nil
		end

		local match = value:match("^%s*(.-)%s*$")
		local v = match:match("^rbxassetid://(%d+)$") or match:match("^(%d+)$")

		if v and v:match("[1-9]") then
			return `rbxassetid://{v}`
		end

		return nil
	end
end

function CutsceneVideoEvents.Compile(p, p2: number, p3)
	local clone = table.clone(p)

	local v = {}
	local v2 = {}
	local result = {}
	local result2 = {}

	for k, v3 in clone do
		v[v3] = k
	end

	table.sort(clone, function(a, b): boolean
		if a.Frame == b.Frame then
			return v[a] < v[b]
		end

		return a.Frame < b.Frame
	end)

	for _, v3 in clone do
		local name = v3.Name

		if name:sub(-10) ~= "VideoFrame" then
			continue
		end

		local v4 = (v3.Parameter or ""):match("^%s*(.-)%s*$")
		local v5 = v2[name]

		if v5 then
			v5.EndFrame = v3.Frame
			v2[name] = nil
		end

		if v4:lower() == "stop" then
			continue
		end

		if v4 == "" or v4:lower() == "start" then
			v4 = p3 and p3[name]
		end

		local v6 = if type(v4) == "table" then v4.AssetId else v4
		local assetId2 = assetId(v6)

		if assetId2 then
			local v7 = {
				Id = `{name}:{#result + 1}`,
				Kind = "Video",
				AssetId = assetId2,
				StartFrame = v3.Frame,
				EndFrame = p2 + 1,
				Fullscreen = true,
				OverlayText = 0
			}
			local overlayText

			if type(v4) == "table" then
				overlayText = v4.OverlayText
			end

			v7.OverlayText = overlayText

			v2[name] = v7
			table.insert(result, v7)
		else
			table.insert(result2, `VideoFrame event {name} at frame {v3.Frame} has no valid video asset ID`)
		end
	end

	for i = #result, 1, -1 do
		local v3 = result[i]

		if v3.EndFrame <= v3.StartFrame then
			table.remove(result, i)
		end
	end

	return result, result2
end

function CutsceneVideoEvents.AssetIds(data, items)
	local v = {}

	if data then
		for _, cue in data.Cues do
			if cue.Kind == "AnimationEvent" then
				table.insert(v, cue)
			end
		end
	elseif items then
		for k in items do
			table.insert(v, { Frame = 0, Name = k, Parameter = "Start" })
		end
	end

	local compile = CutsceneVideoEvents.Compile(v, not data and 1 or data.Frames, items)
	local v2 = {}
	local set = {}
	local function add(assetId2) -- 2 equivalent calls inferred from this helper
		local v3 = assetId(assetId2)

		if v3 and not set[v3] then
			set[v3] = true
			table.insert(v2, v3)
		end
	end

	for _, v3 in compile do
		add(v3.AssetId) -- inferred equivalent call
	end

	if data then
		for _, v3 in data.Media do
			if v3.Kind == "Video" then
				add(v3.AssetId) -- inferred equivalent call
			end
		end
	end

	return v2
end

return CutsceneVideoEvents