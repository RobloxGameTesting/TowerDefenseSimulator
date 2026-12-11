local Conditions = require(script.Parent.Conditions)
require(script.Parent.Types)

local Document = {}
Document.SchemaVersion = 3
local v = {
	SchemaVersion = true,
	Name = true,
	Profile = true,
	FrameRate = true,
	Frames = true,
	Looped = true,
	LoopRegionStart = true,
	LoopRegionEnd = true,
	Targets = true,
	Tracks = true,
	Cues = true,
	Media = true,
	Metadata = true
}

local v2 = {
	CFrame = true,
	Vector2 = true,
	Vector3 = true,
	Color3 = true,
	UDim = true,
	UDim2 = true,
	Rect = true,
	NumberRange = true,
	NumberSequence = true,
	ColorSequence = true,
	EnumItem = true,
	Ray = true
}

local function finite(value): boolean -- 22 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and math.abs(value) < 1e999
end

local function sortedKeys(items)
	local result = {}

	for k in items do
		table.insert(result, k)
	end

	table.sort(result, function(a, b): boolean
		if type(a) ~= type(b) then
			return type(a) < type(b)
		end

		if type(a) == "number" then
			return a < b
		end

		return tostring(a) < tostring(b)
	end)

	return result
end

local function clone(items, p)
	if type(items) ~= "table" then
		return items
	end

	if p[items] then
		return p[items]
	end

	local result = {}
	p[items] = result

	for k, item in items do
		result[clone(k, p)] = clone(item, p)
	end

	return result
end

function Document.Clone(p)
	return (clone(p, {}))
end

local function issue(list, code: string, message: string, path: string, value) -- 29 equivalent calls inferred from this helper
	table.insert(list, {
		Severity = value or "Error",
		Code = code,
		Message = message,
		Path = path
	})
end

local function denseArray(list): boolean
	if type(list) ~= "table" or getmetatable(list) ~= nil then
		return false
	end

	local count = #list

	for k in list do
		if type(k) ~= "number" or k % 1 ~= 0 or k < 1 or count < k then
			return false
		end
	end

	for i = 1, count do
		if list[i] == nil then
			return false
		end
	end

	return true
end

local function validPath(list): boolean
	if not denseArray(list) or #list == 0 then
		return false
	end

	for _, item in list do
		if type(item) ~= "string" or item == "" then
			return false
		end
	end

	return true
end

local function validClasses(classes, path): boolean
	if not denseArray(classes) or #classes ~= 0 and (type(path) ~= "table" or #classes ~= #path) then
		return false
	end

	for _, item in classes do
		if type(item) ~= "string" or item == "" then
			return false
		end
	end

	return true
end

local function validTypedValue(cframe): boolean
	local typeName = typeof(cframe)
	local v3 = {}

	if typeName == "CFrame" then
		v3 = { cframe:GetComponents() }
	elseif typeName == "Vector2" then
		v3 = { cframe.X, cframe.Y }
	elseif typeName == "Vector3" then
		v3 = { cframe.X, cframe.Y, cframe.Z }
	elseif typeName == "Color3" then
		v3 = { cframe.R, cframe.G, cframe.B }
	elseif typeName == "UDim" then
		v3 = { cframe.Scale, cframe.Offset }
	elseif typeName == "UDim2" then
		v3 = { cframe.X.Scale, cframe.X.Offset, cframe.Y.Scale, cframe.Y.Offset }
	elseif typeName == "Rect" then
		v3 = { cframe.Min.X, cframe.Min.Y, cframe.Max.X, cframe.Max.Y }
	elseif typeName == "NumberRange" then
		v3 = { cframe.Min, cframe.Max }
	elseif typeName == "Ray" then
		v3 = {
			cframe.Origin.X,
			cframe.Origin.Y,
			cframe.Origin.Z,
			cframe.Direction.X,
			cframe.Direction.Y,
			cframe.Direction.Z
		}
	elseif typeName == "NumberSequence" then
		for _, keypoint in cframe.Keypoints do
			table.insert(v3, keypoint.Time)
			table.insert(v3, keypoint.Value)
			table.insert(v3, keypoint.Envelope)
		end
	elseif typeName == "ColorSequence" then
		for _, keypoint in cframe.Keypoints do
			table.insert(v3, keypoint.Time)
			table.insert(v3, keypoint.Value.R)
			table.insert(v3, keypoint.Value.G)
			table.insert(v3, keypoint.Value.B)
		end
	end

	for _, v4 in v3 do
		if not finite(v4) then -- inferred equivalent call
			return false
		end
	end

	return v2[typeName] == true
end

function Document.ValidateData(p, value: string?)
	local v3 = {}
	local v4 = {}
	local function visit(value2, path: string, p2: number)
		if p2 > 128 then
			issue(v3, "DataNestingLimit", "Save data must be no deeper than 128 levels.", path) -- inferred equivalent call
			return
		end

		local typeName = typeof(value2)

		if value2 == nil or typeName == "boolean" or typeName == "string" then
			return
		end

		if typeName == "number" then
			if not finite(value2) then -- inferred equivalent call
				issue(v3, "NonFiniteValue", "Use finite numeric values.", path) -- inferred equivalent call
			end
		elseif v2[typeName] then
			if not validTypedValue(value2) then
				table.insert(v3, {
					Severity = "Error",
					Code = "NonFiniteValue",
					Message = "The " .. typeName .. " contains a non-finite component.",
					Path = path
				})
			end
		else
			if typeName ~= "table" then
				table.insert(v3, {
					Severity = "Error",
					Code = "UnsupportedDataValue",
					Message = "Cannot save " .. typeName .. "; use a stable Reference for an Instance.",
					Path = path
				})

				return
			end

			if v4[value2] then
				issue(v3, "CyclicData", "Save data must be acyclic and no deeper than 128 levels.", path) -- inferred equivalent call
				return
			end

			if getmetatable(value2) ~= nil then
				issue(v3, "DataMetatable", "Save data must use plain tables without metatables.", path) -- inferred equivalent call
				return
			end

			v4[value2] = true

			for _, v5 in sortedKeys(value2) do
				if type(v5) == "number" or type(v5) == "string" then
					if type(v5) == "number" and not finite(v5) then -- inferred equivalent call
						issue(v3, "UnsupportedDataKey", "Data map keys must be strings or finite numbers.", path) -- inferred equivalent call
						continue
					end

					visit(value2[v5], path .. "[" .. tostring(v5) .. "]", p2 + 1)
				else
					issue(v3, "UnsupportedDataKey", "Data map keys must be strings or finite numbers.", path) -- inferred equivalent call
				end
			end

			v4[value2] = nil
		end
	end
	visit(p, value or "Document", 1)
	return v3
end

local function validValue(data)
	local typeName = typeof(data)

	if data == nil or typeName == "boolean" or typeName == "string" then
		return true
	end

	if typeName == "number" then
		return finite(data) -- inferred equivalent call
	end

	if v2[typeName] then
		return validTypedValue(data)
	end

	if typeName == "table" and data.Kind == "Reference" then
		return validPath(data.Path)
			and (data.Classes == nil or validClasses(data.Classes, data.Path))
			and (data.Scope == "Scene" or data.Scope == "Game")
	end

	return false
end

function Document.Validate(data)
	local result = Document.ValidateData(data)

	if type(data) ~= "table" then
		issue(result, "InvalidDocument", "Expected a Moonlite v3 document table.", "Document") -- inferred equivalent call
		return false, result
	end

	for _, v3 in sortedKeys(data) do
		if v[v3] ~= true then
			table.insert(result, {
				Severity = "Error",
				Code = "UnknownDocumentField",
				Message = "Put extension data under Metadata instead of the unsupported document field '" .. tostring(v3) .. "'.",
				Path = tostring(v3)
			})
		end
	end

	if data.SchemaVersion ~= Document.SchemaVersion then
		issue(result, "UnsupportedSchemaVersion", "Expected SchemaVersion 3.", "SchemaVersion") -- inferred equivalent call
	end

	if type(data.Name) ~= "string" then
		issue(result, "InvalidName", "Document.Name must be a string.", "Name") -- inferred equivalent call
	end

	if data.Profile ~= "Moon34000" and data.Profile ~= "Moonlite2" then
		issue(result, "UnsupportedProfile", "Choose the Moon34000 or Moonlite2 playback profile.", "Profile") -- inferred equivalent call
	end

	if not finite(data.FrameRate) or data.FrameRate <= 0 then -- inferred equivalent call
		issue(result, "InvalidFrameRate", "FrameRate must be a positive finite number.", "FrameRate") -- inferred equivalent call
	end

	if not finite(data.Frames) or data.Frames < 0 then -- inferred equivalent call
		issue(result, "InvalidDuration", "Frames must be a nonnegative finite number.", "Frames") -- inferred equivalent call
	end

	if type(data.Looped) ~= "boolean" then
		issue(result, "InvalidLooped", "Looped must be a boolean.", "Looped") -- inferred equivalent call
	end

	if data.LoopRegionStart ~= nil or data.LoopRegionEnd ~= nil then
		if finite(data.LoopRegionStart) then -- inferred equivalent call
			if finite(data.LoopRegionEnd) then -- inferred equivalent call
				if
					not finite(data.Frames) -- inferred equivalent call
					or data.LoopRegionStart < 0
					or data.LoopRegionEnd < data.LoopRegionStart
					or data.LoopRegionEnd > data.Frames
				then
					issue( -- inferred equivalent call
						result,
						"InvalidLoopRegion",
						"Provide both loop-region bounds with 0 <= LoopRegionStart <= LoopRegionEnd <= Frames.",
						"LoopRegionStart"
					)
				end
			else
				issue( -- inferred equivalent call
					result,
					"InvalidLoopRegion",
					"Provide both loop-region bounds with 0 <= LoopRegionStart <= LoopRegionEnd <= Frames.",
					"LoopRegionStart"
				)
			end
		else
			issue( -- inferred equivalent call
				result,
				"InvalidLoopRegion",
				"Provide both loop-region bounds with 0 <= LoopRegionStart <= LoopRegionEnd <= Frames.",
				"LoopRegionStart"
			)
		end
	end

	if type(data.Metadata) ~= "table" then
		issue(result, "InvalidMetadata", "Metadata must be a data table.", "Metadata") -- inferred equivalent call
	end

	local v3 = true

	for _, path in { "Targets", "Tracks", "Cues", "Media" } do
		if denseArray(data[path]) then
			continue
		end

		table.insert(result, {
			Severity = "Error",
			Code = "InvalidArray",
			Message = path .. " must be a dense array.",
			Path = path
		})
		v3 = false
	end

	if not v3 then
		return false, result
	end

	local function uniqueId(p, p2, p3: string): boolean
		if type(p) ~= "table" or type(p.Id) ~= "string" or p.Id == "" then
			table.insert(result, {
				Severity = "Error",
				Code = "InvalidId",
				Message = "Records require a nonempty string Id.",
				Path = p3 .. ".Id"
			})
			return false
		end

		if p2[p.Id] then
			table.insert(result, {
				Severity = "Error",
				Code = "DuplicateId",
				Message = "Duplicate Id '" .. p.Id .. "'.",
				Path = p3 .. ".Id"
			})
			return false
		end

		p2[p.Id] = p
		return true
	end

	local v4 = {}
	local v5 = {}
	local v6 = {}
	local v7 = {}

	for k, target in data.Targets do
		local v8 = "Targets[" .. k .. "]"

		if not uniqueId(target, v4, v8) then
			continue
		end

		if not validPath(target.Path) then
			table.insert(result, {
				Severity = "Error",
				Code = "InvalidTargetPath",
				Message = "Target paths require nonempty string segments.",
				Path = v8 .. ".Path"
			})
		end

		if not validClasses(target.Classes, target.Path) then
			table.insert(result, {
				Severity = "Error",
				Code = "InvalidTargetClasses",
				Message = "Classes must be empty or match every target path segment.",
				Path = v8 .. ".Classes"
			})
		end

		if type(target.ItemType) ~= "string" or target.ItemType == "" then
			table.insert(result, {
				Severity = "Error",
				Code = "InvalidItemType",
				Message = "Targets require a nonempty ItemType.",
				Path = v8 .. ".ItemType"
			})
		end
	end

	for k, track in data.Tracks do
		local v8 = "Tracks[" .. k .. "]"

		if not uniqueId(track, v5, v8) then
			continue
		end

		if not v4[track.TargetId] then
			table.insert(result, {
				Severity = "Error",
				Code = "UnknownTarget",
				Message = "Track target '" .. tostring(track.TargetId) .. "' does not exist.",
				Path = v8 .. ".TargetId"
			})
		end

		if track.Kind ~= "Property" and track.Kind ~= "Motor" and track.Kind ~= "Bone" and track.Kind ~= "Action" then
			table.insert(result, {
				Severity = "Error",
				Code = "InvalidTrackKind",
				Message = "Track kind must be Property, Motor, Bone, or Action.",
				Path = v8 .. ".Kind"
			})
		end

		if type(track.Property) ~= "string" or track.Property == "" then
			table.insert(result, {
				Severity = "Error",
				Code = "InvalidProperty",
				Message = "Tracks require a nonempty Property.",
				Path = v8 .. ".Property"
			})
		end

		if track.JointPath ~= nil and type(track.JointPath) ~= "string" then
			table.insert(result, {
				Severity = "Error",
				Code = "InvalidJointPath",
				Message = "JointPath must be a string.",
				Path = v8 .. ".JointPath"
			})
		end

		if track.LockedInPlace ~= nil and type(track.LockedInPlace) ~= "boolean" then
			table.insert(result, {
				Severity = "Error",
				Code = "InvalidTrackBoolean",
				Message = "LockedInPlace must be a boolean.",
				Path = v8 .. ".LockedInPlace"
			})
		end

		if type(track.HasDefault) ~= "boolean" or not validValue(track.Default) then
			table.insert(result, {
				Severity = "Error",
				Code = "InvalidDefault",
				Message = "HasDefault must be boolean and Default must be a supported value.",
				Path = v8 .. ".Default"
			})
		end

		if denseArray(track.Keys) then
			local v9 = -1e999

			for k2, key in track.Keys do
				local v10 = v8 .. ".Keys[" .. k2 .. "]"

				if type(key) == "table" and finite(key.Frame) then -- inferred equivalent call
					if key.Frame <= v9 then
						table.insert(result, {
							Severity = "Error",
							Code = "UnsortedKeys",
							Message = "Key frames must be strictly increasing; use SetKey to replace a frame.",
							Path = v10 .. ".Frame"
						})
					end

					v9 = key.Frame

					if track.Kind == "Action" then
						if key.Frame < 0 then
							table.insert(result, {
								Severity = "Error",
								Code = "InvalidActionKeyFrame",
								Message = "Action key frames must be within the document; only property, motor, and bone curves may retain context keys.",
								Path = v10 .. ".Frame"
							})
						elseif not finite(data.Frames) or key.Frame > data.Frames then -- inferred equivalent call
							table.insert(result, {
								Severity = "Error",
								Code = "InvalidActionKeyFrame",
								Message = "Action key frames must be within the document; only property, motor, and bone curves may retain context keys.",
								Path = v10 .. ".Frame"
							})
						end
					end

					if not validValue(key.Value) then
						table.insert(result, {
							Severity = "Error",
							Code = "InvalidKeyValue",
							Message = "Use a supported value or stable Reference.",
							Path = v10 .. ".Value"
						})
					end

					if key.Ease == nil then
						continue
					end

					if type(key.Ease) == "table" and type(key.Ease.Type) == "string" and key.Ease.Type ~= "" then
						if key.Ease.Params ~= nil and type(key.Ease.Params) ~= "table" then
							table.insert(result, {
								Severity = "Error",
								Code = "InvalidEaseParams",
								Message = "Easing Params must be a data table.",
								Path = v10 .. ".Ease.Params"
							})
						end
					else
						table.insert(result, {
							Severity = "Error",
							Code = "InvalidEase",
							Message = "Easing requires a nonempty Type.",
							Path = v10 .. ".Ease"
						})
					end

					continue
				end

				table.insert(result, {
					Severity = "Error",
					Code = "InvalidKeyFrame",
					Message = "Keys require a finite frame number.",
					Path = v10 .. ".Frame"
				})
			end
		else
			table.insert(result, {
				Severity = "Error",
				Code = "InvalidKeys",
				Message = "Track.Keys must be a dense key array.",
				Path = v8 .. ".Keys"
			})
		end
	end

	local function validFrame(value) -- 3 equivalent calls inferred from this helper
		local v8 = finite(value) -- inferred equivalent call

		if v8 then
			if value >= 0 then
				return finite(data.Frames) and value <= data.Frames -- inferred equivalent call
			end

			return false
		end

		return v8
	end

	for k, cue in data.Cues do
		local v8 = "Cues[" .. k .. "]"

		if not uniqueId(cue, v6, v8) then
			continue
		end

		if not v4[cue.TargetId] then
			table.insert(result, {
				Severity = "Error",
				Code = "UnknownTarget",
				Message = "Cue target does not exist.",
				Path = v8 .. ".TargetId"
			})
		end

		if cue.TrackId ~= nil and not v5[cue.TrackId] then
			table.insert(result, {
				Severity = "Error",
				Code = "UnknownTrack",
				Message = "Cue TrackId does not exist.",
				Path = v8 .. ".TrackId"
			})
		end

		if validFrame(cue.Frame) then -- inferred equivalent call
			if not finite(cue.Order) then -- inferred equivalent call
				table.insert(result, {
					Severity = "Error",
					Code = "InvalidCueFrame",
					Message = "Cue frame must be within the document and Order must be finite.",
					Path = v8 .. ".Frame"
				})
			end
		else
			table.insert(result, {
				Severity = "Error",
				Code = "InvalidCueFrame",
				Message = "Cue frame must be within the document and Order must be finite.",
				Path = v8 .. ".Frame"
			})
		end

		if
			cue.Kind ~= "MarkerStart"
			and cue.Kind ~= "MarkerEnd"
			and cue.Kind ~= "AnimationEvent"
			and cue.Kind ~= "Action"
		then
			table.insert(result, {
				Severity = "Error",
				Code = "InvalidCueKind",
				Message = "Unsupported cue kind.",
				Path = v8 .. ".Kind"
			})
		end

		if type(cue.Name) ~= "string" or not validValue(cue.Value) then
			issue(result, "InvalidCueValue", "Cue Name must be a string and Value must be supported data.", v8) -- inferred equivalent call
		end

		if cue.Parameter ~= nil and type(cue.Parameter) ~= "string" then
			table.insert(result, {
				Severity = "Error",
				Code = "InvalidCueParameter",
				Message = "Cue Parameter must be a string.",
				Path = v8 .. ".Parameter"
			})
		end

		if cue.Data ~= nil and type(cue.Data) ~= "table" then
			table.insert(result, {
				Severity = "Error",
				Code = "InvalidCueData",
				Message = "Cue Data must be a data table.",
				Path = v8 .. ".Data"
			})
		end

		local _, v9 = Conditions.Validate(cue.When, v8 .. ".When")

		for _, v10 in v9 do
			table.insert(result, v10)
		end
	end

	for k, v8 in data.Media do
		local v9 = "Media[" .. k .. "]"

		if not uniqueId(v8, v7, v9) then
			continue
		end

		if v8.TargetId ~= nil and not v4[v8.TargetId] then
			table.insert(result, {
				Severity = "Error",
				Code = "UnknownTarget",
				Message = "Media target does not exist.",
				Path = v9 .. ".TargetId"
			})
		end

		if v8.Kind ~= "Video" and v8.Kind ~= "Sound" then
			table.insert(result, {
				Severity = "Error",
				Code = "InvalidMediaKind",
				Message = "Media kind must be Video or Sound.",
				Path = v9 .. ".Kind"
			})
		end

		if type(v8.AssetId) ~= "string" or v8.AssetId == "" then
			table.insert(result, {
				Severity = "Error",
				Code = "InvalidMediaAsset",
				Message = "Media requires a nonempty AssetId string.",
				Path = v9 .. ".AssetId"
			})
		end

		if validFrame(v8.StartFrame) then -- inferred equivalent call
			if not validFrame(v8.EndFrame) or v8.EndFrame < v8.StartFrame then -- inferred equivalent call
				issue(result, "InvalidMediaRange", "Media ranges must be ordered and within the document.", v9) -- inferred equivalent call
			end
		else
			issue(result, "InvalidMediaRange", "Media ranges must be ordered and within the document.", v9) -- inferred equivalent call
		end

		for _, v10 in { "Offset", "Volume" } do
			if not (v8[v10] ~= nil and (not finite(v8[v10]) or v8[v10] < 0)) then -- inferred equivalent call
				continue
			end

			table.insert(result, {
				Severity = "Error",
				Code = "InvalidMediaNumber",
				Message = v10 .. " must be a nonnegative finite number.",
				Path = v9 .. "." .. v10
			})
		end

		for _, v10 in { "Looped", "Fullscreen", "MuteSoundtrack" } do
			if v8[v10] ~= nil and type(v8[v10]) ~= "boolean" then
				table.insert(result, {
					Severity = "Error",
					Code = "InvalidMediaBoolean",
					Message = v10 .. " must be a boolean.",
					Path = v9 .. "." .. v10
				})
			end
		end

		if v8.Fit ~= nil and v8.Fit ~= "Contain" and v8.Fit ~= "Cover" and v8.Fit ~= "Stretch" then
			table.insert(result, {
				Severity = "Error",
				Code = "InvalidMediaFit",
				Message = "Fit must be Contain, Cover, or Stretch.",
				Path = v9 .. ".Fit"
			})
		end

		local _, v10 = Conditions.Validate(v8.When, v9 .. ".When")

		for _, v11 in v10 do
			table.insert(result, v11)
		end
	end

	return #result == 0, result
end

function Document.GetPlaybackCues(data)
	local tracksById = {}
	local v3 = {}
	local v4 = {}
	local set = {}
	local order = 0
	local result = {}
	local result2 = {}

	for _, track in data.Tracks do
		if track.Kind ~= "Action" then
			continue
		end

		tracksById[track.Id] = track
		v3[track.Id] = {}
		v4[track.Id] = {}
	end

	for k, cue in data.Cues do
		set[cue.Id] = true
		order = math.max(order, cue.Order)
		local v5 = cue.TrackId and tracksById[cue.TrackId]

		if cue.Kind == "Action" and v5 then
			table.insert(v4[v5.Id], cue)
			local cuesByFrame = v3[v5.Id]

			if cuesByFrame[cue.Frame] then
				table.insert(result2, {
					Severity = "Error",
					Code = "AmbiguousActionCue",
					Message = "Multiple cues own the action key at frame " .. tostring(cue.Frame) .. " on track '" .. v5.Id .. "'. Make additional independent cues loose by removing TrackId.",
					Path = "Cues[" .. k .. "]"
				})
			else
				cuesByFrame[cue.Frame] = cue
			end
		else
			table.insert(result, (clone(cue, {})))
		end
	end

	local function newId(p: string, p2: number)
		local v5 = p .. "/key:" .. string.format("%.17g", p2)
		local id = v5
		local v6 = 2

		while set[id] do
			id = v5 .. "#" .. v6
			v6 += 1
		end

		set[id] = true
		return id
	end

	for _, track in data.Tracks do
		if track.Kind ~= "Action" then
			continue
		end

		local v5 = v3[track.Id]
		local frameSet = {}

		for _, key in track.Keys do
			if finite(key.Frame) and not (key.Frame < 0 or key.Frame > data.Frames) then -- inferred equivalent call
				frameSet[key.Frame] = true
				local v6 = v5[key.Frame]
				local v7

				if v6 then
					v7 = clone(v6, {})
				else
					order += 1
					local id = track.Id
					local frame = key.Frame
					local v8 = id .. "/key:" .. string.format("%.17g", frame)
					local id2 = v8
					local v9 = 2
					v7 = { Id = 0, Order = 0 }

					while set[id2] do
						id2 = v8 .. "#" .. v9
						v9 += 1
					end

					set[id2] = true

					v7.Id = id2
					v7.Order = order
				end

				local id = track.Id
				v7.Kind = "Action"
				v7.TrackId = id
				local targetId = track.TargetId
				local property = track.Property
				v7.TargetId = targetId
				v7.Name = property
				local frame = key.Frame
				local v8 = clone(key.Value, {})
				v7.Frame = frame
				v7.Value = v8
				table.insert(result, v7)
			else
				table.insert(result2, {
					Severity = "Error",
					Code = "InvalidActionKeyFrame",
					Message = "Action key frames must be within the document.",
					Path = "Tracks." .. track.Id
				})
			end
		end

		for _, v6 in v4[track.Id] do
			if not frameSet[v6.Frame] then
				table.insert(result2, {
					Severity = "Info",
					Code = "RemovedActionCue",
					Message = "Removed cue '" .. v6.Id .. "' because its action key no longer exists.",
					Path = "Cues"
				})
			end
		end
	end

	return result, result2
end

local function finish(p, list)
	local v3, v4 = Document.Validate(p)

	for _, v5 in v4 do
		table.insert(list, v5)
	end

	if not v3 then
		return nil, list
	end

	local playbackCues, v5 = Document.GetPlaybackCues(p)
	p.Cues = playbackCues
	local v6 = true

	for _, v7 in v5 do
		table.insert(list, v7)

		if v7.Severity == "Error" then
			v6 = false
		end
	end

	if not v6 then
		p = nil
	end

	return p, list
end

local function start(p) -- 8 equivalent calls inferred from this helper
	local v3, v4 = Document.Validate(p)
	local v5

	if v3 then
		v5 = Document.Clone(p)
	end

	return v5, v4
end

local function findTrack(p, p2: string)
	for k, track in p.Tracks do
		if track.Id == p2 then
			return track, k
		end
	end

	return nil, nil
end

function Document.SetKey(p, p2: string, p3)
	local v3, v4 = start(p) -- inferred equivalent call

	if not v3 then
		return nil, v4
	end

	local v5 = nil

	for _, track in v3.Tracks do
		if track.Id == p2 then
			v5 = track
			break
		end
	end

	if not v5 then
		table.insert(v4, {
			Severity = "Error",
			Code = "UnknownTrack",
			Message = "No track named '" .. p2 .. "'.",
			Path = "Tracks"
		})
		return nil, v4
	end

	if type(p3) == "table" and finite(p3.Frame) then -- inferred equivalent call
		for k, key in v5.Keys do
			if key.Frame == p3.Frame then
				v5.Keys[k] = clone(p3, {})
				return finish(v3, v4)
			end
		end

		table.insert(v5.Keys, (clone(p3, {})))
		table.sort(v5.Keys, function(a, b): boolean
			return a.Frame < b.Frame
		end)

		return finish(v3, v4)
	end

	issue(v4, "InvalidKeyFrame", "SetKey requires a key with a finite Frame.", "Key.Frame") -- inferred equivalent call
	return nil, v4
end

function Document.RemoveKey(p, p2: string, p3: number)
	local v3, v4 = start(p) -- inferred equivalent call

	if not v3 then
		return nil, v4
	end

	local v5 = nil

	for _, track in v3.Tracks do
		if track.Id == p2 then
			v5 = track
			break
		end
	end

	if v5 then
		for k, key in v5.Keys do
			if key.Frame == p3 then
				table.remove(v5.Keys, k)
				return finish(v3, v4)
			end
		end
	end

	table.insert(v4, {
		Severity = "Error",
		Code = v5 and "UnknownKey" or "UnknownTrack",
		Message = "No key at frame " .. tostring(p3) .. " on track '" .. p2 .. "'.",
		Path = "Tracks"
	})

	return nil, v4
end

function Document.AddTrack(p, p2)
	local v3, v4 = start(p) -- inferred equivalent call

	if not v3 then
		return nil, v4
	end

	if type(p2) == "table" then
		table.insert(v3.Tracks, (clone(p2, {})))
		return finish(v3, v4)
	end

	issue(v4, "InvalidTrack", "AddTrack requires a track record.", "Track") -- inferred equivalent call
	return nil, v4
end

function Document.RemoveTrack(p, p2: string)
	local v3, v4 = start(p) -- inferred equivalent call

	if not v3 then
		return nil, v4
	end

	local v5 = nil

	for k, track in v3.Tracks do
		if track.Id == p2 then
			v5 = k
			break
		end
	end

	if not v5 then
		table.insert(v4, {
			Severity = "Error",
			Code = "UnknownTrack",
			Message = "No track named '" .. p2 .. "'.",
			Path = "Tracks"
		})
		return nil, v4
	end

	table.remove(v3.Tracks, v5)
	local cues = {}

	for _, cue in v3.Cues do
		if cue.TrackId == p2 then
			table.insert(v4, {
				Severity = "Info",
				Code = "RemovedTrackCue",
				Message = "Removed cue '" .. cue.Id .. "' owned by the removed track.",
				Path = "Cues"
			})
		else
			table.insert(cues, cue)
		end
	end

	v3.Cues = cues
	return finish(v3, v4)
end

function Document.Trim(p, value: number, value2: number)
	local v3, v4 = start(p) -- inferred equivalent call

	if not v3 then
		return nil, v4
	end

	if finite(value) and finite(value2) and not (value < 0 or value2 < value or v3.Frames < value2) then -- inferred equivalent call
		for _, track in v3.Tracks do
			local keys = track.Keys

			if track.Kind ~= "Action" and track.HasDefault and (#keys == 0 or keys[1].Frame > 0) then
				table.insert(keys, 1, { Frame = 0, Value = track.Default })
			end

			local keys2 = {}
			local v5 = nil
			local v6 = nil

			for _, key in keys do
				if key.Frame < value then
					v5 = key
				elseif value2 < key.Frame then
					v6 = key
					break
				else
					table.insert(keys2, key)
				end
			end

			if v5 and track.Kind ~= "Action" then
				table.insert(keys2, 1, v5)
			end

			if v6 and track.Kind ~= "Action" then
				table.insert(keys2, v6)
			end

			for _, v7 in keys2 do
				v7.Frame -= value
			end

			track.Keys = keys2
		end

		local cues = {}

		for _, cue in v3.Cues do
			if value <= cue.Frame and cue.Frame <= value2 then
				cue.Frame -= value
				table.insert(cues, cue)
			else
				table.insert(v4, {
					Severity = "Info",
					Code = "TrimmedCue",
					Message = "Removed out-of-range cue '" .. cue.Id .. "'.",
					Path = "Cues"
				})
			end
		end

		v3.Cues = cues
		local media = {}

		for _, v5 in v3.Media do
			if value <= v5.EndFrame and v5.StartFrame <= value2 then
				local v6 = math.max(0, value - v5.StartFrame)
				v5.Offset = (v5.Offset or 0) + v6 / v3.FrameRate
				v5.StartFrame = math.max(value, v5.StartFrame) - value
				v5.EndFrame = math.min(value2, v5.EndFrame) - value
				table.insert(media, v5)
			else
				table.insert(v4, {
					Severity = "Info",
					Code = "TrimmedMedia",
					Message = "Removed out-of-range media '" .. v5.Id .. "'.",
					Path = "Media"
				})
			end
		end

		v3.Media = media
		v3.Frames = value2 - value

		if v3.LoopRegionStart ~= nil and v3.LoopRegionEnd ~= nil then
			local loopRegionStart = v3.LoopRegionStart
			local loopRegionEnd = v3.LoopRegionEnd
			v3.LoopRegionStart = math.clamp(loopRegionStart - value, 0, v3.Frames)
			v3.LoopRegionEnd = math.clamp(loopRegionEnd - value, 0, v3.Frames)

			if loopRegionStart < value or value2 < loopRegionEnd then
				table.insert(v4, {
					Severity = "Info",
					Code = "TrimmedLoopRegion",
					Message = "The playback region was clipped to the trimmed timeline.",
					Path = "LoopRegionStart"
				})
			end
		end

		return finish(v3, v4)
	end

	issue(v4, "InvalidTrimRange", "Trim requires 0 <= firstFrame <= lastFrame <= Frames.", "Trim") -- inferred equivalent call
	return nil, v4
end

function Document.Retime(p, frameRate: number, p2: number?)
	local v3, v4 = start(p) -- inferred equivalent call

	if not v3 then
		return nil, v4
	end

	local v5 = p2 == nil and 1 or p2

	if finite(frameRate) and not (frameRate <= 0) and finite(v5) and not (v5 <= 0) then -- inferred equivalent call
		if v5 ~= 1 and #v3.Media > 0 then
			issue( -- inferred equivalent call
				v4,
				"MediaRateUnsupported",
				"Media source-rate changes require a media PlaybackSpeed field; retime video/audio content separately or keep playbackRate=1.",
				"Retime"
			)
			return nil, v4
		end

		local v6 = frameRate / v3.FrameRate / v5

		for _, track in v3.Tracks do
			for _, key in track.Keys do
				key.Frame *= v6
			end
		end

		for _, cue in v3.Cues do
			cue.Frame *= v6
		end

		for _, v7 in v3.Media do
			v7.StartFrame *= v6
			v7.EndFrame *= v6
		end

		v3.Frames *= v6

		if v3.LoopRegionStart ~= nil and v3.LoopRegionEnd ~= nil then
			v3.LoopRegionStart *= v6
			v3.LoopRegionEnd *= v6
		end

		v3.FrameRate = frameRate
		return finish(v3, v4)
	end

	issue(v4, "InvalidRetimeRate", "Frame rate and playback rate must be positive finite numbers.", "Retime") -- inferred equivalent call
	return nil, v4
end

local function pathKey(items)
	local v3 = {}

	for _, item in items do
		table.insert(v3, #item .. ":" .. item)
	end

	return table.concat(v3)
end

local function nextId(id: string, idSet) -- 4 equivalent calls inferred from this helper
	local id2 = id
	local v3 = 2

	while idSet[id2] do
		id2 = id .. "#" .. v3
		v3 += 1
	end

	idSet[id2] = true
	return id2
end

function Document.Merge(data, p, p2: number?)
	local v3, v4 = start(data) -- inferred equivalent call
	local v5, v6 = Document.Validate(p)

	for _, v7 in v6 do
		table.insert(v4, v7)
	end

	if not (v3 and v5) then
		return nil, v4
	end

	if p2 == nil then
		p2 = data.Frames
	end

	if not finite(p2) or p2 < 0 then -- inferred equivalent call
		issue(v4, "InvalidMergeOffset", "Merge offset must be a nonnegative finite frame number.", "Merge") -- inferred equivalent call
		return nil, v4
	end

	if data.Profile ~= p.Profile then
		issue( -- inferred equivalent call
			v4,
			"MixedProfiles",
			"Merge requires matching playback profiles; convert and validate the source profile first.",
			"Merge"
		)
		return nil, v4
	end

	local retime, v7 = Document.Retime(p, data.FrameRate)

	for _, v8 in v7 do
		table.insert(v4, v8)
	end

	if not retime then
		return nil, v4
	end

	if
		retime.LoopRegionStart ~= nil
		and retime.LoopRegionEnd ~= nil
		and (retime.LoopRegionStart + p2 ~= v3.LoopRegionStart or retime.LoopRegionEnd + p2 ~= v3.LoopRegionEnd)
	then
		issue( -- inferred equivalent call
			v4,
			"MergeLoopRegionConflict",
			"One timeline cannot keep two playback regions. Choose the merged region explicitly before merging.",
			"LoopRegionStart"
		)
		return nil, v4
	end

	local idSet = {}
	local targets = {}
	local idsById = {}
	local idSet2 = {}
	local idsById2 = {}
	local idSet3 = {}
	local idSet4 = {}

	for _, target in v3.Targets do
		idSet[target.Id] = true
		targets[pathKey(target.Path)] = target
	end

	for _, target in retime.Targets do
		local v8 = targets[pathKey(target.Path)]

		if v8 then
			if pathKey(v8.Classes) == pathKey(target.Classes) and v8.ItemType == target.ItemType then
				idsById[target.Id] = v8.Id
			else
				table.insert(v4, {
					Severity = "Error",
					Code = "TargetTypeConflict",
					Message = "Matching target paths have different classes or item types.",
					Path = "Targets." .. target.Id
				})

				return nil, v4
			end
		else
			local id = target.Id
			target.Id = nextId(id, idSet) -- inferred equivalent call
			idsById[id] = target.Id
			targets[pathKey(target.Path)] = target
			table.insert(v3.Targets, target)
		end
	end

	local function bindingKey(track) -- 3 equivalent calls inferred from this helper
		return pathKey({
			track.TargetId,
			track.Kind,
			track.Property,
			track.JointPath or ""
		})
	end

	local set = {}

	for _, track in v3.Tracks do
		idSet2[track.Id] = true
		set[bindingKey(track)] = true -- inferred equivalent call
	end

	for _, track in retime.Tracks do
		track.TargetId = idsById[track.TargetId]

		if set[bindingKey(track)] then -- inferred equivalent call
			table.insert(v4, {
				Severity = "Error",
				Code = "MergeBindingConflict",
				Message = "Both documents animate the same binding. Remap the incoming target or merge its keys explicitly with SetKey.",
				Path = "Tracks." .. track.Id
			})

			return nil, v4
		end

		set[bindingKey(track)] = true -- inferred equivalent call
		local id = track.Id
		track.Id = nextId(id, idSet2) -- inferred equivalent call
		idsById2[id] = track.Id

		if p2 > 0 and track.Kind ~= "Action" then
			if #track.Keys > 0 and track.Keys[1].Frame < 0 then
				table.insert(v4, {
					Severity = "Error",
					Code = "MergeContextKeyConflict",
					Message = "A trimmed curve with negative context keys needs an active track range before merging at a later offset. Remap its target and bake the boundary first.",
					Path = "Tracks." .. id
				})

				return nil, v4
			end

			if track.HasDefault then
				if #track.Keys == 0 or track.Keys[1].Frame > 0 then
					table.insert(track.Keys, 1, { Frame = 0, Value = track.Default })
				end
			else
				table.insert(v4, {
					Severity = "Error",
					Code = "MergeMissingDefault",
					Message = "Incoming tracks need an authored default to preserve the period before their start offset.",
					Path = "Tracks." .. id
				})

				return nil, v4
			end
		end

		for _, key in track.Keys do
			key.Frame += p2
		end

		if p2 > 0 and track.Kind ~= "Action" then
			table.insert(track.Keys, 1, {
				Frame = 0,
				Value = track.Default,
				Ease = { Type = "Constant" }
			})
		end

		table.insert(v3.Tracks, track)
	end

	for _, cue in v3.Cues do
		idSet3[cue.Id] = true
	end

	for _, cue in retime.Cues do
		cue.Id = nextId(cue.Id, idSet3) -- inferred equivalent call
		cue.TargetId = idsById[cue.TargetId]
		local trackId

		if cue.TrackId then
			trackId = idsById2[cue.TrackId]
		end

		cue.TrackId = trackId
		cue.Frame += p2
		table.insert(v3.Cues, cue)
	end

	for _, v8 in v3.Media do
		idSet4[v8.Id] = true
	end

	for _, v8 in retime.Media do
		v8.Id = nextId(v8.Id, idSet4) -- inferred equivalent call
		local targetId

		if v8.TargetId then
			targetId = idsById[v8.TargetId]
		end

		v8.TargetId = targetId
		v8.StartFrame += p2
		v8.EndFrame += p2
		table.insert(v3.Media, v8)
	end

	local v8 = {}

	for _, v9 in sortedKeys(retime.Metadata) do
		if v3.Metadata[v9] == nil then
			v3.Metadata[v9] = retime.Metadata[v9]
		else
			v8[v9] = retime.Metadata[v9]
		end
	end

	if next(v8) ~= nil then
		local v9 = "MergedMetadata"
		local v10 = 2

		while v3.Metadata[v9] ~= nil do
			v9 = "MergedMetadata" .. v10
			v10 += 1
		end

		v3.Metadata[v9] = v8
		table.insert(v4, {
			Severity = "Info",
			Code = "MergedMetadataConflict",
			Message = "Incoming metadata with existing keys was retained under Metadata." .. v9 .. ".",
			Path = "Metadata"
		})
	end

	v3.Frames = math.max(v3.Frames, p2 + retime.Frames)
	return finish(v3, v4)
end

function Document.RemapTargets(p, p2)
	local v3, v4 = start(p) -- inferred equivalent call

	if not v3 then
		return nil, v4
	end

	if type(p2) ~= "table" then
		issue(v4, "InvalidRemap", "Provide a map from target Id to Target or path array.", "RemapTargets") -- inferred equivalent call
		return nil, v4
	end

	local targetsById = {}

	for _, target in v3.Targets do
		targetsById[target.Id] = target
	end

	local ids = {}
	local v5 = {}

	for _, v6 in sortedKeys(p2) do
		local v7 = targetsById[v6]
		local v8 = p2[v6]

		if not v7 then
			table.insert(v4, {
				Severity = "Error",
				Code = "UnknownTarget",
				Message = "No target named '" .. tostring(v6) .. "'.",
				Path = "RemapTargets"
			})

			return nil, v4
		end

		local v9

		if validPath(v8) then
			v9 = clone(v7, {})
			v9.Path = clone(v8, {})
			v9.Classes = {}
		elseif type(v8) == "table" and type(v8.Id) == "string" and validPath(v8.Path) then
			v9 = clone(v8, {})
		else
			table.insert(v4, {
				Severity = "Error",
				Code = "InvalidRemapPath",
				Message = "Replacement must be a complete Target or nonempty path array.",
				Path = "RemapTargets." .. tostring(v6)
			})

			return nil, v4
		end

		ids[v6] = v9.Id
		table.insert(v5, { oldPath = v7.Path, newPath = v9.Path, classes = v9.Classes })

		for k, target in v3.Targets do
			if target == v7 then
				v3.Targets[k] = v9
				break
			end
		end
	end

	table.sort(v5, function(a, b): boolean
		if #a.oldPath == #b.oldPath then
			return pathKey(a.oldPath) < pathKey(b.oldPath)
		end

		return #a.oldPath > #b.oldPath
	end)

	for _, track in v3.Tracks do
		track.TargetId = ids[track.TargetId] or track.TargetId
	end

	for _, cue in v3.Cues do
		cue.TargetId = ids[cue.TargetId] or cue.TargetId
	end

	for _, v6 in v3.Media do
		if v6.TargetId then
			v6.TargetId = ids[v6.TargetId] or v6.TargetId
		end
	end

	local set = {}
	local function remap(p3)
		if type(p3) ~= "table" or set[p3] then
			return
		end

		set[p3] = true

		if p3.Kind == "Reference" and validPath(p3.Path) then
			for _, v6 in v5 do
				local v7 = #p3.Path >= #v6.oldPath

				for k, v8 in v6.oldPath do
					if p3.Path[k] ~= v8 then
						v7 = false
						break
					end
				end

				if v7 then
					local path = clone(v6.newPath, {})
					local classes

					if p3.Classes and #v6.classes > 0 then
						classes = clone(v6.classes, {})
					end

					for i = #v6.oldPath + 1, #p3.Path do
						table.insert(path, p3.Path[i])

						if classes and p3.Classes then
							table.insert(classes, p3.Classes[i])
						end
					end

					p3.Path = path
					p3.Classes = classes
					return
				end
			end
		else
			for _, v6 in p3 do
				remap(v6)
			end
		end
	end
	remap(v3)
	return finish(v3, v4)
end

return Document