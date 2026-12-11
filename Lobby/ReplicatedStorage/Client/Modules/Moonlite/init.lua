local Moonlite = {}

local AnimationEvents = require(script.AnimationEvents)
local EaseFuncs = require(script.EaseFuncs)
local MoonTimeline = require(script.MoonTimeline)
local Specials = require(script.Specials)
require(script.Types)
local VFXEmitter = require(script.VFXEmitter)

local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

if RunService:IsServer() then
	warn("Moonlite should NOT be used on the server! Rig transforms will not be replicated.")
end

local class = {}
class.__index = class

local v = { Instance = true, boolean = true, string = true, ["nil"] = true }

local v2 = {}

local v3 = {}

local object = setmetatable({}, { __mode = "k" })

local function now() -- 8 equivalent calls inferred from this helper
	if RunService:IsClient() then
		return workspace:GetServerTimeNow()
	end

	return tick()
end

local function lerp(value, value2, p: number) -- 3 equivalent calls inferred from this helper
	if type(value) ~= "number" then
		return value:Lerp(value2, p)
	end

	assert(type(value2) == "number")
	return value + (value2 - value) * p
end

local function recordDiagnostic(p, instance, property: string?, p2, message: string, frame: number?, value: string?) -- 2 equivalent calls inferred from this helper
	table.insert(p._diagnostics, {
		Frame = frame,
		Instance = instance,
		Kind = value or "Error",
		Message = message,
		Property = property,
		ValueType = p2 == nil and "nil" or typeof(p2)
	})
end

local function shouldTraceAction(emitter, p: string, value): boolean
	if emitter == nil or not emitter:IsA("ParticleEmitter") then
		return false
	end

	if p == "Emit" then
		if value == true then
			return true
		elseif type(value) == "number" then
			return value > 0
		else
			return false
		end
	else
		return p == "Clear" and value == true
	end
end

local function getPathToRoot(instance, primaryPart)
	local v4 = {}

	while instance and instance ~= primaryPart do
		table.insert(v4, 1, instance.Name)
		instance = instance.Parent
	end

	return table.concat(v4, ".")
end

local function toPath(path) -- 1 equivalent call inferred from this helper
	return table.concat(path.InstanceNames, ".")
end

local function resolveAnimPath(path, root)
	if not path then
		return nil
	end

	local count = #path.InstanceNames
	local v4 = root or game

	if pcall(function()
		for i = 2, count do
			local instanceName = path.InstanceNames[i]
			local instanceType = path.InstanceTypes[i]

			local v5 = v4[instanceName]
			assert(typeof(v5) == "Instance")
			assert(v5.ClassName == instanceType)

			v4 = v5
		end
	end) then
		return v4
	end

	warn("[Moonlite] path resolve failed, path=", table.concat(path.InstanceNames, "."))
	return nil
end

local function resolveJointTree(folder, rigParents, moonTimelinePlayback: boolean?)
	local primaryPart = folder.PrimaryPart
	assert(primaryPart, "No primary part found in target!")
	local descendants = {}
	local result = {}

	for _, descendant in folder:GetDescendants() do
		if not (descendant:IsA("Motor6D") and (descendant.Active or moonTimelinePlayback and descendant.Enabled) or descendant:IsA("Bone")) then
			continue
		end

		table.insert(descendants, descendant)
	end

	local v4 = {}
	local function addJoints(primaryPart2, p)
		if moonTimelinePlayback then
			assert(not v4[primaryPart2], "[Moonlite] Cyclic joint hierarchy in " .. folder:GetFullName())

			v4[primaryPart2] = true
		end

		local result2 = {}

		for _, instance in descendants do
			if instance:IsA("Bone") then
				if instance.Parent == primaryPart2 then
					local v5 = {
						Name = instance.Name,
						Joint = instance,
						Children = addJoints(instance, primaryPart2)
					}

					result2[instance.Name] = v5
					result[getPathToRoot(instance, primaryPart)] = v5
				end
			elseif instance:IsA("Motor6D") then
				local v5 = instance.Part0
				local part1 = instance.Part1

				if v5 and part1 and (instance.Part0 == primaryPart2 or instance.Part1 == primaryPart2) then
					v5 = v5 == primaryPart2 and part1 or v5

					if p ~= v5 then
						rigParents[v5] = { Part = primaryPart2, Joint = instance }

						result2[v5.Name] = {
							Name = v5.Name,
							Joint = instance,
							Children = addJoints(v5, primaryPart2)
						}
					end
				end
			end
		end

		v4[primaryPart2] = nil
		return result2
	end

	return addJoints(primaryPart), result
end

local function parseEase(child)
	local kind = child:FindFirstChild("Type")
	local params = child:FindFirstChild("Params")
	local v4

	if kind and kind:IsA("StringValue") then
		v4 = kind.Value
	end

	local ease = { Type = assert(v4), Params = {} }

	if not params then
		return ease
	end

	for _, valueBase in params:GetChildren() do
		if not valueBase:IsA("ValueBase") then
			continue
		end

		local value = valueBase.Value
		ease.Params[valueBase.Name] = value
	end

	return ease
end

local function parseEaseOld(ease)
	local style = ease:FindFirstChild("Style")
	assert(style and style:IsA("StringValue"), "No style in legacy ease!")

	local direction = ease:FindFirstChild("Direction")
	assert(direction and direction:IsA("StringValue"), "No direction in legacy ease!")

	return {
		Type = style.Value,
		Params = { Direction = direction.Value }
	}
end

local function readValue(instance)
	if not instance:IsA("ValueBase") then
		return instance:GetAttribute("Value")
	end

	local v4

	if tonumber(instance.Name) then
		v4 = assert(instance.Parent)
	else
		v4 = instance
	end

	local v5 = instance.Value
	local moonliteCameraCFrameV1 = instance:GetAttribute("MoonliteCameraCFrameV1")

	if instance:IsA("CFrameValue") and typeof(moonliteCameraCFrameV1) == "string" then
		local success, result = pcall(HttpService.JSONDecode, HttpService, moonliteCameraCFrameV1)

		if success and type(result) == "table" and #result == 12 then
			local flag = true

			for _, v6 in result do
				if type(v6) ~= "number" or v6 ~= v6 or math.abs(v6) == 1e999 then
					flag = false
					break
				end
			end

			if flag then
				v5 = CFrame.new(table.unpack(result))
			end
		end
	end

	local enumType = v4:FindFirstChild("EnumType")

	if enumType and enumType:IsA("StringValue") then
		return Enum[enumType.Value][v5]
	end

	if v4:FindFirstChild("Vector2") then
		return (Vector2.new(v5.X, v5.Y))
	end

	if v4:FindFirstChild("ColorSequence") then
		return (ColorSequence.new(v5))
	end

	if v4:FindFirstChild("NumberSequence") then
		return (NumberSequence.new(v5))
	end

	if v4:FindFirstChild("NumberRange") then
		return (NumberRange.new(v5))
	end

	return v5
end

local function getPropValue(object2, motor6D, k: string)
	local v4 = motor6D and Specials.Get(object2._scratch, motor6D, k)

	if v4 then
		local get = v4.Get

		if not get then
			return true, v4.Default
		end

		local success, result = pcall(get, motor6D)

		if not success then
			local message = tostring(result)
			table.insert(object2._diagnostics, {
				Frame = nil,
				Instance = motor6D,
				Kind = "Error",
				Message = message,
				Property = k,
				ValueType = "nil"
			})
		end

		return success, result
	else
		local success, result = pcall(function()
			return motor6D[k]
		end)

		if not success then
			local message = tostring(result)
			table.insert(object2._diagnostics, {
				Frame = nil,
				Instance = motor6D,
				Kind = "Error",
				Message = message,
				Property = k,
				ValueType = "nil"
			})
		end

		return success, result
	end
end

local function convertPropValue(value)
	if typeof(value) ~= "string" or value:sub(1, 1) ~= "\1" then
		return value
	end

	local game = game

	for _, childName in string.split(value:sub(2), ".") do
		game = game:FindFirstChild(childName)

		if not game then
			break
		end
	end

	return game
end

local function setPropValue(p, instance, property: string, p2, flag: boolean?, frame: number?)
	local v4 = instance and Specials.Get(p._scratch, instance, property)

	if v4 then
		if v4.Get == nil and flag and p2 == true then
			p2 = false
		end

		local v5 = convertPropValue(p2)
		local success, result = pcall(v4.Set, v5)

		if success then
			local v6

			if instance == nil or not instance:IsA("ParticleEmitter") then
				v6 = false
			elseif property == "Emit" then
				if v5 == true then
					v6 = true
				elseif type(v5) == "number" then
					v6 = v5 > 0
				else
					v6 = false
				end
			elseif property == "Clear" then
				v6 = v5 == true
			else
				v6 = false
			end

			if v6 then
				local formatted = `Applied {instance.ClassName}.{property}`
				table.insert(p._diagnostics, {
					Frame = frame,
					Instance = instance,
					Kind = "Action",
					Message = formatted,
					Property = property,
					ValueType = v5 == nil and "nil" or typeof(v5)
				})
			end
		else
			recordDiagnostic(p, instance, property, p2, tostring(result), frame) -- inferred equivalent call
		end

		return success
	else
		local success, result = pcall(function()
			instance[property] = convertPropValue(p2)
		end)

		if success then
			if instance and instance:IsA("Motor6D") and property == "Transform" then
				p._scratch._rigTransforms[instance] = p2
			end
		else
			recordDiagnostic(p, instance, property, p2, tostring(result), frame) -- inferred equivalent call
		end

		return success
	end
end

local function parseKeyframePack(moduleScript, callback)
	local name = tonumber(moduleScript.Name)
	assert(name, "Bad frame number")

	if moduleScript:IsA("ModuleScript") then
		local module = require(moduleScript)

		local values = module.Values or {}
		local eases = module.Eases or {}
		return { FrameIndex = name, FrameCount = module.Count, Values = values, Eases = eases }
	else
		local values = moduleScript:FindFirstChild("Values")
		assert(values, "No value folder!")

		assert(values:FindFirstChild("0"), "No starting value!")

		local values2 = {}
		local maxValue = 0

		for _, child in values:GetChildren() do
			local name2 = tonumber(child.Name)

			if not name2 then
				continue
			end

			local success, result = pcall(readValue, child)

			if not success then
				continue
			end

			if callback then
				result = callback(result, child, name + name2)
			end

			values2[name2] = result
			maxValue = math.max(name2, maxValue)
		end

		local eases = moduleScript:FindFirstChild("Eases")
		local ease = moduleScript:FindFirstChild("Ease")
		local eases2 = {}

		if eases then
			for _, child in eases:GetChildren() do
				local name2 = tonumber(child.Name)
				assert(name2, `Bad index on ease @{child:GetFullName()}`)

				eases2[name2] = parseEase(child)
			end
		elseif ease then
			eases2[maxValue] = parseEaseOld(ease)
		end

		return { FrameIndex = name, FrameCount = maxValue, Values = values2, Eases = eases2 }
	end
end

local function unpackKeyframes(instance, fn, callback, moonTimelinePlayback: boolean?)
	local v4 = {}
	local names = {}
	local result = {}

	for _, child in instance:GetChildren() do
		local name = tonumber(child.Name)

		if not name then
			continue
		end

		v4[name] = parseKeyframePack(child, callback)
		table.insert(names, name)
	end

	table.sort(names)

	for i = 2, #names do
		local prev = v4[names[i - 1]]
		local nextNode = v4[names[i]]

		prev.Next = nextNode
		nextNode.Prev = prev
	end

	local v5 = v4[names[1]]

	while v5 do
		local frameIndex = v5.FrameIndex
		local v6 = nil

		for i = 0, v5.FrameCount do
			local ease = v5.Eases[i]

			if not ease then
				ease = if not moonTimelinePlayback then v6 else nil
			end

			local value = v5.Values[i]

			if value == nil then
				continue
			end

			if fn then
				value = fn(value)
			end

			table.insert(result, {
				Time = frameIndex + i,
				Value = value,
				Ease = ease
			})

			if ease then
				v6 = ease
			end
		end

		v5 = v5.Next
	end

	return result
end

local function readValueBase(child, childName: string) -- 2 equivalent calls inferred from this helper
	local valueBase = child:FindFirstChild(childName)
	assert(valueBase and valueBase:IsA("ValueBase"))
	return valueBase.Value
end

local function transformWorldValue(data, override, name: string, p)
	local worldTransform = data._worldTransform

	if not (worldTransform and (override:IsA("BasePart") or override:IsA("Model") or override:IsA("Camera"))) then
		return p
	end

	if (name == "CFrame" or name == "Focus") and typeof(p) == "CFrame" then
		return worldTransform * p
	end

	if name == "Position" and typeof(p) == "Vector3" then
		return worldTransform:PointToWorldSpace(p)
	end

	return p
end

local function remapObjectValue(data, instance)
	if typeof(instance) ~= "Instance" then
		return instance
	end

	local v4 = data._objectRoot
	local parent = data._save.Parent
	local asset = parent and parent:FindFirstChild("Asset")

	if not v4 or not asset or instance ~= asset and not instance:IsDescendantOf(asset) then
		return instance
	end

	local v5 = {}

	while instance and instance ~= asset do
		table.insert(v5, 1, instance.Name)
		instance = instance.Parent
	end

	for _, childName in v5 do
		v4 = v4 and v4:FindFirstChild(childName)
	end

	return v4
end

local function resolveSavedObjectValue(data, objectValue, p)
	if not objectValue:IsA("ObjectValue") then
		return p
	end

	local moonliteReferencePath = objectValue:GetAttribute("MoonliteReferencePath")

	if typeof(moonliteReferencePath) ~= "string" then
		return p
	end

	local success, result = pcall(HttpService.JSONDecode, HttpService, moonliteReferencePath)

	if not success or type(result) ~= "table" then
		return nil
	end

	local v4

	if result[1] == "Asset" then
		v4 = data._objectRoot
	elseif result[1] == "game" then
		v4 = game
	end

	if not v4 then
		return nil
	end

	for i = 2, #result do
		local v5 = result[i]

		if type(v5) ~= "string" then
			return nil
		end

		v4 = v4:FindFirstChild(v5)

		if not v4 then
			return nil
		end
	end

	return v4
end

local function findCameraRigPart(data)
	local objectRoot = data._objectRoot

	if not objectRoot then
		return nil
	end

	local v4 = nil

	for _, item in data._data.Items do
		local path = item.Path
		local instanceNames = path and path.InstanceNames
		local v5 = instanceNames and instanceNames[#instanceNames]

		if not (path and path.ItemType == "Rig" and v5 and v5:upper():find("CAMERA", 1, true)) then
			continue
		end

		local model = objectRoot:FindFirstChild(v5, true)

		if not (model and model:IsA("Model")) then
			continue
		end

		local part = model:FindFirstChild("Torso")

		if not (part and part:IsA("BasePart")) then
			part = model.PrimaryPart
		end

		if not part then
			continue
		end

		if v4 and v4 ~= part then
			return nil
		end

		v4 = part
	end

	return v4
end

local function compileItem(data, item, p, p2)
	local index = table.find(data._data.Items, item)

	if not index then
		return
	end

	local path = item.Path
	local itemType = path.ItemType

	local override = item.Override or resolveAnimPath(path, data._root)
	local child = data._save:FindFirstChild((tostring(index)))

	if not (override and child) then
		return
	end

	assert(override)
	assert(child)

	local rig = child:FindFirstChild("Rig")
	local markerTrack = child:FindFirstChild("MarkerTrack")

	if rig and itemType == "Rig" then
		local v4 = p2[override]
		local v5

		if not v4 then
			v4, v5 = resolveJointTree(override, data._scratch._rigParents, data._moonTimelinePlayback)

			p2[override] = v4
		end

		for _, child2 in rig:GetChildren() do
			if child2.Name ~= "_joint" then
				continue
			end

			local hier = child2:FindFirstChild("_hier")
			local default = child2:FindFirstChild("default")
			local keyframes = child2:FindFirstChild("_keyframes")

			local v6 = default and readValue(default)

			if not (hier and keyframes) then
				continue
			end

			local v7 = readValue(hier)
			local v8 = v7:gmatch("[^%.]+")

			local v9 = v4[v8()]
			local v10, v11

			if v5 then
				v10 = v5[v7]
				v11 = v9
			else
				v11 = v9
				v10 = v5
			end

			while v9 and not v10 do
				local children = v9.Children
				local v12 = v8()

				if v12 == nil then
					break
				end

				if children[v12] then
					v9 = children[v12]
				else
					print("[Moonlite] data", v11)
					warn(`[Moonlite] failed to resolve joint '{v7}' (could not find child '{v12}' in {v9.Name}!)`)
					v9 = nil
				end
			end

			local v12 = v10 or v9

			if not v12 then
				continue
			end

			local joint = v12.Joint
			local v13 = data._moonTimelinePlayback and joint:IsA("Motor6D")
			local default2

			if data._moonTimelinePlayback then
				default2 = v6
			else
				default2 = CFrame.identity
			end

			p[joint] = {
				Props = {
					[v13 and "C1" or "Transform"] = {
						Default = default2,
						Static = false,
						Interpolate = v13 and function(p3, p4, p5)
							return MoonTimeline.InterpolateMotorC1(p3, p4, p5, v6)
						end or nil,
						Sequence = unpackKeyframes(keyframes, function(cframe: CFrame)
							if joint:IsA("Motor6D") and not v13 then
								return cframe:Inverse() * v6
							end

							return cframe
						end, nil, data._moonTimelinePlayback)
					}
				},
				Target = joint
			}
		end
	end

	local props = {}

	for _, folder in child:GetChildren() do
		if not (folder:IsA("Folder") and folder ~= markerTrack and folder.Name ~= "Rig") then
			continue
		end

		local default = folder:FindFirstChild("default")
		local name = folder.Name

		if default then
			default = transformWorldValue(
				data,
				override,
				name,
				remapObjectValue(data, resolveSavedObjectValue(data, default, readValue(default)))
			)
		end

		local function fn(p3, objectValue, frame)
			if not objectValue:IsA("ObjectValue") then
				return p3
			end

			local v4 = resolveSavedObjectValue(data, objectValue, p3)

			if
				v4 == nil
				and objectValue:GetAttribute("MoonliteReferencePath") == nil
				and override:IsA("Camera")
				and name == "AttachToPart"
				and frame == 0
			then
				v4 = findCameraRigPart(data)
			end

			if v4 == nil then
				table.insert(data._diagnostics, {
					Frame = frame,
					Instance = override,
					Kind = "Error",
					Message = "Saved object reference did not resolve",
					Property = name,
					ValueType = "nil"
				})
			end

			return v4
		end

		props[name] = {
			Default = default,
			Static = Specials.Static(override, name),
			Sequence = unpackKeyframes(folder, function(p3)
				return transformWorldValue(data, override, name, remapObjectValue(data, p3))
			end, fn, data._moonTimelinePlayback)
		}
	end

	p[override] = { Props = props, Target = override }

	if markerTrack then
		local v4 = {}
		data._markers[override] = v4

		for _, child2 in markerTrack:GetChildren() do
			local name = tonumber(child2.Name)

			if not name or (name < 0 or data.Frames < name) then
				continue
			end

			local v5, v6 = AnimationEvents.Read(child2)

			if #v5 > 0 then
				local v7 = data._animationEvents[name]

				if not v7 then
					v7 = {}
					data._animationEvents[name] = v7
				end

				for _, v8 in v5 do
					table.insert(v7, { Name = v8.Name, Parameter = v8.Parameter, Target = override })
				end
			end

			if not child2:FindFirstChild("name") then
				continue
			end

			local valueBase = readValueBase(child2, "width") -- inferred equivalent call
			local valueBase2 = readValueBase(child2, "name") -- inferred equivalent call
			local v7 = v4[name]

			if not v7 then
				v7 = { StartMarkers = {}, EndMarkers = {} }

				v4[name] = v7
			end

			if valueBase > 0 then
				local v8 = math.min(name + valueBase, data.Frames)
				local v9 = v4[v8]

				if not v9 then
					v9 = { StartMarkers = {}, EndMarkers = {} }

					v4[v8] = v9
				end

				v9.EndMarkers[valueBase2] = v6
			end

			v7.StartMarkers[valueBase2] = v6
		end
	end
end

local function getInterpolator(value)
	if typeof(value) == "ColorSequence" then
		return function(sequence, sequence2, p: number)
			local v4 = lerp(sequence.Keypoints[1].Value, sequence2.Keypoints[1].Value, p) -- inferred equivalent call
			return ColorSequence.new(v4)
		end
	end

	if typeof(value) == "NumberSequence" then
		return function(sequence, sequence2, p: number)
			local v4 = lerp(sequence.Keypoints[1].Value, sequence2.Keypoints[1].Value, p) -- inferred equivalent call
			return NumberSequence.new(v4)
		end
	end

	if typeof(value) == "NumberRange" then
		return function(range: NumberRange, range2: NumberRange, p: number)
			local v4 = lerp(range.Min, range2.Min, p) -- inferred equivalent call
			return NumberRange.new(v4)
		end
	end

	if v[typeof(value)] then
		return function(p, p2, p3: number)
			return if p3 >= 1 then p2 else p
		end
	end

	return lerp
end

local function compileFrames(data, items)
	debug.profilebegin("compileFrames")
	local buf = data._buffer
	local v4 = os.clock() + 0.008

	for k, item in items do
		if not v3[data] and v4 <= os.clock() then
			task.wait()
			v4 = os.clock() + 0.008
		end

		local v5 = {}
		buf[k] = v5

		for k2, v6 in item.Props do
			if not v6.Sequence[1] then
				continue
			end

			local v7 = v6.Default

			local interpolate = v6.Interpolate or getInterpolator(v6.Sequence[1].Value)
			local v8 = 0
			local ease = nil

			for _, v9 in v6.Sequence do
				if not v5[v9.Time] then
					v5[v9.Time] = {}
				end

				local v10 = v9.Time - v8
				v5[v9.Time][k2] = v9.Value

				if v10 < 1 or v10 == 1 and not data._moonTimelinePlayback then
					v7 = v9.Value
					ease = v9.Ease
				else
					if not v6.Static then
						local v11 = EaseFuncs.Get(ease)

						for i = 0, v10 do
							local v12 = v11(i / v10)
							local v13 = v8 + i

							if not v5[v13] then
								v5[v13] = {}
							end

							v5[v13][k2] = interpolate(v7, v9.Value, v12)
						end
					end

					ease = v9.Ease
					v7 = v9.Value
				end

				v8 = v9.Time
			end

			if v6.Static or not (v8 < data.Frames) then
				continue
			end

			local v9 = v5[v8][k2]

			for i = v8, data.FrameRate do
				if not v5[i] then
					v5[i] = {}
				end

				v5[i][k2] = v9
			end
		end

		if not next(v5) then
			buf[k] = nil
		end
	end

	debug.profileend()
end

local function compileRouting(state)
	debug.profilebegin("compileRouting")
	state._scratch._rigParents = {}
	state._scratch._rigTransforms = {}
	table.clear(state._buffer)
	table.clear(state._elements)
	table.clear(state._markers)
	table.clear(state._animationEvents)

	if state._scratch._specialBindings then
		table.clear(state._scratch._specialBindings)
	end

	local v4 = os.clock() + 0.008
	local targets = {}
	local v5 = {}

	for _, item in state._data.Items do
		if not v3[state] and v4 <= os.clock() then
			task.wait()
			v4 = os.clock() + 0.008
		end

		compileItem(state, item, targets, v5)
	end

	compileFrames(state, targets)

	state._targets = targets
	state._compiled = true
	debug.profileend()
end

local function restoreTrack(p)
	local v4 = v3[p]

	if not v4 then
		return
	end

	if p.RestoreDefaults then
		for camera, v5 in v4 do
			for k, v6 in v5 do
				setPropValue(p, camera, k, v6)
			end

			if camera:IsA("Camera") then
				setPropValue(p, camera, "AttachToPart", nil)
			end
		end
	end

	v3[p] = nil
end

local function seekTrackProperties(object2, frame: number)
	for camera, target in object2._targets do
		local v4 = object2._buffer[camera]
		local v5 = {}
		local v6 = {}

		for k, v7 in target.Props do
			local v8 = camera:IsA("Camera") and (k == "AttachToPart" or k == "LookAtPart")

			if not v7.Static or v8 then
				v5[k] = -1
			end
		end

		if v4 then
			for k, v7 in v4 do
				if frame < k then
					continue
				end

				for k2, v8 in v7 do
					local v9 = v5[k2]

					if not (v9 ~= nil and v9 <= k) then
						continue
					end

					v5[k2] = k
					v6[k2] = v8
				end
			end
		end

		for k, v7 in v5 do
			local v8

			if v7 == -1 then
				v8 = target.Props[k].Default
			else
				v8 = v6[k]
			end

			setPropValue(object2, camera, k, v8, false, frame)
		end
	end
end

local function dispatchAnimationEvents(state, p: number)
	local lastAnimationEventFrame = math.min(p, state.Frames)

	if lastAnimationEventFrame <= state._lastAnimationEventFrame then
		return
	end

	for i = state._lastAnimationEventFrame + 1, lastAnimationEventFrame do
		for _, v4 in state._animationEvents[i] or {} do
			local animationEventSignal = state._animationEventSignals[v4.Name]

			if animationEventSignal then
				animationEventSignal:Fire(v4.Parameter, v4.Target)
			end
		end
	end

	state._lastAnimationEventFrame = lastAnimationEventFrame
end

local function stepTrackProperties(data, frame: number)
	for k, v4 in data._buffer do
		if data._locks[k] ~= nil then
			continue
		end

		local v5 = v4[frame]

		if not v5 then
			continue
		end

		for k2, v6 in v5 do
			setPropValue(data, k, k2, v6, nil, frame)
		end
	end

	for k, marker in data._markers do
		local v4 = marker[frame]

		if not v4 then
			continue
		end

		for k2, startMarker in v4.StartMarkers do
			if data._markerSignals[k2] then
				data._markerSignals[k2]:Fire(k, startMarker)
			end
		end

		for k2, endMarker in v4.EndMarkers do
			if data._endMarkerSignals[k2] then
				data._endMarkerSignals[k2]:Fire(k, endMarker)
			end
		end
	end

	dispatchAnimationEvents(data, frame)
end

local function stepTrack(state): boolean
	local v4 = math.max(now() - state._startTime, 0) -- inferred equivalent call

	local lastFrame = math.floor(v4 * state.FrameRate)

	if state.Frames < lastFrame then
		for i = math.max(state._lastFrame + 1, 0), state.Frames do
			stepTrackProperties(state, i)
		end

		if not state.Looped then
			state._completed:Fire(Enum.PlaybackState.Completed)
			return true
		end

		lastFrame = 0
		state._startTime = now() -- inferred equivalent call
		state._lastFrame = -1
		state._lastAnimationEventFrame = -1

		state.TimePosition = 0
		local v5 = v2[state]

		if v5 then
			v5.TimePosition = 0
			v5:Play()
		end
	end

	if lastFrame - state._lastFrame > 1 then
		local v5 = math.max(state._lastFrame + 1, 0)
		state._lastFrame = lastFrame

		task.spawn(print, `[Moonlite] Cutscene missed frames (start={v5}, end={lastFrame})`)

		for i = v5, lastFrame do
			stepTrackProperties(state, i)
		end
	elseif state._lastFrame < lastFrame then
		state._lastFrame = lastFrame
		stepTrackProperties(state, lastFrame)
	end

	state.TimePosition = v4

	local v5 = v2[state]

	if not v5 then
		return false
	end

	local driftStats = state._scratch._DriftStats

	if not driftStats then
		driftStats = {
			Frames = 0,
			DriftMin = 1e999,
			DriftMax = -1e999,
			DriftSum = 0,
			SoftCorrections = 0,
			HardSeeks = 0,
			CooldownCorrections = 0
		}

		state._scratch._DriftStats = driftStats
	end

	local v6 = v4 - v5.TimePosition
	local v7 = math.abs(v6)

	state._scratch._LastHardSeek = state._scratch._LastHardSeek or -1
	local lastHardSeek = state._scratch._LastHardSeek

	driftStats.Frames += 1
	local driftMin

	if v7 < driftStats.DriftMin then
		driftMin = v7
	else
		driftMin = driftStats.DriftMin
	end

	driftStats.DriftMin = driftMin
	local driftMax

	if driftStats.DriftMax < v7 then
		driftMax = v7
	else
		driftMax = driftStats.DriftMax
	end

	driftStats.DriftMax = driftMax
	driftStats.DriftSum += v7

	if not (v4 <= v5.TimeLength) then
		return false
	end

	local v8 = v4 - lastHardSeek

	if v7 < 0.02 then
		if v5.PlaybackSpeed ~= 1 then
			v5.PlaybackSpeed = 1
		end
	elseif v7 < 0.25 then
		v5.PlaybackSpeed = math.clamp(v6 * 0.2, -0.05, 0.05) + 1
		driftStats.SoftCorrections += 1
	elseif v7 >= 0.3 and v8 > 0.75 then
		v5.TimePosition = v4
		v5.PlaybackSpeed = 1
		state._scratch._LastHardSeek = v4
		print(string.format("[Moonlite] Hard audio resync drift=%.3fs", v6))
		driftStats.HardSeeks += 1
	else
		v5.PlaybackSpeed = math.clamp(v6 * 0.2, -0.05, 0.05) + 1
		driftStats.CooldownCorrections += 1
	end

	return false
end

function Moonlite.CreatePlayer(save, root, worldTransform: CFrame?, objectRoot, p: string?)
	local jsonDecode = HttpService:JSONDecode(save.Value)
	local bindableEvent = Instance.new("BindableEvent")

	local object2 = setmetatable({
		Completed = bindableEvent.Event,
		Looped = jsonDecode.Information.Looped,
		Frames = jsonDecode.Information.Length,
		FrameRate = jsonDecode.Information.FPS or 60,
		RestoreDefaults = true,
		_moonTimelinePlayback = p == "Moon",
		_paused = false,
		_startTime = 0,
		TimePosition = 0,
		_lastFrame = -1,
		_lastAnimationEventFrame = -1,
		_save = save,
		_data = jsonDecode,
		_compiled = false,
		_completed = bindableEvent,
		_markers = {},
		_markerSignals = {},
		_endMarkerSignals = {},
		_animationEventSignals = {},
		_animationEvents = {},
		_locks = {},
		_diagnostics = {},
		_elements = {},
		_buffer = {},
		_targets = {},
		_scratch = {
			_moonTimelinePlayback = p == "Moon"
		},
		_root = root,
		_worldTransform = worldTransform,
		_objectRoot = objectRoot
	}, class)

	compileRouting(object2)
	object[object2] = true
	return object2
end

function class:Destroy()
	restoreTrack(self)
	object[self] = nil
	v2[self] = nil

	for _, markerSignal in self._markerSignals do
		markerSignal:Destroy()
	end

	for _, endMarkerSignal in self._endMarkerSignals do
		endMarkerSignal:Destroy()
	end

	for _, animationEventSignal in self._animationEventSignals do
		animationEventSignal:Destroy()
	end

	self._completed:Destroy()
	table.clear(self._markerSignals)
	table.clear(self._endMarkerSignals)
	table.clear(self._animationEventSignals)
	table.clear(self._animationEvents)
end

function class.IsPlaying(p): boolean
	return v3[p] ~= nil
end

function class:IsPaused()
	return self._paused
end

function class:GetDiagnostics()
	return table.clone(self._diagnostics)
end

function class:ClearDiagnostics()
	table.clear(self._diagnostics)
end

function Moonlite.GetTracks()
	local tracks = {}

	for k in object do
		table.insert(tracks, k)
	end

	return tracks
end

function class:GetTimeLength()
	return self.Frames / self.FrameRate
end

function class:GetMarkerReachedSignal(p: string)
	if not self._markerSignals[p] then
		self._markerSignals[p] = Instance.new("BindableEvent")
	end

	return self._markerSignals[p].Event
end

function class:GetMarkerEndedSignal(p: string)
	if not self._endMarkerSignals[p] then
		self._endMarkerSignals[p] = Instance.new("BindableEvent")
	end

	return self._endMarkerSignals[p].Event
end

function class:GetAnimationEventSignal(p: string)
	if not self._animationEventSignals[p] then
		self._animationEventSignals[p] = Instance.new("BindableEvent")
	end

	return self._animationEventSignals[p].Event
end

function class:GetAnimationEvents()
	local animationEvents = {}

	for k, animationEvent in self._animationEvents do
		for k2, v4 in animationEvent do
			table.insert(animationEvents, {
				Frame = k,
				Name = v4.Name,
				Parameter = v4.Parameter,
				Order = k2
			})
		end
	end

	table.sort(animationEvents, function(a, b): boolean
		if a.Frame == b.Frame then
			return a.Order < b.Order
		end

		return a.Frame < b.Frame
	end)

	return animationEvents
end

function class:GetSetting(p: string)
	return self._scratch[p]
end

function class:SetSetting(p: string, p2)
	self._scratch[p] = p2
end

function class:GetElements()
	return table.clone(self._elements)
end

function class:Inspect()
	local v4 = {}
	local values = {}
	local targets = {}
	local cues = {}
	local tracks = {}

	for k in self._targets do
		table.insert(v4, k)
	end

	table.sort(v4, function(a, b): boolean
		return a:GetFullName() < b:GetFullName()
	end)

	for k, instance in v4 do
		local formatted = `legacy:{k}`
		values[instance] = formatted
		table.insert(targets, {
			Id = formatted,
			Path = string.split(instance:GetFullName(), "."),
			ItemType = instance.ClassName,
			Instance = instance
		})

		for k2, v5 in self._targets[instance].Props do
			local v6 = v5.Static and not instance:IsA("Camera")
			local keys = {}

			for _, v7 in v5.Sequence do
				table.insert(keys, { Frame = v7.Time, Value = v7.Value, Ease = v7.Ease })

				if v6 then
					table.insert(cues, {
						Id = `{formatted}:{k2}:{v7.Time}`,
						TargetId = formatted,
						Target = instance,
						Frame = v7.Time,
						Kind = "Action",
						Name = k2,
						Value = v7.Value
					})
				end
			end

			table.insert(tracks, {
				Id = `{formatted}:{k2}`,
				TargetId = formatted,
				Target = instance,
				Kind = v6 and "Action" or instance:IsA("Motor6D") and "Motor" or instance:IsA("Bone") and "Bone" or "Property",
				Property = k2,
				Default = v5.Default,
				HasDefault = true,
				Keys = keys
			})
		end
	end

	for k, marker in self._markers do
		for k2, v5 in marker do
			for _, v6 in {
				{ "MarkerStart", v5.StartMarkers },
				{ "MarkerEnd", v5.EndMarkers }
			} do
				for k3, v7 in v6[2] do
					table.insert(cues, {
						Id = `{values[k] or k.Name}:{v6[1]}:{k2}:{k3}`,
						TargetId = values[k],
						Target = k,
						Frame = k2,
						Kind = v6[1],
						Name = k3,
						Data = v7
					})
				end
			end
		end
	end

	for k, animationEvent in self._animationEvents do
		for k2, v5 in animationEvent do
			table.insert(cues, {
				Id = `event:{k}:{k2}`,
				TargetId = values[v5.Target],
				Target = v5.Target,
				Frame = k,
				Kind = "AnimationEvent",
				Name = v5.Name,
				Parameter = v5.Parameter
			})
		end
	end

	table.sort(cues, function(a, b): boolean
		if a.Frame == b.Frame then
			return a.Id < b.Id
		end

		return a.Frame < b.Frame
	end)

	return {
		Name = self._save.Name,
		Profile = self._moonTimelinePlayback and "Moon34000" or "Moonlite2",
		FrameRate = self.FrameRate,
		Frames = self.Frames,
		Duration = self:GetTimeLength(),
		Targets = targets,
		Tracks = tracks,
		Cues = cues,
		Media = {},
		Diagnostics = self:GetDiagnostics()
	}
end

function class:LockElement(p, value): boolean
	if not self._locks[p] then
		self._locks[p] = {}
	end

	if value then
		self._locks[p][value or "Default"] = true
	end

	return true
end

function class:UnlockElement(p, value): boolean
	local lock = self._locks[p]

	if lock then
		lock[value or "Default"] = nil

		if not next(lock) then
			self._locks[p] = nil
		end
	end

	return true
end

function class:IsElementLocked(p): boolean
	return self._locks[p] ~= nil
end

function class:ReplaceElementByPath(value: string, override): boolean
	for _, item in self._data.Items do
		local path = item.Path
		local path2 = toPath(path) -- inferred equivalent call

		if value:lower() == path2:lower() and (path.ItemType == "Rig" or override:IsA(path.ItemType)) then
			item.Override = override
			compileRouting(self)

			return true
		end
	end

	return false
end

function class:FindElement(p: string)
	for _, element in self._elements do
		if element and element.Name == p then
			return element
		end
	end

	return nil
end

function class:FindElementOfType(className: string)
	for _, element in self._elements do
		if element and element:IsA(className) then
			return element
		end
	end

	return nil
end

function class:Stop()
	self._paused = false
	self._lastFrame = -1
	self._lastAnimationEventFrame = -1
	self._startTime = now() -- inferred equivalent call
	self.TimePosition = 0

	task.spawn(restoreTrack, self)
	self._completed:Fire(Enum.PlaybackState.Cancelled)
end

function class:Pause(): boolean
	if not v3[self] or self._paused then
		return false
	end

	self.TimePosition = math.clamp(now() - self._startTime, 0, self:GetTimeLength()) -- inferred equivalent call
	self._paused = true

	local v4 = v2[self]

	if v4 then
		v4:Pause()
	end

	return true
end

function class:Resume(): boolean
	if not (v3[self] and self._paused) then
		return false
	end

	self._startTime = now() - self.TimePosition -- inferred equivalent call
	self._paused = false

	local v4 = v2[self]

	if v4 then
		v4.PlaybackSpeed = 1
		v4:Resume()
	end

	return true
end

function class:Seek(value: number)
	if not v3[self] then
		return nil
	end

	local timePosition = math.clamp(value, 0, (self:GetTimeLength()))
	local v4 = math.min(math.floor(timePosition * self.FrameRate), self.Frames)

	seekTrackProperties(self, v4)

	if self._scratch._updateCamera then
		self._scratch._updateCamera()
	end

	self.TimePosition = timePosition
	self._startTime = now() - timePosition -- inferred equivalent call
	self._lastFrame = v4
	self._lastAnimationEventFrame = v4

	local v5 = v2[self]

	if v5 then
		pcall(function()
			local timeLength = v5.TimeLength
			local timePosition2

			if timeLength > 0 then
				timePosition2 = math.min(timePosition, timeLength)
			else
				timePosition2 = timePosition
			end

			v5.TimePosition = timePosition2
		end)
	end

	return timePosition
end

function class:Reset(): boolean
	self._lastFrame = -1
	self._lastAnimationEventFrame = 0
	self._startTime = now() -- inferred equivalent call
	self.TimePosition = 0

	stepTrack(self)

	return true
end

function class:Play(object2)
	if v3[self] then
		return
	end

	if self.TimePosition >= self:GetTimeLength() then
		self.TimePosition = 0
		self._lastFrame = -1
	end

	local v4 = {}

	for motor6D, target in self._targets do
		local v5 = {}
		v4[motor6D] = v5

		if self._moonTimelinePlayback and motor6D:IsA("Motor6D") and target.Props.C1 then
			v5.Transform = motor6D.Transform
			motor6D.Transform = CFrame.identity
		end

		for k, v6 in target.Props do
			local propValue, v7 = getPropValue(self, motor6D, k)

			if propValue then
				v5[k] = v7
			end

			if self.RestoreDefaults then
				setPropValue(self, motor6D, k, v6.Default)
			end
		end
	end

	self._lastAnimationEventFrame = not (self.TimePosition > 0) and -1
		or math.min(math.floor(self.TimePosition * self.FrameRate), self.Frames)

	self._startTime = now() - self.TimePosition -- inferred equivalent call
	self._paused = false

	v3[self] = v4
	v2[self] = object2

	task.spawn(function()
		if object2 and not object2.IsPlaying then
			object2:Play()
		end
	end)

	self._completed:Fire(Enum.PlaybackState.Playing)
end

function class:GetDriftStats()
	local driftStats = self._scratch._DriftStats

	if not driftStats then
		return nil
	end

	local average = not (driftStats.Frames > 0) and 0 or driftStats.DriftSum / driftStats.Frames
	return {
		Frames = driftStats.Frames,
		Min = driftStats.DriftMin == 1e999 and 0 or driftStats.DriftMin or 0,
		Max = driftStats.DriftMax == -1e999 and 0 or driftStats.DriftMax or 0,
		Average = average,
		SoftCorrections = driftStats.SoftCorrections,
		CooldownCorrections = driftStats.CooldownCorrections,
		HardSeeks = driftStats.HardSeeks
	}
end

function Moonlite.EmitVFX(p)
	VFXEmitter.Emit(p)
end

RunService.PreSimulation:Connect(function()
	for k in v3 do
		if not k._moonTimelinePlayback then
			continue
		end

		for motor6D, target in k._targets do
			if motor6D.Parent and motor6D:IsA("Motor6D") and target.Props.C1 then
				motor6D.Transform = CFrame.identity
			end
		end
	end
end)

RunService:BindToRenderStep("__UPDATE_MOONLITE_TRACKS", Enum.RenderPriority.Camera.Value + 1, function(_: number)
	for k in v3 do
		if k._paused or not stepTrack(k) then
			continue
		end

		restoreTrack(k)
	end
end)

return Moonlite