local CutsceneDemoTimeline = {}

local function isFinite(value: number): boolean -- 6 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and value > -1e999 and value < 1e999
end

local function getFrameRate(value: number) -- 5 equivalent calls inferred from this helper
	if isFinite(value) and value > 0 then -- inferred equivalent call
		return value
	end

	return 60
end

function CutsceneDemoTimeline.ClampTime(value: number, value2: number, p: number)
	if isFinite(value) and isFinite(value2) and not (value2 <= 0) then -- inferred equivalent call
		return (math.clamp(value, 0, (math.max(0, value2 - 1 / getFrameRate(p))))) -- inferred equivalent call
	end

	return 0
end

function CutsceneDemoTimeline.StepTime(p: number, value: number, p2: number, p3: number)
	local frameRate = getFrameRate(p3) -- inferred equivalent call
	local clampTime = CutsceneDemoTimeline.ClampTime(p, p2, frameRate)
	local v = not isFinite(value) and 0 or math.sign(value) -- inferred equivalent call
	local v2 = math.round(clampTime * frameRate) + v
	return CutsceneDemoTimeline.ClampTime(v2 / frameRate, p2, frameRate)
end

function CutsceneDemoTimeline:ReadInspection()
	if not self then
		return nil
	end

	if type(self.Inspect) == "function" then
		return self:Inspect()
	end

	local targets = {}
	local values = {}
	local tracks = {}
	local cues = {}

	for instance, v in self._targets or {} do
		local formatted = `legacy:{#targets + 1}`
		values[instance] = formatted
		table.insert(targets, { Id = formatted, Instance = instance, ItemType = instance.ClassName })

		for k, v2 in v.Props do
			local keys = {}

			for _, v3 in v2.Sequence do
				table.insert(keys, { Frame = v3.Time, Value = v3.Value, Ease = v3.Ease })
			end

			table.insert(tracks, {
				Id = `{formatted}:{k}`,
				TargetId = formatted,
				Target = instance,
				Kind = instance:IsA("Motor6D") and "Motor" or instance:IsA("Bone") and "Bone" or "Property",
				Property = k,
				Default = v2.Default,
				HasDefault = true,
				Keys = keys
			})
		end
	end

	for k, v in self._markers or {} do
		for k2, v2 in v do
			for k3 in v2.StartMarkers do
				table.insert(cues, {
					TargetId = values[k],
					Target = k,
					Frame = k2,
					Kind = "MarkerStart",
					Name = k3
				})
			end
		end
	end

	for k, v in self._animationEvents or {} do
		for _, v2 in v do
			table.insert(cues, {
				TargetId = values[v2.Target],
				Target = v2.Target,
				Frame = k,
				Kind = "AnimationEvent",
				Name = v2.Name,
				Parameter = v2.Parameter
			})
		end
	end

	local v = {
		FrameRate = self.FrameRate,
		Frames = self.Frames,
		Duration = 0,
		Tracks = 0,
		Cues = 0,
		Targets = 0,
		Media = 0,
		Diagnostics = 0
	}
	local duration

	if type(self.GetTimeLength) == "function" then
		duration = self:GetTimeLength()
	end

	v.Duration = duration
	v.Tracks = tracks
	v.Cues = cues
	v.Targets = targets
	v.Media = {}
	local diagnostics

	if type(self.GetDiagnostics) == "function" then
		diagnostics = self:GetDiagnostics()
	else
		diagnostics = self._diagnostics or {}
	end

	v.Diagnostics = diagnostics
	return v
end

function CutsceneDemoTimeline.InspectPlayer(p)
	local v = {}
	local result = { tracks = 0, keyframes = 0, issues = 0 }

	if not p then
		return v, result
	end

	local inspection = CutsceneDemoTimeline.ReadInspection(p)
	local frameRate = getFrameRate(inspection.FrameRate or 60) -- inferred equivalent call
	local set = {}
	local function addMarker(frame: number, name: string)
		if not isFinite(frame) or frame < 0 or name == "" then -- inferred equivalent call
			return
		end

		local formatted = `{frame}:{name}`

		if set[formatted] then
			return
		end

		set[formatted] = true
		table.insert(v, {
			id = formatted,
			label = name,
			time = frame / frameRate
		})
	end

	for _, v2 in inspection.Cues or {} do
		if v2.Kind == "MarkerStart" or v2.Kind == "AnimationEvent" then
			addMarker(v2.Frame, v2.Name)
		end
	end

	table.sort(v, function(a, b): boolean
		if a.time == b.time then
			return a.label < b.label
		end

		return a.time < b.time
	end)

	while #v > 80 do
		table.remove(v)
	end

	for _, v2 in inspection.Tracks or {} do
		result.tracks += 1
		result.keyframes += #v2.Keys
	end

	if type(inspection.StreamKeyCount) == "number" then
		result.keyframes = inspection.StreamKeyCount
	end

	for _, v2 in inspection.Diagnostics or {} do
		if v2.Kind ~= "Action" and v2.Severity ~= "Info" then
			result.issues += 1
		end
	end

	return v, result
end

function CutsceneDemoTimeline.GetLanes(p)
	if not p then
		return {}
	end

	local v = {
		{ "camera", "Camera" },
		{ "rig", "Rig transforms" },
		{ "effects", "Effects" },
		{ "sound", "Audio" },
		{ "scene", "Scene properties" }
	}

	local v2 = {}
	local v3 = {}

	for _, v4 in v do
		v2[v4[1]] = {
			id = v4[1],
			label = v4[2],
			tracks = 0,
			keys = 0,
			times = {}
		}
		v3[v4[1]] = {}
	end

	local inspection = CutsceneDemoTimeline.ReadInspection(p)

	if inspection.StreamTimeline then
		local result = {}
		local frameRate = getFrameRate(inspection.FrameRate or 60) -- inferred equivalent call

		for _, v4 in inspection.StreamTimeline do
			local times = {}

			for _, frame in v4.Frames do
				table.insert(times, frame / frameRate)
			end

			table.insert(result, {
				id = v4.Id,
				label = v4.Label,
				tracks = v4.Tracks,
				keys = v4.Keys,
				times = times
			})
		end

		return result
	else
		local v4 = {}

		for _, v5 in inspection.Targets or {} do
			v4[v5.Id] = v5
		end

		for _, v5 in inspection.Tracks or {} do
			local v6 = v4[v5.TargetId]
			local target = v5.Target or v6 and v6.Instance
			local v7

			if target then
				v7 = target.ClassName
			else
				v7 = v6 and v6.ItemType
			end

			local v8

			if v7 == "Camera" then
				v8 = "camera"
			elseif v5.Kind == "Motor" or v5.Kind == "Bone" then
				v8 = "rig"
			elseif v7 == "ParticleEmitter" or v7 == "Beam" or v7 == "Trail" then
				v8 = "effects"
			else
				v8 = if v7 == "Sound" then "sound" else "scene"
			end

			local v9 = v2[v8]
			v9.tracks += 1
			v9.keys += #v5.Keys

			for _, key in v5.Keys do
				if isFinite(key.Frame) and key.Frame >= 0 then -- inferred equivalent call
					v3[v8][key.Frame] = true
				end
			end
		end

		local result = {}
		local frameRate = getFrameRate(inspection.FrameRate or 60) -- inferred equivalent call

		for _, v5 in v do
			local v6 = v2[v5[1]]

			if v6.tracks == 0 then
				continue
			end

			local v7 = {}

			for k in v3[v6.id] do
				table.insert(v7, k)
			end

			table.sort(v7)

			local v8 = math.min(#v7, 96)

			for i = 1, v8 do
				local v9 = v8 == 1 and 1 or math.round((i - 1) * (#v7 - 1) / (v8 - 1)) + 1
				table.insert(v6.times, v7[v9] / frameRate)
			end

			table.insert(result, v6)
		end

		return result
	end
end

return CutsceneDemoTimeline