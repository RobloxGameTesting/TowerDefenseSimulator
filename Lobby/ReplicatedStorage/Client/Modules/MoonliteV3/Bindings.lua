local Paths = require(script.Parent.Paths)
local Properties = require(script.Parent.Properties)
local Rig = require(script.Parent.Rig)
require(script.Parent.Types)

local Bindings = {}
Bindings.__index = Bindings

local object = setmetatable({}, { __mode = "k" })

local v = { "CFrame", "Focus", "FieldOfView", "FieldOfViewMode", "CameraType", "CameraSubject" }

local function diagnose(p, code: string, message: string, p2, frame: number?) -- 13 equivalent calls inferred from this helper
	table.insert(p.Diagnostics, {
		Severity = "Warning",
		Code = code,
		Message = message,
		TrackId = p2 and p2.Id,
		TargetId = p2 and p2.TargetId,
		Frame = frame
	})
end

local function bindAction(data, p, name: string) -- 1 equivalent call inferred from this helper
	return data.Options.BindAction and data.Options.BindAction(p, name, data.Clip.Profile)
		or Properties.BindAction(p, name, data.Clip.Profile)
end

local function releaseActions(p, p2: string?)
	for k, looseAction in p.LooseActions do
		if not (not p2 or k == p2) then
			continue
		end

		for k2, v2 in looseAction do
			local success, result = pcall(v2.Adapter.Release)

			if not success then
				diagnose(p, "ActionReleaseFailed", `{k}.{k2}: {tostring(result)}`, nil) -- inferred equivalent call
			end
		end

		p.LooseActions[k] = nil
	end
end

local function resolveValue(data, value)
	if type(value) ~= "table" or value.Kind ~= "Reference" then
		return value
	end

	local v2 = data.ReferenceCache[value]

	if v2 then
		return v2.Value
	end

	local v3 = Paths.Reference(value, data.Options)

	if v3 then
		for ancestor, replacement in data.Replacements do
			if v3 == ancestor then
				v3 = replacement
				break
			elseif v3:IsDescendantOf(ancestor) then
				local v4 = {}
				local v5 = {}

				while v3 and v3 ~= ancestor do
					table.insert(v4, 1, v3.Name)
					table.insert(v5, 1, v3.ClassName)
					v3 = v3.Parent
				end

				v3 = Paths.Walk(replacement, v4, v5)
				break
			end
		end
	end

	v2 = { Value = v3 }
	data.ReferenceCache[value] = v2

	return v2.Value
end

local function cameraState(data, instance)
	local v2 = data.Cameras[instance]

	if v2 then
		return v2
	end

	local values = {}

	for _, v3 in v do
		values[v3] = instance[v3]
	end

	v2 = {
		Target = instance,
		Values = values,
		Fields = {},
		AuthoredFields = {},
		HasPoseTrack = false,
		HasCFrameTrack = false,
		AttachActive = false,
		LookActive = false,
		Owned = false
	}

	data.Cameras[instance] = v2

	return v2
end

local function isLockedRoot(data, bone, rigIndice, model, p: number): boolean
	if not data.LockedInPlace then
		return false
	end

	local v2

	if bone:IsA("Bone") then
		v2 = bone.Parent == model.PrimaryPart
	elseif bone.Part1 == nil or rigIndice.Parents[bone.Part1] == nil then
		v2 = false
	else
		v2 = rigIndice.Parents[bone.Part1].Parent == model.PrimaryPart
	end

	if not v2 then
		return false
	end

	local v3 = if bone:IsA("Bone") then bone.Name else bone.Part1.Name
	local lower = v3:lower()

	for _, v4 in { "torso", "hips", "pelvis", "root", "waist", "body" } do
		if lower:find(v4, 1, true) then
			return true
		end
	end

	return p == 1
end

local function countRootTracks(data, p: string)
	local model = data.Targets[p]
	local rigIndice = data.RigIndices[p]

	if not (model and model:IsA("Model") and rigIndice) then
		return 0
	end

	local count = 0

	for _, track in data.Clip.Tracks do
		if not (track.TargetId == p and track.JointPath) then
			continue
		end

		local instance = rigIndice.Joints[track.JointPath]

		if instance and instance:IsA("Bone") and instance.Parent == model.PrimaryPart then
			count += 1
		elseif instance and instance:IsA("Motor6D") and instance.Part1 then
			local parent = rigIndice.Parents[instance.Part1]

			if parent and parent.Parent == model.PrimaryPart then
				count += 1
			end
		end
	end

	return count
end

local function makeBinding(data, track, model)
	local property = track.Property
	local lockAnchor = nil
	local instance

	if track.Kind == "Motor" or track.Kind == "Bone" then
		if model:IsA("Model") then
			local rigIndice = data.RigIndices[track.TargetId]
			instance = rigIndice and rigIndice.Joints[track.JointPath or ""]

			if instance then
				property = instance:IsA("Bone") and "Transform" or track.Property

				if isLockedRoot(track, instance, rigIndice, model, data.RootCounts[track.TargetId] or 0) then
					lockAnchor = data.Options.LockAnchors and data.Options.LockAnchors[track.Id]

					if not lockAnchor then
						if typeof(track.Default) == "CFrame" then
							lockAnchor = track.Default
						else
							lockAnchor = instance[property]
						end

						diagnose( -- inferred equivalent call
							data,
							"DefaultLockAnchor",
							`Track {track.Id} uses its authored default as its lock anchor`,
							track
						)
					end
				end
			else
				diagnose( -- inferred equivalent call
					data,
					"MissingJoint",
					`Joint {track.JointPath or ""} did not resolve in {model:GetFullName()}`,
					track
				)

				return nil
			end
		else
			diagnose(data, "InvalidRigTarget", `Track {track.Id} expects a Model`, track) -- inferred equivalent call
			return nil
		end
	else
		instance = model
	end

	local result = nil
	local result2 = nil

	if track.Kind == "Action" then
		local success
		success, result2 = pcall(bindAction, data, instance, track.Property)

		if success then
			return {
				Track = track,
				Target = instance,
				Property = property,
				Adapter = result,
				Action = result2,
				Alive = true,
				Captured = false,
				HasLast = false,
				Last = nil,
				Previous = nil,
				LockAnchor = lockAnchor
			}
		end

		diagnose(data, "InvalidAction", tostring(result2), track) -- inferred equivalent call
		return nil
	elseif instance:IsA("Camera") then
		local v2 = cameraState(data, instance)

		if property ~= "AttachToPart" and property ~= "LookAtPart" then
			local success, result3 = pcall(function()
				return instance[property]
			end)

			if success then
				v2.Fields[property] = true

				if v2.Values[property] == nil then
					v2.Values[property] = result3
				end
			else
				diagnose(data, "InvalidProperty", tostring(result3), track) -- inferred equivalent call
				return nil
			end
		end

		if property == "CFrame" or property == "AttachToPart" then
			v2.HasPoseTrack = true
			v2.Fields.CFrame = true
			v2.Fields.CameraType = true

			if property == "CFrame" then
				v2.HasCFrameTrack = true
			end
		elseif property ~= "LookAtPart" then
			v2.AuthoredFields[property] = true
			v2.Fields[property] = true
		end

		result = {
			Get = function()
				return v2.Values[property]
			end,
			Set = function(p)
				v2.Values[property] = p
			end
		}

		return {
			Track = track,
			Target = instance,
			Property = property,
			Adapter = result,
			Action = result2,
			Alive = true,
			Captured = false,
			HasLast = false,
			Last = nil,
			Previous = nil,
			LockAnchor = lockAnchor
		}
	else
		local clone = table.clone(track)
		clone.Property = property
		local definition = data.Definitions[track.TargetId]
		local itemType = definition and definition.ItemType
		local success
		success, result = pcall(function()
			return data.Options.BindProperty and data.Options.BindProperty(instance, clone)
				or Properties.Bind(instance, clone, data.Clip.Profile, itemType)
		end)

		if success then
			local success2, result3 = pcall(result.Get)

			if success2 then
				return {
					Track = track,
					Target = instance,
					Property = property,
					Adapter = result,
					Action = result2,
					Alive = true,
					Captured = false,
					HasLast = false,
					Last = nil,
					Previous = nil,
					LockAnchor = lockAnchor
				}
			end

			diagnose(data, "InvalidProperty", tostring(result3), track) -- inferred equivalent call
			return nil
		end

		diagnose(data, "InvalidProperty", tostring(result), track) -- inferred equivalent call
		return nil
	end
end

local function captureBound(_, state)
	if not state.Alive or state.Captured or state.Target:IsA("Camera") then
		return
	end

	if state.Action then
		state.Captured = true
		return
	end

	if not state.Adapter then
		return
	end

	if state.Adapter.Capture then
		state.Adapter.Capture()
	end

	if state.Target:IsA("Motor6D") and state.Property == "C1" then
		state.CapturedTransform = state.Target.Transform
		state.Target.Transform = CFrame.identity
	end

	state.Captured = true
	state.HasLast = false
	state.Previous = nil
end

local function releaseBound(p, state, flag: boolean)
	local function attempt(callback) -- 4 equivalent calls inferred from this helper
		if callback then
			local success, result = pcall(callback)

			if not success then
				diagnose(p, "RestoreFailed", tostring(result), state.Track) -- inferred equivalent call
			end
		end
	end
	local release = state.Action and state.Action.Release
	attempt(release) -- inferred equivalent call

	if state.Captured and state.Adapter then
		attempt(state.Adapter.Release) -- inferred equivalent call

		local restore = flag and state.Adapter.Restore
		attempt(restore) -- inferred equivalent call
		local fn = state.CapturedTransform and state.Target:IsA("Motor6D") and function()
			state.Target.Transform = state.CapturedTransform
		end
		attempt(fn) -- inferred equivalent call
	end

	state.Captured = false
	state.HasLast = false
	state.Previous = nil
end

local function orderTracks(data)
	table.clear(data.ApplyOrder)

	for i = 1, 2 do
		for k in data.Clip.Tracks do
			local track = data.Tracks[k]

			if not (track and (i == 2) == (track.Target:IsA("Model") and (track.Property == "Scale" or track.Property == "Transparency" or track.Property == "Reflectance"))) then
				continue
			end

			table.insert(data.ApplyOrder, k)
		end
	end
end

function Bindings.New(clip, options, options2)
	local object2 = setmetatable({
		Clip = clip,
		Options = table.clone(options or {}),
		Diagnostics = options2 or {},
		Targets = {},
		Tracks = {},
		ApplyOrder = {},
		ByTrackId = {},
		LooseActions = {},
		RigIndices = {},
		Definitions = {},
		RootCounts = {},
		Cameras = {},
		Locks = {},
		Connections = {},
		Replacements = {},
		ReferenceCache = {},
		CameraEnabled = not options or options.CameraEnabled ~= false,
		Captured = false,
		Destroyed = false,
		Writes = 0,
		LastFrame = -1
	}, Bindings)

	for _, target in clip.Targets do
		object2.Definitions[target.Id] = target
		local model = Paths.Target(target, object2.Options)

		if model then
			object2.Targets[target.Id] = model

			if target.ItemType == "Rig" and model:IsA("Model") then
				local index = Rig.Index(model, clip.Profile)
				object2.RigIndices[target.Id] = index

				for _, diagnostic in index.Diagnostics do
					table.insert(object2.Diagnostics, diagnostic)
				end
			end
		else
			table.insert(object2.Diagnostics, {
				Severity = "Warning",
				Code = "MissingTarget",
				Message = `Target {table.concat(target.Path, ".")} did not resolve`,
				TargetId = target.Id
			})
		end
	end

	for k in object2.RigIndices do
		object2.RootCounts[k] = countRootTracks(object2, k)
	end

	local targetSet = {}

	for k, track in clip.Tracks do
		local target = object2.Targets[track.TargetId]

		if not target then
			continue
		end

		local binding = makeBinding(object2, track, target)
		object2.Tracks[k] = binding

		if not binding then
			continue
		end

		object2.ByTrackId[track.Id] = binding

		if targetSet[binding.Target] then
			continue
		end

		targetSet[binding.Target] = true
		table.insert(object2.Connections, binding.Target.Destroying:Connect(function()
			for _, v2 in object2.ByTrackId do
				if v2.Target == binding.Target then
					v2.Alive = false
				end
			end
		end))
	end

	orderTracks(object2)
	return object2
end

function Bindings:Capture()
	assert(not self.Destroyed, "Bindings have been destroyed")

	if self.Captured then
		return
	end

	if self.CameraEnabled then
		for k in self.Cameras do
			local v2 = object[k]
			assert(v2 == nil or v2 == self, "Another Moonlite session owns this camera")
		end
	end

	self.Captured = true

	for _, v2 in self.ByTrackId do
		captureBound(self, v2)
	end

	if self.CameraEnabled then
		for k, camera in self.Cameras do
			local v2 = object[k]
			assert(v2 == nil or v2 == self, "Another Moonlite session owns this camera")
			local saved = {}

			for k2 in camera.Fields do
				saved[k2] = k[k2]
			end

			camera.Saved = saved
			camera.Owned = true
			object[k] = self
		end
	end
end

function Bindings.Neutralize(p)
	if not p.Captured then
		return
	end

	for _, v2 in p.ByTrackId do
		if v2.Alive and v2.CapturedTransform and v2.Target:IsA("Motor6D") then
			v2.Target.Transform = CFrame.identity
		elseif v2.Alive and v2.Captured and v2.Property == "Transform" and v2.HasLast then
			v2.Target.Transform = v2.Last
		end
	end
end

local function worldValue(object2, track, value)
	local worldTransform = object2.Options.WorldTransform

	if worldTransform and (track.Target:IsA("BasePart") or track.Target:IsA("Model") or track.Target:IsA("Camera")) then
		if (track.Property == "CFrame" or track.Property == "Focus") and typeof(value) == "CFrame" then
			return worldTransform * value
		end

		if track.Property == "Position" and typeof(value) == "Vector3" then
			return worldTransform:PointToWorldSpace(value)
		end
	end

	return value
end

function Bindings:Apply(p, lastFrame: number)
	assert(not self.Destroyed, "Bindings have been destroyed")
	self.ActiveTrack = nil

	for _, v2 in self.ApplyOrder do
		local v3 = p[v2]
		local track = self.Tracks[v2]
		local v4 = track and self.Locks[track.Target]

		if not track or not track.Alive or not track.Adapter or v4 and v4[track.Property] then
			continue
		end

		self.ActiveTrack = track
		local previous = resolveValue(self, v3.Value)

		local v5 = track.Target:IsA("Camera")
			and (track.Property == "CFrame" or track.Property == "AttachToPart" or track.Property == "LookAtPart")

		if not (self.Clip.Profile ~= "Moon34000" or v5 or previous ~= track.Previous) then
			continue
		end

		local last = worldValue(self, track, previous)

		if track.LockAnchor and typeof(last) == "CFrame" then
			local objectSpace = track.LockAnchor:ToObjectSpace(last)
			last = track.LockAnchor * CFrame.new(0, objectSpace.Y, 0) * (objectSpace - objectSpace.Position)
		end

		track.Adapter.Set(last)
		track.Previous = previous
		track.Last = last
		track.HasLast = true
		self.Writes += 1
	end

	self.ActiveTrack = nil
	self.LastFrame = lastFrame
	self:UpdateCameras(true)
end

local function cameraPose(camera)
	if not camera.HasPoseTrack then
		return nil
	end

	local values = camera.Values
	local attachToPart = values.AttachToPart
	local lookAtPart = values.LookAtPart
	local cframe

	if camera.HasCFrameTrack then
		cframe = values.CFrame
	end

	if typeof(attachToPart) == "Instance" and attachToPart:IsA("BasePart") then
		cframe = attachToPart.CFrame
	end

	if typeof(lookAtPart) == "Instance" and lookAtPart:IsA("BasePart") and typeof(cframe) == "CFrame" then
		cframe = CFrame.lookAt(cframe.Position, lookAtPart.Position)
	end

	return if typeof(cframe) == "CFrame" then cframe else nil
end

local function writeCamera(k, camera, cframe: CFrame?)
	if cframe then
		k.CameraType = Enum.CameraType.Scriptable
		k.CFrame = cframe

		for k2 in camera.AuthoredFields do
			if k2 ~= "CameraType" then
				k[k2] = camera.Values[k2]
			end
		end
	else
		for k2 in camera.AuthoredFields do
			k[k2] = camera.Values[k2]
		end
	end
end

function Bindings:UpdateCameras(flag: boolean?)
	if not (self.CameraEnabled and self.Captured) then
		return
	end

	for k, camera in self.Cameras do
		if object[k] ~= self then
			continue
		end

		local values = camera.Values
		local attachToPart = values.AttachToPart
		local lookAtPart = values.LookAtPart
		local attachActive

		if typeof(attachToPart) == "Instance" then
			attachActive = attachToPart:IsA("BasePart")
		else
			attachActive = false
		end

		local lookActive

		if typeof(lookAtPart) == "Instance" then
			lookActive = lookAtPart:IsA("BasePart")
				and (attachActive or camera.HasCFrameTrack and typeof(values.CFrame) == "CFrame")
		else
			lookActive = false
		end

		local v2

		if flag then
			v2 = camera.LookActive and not lookActive

			if not v2 then
				v2 = camera.AttachActive and not (attachActive or lookActive)
			end
		else
			v2 = flag
		end

		local resolvedPose

		if v2 then
			resolvedPose = camera.ResolvedPose
		else
			resolvedPose = cameraPose(camera)
		end

		if not (flag and camera.LookActive) then
			camera.AttachActive = attachActive
		end

		camera.LookActive = lookActive
		camera.ResolvedPose = resolvedPose
		writeCamera(k, camera, resolvedPose)
	end
end

function Bindings.ReapplyCameraOutput(data)
	if not (data.CameraEnabled and data.Captured) then
		return
	end

	for k, camera in data.Cameras do
		if object[k] == data then
			writeCamera(k, camera, camera.ResolvedPose)
		end
	end
end

function Bindings.GetCameraSnapshot(data)
	local cameraSnapshot = {}

	for k, camera in data.Cameras do
		local attachToPart = camera.Values.AttachToPart
		local lookAtPart = camera.Values.LookAtPart
		local v2 = {
			Target = k,
			Frame = data.LastFrame,
			Authored = camera.Values.CFrame,
			Expected = cameraPose(camera),
			Output = camera.ResolvedPose,
			Displayed = k.CFrame,
			AuthoredFieldOfView = camera.Values.FieldOfView,
			FieldOfView = k.FieldOfView,
			Attachment = 0,
			AttachedPart = 0,
			LookAtPart = 0,
			Enabled = 0,
			Owned = 0
		}
		local attachment

		if typeof(attachToPart) == "Instance" and attachToPart:IsA("BasePart") then
			attachment = attachToPart.CFrame
		end

		v2.Attachment = attachment

		v2.AttachedPart = attachToPart
		v2.LookAtPart = lookAtPart
		v2.Enabled = data.CameraEnabled
		v2.Owned = object[k] == data
		table.insert(cameraSnapshot, v2)
	end

	return cameraSnapshot
end

function Bindings:SetCameraEnabled(cameraEnabled: boolean)
	if cameraEnabled == self.CameraEnabled then
		return
	end

	if cameraEnabled and self.Captured then
		for k in self.Cameras do
			assert(object[k] == nil or object[k] == self, "Another Moonlite session owns this camera")
		end
	end

	self.CameraEnabled = cameraEnabled

	for k, camera in self.Cameras do
		if cameraEnabled and self.Captured then
			if not camera.Saved then
				local saved = {}

				for k2 in camera.Fields do
					saved[k2] = k[k2]
				end

				camera.Saved = saved
			end

			object[k] = self
			camera.Owned = true
		elseif object[k] == self then
			object[k] = nil
			camera.Owned = false
		end
	end

	self:UpdateCameras()
end

function Bindings.Dispatch(data, data2)
	local target = data.Targets[data2.TargetId]

	if data2.Kind ~= "Action" then
		return target
	end

	local v2 = data2.TrackId and data.ByTrackId[data2.TrackId]

	if v2 and not v2.Alive then
		return nil
	end

	if v2 then
		target = v2.Target
	end

	local v3 = target and data.Locks[target]

	if v3 then
		local v4 = if v2 then v2.Property else data2.Name

		if v3[v4] then
			return target
		end
	end

	if v2 and v2.Action then
		v2.Action.Dispatch(resolveValue(data, data2.Value))
		return target
	end

	if not (target and not data2.TrackId) then
		return target
	end

	local v4 = data.LooseActions[data2.TargetId]

	if not v4 then
		v4 = {}
		data.LooseActions[data2.TargetId] = v4
	end

	local v5 = v4[data2.Name]

	if not v5 then
		v5 = { Target = target, Adapter = 0 }
		v5.Adapter = bindAction(data, target, data2.Name) -- inferred equivalent call
		v4[data2.Name] = v5
	end

	v5.Adapter.Dispatch(resolveValue(data, data2.Value))

	return target
end

function Bindings:DisableFailedTrack(p, frame: number)
	local activeTrack = self.ActiveTrack

	if activeTrack then
		activeTrack.Alive = false
		diagnose(self, "PropertyWriteFailed", tostring(p), activeTrack.Track, frame) -- inferred equivalent call
	else
		diagnose(self, "PoseApplyFailed", tostring(p), nil, frame) -- inferred equivalent call
		self:SetCameraEnabled(false)
	end

	self.ActiveTrack = nil
end

function Bindings:Release(flag: boolean)
	releaseActions(self)

	for _, v2 in self.ByTrackId do
		releaseBound(self, v2, flag)
	end

	for k, camera in self.Cameras do
		if object[k] == self then
			object[k] = nil
			local success, result = pcall(function()
				if camera.Saved then
					for k2 in camera.Fields do
						k[k2] = camera.Saved[k2]
					end
				end
			end)

			if not success then
				diagnose(self, "CameraRestoreFailed", tostring(result), nil) -- inferred equivalent call
			end
		end

		camera.Owned = false
		camera.Saved = nil
		camera.AttachActive = false
		camera.LookActive = false
	end

	self.Captured = false
end

function Bindings.SetPropertyLocked(data, p, p2: string, flag: boolean)
	assert(not data.Destroyed, "Bindings have been destroyed")
	local v2 = data.Locks[p]

	if not v2 then
		v2 = {}
		data.Locks[p] = v2
	end

	v2[p2] = flag and true or nil

	for _, v3 in data.ByTrackId do
		if not (v3.Target == p and v3.Property == p2) then
			continue
		end

		v3.HasLast = false
		v3.Previous = nil
	end
end

function Bindings.ReplaceTarget(data, p: string, instance, flag: boolean?)
	assert(not data.Destroyed, "Bindings have been destroyed")
	local definition = data.Definitions[p]
	assert(definition, `Unknown target {p}`)
	local target = data.Targets[p]

	if target == instance then
		return
	end

	if instance:IsA("Camera") and data.Captured and data.CameraEnabled then
		assert(object[instance] == nil or object[instance] == data, "Another Moonlite session owns this camera")
	end

	releaseActions(data, p)

	for k, track in data.Clip.Tracks do
		if track.TargetId ~= p then
			continue
		end

		local track2 = data.Tracks[k]

		if track2 then
			releaseBound(data, track2, flag ~= false)
		end

		data.ByTrackId[track.Id] = nil
		data.Tracks[k] = nil
	end

	if target then
		for k, replacement in data.Replacements do
			if replacement == target then
				data.Replacements[k] = instance
			end
		end

		data.Replacements[target] = instance
	end

	data.Targets[p] = instance
	local clone = table.clone(data.Options.Bindings or {})
	clone[p] = instance
	data.Options.Bindings = clone
	local rigIndices = data.RigIndices
	local v2

	if definition.ItemType == "Rig" and instance:IsA("Model") then
		v2 = Rig.Index(instance, data.Clip.Profile)
	end

	rigIndices[p] = v2

	local rigIndice = data.RigIndices[p]
	data.RootCounts[p] = countRootTracks(data, p)

	if rigIndice then
		for _, diagnostic in rigIndice.Diagnostics do
			table.insert(data.Diagnostics, diagnostic)
		end
	end

	table.clear(data.ReferenceCache)

	for k, track in data.Clip.Tracks do
		if track.TargetId ~= p then
			continue
		end

		local binding = makeBinding(data, track, instance)
		data.Tracks[k] = binding

		if not binding then
			continue
		end

		data.ByTrackId[track.Id] = binding

		if data.Captured then
			captureBound(data, binding)
		end
	end

	local targetSet = {}

	for _, v3 in data.ByTrackId do
		if v3.Target:IsA("Camera") then
			targetSet[v3.Target] = true
		end
	end

	for k, camera in data.Cameras do
		if targetSet[k] then
			if data.Captured and data.CameraEnabled and not camera.Owned then
				local saved = {}

				for k2 in camera.Fields do
					saved[k2] = k[k2]
				end

				camera.Saved = saved
				camera.Owned = true
				object[k] = data
			end
		else
			if object[k] == data then
				object[k] = nil
				local success, result = pcall(function()
					if camera.Saved then
						for k2 in camera.Fields do
							k[k2] = camera.Saved[k2]
						end
					end
				end)

				if not success then
					diagnose(data, "CameraRestoreFailed", tostring(result), nil) -- inferred equivalent call
				end
			end

			data.Cameras[k] = nil
		end
	end

	for _, connection in data.Connections do
		connection:Disconnect()
	end

	table.clear(data.Connections)
	local targetSet2 = {}

	for _, v3 in data.ByTrackId do
		if targetSet2[v3.Target] then
			continue
		end

		local target2 = v3.Target
		targetSet2[target2] = true
		table.insert(data.Connections, target2.Destroying:Connect(function()
			for _, v4 in data.ByTrackId do
				if v4.Target == target2 then
					v4.Alive = false
				end
			end
		end))
	end

	for _, v3 in data.ByTrackId do
		v3.HasLast = false
		v3.Previous = nil
	end

	orderTracks(data)
end

function Bindings.GetElements(p)
	local targetSet = {}
	local targets = {}

	for _, target in p.Targets do
		if targetSet[target] then
			continue
		end

		targetSet[target] = true
		table.insert(targets, target)
	end

	return targets
end

function Bindings.GetPoseSnapshot(p)
	local poseSnapshot = {}

	for k, rigIndice in p.RigIndices do
		for k2, parent in rigIndice.Parents do
			table.insert(poseSnapshot, {
				TargetId = k,
				Part = k2,
				Joint = parent.Joint,
				Frame = p.LastFrame,
				Displayed = k2.CFrame,
				Expected = Rig.WorldPose(k2, rigIndice.Parents),
				C1 = parent.Joint.C1,
				Transform = parent.Joint.Transform
			})
		end
	end

	return poseSnapshot
end

function Bindings:Destroy(flag: boolean?)
	if self.Destroyed then
		return
	end

	self.Destroyed = true
	self:Release(flag == true)

	for _, connection in self.Connections do
		connection:Disconnect()
	end

	table.clear(self.Connections)

	table.clear(self.Targets)
	table.clear(self.Tracks)
	table.clear(self.ApplyOrder)
	table.clear(self.ByTrackId)
	table.clear(self.LooseActions)
	table.clear(self.RigIndices)
	table.clear(self.Definitions)
	table.clear(self.RootCounts)
	table.clear(self.Cameras)
	table.clear(self.Locks)
	table.clear(self.Replacements)
	table.clear(self.ReferenceCache)
	self.ActiveTrack = nil

	for k, option in self.Options do
		if not (type(option) == "function" or type(option) == "table" or typeof(option) == "Instance") then
			continue
		end

		self.Options[k] = nil
	end
end

return Bindings