local Paths = require(script.Parent.MoonliteV3.Paths)

local object = setmetatable({}, { __mode = "k" })

local function sceneRoot(instance)
	while instance.Parent and instance.Parent ~= workspace do
		if instance.Parent.Name == "CutScenes" and instance.Parent.Parent == workspace then
			return instance
		end

		instance = instance.Parent
	end

	return nil
end

local function collectRoots(targets)
	local roots = {}

	for _, item in targets do
		local instance = item.Instance

		if not (typeof(instance) == "Instance" and instance:IsDescendantOf(workspace)) then
			continue
		end

		local v = sceneRoot(instance)

		if not v and (instance:IsA("Model") or instance:IsA("BasePart")) then
			v = instance
		end

		if not v then
			continue
		end

		local v2 = false

		for i = #roots, 1, -1 do
			local root = roots[i]

			if v == root or v:IsDescendantOf(root) then
				v2 = true
				break
			elseif root:IsDescendantOf(v) then
				table.remove(roots, i)
			end
		end

		if not v2 then
			table.insert(roots, v)
		end
	end

	return roots
end

local CutsceneGizmoInspection = {
	IsSupported = function(data): boolean
		return type(data.Inspect) == "function"
			and type(data.GetCameraSnapshot) == "function"
			and type(data.GetPoseSnapshot) == "function"
	end,
	GetRoots = function(object2)
		return collectRoots(object2:Inspect().Targets)
	end,
	GetDiagnostics = function(object2)
		local inspect = object2:Inspect()
		local instancesById = {}
		local tracksById = {}

		for _, target in inspect.Targets do
			instancesById[target.Id] = target.Instance
		end

		for _, track in inspect.Tracks do
			tracksById[track.Id] = track
		end

		local clones = {}

		for _, diagnostic in inspect.Diagnostics do
			local clone = table.clone(diagnostic)
			local v = tracksById[diagnostic.TrackId]
			clone.Instance = diagnostic.Instance or v and v.Target or instancesById[diagnostic.TargetId]
			clone.Property = diagnostic.Property or v and v.Property
			clone.Kind = diagnostic.Kind or diagnostic.Code
			table.insert(clones, clone)
		end

		return clones
	end
}

local function matches(data, data2, p: number): boolean
	if
		not data
		or data.Limit ~= p
		or data.Frames ~= data2.Frames
		or data.TargetCount ~= #data2.Targets
		or data.TrackCount ~= #data2.Tracks
	then
		return false
	end

	for k, target in data2.Targets do
		if data.Targets[k] ~= (target.Instance or false) then
			return false
		end
	end

	for k, track in data2.Tracks do
		if data.Tracks[k] ~= (track.Target or false) then
			return false
		end
	end

	return true
end

local function samplesFor(object2, data, limit: number)
	local v = object[object2]

	if matches(v, data, limit) then
		return v.Samples
	end

	local v2

	if type(object2.SampleFrame) == "function" then
		v2 = object2
	else
		v2 = object2.Player
	end

	local object3 = setmetatable({}, { __mode = "v" })
	local object4 = setmetatable({}, { __mode = "v" })
	local result = {}

	for k, target in data.Targets do
		object3[k] = target.Instance or false
	end

	for k, track in data.Tracks do
		object4[k] = track.Target or false
	end

	local v3 = math.min(limit, (math.max(math.floor(data.Frames) + 1, 1)))

	for i = 1, v3 do
		local frame = v3 == 1 and 0 or math.floor(data.Frames * (i - 1) / (v3 - 1))
		local values = {}

		for _, v4 in v2:SampleFrame(frame) do
			local property = v4.Track.Property

			if not (property == "CFrame" or property == "C0" or property == "C1" or property == "Transform" or property == "AttachToPart" or property == "LookAtPart") then
				continue
			end

			local id = v4.Track.Id
			local v5

			if typeof(v4.Value) == "Instance" then
				v5 = {
					WeakInstance = setmetatable({ v4.Value }, { __mode = "v" })
				}
			else
				v5 = v4.Value
			end

			values[id] = v5
		end

		table.insert(result, { Frame = frame, Values = values })
	end

	object[object2] = {
		Limit = limit,
		Frames = data.Frames,
		Targets = object3,
		Tracks = object4,
		TargetCount = #data.Targets,
		TrackCount = #data.Tracks,
		Samples = result
	}

	return result
end

local function resolveReference(value, inspect, items)
	if type(value) == "table" and value.WeakInstance then
		return value.WeakInstance[1]
	end

	if typeof(value) == "Instance" then
		return value
	end

	if type(value) ~= "table" or value.Kind ~= "Reference" then
		return nil
	end

	for _, target in inspect.Targets do
		local instance = target.Instance

		if typeof(instance) ~= "Instance" then
			continue
		end

		local path = target.Path
		local v = value.Scope ~= "Scene" and 1 or Paths.SceneSuffix(path) or 1
		local v2 = (value.Path[1] == "Asset" or value.Path[1] == "game") and 2 or 1
		local v3 = #path - v + 1

		if v3 <= 0 or #value.Path - v2 + 1 < v3 then
			continue
		end

		local flag = true

		for i = 0, v3 - 1 do
			if path[v + i] ~= value.Path[v2 + i] then
				flag = false
				break
			end
		end

		if flag then
			return Paths.Walk(instance, value.Path, value.Classes, v2 + v3)
		end
	end

	if value.Scope ~= "Scene" then
		return Paths.Reference(value, {})
	end

	for _, item in items do
		local reference = Paths.Reference(value, { ObjectRoot = item })

		if reference then
			return reference
		end
	end

	return nil
end

local function projected(p, p2)
	if not p.LockedInPlace or typeof(p2) ~= "CFrame" or typeof(p.Default) ~= "CFrame" then
		return p2
	end

	local default = p.Default
	local objectSpace = default:ToObjectSpace(p2)
	return default * CFrame.new(0, objectSpace.Y, 0) * (objectSpace - objectSpace.Position)
end

function CutsceneGizmoInspection.Read(object2, value: number?)
	local inspect = object2:Inspect()
	local stats = object2:GetStats()
	local roots = collectRoots(inspect.Targets)
	local cameraSnapshot = object2:GetCameraSnapshot()
	local cameraPaths = {}

	if stats.State == "Destroyed" or #cameraSnapshot == 0 then
		object[object2] = nil
		return { Roots = roots, CameraPaths = cameraPaths }
	end

	local v = math.min(#cameraSnapshot, 4)

	local v2 = math.floor((math.clamp(value or 161, 2, 161)))
	local v3 = samplesFor(object2, inspect, math.max(math.floor(v2 / v), 2))
	local v4

	if type(object2.SampleFrame) == "function" then
		v4 = object2
	else
		v4 = object2.Player
	end

	local v5 = {}

	for _, v6 in v4:SampleFrame(stats.SourceFrame) do
		v5[v6.Track.Id] = v6.Value
	end

	local v6 = {}

	for _, track in inspect.Tracks do
		if typeof(track.Target) ~= "Instance" then
			continue
		end

		v6[track.Target] = v6[track.Target] or {}
		v6[track.Target][track.Property] = track
	end

	local worldTransform = inspect.WorldTransform
	local v7 = {}

	for _, v8 in object2:GetPoseSnapshot() do
		local joint = v8.Joint
		local part = v8.Part
		local parent

		if joint.Part1 == part then
			parent = joint.Part0
		else
			parent = joint.Part1
		end

		v7[part] = {
			Parent = parent,
			Joint = joint,
			C0 = joint.C0,
			C1 = v8.C1,
			Transform = v8.Transform
		}
	end

	local v8 = {}

	for _, target in inspect.Targets do
		local instance = target.Instance

		if typeof(instance) ~= "Instance" then
			continue
		end

		local v9

		if instance:IsA("BasePart") then
			v9 = instance
		elseif instance:IsA("Model") then
			v9 = instance.PrimaryPart
		end

		local cframe = v6[instance] and v6[instance].CFrame

		if not (v9 and cframe and typeof(v5[cframe.Id]) == "CFrame") then
			continue
		end

		local offset

		if instance:IsA("Model") and (inspect.Profile ~= "Moon34000" or target.ItemType ~= "Rig") then
			offset = instance:GetPivot():ToObjectSpace(v9.CFrame)
		end

		v8[v9] = { Track = cframe, Offset = offset }
	end

	local function property(p, p2: string, p3, p4) -- 5 equivalent calls inferred from this helper
		local v9 = v6[p] and v6[p][p2]

		if v9 then
			return p3[v9.Id]
		end

		return p4
	end

	local function partPose(reference, values)
		local identity = CFrame.identity
		local v9 = reference
		local set = {}

		for _ = 1, 64 do
			local v10 = v7[v9]

			if not (v10 and v10.Parent) then
				break
			end

			if set[v9] then
				return reference.CFrame
			end

			set[v9] = true
			local joint = v10.Joint
			local cframe = property(joint, "C0", values, v10.C0) * property(joint, "Transform", values, v10.Transform) * property(joint, "C1", values, v10.C1):Inverse() -- inferred equivalent call

			if joint.Part1 == v10.Parent then
				cframe = cframe:Inverse()
			end

			identity = cframe * identity
			v9 = v10.Parent
		end

		local v10 = v8[v9]

		if not v10 then
			return v9.CFrame * identity
		end

		local v11 = worldTransform * projected(v10.Track, values[v10.Track.Id])

		if v10.Offset then
			v11 *= v10.Offset
		end

		return v11 * identity
	end

	for i = 1, v do
		local v9 = cameraSnapshot[i]
		local cframe = v6[v9.Target] and v6[v9.Target].CFrame
		local v10 = { Target = v9.Target, Samples = {}, Current = 0 }
		local current

		if v9.Enabled then
			current = v9.Output or v9.Expected or v9.Authored
		else
			current = v9.Expected or v9.Authored
		end

		v10.Current = current

		for _, v11 in v3 do
			local values = v11.Values
			local v12

			if cframe and typeof(values[cframe.Id]) == "CFrame" then
				v12 = worldTransform * projected(cframe, values[cframe.Id])
			else
				v12 = v9.Authored
			end

			local reference = resolveReference(
				property(v9.Target, "AttachToPart", values, v9.AttachedPart), -- inferred equivalent call
				inspect,
				roots
			)

			local reference2 = resolveReference(
				property(v9.Target, "LookAtPart", values, v9.LookAtPart), -- inferred equivalent call
				inspect,
				roots
			)

			if reference and reference:IsA("BasePart") then
				v12 = partPose(reference, values)
			end

			if typeof(v12) ~= "CFrame" then
				continue
			end

			if reference2 and reference2:IsA("BasePart") then
				local position = partPose(reference2, values).Position

				if (position - v12.Position).Magnitude > 0.00001 then
					v12 = CFrame.lookAt(v12.Position, position)
				end
			end

			table.insert(v10.Samples, { Frame = v11.Frame, Value = v12 })
		end

		table.insert(cameraPaths, v10)
	end

	return { Roots = roots, CameraPaths = cameraPaths }
end

return CutsceneGizmoInspection