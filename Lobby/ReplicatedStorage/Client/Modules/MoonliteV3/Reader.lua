local AnimationEvents = require(script.Parent.AnimationEvents)
local Container = require(script.Parent.Container)
local Rig = require(script.Parent.Rig)
require(script.Parent.Types)

local v = { "Vector2", "ColorSequence", "NumberSequence", "NumberRange" }
local v2 = {
	BoolValue = true,
	BrickColorValue = true,
	CFrameValue = true,
	Color3Value = true,
	IntValue = true,
	NumberValue = true,
	ObjectValue = true,
	RayValue = true,
	StringValue = true,
	Vector3Value = true
}

local v3 = {
	Part = true,
	MeshPart = true,
	WedgePart = true,
	CornerWedgePart = true,
	TrussPart = true,
	UnionOperation = true,
	NegateOperation = true
}

local v4 = {
	Sound = {
		PlayOnce = true,
		SetTime = true,
		Play = true,
		Resume = true,
		Pause = true,
		Stop = true
	},
	ParticleEmitter = { Emit = true, Clear = true },
	BasePart = { ApplyMesh = true, ApplyTexture = true },
	Humanoid = {
		AddAccessory = true,
		ChangeState = true,
		EquipTool = true,
		Jump = true,
		MoveTo = true,
		Move = true,
		PlayAnimation = true,
		PlayEmote = true,
		RemoveAccessories = true,
		Sit = true,
		TakeDamage = true,
		UnequipTools = true
	}
}

local function finite(value): boolean -- 17 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and math.abs(value) < 1e999
end

local function convertStoredValue(value, value2, p: string?)
	if value2 == nil then
		if p == "Vector2" then
			assert(typeof(value) == "Vector3" or typeof(value) == "Vector2", "Stored Vector2 must be a vector")

			local v5 = finite(value.X) and finite(value.Y) -- inferred equivalent call
			assert(v5, "Stored Vector2 components must be finite")
			return Vector2.new(value.X, value.Y)
		elseif p == "ColorSequence" then
			assert(typeof(value) == "Color3", "Stored ColorSequence must be a Color3")

			local v5 = finite(value.R) -- inferred equivalent call

			if v5 then
				v5 = finite(value.G) and finite(value.B) -- inferred equivalent call
			end

			assert(v5, "Stored ColorSequence components must be finite")

			return ColorSequence.new(value)
		elseif p == "NumberSequence" then
			assert(finite(value), "Stored NumberSequence must be a finite number") -- inferred equivalent call
			return NumberSequence.new(value)
		else
			if p ~= "NumberRange" then
				return value
			end

			assert(finite(value), "Stored NumberRange must be a finite number") -- inferred equivalent call
			return NumberRange.new(value)
		end
	else
		assert(type(value2) == "string", "Enum type must be a string")
		assert(type(value) == "string", "Stored enum member must be a string")

		local v5 = value2:gsub("^Enum%.", "")
		local v6 = Enum[v5][value]
		assert(typeof(v6) == "EnumItem", `Invalid {value2} member {tostring(value)}`)
		return v6
	end
end

local function add(list, severity, code: string, message: string, instance, trackId: string?, frame: number?) -- 4 equivalent calls inferred from this helper
	local path

	if instance then
		path = instance:GetFullName()
	end

	table.insert(list, {
		Severity = severity,
		Code = code,
		Message = message,
		Path = path,
		TrackId = trackId,
		Frame = frame
	})
end

local function readField(instance, childName: string) -- 8 equivalent calls inferred from this helper
	local valueBase = instance:FindFirstChild(childName)

	if valueBase and valueBase:IsA("ValueBase") then
		return valueBase.Value
	end

	return nil
end

local function stringArray(items)
	if type(items) ~= "table" then
		return nil
	end

	local result = {}

	for k, item in items do
		if type(k) ~= "number" or type(item) ~= "string" then
			return nil
		end

		result[k] = item
	end

	return result
end

local function relativePath(instance, p)
	local result = {}

	while instance and instance ~= p do
		table.insert(result, 1, instance.Name)
		instance = instance.Parent
	end

	return if instance == p then result else nil
end

local function resolvePath(list, p)
	local v5 = nil

	for i = 1, #list do
		local child = p

		for j = i, #list do
			if child then
				child = child:FindFirstChild(list[j])
			else
				child = nil
			end
		end

		if not child then
			continue
		end

		if v5 and v5 ~= child then
			return nil
		end

		v5 = child
	end

	if p.Name ~= list[#list] then
		return v5
	end

	return if not (v5 and v5 ~= p) then p else nil
end

local function resolveGamePath(list)
	local success, result = pcall(function()
		local Workspace = game

		for i = list[1] == "game" and 2 or 1, #list do
			local item = list[i]

			if Workspace:IsA("Workspace") and item == "CurrentCamera" then
				Workspace = Workspace.CurrentCamera
			else
				Workspace = Workspace:FindFirstChild(item)
			end

			if not Workspace then
				return nil
			end
		end

		return Workspace
	end)
	return if success then result else nil
end

local function classifyJoints(model, profile)
	local result = {}

	if not (model and model:IsA("Model") and model.PrimaryPart) then
		return result, {}
	end

	if profile == "Moon34000" then
		local joints = Rig.Index(model, "Moon34000").Joints

		for k, bone in joints do
			result[k] = bone:IsA("Bone") and "Bone" or "Motor"
		end

		return result, joints
	else
		local v5 = {}
		local function link(p, target, kind: string)
			local v6 = v5[p]

			if not v6 then
				v6 = {}
				v5[p] = v6
			end

			table.insert(v6, { Target = target, Kind = kind })
		end

		for _, descendant in model:GetDescendants() do
			if descendant:IsA("Motor6D") and descendant.Part0 and descendant.Part1 then
				link(descendant.Part0, descendant.Part1, "Motor")
				link(descendant.Part1, descendant.Part0, "Motor")
			elseif descendant:IsA("Bone") and descendant.Parent then
				link(descendant.Parent, descendant, "Bone")
			end
		end

		local set = {}
		local function walk(primaryPart, p: string)
			if set[primaryPart] then
				return
			end

			set[primaryPart] = true

			for _, v6 in v5[primaryPart] or {} do
				if set[v6.Target] then
					continue
				end

				local v7

				if p == "" then
					v7 = v6.Target.Name
				else
					v7 = `{p}.{v6.Target.Name}`
				end

				result[v7] = v6.Kind
				walk(v6.Target, v7)
			end
		end
		walk(model.PrimaryPart, "")
		return result, {}
	end
end

local function decodeJson(json: string)
	local HttpService = game:GetService("HttpService")
	return HttpService:JSONDecode(json)
end

local function discoverSave(stringValue, decodeJson2)
	local v5

	if stringValue:IsA("StringValue") then
		v5 = stringValue
	end

	if not v5 then
		local scene = stringValue:FindFirstChild("Scene")

		if scene and scene:IsA("StringValue") then
			v5 = scene
		end
	end

	if v5 then
		return v5
	end

	local stringValues = {}

	for _, stringValue2 in stringValue:GetChildren() do
		if not stringValue2:IsA("StringValue") then
			continue
		end

		if Container.IsContainer(stringValue2) then
			table.insert(stringValues, stringValue2)
		else
			local success, result = pcall(decodeJson2, stringValue2.Value)

			if
				success
				and type(result) == "table"
				and type(result.Items) == "table"
				and type(result.Information) == "table"
			then
				table.insert(stringValues, stringValue2)
			end
		end
	end

	return if #stringValues == 1 then stringValues[1] else v5
end

local function missingSave(instance, list)
	local path

	if instance then
		path = instance:GetFullName()
	end

	table.insert(list, {
		Severity = "Error",
		Code = "MissingSave",
		Message = "Select one Moon save or a package containing Scene",
		Path = path,
		TrackId = nil,
		Frame = nil
	})
end

local function readMoonHeader(instance, decodeJson2, list)
	local success, result = pcall(decodeJson2, instance.Value)

	if
		success
		and type(result) == "table"
		and type(result.Items) == "table"
		and type(result.Information) == "table"
	then
		return result
	end

	local path

	if instance then
		path = instance:GetFullName()
	end

	table.insert(list, {
		Severity = "Error",
		Code = "InvalidSave",
		Message = "Moon save must contain Information and Items",
		Path = path,
		TrackId = nil,
		Frame = nil
	})

	return nil
end

local function moonName(instance) -- 2 equivalent calls inferred from this helper
	if instance.Name == "Scene" and instance.Parent then
		return instance.Parent.Name
	end

	return instance.Name
end

local function describeMoon(instance, information, profile, list)
	if profile == "Moon34000" or profile == "Moonlite2" then
		local fps = information.FPS or 60
		local length = information.Length

		if finite(fps) and not (fps <= 0) and finite(length) and not (length < 0) then -- inferred equivalent call
			local v5 = {
				Format = "Moon",
				Scene = instance,
				Name = moonName(instance), -- inferred equivalent call
				Profile = profile,
				FrameRate = fps,
				Frames = length,
				Duration = length / fps,
				Looped = information.Looped == true,
				Revision = instance.Value
			}

			if profile ~= "Moon34000" then
				return v5
			end

			local loopRegionStart = information.LoopRegionStart
			local loopRegionEnd = information.LoopRegionEnd

			if not (loopRegionStart ~= nil or loopRegionEnd ~= nil) then
				return v5
			end

			if finite(loopRegionStart) and finite(loopRegionEnd) then -- inferred equivalent call
				v5.LoopRegionStart = math.clamp(math.floor(loopRegionStart + 0.5), 0, length)
				v5.LoopRegionEnd = math.clamp(math.floor(loopRegionEnd + 0.5), v5.LoopRegionStart, length)
				return v5
			end

			local path

			if instance then
				path = instance:GetFullName()
			end

			table.insert(list, {
				Severity = "Warning",
				Code = "InvalidLoopRegion",
				Message = "Moon loop region requires two finite frame endpoints; using the full timeline",
				Path = path,
				TrackId = nil,
				Frame = nil
			})

			return v5
		end

		local path

		if instance then
			path = instance:GetFullName()
		end

		table.insert(list, {
			Severity = "Error",
			Code = "InvalidTiming",
			Message = "Moon save has invalid FPS or Length",
			Path = path,
			TrackId = nil,
			Frame = nil
		})

		return nil
	else
		local path

		if instance then
			path = instance:GetFullName()
		end

		table.insert(list, {
			Severity = "Error",
			Code = "UnsupportedProfile",
			Message = "Unknown Moon playback profile",
			Path = path,
			TrackId = nil,
			Frame = nil
		})

		return nil
	end
end

local function preserveEncodedProfile(instance, p, profile, list) -- 2 equivalent calls inferred from this helper
	if p.Profile ~= nil and p.Profile ~= profile then
		local path

		if instance then
			path = instance:GetFullName()
		end

		table.insert(list, {
			Severity = "Warning",
			Code = "EncodedProfilePreserved",
			Message = "The encoded save's authored playback profile overrides ReaderOptions.Profile",
			Path = path,
			TrackId = nil,
			Frame = nil
		})
	end
end

local Reader = {}

function Reader.Describe(instance, options)
	local v5 = options or {}
	local v6 = {}
	local decodeJson2 = v5.DecodeJson or decodeJson
	local scene = discoverSave(instance, decodeJson2)

	if scene then
		if Container.IsContainer(scene) then
			local success, metadata = pcall(Container.GetMetadata, scene)

			if success then
				preserveEncodedProfile(scene, v5, metadata.Profile, v6) -- inferred equivalent call
				return {
					Format = "MoonliteV3",
					Scene = scene,
					Name = metadata.Name,
					Profile = metadata.Profile,
					FrameRate = metadata.FrameRate,
					Frames = metadata.Frames,
					Duration = metadata.Frames / metadata.FrameRate,
					Looped = metadata.Looped,
					LoopRegionStart = metadata.LoopRegionStart,
					LoopRegionEnd = metadata.LoopRegionEnd,
					Revision = scene.Value
				}, v6
			else
				local v7 = {
					Severity = "Error",
					Code = "InvalidContainer",
					Message = tostring(metadata),
					Path = 0,
					TrackId = nil,
					Frame = nil
				}
				local path

				if scene then
					path = scene:GetFullName()
				end

				v7.Path = path
				table.insert(v6, v7)

				return nil, v6
			end
		else
			local v7 = readMoonHeader(scene, decodeJson2, v6)

			if v7 then
				return describeMoon(scene, v7.Information, v5.Profile or "Moon34000", v6), v6
			end

			return nil, v6
		end
	else
		local path

		if instance then
			path = instance:GetFullName()
		end

		table.insert(v6, {
			Severity = "Error",
			Code = "MissingSave",
			Message = "Select one Moon save or a package containing Scene",
			Path = path,
			TrackId = nil,
			Frame = nil
		})

		return nil, v6
	end
end

local function addNamedVideoFrameEvents(p)
	local cues = {}
	local set = {}

	for _, cue in p.Cues do
		if cue.Name:sub(-10) ~= "VideoFrame" then
			continue
		end

		if cue.Kind == "AnimationEvent" then
			set[`{cue.TargetId}:{cue.Frame}:{cue.Name}`] = true
		elseif cue.Kind == "MarkerStart" or cue.Kind == "MarkerEnd" then
			table.insert(cues, cue)
		end
	end

	table.sort(cues, function(a, b): boolean
		if a.Frame == b.Frame then
			return a.Order < b.Order
		end

		return a.Frame < b.Frame
	end)

	local v5 = {}

	for _, v6 in cues do
		if set[`{v6.TargetId}:{v6.Frame}:{v6.Name}`] then
			continue
		end

		local v7 = v5[v6.Name] == true

		if not (v6.Kind ~= "MarkerEnd" or v7) then
			continue
		end

		local v8 = v6.Kind == "MarkerEnd" or v7
		v5[v6.Name] = not v8
		table.insert(p.Cues, {
			Id = v6.Id .. "/video",
			TargetId = v6.TargetId,
			Frame = v6.Frame,
			Order = v6.Order + 0.5,
			Kind = "AnimationEvent",
			Name = v6.Name,
			Parameter = v8 and "Stop" or "Start"
		})
	end
end

function Reader.Read(instance, options)
	local v5 = options or {}
	local result = {}
	local decodeJson2 = v5.DecodeJson or decodeJson
	local scene = discoverSave(instance, decodeJson2)
	local v6 = {
		SchemaVersion = 3,
		Name = instance.Name,
		Profile = v5.Profile or "Moon34000",
		FrameRate = 60,
		Frames = 0,
		Looped = false,
		Targets = {},
		Tracks = {},
		Cues = {},
		Media = {},
		Metadata = {}
	}

	if scene then
		if Container.IsContainer(scene) then
			local success, result2 = pcall(Container.Read, scene, v5)

			if success then
				preserveEncodedProfile(scene, v5, result2.Profile, result) -- inferred equivalent call
				return result2, result
			else
				local v7 = {
					Severity = "Error",
					Code = "InvalidContainer",
					Message = tostring(result2),
					Path = 0,
					TrackId = nil,
					Frame = nil
				}
				local path

				if scene then
					path = scene:GetFullName()
				end

				v7.Path = path
				table.insert(result, v7)

				return v6, result
			end
		else
			local v7 = readMoonHeader(scene, decodeJson2, result)

			if not v7 then
				return v6, result
			end

			local information = v7.Information
			v6.Name = moonName(scene) -- inferred equivalent call
			v6.Looped = information.Looped == true
			v6.Metadata = { Information = information }
			local v8 = describeMoon(scene, information, v6.Profile, result)

			if not v8 then
				return v6, result
			end

			local frameRate = v8.FrameRate
			local frames = v8.Frames
			v6.FrameRate = frameRate
			v6.Frames = frames

			local loopRegionStart = v8.LoopRegionStart
			local loopRegionEnd = v8.LoopRegionEnd
			v6.LoopRegionStart = loopRegionStart
			v6.LoopRegionEnd = loopRegionEnd

			local v9 = v5.SceneRoot

			if not v9 and scene.Parent then
				v9 = scene.Parent:FindFirstChild("Asset")
			end

			local function reference(instance2)
				if not instance2 then
					return nil
				end

				local path = v9 and relativePath(instance2, v9)

				if path then
					return { Kind = "Reference", Scope = "Scene", Path = path }
				end

				local path2 = relativePath(instance2, game)

				if path2 then
					return { Kind = "Reference", Scope = "Game", Path = path2 }
				end

				local path3

				if instance2 then
					path3 = instance2:GetFullName()
				end

				table.insert(result, {
					Severity = "Warning",
					Code = "DetachedReference",
					Message = "Object reference is outside the scene and game",
					Path = path3,
					TrackId = nil,
					Frame = nil
				})

				return nil
			end

			local v10 = {}
			local function readValue(valueBase, trackId: string?, frame: number?, instance2)
				local className = valueBase.ClassName
				local v11

				if v2[className] or valueBase:IsA("ValueBase") then
					v11 = valueBase.Value
				else
					v11 = valueBase:GetAttribute("Value")
				end

				if className == "ObjectValue" then
					local moonliteReferencePath = valueBase:GetAttribute("MoonliteReferencePath")

					if typeof(moonliteReferencePath) ~= "string" then
						return reference(v11)
					end

					local success, result2 = pcall(decodeJson2, moonliteReferencePath)
					local path

					if success then
						path = stringArray(result2)
					end

					if path and (path[1] == "Asset" or path[1] == "game") then
						local scope = path[1] == "Asset" and "Scene" or "Game"
						table.remove(path, 1)
						return { Kind = "Reference", Scope = scope, Path = path }
					end

					add(result, "Error", "InvalidReference", "Invalid MoonliteReferencePath", valueBase, trackId, frame) -- inferred equivalent call
					return nil
				else
					if typeof(v11) == "Instance" then
						return reference(v11)
					end

					if typeof(v11) == "string" and v11:sub(1, 1) == "\1" then
						return {
							Kind = "Reference",
							Scope = "Game",
							Path = string.split(v11:sub(2), ".")
						}
					end

					local moonliteCameraCFrameV1

					if className == "CFrameValue" then
						moonliteCameraCFrameV1 = valueBase:GetAttribute("MoonliteCameraCFrameV1")
					end

					if typeof(moonliteCameraCFrameV1) == "string" then
						local success, result2 = pcall(decodeJson2, moonliteCameraCFrameV1)

						if success then
							if type(result2) == "table" then
								success = #result2 == 12
							else
								success = false
							end
						end

						if success then
							for _, v12 in result2 do
								if not finite(v12) then -- inferred equivalent call
									success = false
									break
								end
							end
						end

						if success then
							v11 = CFrame.new(table.unpack(result2))
						else
							add( -- inferred equivalent call
								result,
								"Warning",
								"InvalidPrecision",
								"Invalid precise CFrame; retaining saved value",
								valueBase,
								trackId,
								frame
							)
						end
					end

					if not instance2 then
						if tonumber(valueBase.Name) then
							instance2 = valueBase.Parent
						else
							instance2 = valueBase
						end
					end

					if not instance2 then
						return v11
					end

					local v12 = v10[instance2]

					if not v12 then
						v12 = { EnumType = 0 }
						v12.EnumType = readField(instance2, "EnumType") or readField(instance2, "EnumItem") -- inferred equivalent call

						if not v12.EnumType then
							for _, childName in v do
								if instance2:FindFirstChild(childName) then
									v12.Kind = childName
									break
								end
							end
						end

						v10[instance2] = v12
					end

					if not (v12.EnumType or v12.Kind) then
						return v11
					end

					local success, result2 = pcall(convertStoredValue, v11, v12.EnumType, v12.Kind)

					if success then
						return result2
					end

					add(result, "Error", "InvalidValue", tostring(result2), valueBase, trackId, frame) -- inferred equivalent call

					return v11
				end
			end

			local function readEase(instance2, flag: boolean)
				local field = readField(instance2, flag and "Style" or "Type") -- inferred equivalent call

				if type(field) == "string" then
					local params2 = {}

					if flag then
						params2.Direction = readField(instance2, "Direction") -- inferred equivalent call
					else
						local params = instance2:FindFirstChild("Params")

						if params then
							for _, valueBase in params:GetChildren() do
								if valueBase:IsA("ValueBase") then
									params2[valueBase.Name] = valueBase.Value
								end
							end
						end
					end

					return { Type = field, Params = params2 }
				else
					local path

					if instance2 then
						path = instance2:GetFullName()
					end

					table.insert(result, {
						Severity = "Error",
						Code = "InvalidEasing",
						Message = "Ease has no Type or Style",
						Path = path,
						TrackId = nil,
						Frame = nil
					})

					return { Type = "__Invalid" }
				end
			end

			local function readKeys(instance2, trackId: string)
				local v11 = {}

				for _, child in instance2:GetChildren() do
					local name = tonumber(child.Name)

					if not name then
						continue
					end

					if finite(name) and name >= 0 and name % 1 == 0 then -- inferred equivalent call
						table.insert(v11, { Frame = name, Source = child })
					else
						local path

						if child then
							path = child:GetFullName()
						end

						table.insert(result, {
							Severity = "Error",
							Code = "InvalidFrame",
							Message = "Moon key-pack frames must be nonnegative integers",
							Path = path,
							TrackId = trackId,
							Frame = nil
						})
					end
				end

				table.sort(v11, function(a, b): boolean
					return a.Frame < b.Frame
				end)

				local keys = {}

				for _, v12 in v11 do
					local source = v12.Source
					local v13 = {}
					local v14 = {}
					local v15 = {}
					local v16, ease2

					if source:IsA("ModuleScript") then
						if v5.ReadData then
							local success, result2 = pcall(v5.ReadData, source)

							if
								success
								and type(result2) == "table"
								and type(result2.Values) == "table"
								and (result2.Eases == nil or type(result2.Eases) == "table")
								and finite(result2.Count) -- inferred equivalent call
								and not (result2.Count < 0)
								and result2.Count % 1 == 0
							then
								local v17 = result2.Values

								local v18 = rawget(v17, "EnumType")
								local v19 = nil
								local flag = true

								for _, v20 in v do
									local v21 = rawget(result2.Values, v20)

									if v21 == nil then
										continue
									end

									if type(v21) == "table" and v19 == nil and v18 == nil then
										v17 = v21
										v19 = v20
									else
										flag = false
										break
									end
								end

								if flag then
									for i = 0, result2.Count do
										local v20 = i
										local success2, result3 = pcall(function()
											local v21 = v17[v20]

											if v21 == nil then
												return nil
											end

											return (convertStoredValue(v21, v18, v19))
										end)

										if success2 then
											if result3 ~= nil then
												local v21

												if typeof(result3) == "Instance" then
													v21 = reference(result3)
												else
													v21 = typeof(result3) == "string"
														and result3:sub(1, 1) == "\1"
														and {
															Kind = "Reference",
															Scope = "Game",
															Path = string.split(result3:sub(2), ".")
														}
														or result3
												end

												v13[i] = v21
												table.insert(v14, i)
											end
										else
											add( -- inferred equivalent call
												result,
												"Error",
												"InvalidValue",
												tostring(result3),
												source,
												trackId,
												v12.Frame + i
											)
										end
									end

									v15 = result2.Eases or {}

									table.sort(v14)

									for k, v23 in v14 do
										ease2 = v15[v23]

										if v6.Profile == "Moonlite2" then
											ease2 = ease2 or v16
										end

										table.insert(keys, {
											Frame = v12.Frame + v23,
											Value = v13[v23],
											Ease = ease2
										})

										if ease2 then
											v16 = ease2
										end
									end
								else
									local path

									if source then
										path = source:GetFullName()
									end

									table.insert(result, {
										Severity = "Error",
										Code = "InvalidPackedData",
										Message = "Packed Values must contain one valid datatype dictionary",
										Path = path,
										TrackId = trackId,
										Frame = nil
									})
								end

								continue
							end

							local path

							if source then
								path = source:GetFullName()
							end

							table.insert(result, {
								Severity = "Error",
								Code = "InvalidPackedData",
								Message = "Expected Values, Eases and a nonnegative integer Count",
								Path = path,
								TrackId = trackId,
								Frame = nil
							})
						else
							local path

							if source then
								path = source:GetFullName()
							end

							table.insert(result, {
								Severity = "Error",
								Code = "PackedDataReaderRequired",
								Message = "Packed ModuleScript needs a trusted ReadData adapter",
								Path = path,
								TrackId = trackId,
								Frame = nil
							})
						end
					else
						local values = source:FindFirstChild("Values")

						if values then
							for _, child in values:GetChildren() do
								local name = tonumber(child.Name)

								if not name then
									continue
								end

								if finite(name) and not (name < 0) and name % 1 == 0 then -- inferred equivalent call
									v13[name] = readValue(child, trackId, v12.Frame + name, values)
									table.insert(v14, name)
								else
									local path

									if child then
										path = child:GetFullName()
									end

									table.insert(result, {
										Severity = "Error",
										Code = "InvalidFrame",
										Message = "Moon key offsets must be nonnegative integers",
										Path = path,
										TrackId = trackId,
										Frame = nil
									})
								end
							end

							local eases = source:FindFirstChild("Eases")
							local ease = source:FindFirstChild("Ease")

							if eases then
								for _, child in eases:GetChildren() do
									local name = tonumber(child.Name)

									if not name then
										continue
									end

									if finite(name) and not (name < 0) and name % 1 == 0 then -- inferred equivalent call
										v15[name] = readEase(child, false)
									else
										local path

										if child then
											path = child:GetFullName()
										end

										table.insert(result, {
											Severity = "Error",
											Code = "InvalidFrame",
											Message = "Moon ease offsets must be nonnegative integers",
											Path = path,
											TrackId = trackId,
											Frame = nil
										})
									end
								end
							elseif ease then
								local maxValue = 0

								for _, v17 in v14 do
									maxValue = math.max(maxValue, v17)
								end

								v15[maxValue] = readEase(ease, true)
							end

							table.sort(v14)

							for k, v23 in v14 do
								ease2 = v15[v23]

								if v6.Profile == "Moonlite2" then
									ease2 = ease2 or v16
								end

								table.insert(keys, {
									Frame = v12.Frame + v23,
									Value = v13[v23],
									Ease = ease2
								})

								if ease2 then
									v16 = ease2
								end
							end
						else
							local path

							if source then
								path = source:GetFullName()
							end

							table.insert(result, {
								Severity = "Error",
								Code = "MissingValues",
								Message = "Key pack has no Values folder",
								Path = path,
								TrackId = trackId,
								Frame = nil
							})
						end
					end
				end

				return keys
			end

			local count = 0

			for k, item in v7.Items do
				local formatted = `item:{k}`
				local path

				if type(item) == "table" then
					path = item.Path
				end

				local path2

				if type(path) == "table" then
					path2 = stringArray(path.InstanceNames)
				end

				local classes

				if type(path) == "table" then
					classes = stringArray(path.InstanceTypes)
				end

				if path2 and classes and type(path.ItemType) == "string" then
					local v11 = {
						Id = formatted,
						Path = path2,
						Classes = classes,
						ItemType = path.ItemType
					}
					table.insert(v6.Targets, v11)
					local child = scene:FindFirstChild((tostring(k)))

					if child then
						local result2

						if v9 then
							result2 = resolvePath(path2, v9)
						else
							local success
							local v12 = path2
							success, result2 = pcall(function()
								local Workspace = game

								for i = v12[1] == "game" and 2 or 1, #v12 do
									local v13 = v12[i]

									if Workspace:IsA("Workspace") and v13 == "CurrentCamera" then
										Workspace = Workspace.CurrentCamera
									else
										Workspace = Workspace:FindFirstChild(v13)
									end

									if not Workspace then
										return nil
									end
								end

								return Workspace
							end)

							if not success then
								result2 = nil
							end
						end

						local rig = child:FindFirstChild("Rig")

						if rig and path.ItemType == "Rig" then
							local v12, v13 = classifyJoints(result2, v6.Profile)
							local lockedInPlace

							if v6.Profile == "Moon34000" and child:FindFirstChild("_LockedInPlace") ~= nil then
								lockedInPlace = true
							else
								lockedInPlace = readField(rig, "_LockedInPlace") == true -- inferred equivalent call
							end

							local v14

							if v6.Profile == "Moon34000" then
								v14 = rig:FindFirstChild("_joint") == nil
							else
								v14 = false
							end

							local v15 = {}

							for _, folder in rig:GetChildren() do
								local jointPath, v16

								if v14 then
									if folder:IsA("Folder") and (not result2 or v12[folder.Name]) then
										jointPath = folder.Name
										v16 = folder
									else
										continue
									end
								else
									if folder.Name ~= "_joint" then
										continue
									end

									jointPath = readField(folder, "_hier") -- inferred equivalent call
									v16 = folder:FindFirstChild("_keyframes")
								end

								if type(jointPath) == "string" and v16 then
									local v17 = (v15[jointPath] or 0) + 1
									v15[jointPath] = v17
									local v18 = `{formatted}/joint:{jointPath}` .. (not (v17 > 1) and "" or `:{v17}`)

									if v17 > 1 then
										local v19 = {
											Severity = "Error",
											Code = "DuplicateJoint",
											Message = `Repeated joint path {jointPath}`,
											Path = 0,
											TrackId = 0,
											Frame = nil
										}
										local path3

										if folder then
											path3 = folder:GetFullName()
										end

										v19.Path = path3
										v19.TrackId = v18
										table.insert(result, v19)
									end

									local kind = v12[jointPath] or "Motor"

									if not v12[jointPath] then
										local v19 = {
											Severity = "Warning",
											Code = "UnknownJointKind",
											Message = `Cannot classify joint {jointPath}; supply its authored SceneRoot`,
											Path = 0,
											TrackId = 0,
											Frame = nil
										}
										local path3

										if folder then
											path3 = folder:GetFullName()
										end

										v19.Path = path3
										v19.TrackId = v18
										table.insert(result, v19)
									end

									local default

									if not v14 then
										default = folder:FindFirstChild("default")
									end

									local bone = v13[jointPath]
									local default2

									if default then
										default2 = readValue(default, v18)
									end

									local hasDefault = default ~= nil

									if v14 and bone then
										if bone:IsA("Bone") then
											default2 = bone.Transform
										else
											default2 = bone.C1
										end

										hasDefault = true
									elseif v14 then
										local path3

										if folder then
											path3 = folder:GetFullName()
										end

										table.insert(result, {
											Severity = "Warning",
											Code = "UnknownJointDefault",
											Message = "Older joint folders require SceneRoot to read the authored initial pose",
											Path = path3,
											TrackId = v18,
											Frame = nil
										})
									end

									local v19 = {
										Id = v18,
										TargetId = formatted,
										Kind = kind,
										JointPath = jointPath,
										Property = kind == "Motor" and "C1" or "Transform",
										HasDefault = hasDefault,
										Default = default2,
										Keys = readKeys(v16, v18),
										LockedInPlace = lockedInPlace
									}

									table.insert(v6.Tracks, v19)
								else
									local path3

									if folder then
										path3 = folder:GetFullName()
									end

									table.insert(result, {
										Severity = "Error",
										Code = "InvalidJoint",
										Message = "Joint track requires _hier and _keyframes",
										Path = path3,
										TrackId = nil,
										Frame = nil
									})
								end
							end

							if not result2 then
								local path3

								if rig then
									path3 = rig:GetFullName()
								end

								table.insert(result, {
									Severity = "Warning",
									Code = "UnknownJointKind",
									Message = "Supply SceneRoot to distinguish Motor6D and Bone tracks",
									Path = path3,
									TrackId = nil,
									Frame = nil
								})
							end

							if lockedInPlace then
								local path3

								if rig then
									path3 = rig:GetFullName()
								end

								table.insert(result, {
									Severity = "Warning",
									Code = "UnsavedLockAnchor",
									Message = "LockedInPlace is saved without its preview anchor; choose a binding anchor",
									Path = path3,
									TrackId = nil,
									Frame = nil
								})
							end
						end

						local children = child:GetChildren()
						table.sort(children, function(a, b): boolean
							return a.Name < b.Name
						end)

						for _, folder in children do
							if not (folder:IsA("Folder") and folder.Name ~= "Rig" and folder.Name ~= "MarkerTrack") then
								continue
							end

							local flag = false

							for className, v12 in v4 do
								local v13 = classes[#classes] or path.ItemType
								local v14

								if result2 then
									v14 = result2:IsA(className)
								elseif v13 == className or path.ItemType == className then
									v14 = true
								elseif className == "BasePart" then
									v14 = v3[v13] == true
								else
									v14 = false
								end

								if
									v14
									and v12[folder.Name]
									and (v6.Profile ~= "Moonlite2" or className ~= "Humanoid" or folder.Name ~= "Jump" and folder.Name ~= "Sit")
								then
									flag = true
									break
								end
							end

							local formatted2 = `{formatted}/property:{folder.Name}`
							local default = folder:FindFirstChild("default")
							local v12 = {
								Id = formatted2,
								TargetId = formatted,
								Kind = flag and "Action" or "Property",
								Property = folder.Name,
								HasDefault = default ~= nil,
								Default = 0,
								Keys = 0
							}
							local default2

							if default then
								default2 = readValue(default, formatted2)
							end

							v12.Default = default2
							v12.Keys = readKeys(folder, formatted2)

							table.insert(v6.Tracks, v12)

							if not flag then
								continue
							end

							for k2, key in v12.Keys do
								count += 1
								table.insert(v6.Cues, {
									Id = `{formatted2}/cue:{k2}`,
									TargetId = formatted,
									TrackId = formatted2,
									Frame = key.Frame,
									Order = count,
									Kind = "Action",
									Name = folder.Name,
									Value = key.Value
								})
							end
						end

						local markerTrack = child:FindFirstChild("MarkerTrack")

						if markerTrack then
							local children2 = markerTrack:GetChildren()
							table.sort(children2, function(a, b): boolean
								return (tonumber(a.Name) or 1e999) < (tonumber(b.Name) or 1e999)
							end)

							for k2, child2 in children2 do
								local name = tonumber(child2.Name)

								if not name or (name < 0 or v6.Frames < name) then
									continue
								end

								local v12, v13 = AnimationEvents.Read(child2)

								for k3, v14 in v12 do
									count += 1
									table.insert(v6.Cues, {
										Id = `{formatted}/marker:{k2}/event:{k3}`,
										TargetId = formatted,
										Frame = name,
										Order = count,
										Kind = "AnimationEvent",
										Name = v14.Name,
										Parameter = v14.Parameter
									})
								end

								local name2 = readField(child2, "name") -- inferred equivalent call

								if type(name2) ~= "string" then
									continue
								end

								count += 1
								table.insert(v6.Cues, {
									Id = `{formatted}/marker:{k2}/start`,
									TargetId = formatted,
									Frame = name,
									Order = count,
									Kind = "MarkerStart",
									Name = name2,
									Data = v13
								})
								local field = readField(child2, "width") -- inferred equivalent call

								if not (finite(field) and field > 0) then -- inferred equivalent call
									continue
								end

								count += 1
								table.insert(v6.Cues, {
									Id = `{formatted}/marker:{k2}/end`,
									TargetId = formatted,
									Frame = math.min(name + field, v6.Frames),
									Order = count,
									Kind = "MarkerEnd",
									Name = name2,
									Data = v13
								})
							end
						end
					else
						local v12 = {
							Severity = "Warning",
							Code = "MissingTargetTracks",
							Message = `Item {k} has no track folder`,
							Path = 0,
							TrackId = nil,
							Frame = nil
						}
						local path3

						if scene then
							path3 = scene:GetFullName()
						end

						v12.Path = path3
						table.insert(result, v12)
					end
				else
					local v11 = {
						Severity = "Error",
						Code = "InvalidTarget",
						Message = `Item {k} has an invalid Path`,
						Path = 0,
						TrackId = nil,
						Frame = nil
					}
					local path3

					if scene then
						path3 = scene:GetFullName()
					end

					v11.Path = path3
					table.insert(result, v11)
				end
			end

			addNamedVideoFrameEvents(v6)
			return v6, result
		end
	else
		local path

		if instance then
			path = instance:GetFullName()
		end

		table.insert(result, {
			Severity = "Error",
			Code = "MissingSave",
			Message = "Select one Moon save or a package containing Scene",
			Path = path,
			TrackId = nil,
			Frame = nil
		})

		return v6, result
	end
end

return Reader