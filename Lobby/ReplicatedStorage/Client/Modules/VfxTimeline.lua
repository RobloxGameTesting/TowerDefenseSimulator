local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local TweenService = game:GetService("TweenService")

local VfxTimeline = {}

local v = {}
local function optional(value: string)
	if v[value] ~= nil then
		return v[value] or nil
	end

	local success, result = pcall(function()
		local moduleScript = ReplicatedStorage

		for childName in string.gmatch(value, "[^%.]+") do
			moduleScript = moduleScript and moduleScript:FindFirstChild(childName)
		end

		if moduleScript and moduleScript:IsA("ModuleScript") then
			local module = require(moduleScript)
			return module
		end

		return nil
	end)

	if not success or result == nil then
		result = false
	end

	v[value] = result

	return v[value] or nil
end

local function attribute(instance, attributeName: string, p) -- 21 equivalent calls inferred from this helper
	local attribute2 = instance:GetAttribute(attributeName)
	return if attribute2 == nil then p else attribute2
end

local function isAttributeValue(item): boolean -- 1 equivalent call inferred from this helper
	local typeName = typeof(item)
	return typeName == "number"
		or typeName == "string"
		or typeName == "boolean"
		or typeName == "Vector3"
		or typeName == "Color3"
end

local function setAttributes(instance, items, p: string?)
	for k, item in items do
		if not (type(k) == "string" and k ~= p and isAttributeValue(item)) then -- inferred equivalent call
			continue
		end

		instance:SetAttribute(k, item)
	end
end

function VfxTimeline.build(name: string, p)
	local folder = Instance.new("Folder")
	folder.Name = name
	setAttributes(folder, p, "Events")

	for k, v2 in type(p.Events) ~= "table" and {} or p.Events do
		if type(v2) ~= "table" then
			continue
		end

		local configuration = Instance.new("Configuration")
		configuration.Name = tostring(k)
		setAttributes(configuration, v2, "Tracks")

		for k2, v3 in type(v2.Tracks) ~= "table" and {} or v2.Tracks do
			local keys

			if type(v3) == "table" then
				keys = v3.Keys or v3
			end

			if type(keys) ~= "table" then
				continue
			end

			local configuration2 = Instance.new("Configuration")
			configuration2.Name = tostring(k2)
			configuration2:SetAttribute("Property", v3.Property or tostring(k2))
			configuration2:SetAttribute("Target", v3.Target or "")

			for i, key in ipairs(keys) do
				if type(key) ~= "table" then
					continue
				end

				local configuration3 = Instance.new("Configuration")
				configuration3.Name = i == 1 and "Key" or `Key {i}`
				setAttributes(configuration3, key)
				configuration3.Parent = configuration2
			end

			configuration2.Parent = configuration
		end

		configuration.Parent = folder
	end

	return folder
end

local object = setmetatable({}, { __mode = "k" })
local function asFolder(moduleScript)
	if object[moduleScript] then
		return object[moduleScript]
	end

	if moduleScript:IsA("ModuleScript") then
		local success, result = pcall(require, moduleScript)

		if not success or type(result) ~= "table" then
			warn(`VfxTimeline: {moduleScript:GetFullName()} didn't return a timeline table: {result}`)
			result = {}
		end

		object[moduleScript] = VfxTimeline.build(moduleScript.Name, result)
	else
		if not moduleScript:FindFirstChildWhichIsA("ModuleScript") then
			return moduleScript
		end

		local folder = Instance.new("Folder")
		folder.Name = moduleScript.Name

		for _, child in moduleScript:GetChildren() do
			local clone = asFolder(child):Clone()
			clone.Parent = folder
		end

		object[moduleScript] = folder
	end

	return object[moduleScript]
end

function VfxTimeline.find(value: string)
	local content = ReplicatedStorage:FindFirstChild("Content") or ServerStorage:FindFirstChild("Content")
	local v2 = content and content:FindFirstChild("VfxTimelines")

	for childName in string.gmatch(value, "[^/]+") do
		v2 = v2 and v2:FindFirstChild(childName)
	end

	if v2 then
		return (asFolder(v2))
	end

	return nil
end

local function byTime(p, p2): boolean
	if p.time == p2.time then
		return p.name < p2.name
	end

	return p.time < p2.time
end

function VfxTimeline.parse(instance)
	local events = {}

	for _, configuration in instance:GetChildren() do
		if not (configuration:IsA("Configuration") and type(configuration:GetAttribute("Type")) == "string") then
			continue
		end

		table.insert(events, {
			type = configuration:GetAttribute("Type"),
			time = math.max(tonumber(configuration:GetAttribute("Time")) or 0, 0),
			name = configuration.Name,
			config = configuration
		})
	end

	table.sort(events, byTime)

	local v2 = events[#events]
	return {
		name = instance.Name,
		duration = tonumber(instance:GetAttribute("Duration")) or not v2 and 0 or v2.time,
		events = events
	}
end

function VfxTimeline:fit(duration: number)
	local v2 = duration - self.duration

	for _, event in self.events do
		if event.config:GetAttribute("FromEnd") == true then
			event.time = math.max(event.time + v2, 0)
		end
	end

	table.sort(self.events, byTime)
	self.duration = duration
	return self
end

local function cframeOf(p)
	local instance = p.instance

	if not instance then
		return p.cframe or CFrame.identity
	end

	if instance:IsA("Attachment") then
		return instance.WorldCFrame
	end

	if instance:IsA("BasePart") then
		return instance.CFrame
	end

	if instance:IsA("Model") then
		return instance:GetPivot()
	end

	return p.cframe or CFrame.identity
end

VfxTimeline.cframeOf = cframeOf
local function toAnchors(position, list)
	local typeName = typeof(position)

	if typeName == "Vector3" then
		table.insert(list, { cframe = CFrame.new(position) })
	elseif typeName == "CFrame" then
		table.insert(list, { cframe = position })
	elseif typeName == "Instance" then
		table.insert(list, { instance = position })
	elseif typeName == "table" then
		if position.Model or position.Position then
			toAnchors(position.Model or position.Position, list)
		elseif position.endPosition or position.startPosition then
			toAnchors(position.endPosition or position.startPosition, list)
		else
			for _, v2 in position do
				toAnchors(v2, list)
			end
		end
	end
end

local function lookup(list, value: string)
	for k in string.gmatch(value, "[^%.]+") do
		if type(list) ~= "table" then
			return nil
		end

		local v2 = tonumber(k)

		if v2 and list[k] == nil then
			list = list[v2]
		elseif list[k] == nil and #list > 0 then
			local v3 = {}

			for _, item in list do
				if type(item) == "table" and item[k] ~= nil then
					table.insert(v3, item[k])
				end
			end

			list = v3
		else
			list = list[k]
		end
	end

	return list
end

VfxTimeline.lookup = lookup

function VfxTimeline.resolve(childName: string?, p)
	local model = p.model or p.npc and p.npc.Model
	local v2 = {}

	if childName == nil or childName == "" then
		local primaryPart = model and model.PrimaryPart

		if primaryPart then
			table.insert(v2, { instance = primaryPart })
			return v2
		end
	else
		if string.sub(childName, 1, 1) == "$" then
			toAnchors(lookup(p, string.sub(childName, 2)), v2)
			return v2
		end

		if childName == "Root" then
			if model and model.PrimaryPart then
				table.insert(v2, { instance = model.PrimaryPart })
				return v2
			end
		elseif model then
			local objectValue = model:FindFirstChild(childName, true)

			if objectValue and objectValue:IsA("ObjectValue") then
				objectValue = objectValue.Value
			end

			if objectValue then
				table.insert(v2, { instance = objectValue })
			end
		end
	end

	return v2
end

function VfxTimeline.ease(p: number, p2: string?, value: string?)
	if p2 == "Constant" then
		return if p >= 1 then 1 else 0
	else
		if p2 == nil or p2 == "" or p2 == "Linear" then
			return p
		end

		local success, result = pcall(function()
			return TweenService:GetValue(p, Enum.EasingStyle[p2], Enum.EasingDirection[value or "Out"])
		end)
		return if success then result else p
	end
end

local function blend(value, value2, p: number)
	local typeName = typeof(value)

	if typeName == typeof(value2) then
		if typeName == "number" then
			return value + (value2 - value) * p
		end

		if typeName == "Vector3" or typeName == "Color3" or typeName == "CFrame" or typeName == "UDim2" then
			return value:Lerp(value2, p)
		end

		return if p >= 1 then value2 else value
	else
		return if p >= 1 then value2 else value
	end
end

function VfxTimeline.tracks(instance)
	local result = {}

	for _, configuration in instance:GetChildren() do
		local property = configuration:GetAttribute("Property")

		if not (configuration:IsA("Configuration") and type(property) == "string" and property ~= "") then
			continue
		end

		local keys = {}

		for _, configuration2 in configuration:GetChildren() do
			local value = configuration2:GetAttribute("Value")

			if configuration2:IsA("Configuration") and value ~= nil then
				table.insert(keys, {
					time = math.max(tonumber(configuration2:GetAttribute("Time")) or 0, 0),
					value = value,
					easing = configuration2:GetAttribute("Easing") or "Linear",
					direction = configuration2:GetAttribute("Direction") or "Out"
				})
			end
		end

		table.sort(keys, function(a, b): boolean
			return a.time < b.time
		end)

		if #keys > 0 then
			table.insert(result, {
				property = property,
				target = configuration:GetAttribute("Target") or "",
				keys = keys,
				config = configuration
			})
		end
	end

	table.sort(result, function(a, b): boolean
		return a.config.Name < b.config.Name
	end)

	return result
end

function VfxTimeline.sample(p, p2: number)
	local keys = p.keys

	if #keys == 0 then
		return nil
	end

	if p2 <= keys[1].time then
		return keys[1].value
	end

	for i = 2, #keys do
		local key = keys[i]

		if p2 < key.time then
			local key2 = keys[i - 1]
			local v2 = key.time - key2.time
			local v3 = not (v2 > 0) and 1 or (p2 - key2.time) / v2
			return blend(key2.value, key.value, VfxTimeline.ease(v3, key.easing, key.direction))
		end
	end

	return keys[#keys].value
end

local function tracksLength(items) -- 3 equivalent calls inferred from this helper
	local maxTime = 0

	for _, item in items do
		maxTime = math.max(maxTime, item.keys[#item.keys].time)
	end

	return maxTime
end

VfxTimeline.tracksLength = tracksLength

function VfxTimeline.arcPosition(vector3: Vector3, vector3_2: Vector3, p: number, p2: number)
	return vector3:Lerp(vector3_2, p2) + Vector3.new(0, p * 4 * p2 * (1 - p2), 0)
end

local function bezier(p, p2: number)
	local clone = table.clone(p)

	for i = #clone - 1, 1, -1 do
		for j = 1, i do
			clone[j] = clone[j]:Lerp(clone[j + 1], p2)
		end
	end

	return clone[1]
end

local function bspline(list, value: number)
	local count = #list
	local v2 = math.min(3, count - 1)

	if v2 < 1 then
		return list[1]
	end

	local v3 = count - v2
	local v4 = {}

	for i = 1, count + v2 + 1 do
		v4[i] = math.clamp((i - 1 - v2) / v3, 0, 1)
	end

	local v5 = math.clamp(value, 0, 1)
	local v6 = v2 + 1

	while v6 < count and v4[v6 + 1] <= v5 do
		v6 += 1
	end

	local v7 = {}

	for i = 0, v2 do
		v7[i] = list[v6 - v2 + i]
	end

	for i = 1, v2 do
		for j = v2, i, -1 do
			local v8 = v6 - v2 + j
			local v9 = v4[v8]
			local v10 = v4[v8 + v2 - i + 1]
			local v11 = not (v9 < v10) and 0 or (v5 - v9) / (v10 - v9)
			v7[j] = v7[j - 1]:Lerp(v7[j], v11)
		end
	end

	return v7[v2]
end

local function through(list, value: number)
	local v2 = #list - 1

	if v2 < 1 then
		return list[1]
	end

	local v3 = math.clamp(value, 0, 1) * v2
	local v4 = math.min(math.floor(v3), v2 - 1)
	local v5 = v3 - v4
	local item = list[math.max(v4, 1)]
	local item2 = list[v4 + 1]
	local item3 = list[v4 + 2]
	local item4 = list[math.min(v4 + 3, #list)]
	local v6 = v5 * v5
	local v7 = v5 * v5 * v5

	return (item2 * 2 + (item3 - item) * v5 + (item * 2 - item2 * 5 + item3 * 4 - item4) * v6 + (item2 * 3 - item - item3 * 3 + item4) * v7) * 0.5
end

function VfxTimeline.curve(p: string?, p2, value: number)
	if p == "BSpline" then
		return bspline(p2, value)
	elseif p == "Through" then
		return through(p2, value)
	end

	return bezier(p2, math.clamp(value, 0, 1))
end

function VfxTimeline.pathFrame(vector3: Vector3, vector3_2: Vector3)
	local v2 = (vector3_2 - vector3) * Vector3.new(1, 0, 1)
	local vector = not (v2.Magnitude > 0.001) and Vector3.new(0, 0, -1) or v2.Unit
	return vector, vector:Cross(Vector3.new(0, 1, 0))
end

function VfxTimeline.pathPoint(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3)
	local _, v2 = VfxTimeline.pathFrame(vector3, vector3_2)
	return vector3:Lerp(vector3_2, vector3_3.X) + Vector3.new(0, 1, 0) * vector3_3.Y + v2 * vector3_3.Z
end

function VfxTimeline.curvePoints(instance)
	local v2 = 1
	local attributes = {}

	while typeof(instance:GetAttribute(`P{v2}`)) == "Vector3" do
		table.insert(attributes, instance:GetAttribute(`P{v2}`))
		v2 += 1
	end

	return attributes
end

function VfxTimeline.pathPoints(instance, vector3: Vector3, vector3_2: Vector3, object2)
	local pathFrame, v2 = VfxTimeline.pathFrame(vector3, vector3_2)
	local jitter = instance:GetAttribute("Jitter")
	local result = { vector3 }

	for _, v3 in VfxTimeline.curvePoints(instance) do
		local pathPoint = VfxTimeline.pathPoint(vector3, vector3_2, v3)

		if object2 and typeof(jitter) == "Vector3" then
			pathPoint += pathFrame * object2:NextNumber(-jitter.X, jitter.X) + Vector3.new(0, 1, 0) * object2:NextNumber(-jitter.Y, jitter.Y) + v2 * object2:NextNumber(-jitter.Z, jitter.Z)
		end

		table.insert(result, pathPoint)
	end

	table.insert(result, vector3_2)
	return result
end

local function itemDropTime(vector3: Vector3, vector3_2: Vector3, p: number, p2: number)
	if v["Shared.Modules.ItemDrop"] == nil then
		local v2
		v2 = "Shared.Modules.ItemDrop"
		local success, result = pcall(function()
			local moduleScript = ReplicatedStorage

			for childName in string.gmatch(v2, "[^%.]+") do
				moduleScript = moduleScript and moduleScript:FindFirstChild(childName)
			end

			if moduleScript and moduleScript:IsA("ModuleScript") then
				local module = require(moduleScript)
				return module
			end

			return nil
		end)

		if not success or result == nil then
			result = false
		end

		v["Shared.Modules.ItemDrop"] = result
	end

	local sharedModulesItemDrop = v["Shared.Modules.ItemDrop"] or nil

	if sharedModulesItemDrop then
		return sharedModulesItemDrop.GetTimeToDestinationWithGV(vector3, vector3_2, p, p2)
	end

	local v2 = vector3_2.Y * 2 * p - p * 2 * vector3.Y + p2 * p2

	if v2 < 0 then
		return -(p2 / p)
	end

	return -((math.sqrt(v2) + p2) / p)
end

local function itemDropStep(vector3: Vector3, vector3_2: Vector3, p: number, p2: number, p3: number, p4: number)
	if v["Shared.Modules.ItemDrop"] == nil then
		local v2
		v2 = "Shared.Modules.ItemDrop"
		local success, result = pcall(function()
			local moduleScript = ReplicatedStorage

			for childName in string.gmatch(v2, "[^%.]+") do
				moduleScript = moduleScript and moduleScript:FindFirstChild(childName)
			end

			if moduleScript and moduleScript:IsA("ModuleScript") then
				local module = require(moduleScript)
				return module
			end

			return nil
		end)

		if not success or result == nil then
			result = false
		end

		v["Shared.Modules.ItemDrop"] = result
	end

	local sharedModulesItemDrop = v["Shared.Modules.ItemDrop"] or nil

	if sharedModulesItemDrop then
		return (sharedModulesItemDrop.StepWithGV(vector3, vector3_2, p, p2, p3, p4))
	end

	return (Vector3.new(
		vector3.X + (vector3_2.X - vector3.X) / p4 * p,
		vector3.Y + p3 * p + p2 * 0.5 * p * p,
		vector3.Z + (vector3_2.Z - vector3.Z) / p4 * p
	))
end

local function projectileStats(instance, p)
	local statsPath = instance:GetAttribute("StatsPath")
	local v2 = p.npc and p.npc.Stats

	if type(statsPath) ~= "string" or statsPath == "" or type(v2) ~= "table" then
		return nil
	end

	for k in string.gmatch(statsPath, "[^%.]+") do
		if type(v2) == "table" then
			v2 = v2[k]
		else
			v2 = nil
		end
	end

	return if type(v2) == "table" then v2 else nil
end

function VfxTimeline.flight(instance, vector3: Vector3, vector3_2: Vector3, p, value: number?, p2)
	local v2 = projectileStats(instance, p)
	local function setting(attributeName: string, p3)
		local selected = v2 and v2[attributeName]

		if selected ~= nil then
			return selected
		end

		return attribute(instance, attributeName, p3) -- inferred equivalent call
	end

	local v3 = v2 and v2.Motion

	if v3 == nil then
		local motion = instance:GetAttribute("Motion")
		v3 = motion == nil and "Arc" or motion
	end

	if v3 == "ItemDrop" then
		local v4 = v2 and v2.Gravity

		if v4 == nil then
			local gravity = instance:GetAttribute("Gravity")
			v4 = gravity == nil and -0.9 or gravity
		end

		local v5 = tonumber(v4) or -0.9
		local v6 = v2 and v2.Velocity

		if v6 == nil then
			local velocity = instance:GetAttribute("Velocity")
			v6 = velocity == nil and 3.7 or velocity
		end

		local v7 = tonumber(v6) or 3.7
		local v8 = v2 and v2.DtMultiplier

		if v8 == nil then
			local dtMultiplier = instance:GetAttribute("DtMultiplier")
			v8 = dtMultiplier == nil and 1 or dtMultiplier
		end

		local v9 = math.max(tonumber(v8) or 1, 0.001)
		local v10 = itemDropTime(vector3, vector3_2, v5, v7)

		if v10 ~= v10 or v10 <= 0 then
			v10 = math.max((vector3_2 - vector3).Magnitude, 0.01)
		end

		return {
			duration = v10 / v9,
			at = function(p3: number)
				return itemDropStep(vector3, vector3_2, math.clamp(p3 * v9, 0, v10), v5, v7, v10)
			end
		}
	else
		local v4 = v2 and v2.Speed

		if v4 == nil then
			local speed = instance:GetAttribute("Speed")
			v4 = speed == nil and 0 or speed
		end

		local v5 = tonumber(v4) or 0
		local v6 = tonumber(instance:GetAttribute("TravelTime")) or value or 0.5
		local v7 = v2 and v2.Motion

		if v7 == nil then
			local motion = instance:GetAttribute("Motion")
			v7 = motion == nil and "Arc" or motion
		end

		if v7 == "Curve" then
			local v8 = v2 and v2.Curve

			if v8 == nil then
				local curve = instance:GetAttribute("Curve")
				v8 = curve == nil and "Bezier" or curve
			end

			local pathPoints = VfxTimeline.pathPoints(instance, vector3, vector3_2, p2)
			local ease = instance:GetAttribute("Ease")
			local easeDirection = instance:GetAttribute("EaseDirection")

			if v5 > 0 then
				local total = 0

				for i = 1, 32 do
					local curve = VfxTimeline.curve(v8, pathPoints, i / 32)
					total += (curve - vector3).Magnitude
					vector3 = curve
				end

				v6 = total / v5
			end

			local duration = math.max(v6, 0.01)

			return {
				duration = duration,
				at = function(p3: number)
					local v9 = math.clamp(p3 / duration, 0, 1)
					return VfxTimeline.curve(v8, pathPoints, VfxTimeline.ease(v9, ease, easeDirection))
				end
			}
		else
			if v5 > 0 then
				v6 = (vector3_2 - vector3).Magnitude / v5
			end

			local duration = math.max(v6, 0.01)
			local v8 = v2 and v2.Arc

			if v8 == nil then
				local arc = instance:GetAttribute("Arc")
				v8 = arc == nil and 0 or arc
			end

			local v9 = tonumber(v8) or 0

			return {
				duration = duration,
				at = function(p3: number)
					return VfxTimeline.arcPosition(vector3, vector3_2, v9, (math.clamp(p3 / duration, 0, 1)))
				end
			}
		end
	end
end

function VfxTimeline.shots(instance, p)
	local from = instance:GetAttribute("From")
	local to = instance:GetAttribute("To")
	local cframe = CFrame.new(attribute(instance, "Offset", Vector3.new(0, 0, 0))) -- inferred equivalent call
	local result = {}
	local v2

	if type(to) == "string" and string.sub(to, 1, 1) == "$" then
		v2 = lookup(p, string.sub(to, 2))
	end

	local v3 = {}

	if type(v2) == "table" then
		if typeof(v2.endPosition) == "Vector3" then
			table.insert(v3, v2)
		else
			for _, v4 in v2 do
				if not (type(v4) == "table" and typeof(v4.endPosition) == "Vector3") then
					continue
				end

				table.insert(v3, v4)
			end
		end
	end

	local v4 = (from == nil or from == "") and #v3 ~= 0 and {} or VfxTimeline.resolve(from, p)

	if #v3 > 0 then
		for k, v5 in v3 do
			local v6 = v4[math.min(k, #v4)]
			local from2

			if v6 then
				from2 = (cframeOf(v6) * cframe).Position
			else
				from2 = v5.startPosition or v5.endPosition
			end

			local v7 = { from = from2, to = v5.endPosition, travelTime = tonumber(v5.travelTime) }
			table.insert(result, v7)
		end
	else
		if #v4 == 0 then
			return result
		end

		for k, v5 in VfxTimeline.resolve(to, p) do
			local v6 = v4[math.min(k, #v4)]
			table.insert(result, {
				from = (cframeOf(v6) * cframe).Position,
				to = cframeOf(v5).Position
			})
		end
	end

	return result
end

local function template(instance, childName: string, attributeName: string)
	local child = instance:FindFirstChild(childName)

	if child then
		return child
	end

	local attribute2 = instance:GetAttribute(attributeName)

	if type(attribute2) ~= "string" or attribute2 == "" then
		return nil
	end

	local v2 = ReplicatedStorage:FindFirstChild("Assets")

	for childName2 in string.gmatch(attribute2, "[^/]+") do
		v2 = v2 and v2:FindFirstChild(childName2)
	end

	return v2
end

local function spawnCopy(instance, cframe: CFrame, parent)
	local clone = instance:Clone()

	if clone:IsA("Model") then
		clone:PivotTo(cframe)
		clone.Parent = parent
		return clone
	elseif clone:IsA("BasePart") then
		clone.Anchored = true
		clone.CFrame = cframe
		clone.Parent = parent
		return clone
	else
		local part = Instance.new("Part")
		part.Name = instance.Name
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Transparency = 1
		part.Size = Vector3.new(0.2, 0.2, 0.2)
		part.CFrame = cframe

		if clone:IsA("Attachment") then
			clone.Parent = part
		else
			local attachment = Instance.new("Attachment")
			attachment.Parent = part
			clone.Parent = attachment
		end

		part.Parent = parent
		return part
	end
end

local function setCFrame(root, cframe: CFrame) -- 2 equivalent calls inferred from this helper
	if root:IsA("Model") then
		root:PivotTo(cframe)
	elseif root:IsA("BasePart") then
		root.CFrame = cframe
	end
end

local function effectLifetime(folder, p: number)
	local maxValue = 0

	for _, descendant in folder:GetDescendants() do
		local v2 = (tonumber(descendant:GetAttribute("EmitDelay")) or 0) + (tonumber(descendant:GetAttribute("EmitDuration")) or 0)

		if descendant:IsA("ParticleEmitter") then
			maxValue = math.max(maxValue, v2 + descendant.Lifetime.Max)
		elseif descendant:IsA("Trail") then
			maxValue = math.max(maxValue, v2 + descendant.Lifetime)
		elseif descendant:IsA("Sound") then
			maxValue = math.max(maxValue, v2 + descendant.TimeLength)
		end
	end

	return maxValue + p + 0.25
end

local function toggleEmitters(folder, enabled: boolean)
	if v["Shared.Modules.EmitterManager"] == nil then
		local v2
		v2 = "Shared.Modules.EmitterManager"
		local success, result = pcall(function()
			local moduleScript = ReplicatedStorage

			for childName in string.gmatch(v2, "[^%.]+") do
				moduleScript = moduleScript and moduleScript:FindFirstChild(childName)
			end

			if moduleScript and moduleScript:IsA("ModuleScript") then
				local module = require(moduleScript)
				return module
			end

			return nil
		end)

		if not success or result == nil then
			result = false
		end

		v["Shared.Modules.EmitterManager"] = result
	end

	local sharedModulesEmitterManager = v["Shared.Modules.EmitterManager"] or nil

	if sharedModulesEmitterManager then
		sharedModulesEmitterManager.toggle(folder, enabled)
		return
	end

	for _, effect in folder:GetDescendants() do
		if not (effect:IsA("ParticleEmitter") or effect:IsA("Beam") or effect:IsA("Trail")) then
			continue
		end

		effect.Enabled = enabled
	end
end

local function emit(folder, emitCount: number)
	if emitCount > 0 then
		for _, emitter in folder:GetDescendants() do
			if emitter:IsA("ParticleEmitter") and emitter:GetAttribute("EmitCount") == nil then
				emitter:SetAttribute("EmitCount", emitCount)
			end
		end
	end

	if v["Shared.Modules.EmitterManager"] == nil then
		local v2
		v2 = "Shared.Modules.EmitterManager"
		local success, result = pcall(function()
			local moduleScript = ReplicatedStorage

			for childName in string.gmatch(v2, "[^%.]+") do
				moduleScript = moduleScript and moduleScript:FindFirstChild(childName)
			end

			if moduleScript and moduleScript:IsA("ModuleScript") then
				local module = require(moduleScript)
				return module
			end

			return nil
		end)

		if not success or result == nil then
			result = false
		end

		v["Shared.Modules.EmitterManager"] = result
	end

	local sharedModulesEmitterManager = v["Shared.Modules.EmitterManager"] or nil

	if sharedModulesEmitterManager then
		sharedModulesEmitterManager.manualEmit(folder)
		return
	end

	for _, emitter in folder:GetDescendants() do
		if emitter:IsA("ParticleEmitter") then
			emitter:Emit(tonumber(emitter:GetAttribute("EmitCount")) or 0)
		end
	end
end

local function normalizeSoundId(value)
	if v["Shared.Modules.AudioPreloader"] == nil then
		local v2
		v2 = "Shared.Modules.AudioPreloader"
		local success, result = pcall(function()
			local moduleScript = ReplicatedStorage

			for childName in string.gmatch(v2, "[^%.]+") do
				moduleScript = moduleScript and moduleScript:FindFirstChild(childName)
			end

			if moduleScript and moduleScript:IsA("ModuleScript") then
				local module = require(moduleScript)
				return module
			end

			return nil
		end)

		if not success or result == nil then
			result = false
		end

		v["Shared.Modules.AudioPreloader"] = result
	end

	local sharedModulesAudioPreloader = v["Shared.Modules.AudioPreloader"] or nil

	if sharedModulesAudioPreloader then
		return sharedModulesAudioPreloader.normalizeId(value)
	end

	local v2

	if type(value) == "number" then
		v2 = string.format("%d", value)
	elseif type(value) == "string" then
		v2 = string.match(value, "(%d+)%s*$")
	end

	if v2 and not string.match(v2, "^0+$") then
		return `rbxassetid://{v2}`
	end

	return nil
end

function VfxTimeline.soundIds(folder)
	local soundIds = {}
	local soundIdSet = {}
	local function add(p) -- 3 equivalent calls inferred from this helper
		local soundId = normalizeSoundId(p)

		if soundId and not soundIdSet[soundId] then
			soundIdSet[soundId] = true
			table.insert(soundIds, soundId)
		end
	end

	local function visit(instance)
		if instance:IsA("Sound") then
			add(instance.SoundId) -- inferred equivalent call
		elseif instance:IsA("Configuration") then
			add(instance:GetAttribute("SoundId")) -- inferred equivalent call
			add(instance:GetAttribute("ImpactSoundId")) -- inferred equivalent call

			for _, attributeName in { "EffectPath", "ImpactPath" } do
				local folder2

				if instance:GetAttribute(attributeName) then
					folder2 = template(instance, "", attributeName)
				end

				if not folder2 then
					continue
				end

				visit(folder2)

				for _, descendant in folder2:GetDescendants() do
					visit(descendant)
				end
			end
		end
	end

	visit(folder)

	for _, descendant in folder:GetDescendants() do
		visit(descendant)
	end

	return soundIds
end

local v2 = {}

local function holdAudio(items)
	for _, item in items do
		local v3 = v2[item]

		if v3 and v3.Parent then
			continue
		end

		local vfxTimelinePreload = Instance.new("AudioPlayer")
		vfxTimelinePreload.Name = "VfxTimelinePreload"
		vfxTimelinePreload.Archivable = false
		vfxTimelinePreload.Asset = item
		vfxTimelinePreload.Parent = game:GetService("SoundService")
		v2[item] = vfxTimelinePreload
	end
end

function VfxTimeline.preload(value)
	local v3

	if type(value) == "string" then
		v3 = VfxTimeline.find(value)
	else
		v3 = asFolder(value)
	end

	if not v3 then
		return
	end

	local soundIds = VfxTimeline.soundIds(v3)

	if #soundIds == 0 then
		return
	end

	if v["Shared.Modules.AudioPreloader"] == nil then
		local v4
		v4 = "Shared.Modules.AudioPreloader"
		local success, result = pcall(function()
			local moduleScript = ReplicatedStorage

			for childName in string.gmatch(v4, "[^%.]+") do
				moduleScript = moduleScript and moduleScript:FindFirstChild(childName)
			end

			if moduleScript and moduleScript:IsA("ModuleScript") then
				local module = require(moduleScript)
				return module
			end

			return nil
		end)

		if not success or result == nil then
			result = false
		end

		v["Shared.Modules.AudioPreloader"] = result
	end

	local sharedModulesAudioPreloader = v["Shared.Modules.AudioPreloader"] or nil

	if sharedModulesAudioPreloader then
		sharedModulesAudioPreloader:queue(soundIds)
	end

	holdAudio(soundIds)
end

local class = {}
class.__index = class

local tweenInfo = TweenInfo.new(0)
local tweenInfo2 = TweenInfo.new(0.3)

function class:_report(p, p2)
	warn(`VfxTimeline {self.timeline.name}: {p.type} event "{p.name}" failed: {p2}`)
end

local function animated(root, tracks, clock: number, restore: boolean)
	local moves = false

	for _, item in tracks do
		if moves then
			continue
		end

		if item.property == "Offset" then
			moves = item.target == ""
		else
			moves = false
		end
	end

	return {
		root = root,
		tracks = tracks,
		started = clock,
		restore = restore,
		offset = Vector3.new(0, 0, 0),
		moves = moves,
		bases = {},
		scales = {},
		matches = {}
	}
end

local function targetsOf(state, p: string)
	if p == "" then
		return { state.root }
	end

	local match = state.matches[p]

	if match then
		return match
	end

	local descendants = state.root:GetDescendants()
	table.insert(descendants, 1, state.root)
	local descendants2 = {}

	for _, descendant in descendants do
		if descendant.Name == p or descendant.ClassName == p then
			table.insert(descendants2, descendant)
		end
	end

	state.matches[p] = descendants2
	return descendants2
end

function class:_remember(p, p2: string, p3)
	local v3 = self._originals[p]

	if not v3 then
		v3 = {}
		self._originals[p] = v3
	end

	if v3[p2] == nil then
		v3[p2] = p3
	end
end

function class:_write(state, p: string, p2: string, localTransparencyModifier)
	if p2 == "Offset" and p == "" then
		state.offset = typeof(localTransparencyModifier) ~= "Vector3" and Vector3.new(0, 0, 0)
			or localTransparencyModifier
		return
	end

	for _, folder in targetsOf(state, p) do
		if p2 == "Scale" and type(localTransparencyModifier) == "number" then
			if state.scales[folder] ~= localTransparencyModifier then
				state.scales[folder] = localTransparencyModifier

				local v3 = math.max(localTransparencyModifier, 0.001)

				if folder:IsA("Model") then
					local v4 = state.bases[folder] or folder:GetScale()
					state.bases[folder] = v4

					if state.restore then
						self:_remember(folder, "Scale", v4)
					end

					folder:ScaleTo(v4 * v3)
				elseif folder:IsA("BasePart") then
					local v4 = state.bases[folder] or folder.Size
					state.bases[folder] = v4

					if state.restore then
						self:_remember(folder, "Size", v4)
					end

					folder.Size = v4 * v3
				end
			end
		elseif p2 == "Fade" and type(localTransparencyModifier) == "number" then
			local descendants = folder:GetDescendants()
			table.insert(descendants, folder)

			for _, instance in descendants do
				if not (instance:IsA("BasePart") or instance:IsA("Decal")) then
					continue
				end

				if state.restore then
					self:_remember(instance, "LocalTransparencyModifier", instance.LocalTransparencyModifier)
				end

				instance.LocalTransparencyModifier = localTransparencyModifier
			end
		else
			local success, result = pcall(function()
				return folder[p2]
			end)

			if success and result ~= localTransparencyModifier then
				if state.restore then
					self:_remember(folder, p2, result)
				end

				pcall(function()
					folder[p2] = localTransparencyModifier
				end)
			end
		end
	end
end

function class:_animate(p, p2: number)
	local v3 = p2 - p.started

	if v3 < 0 then
		return
	end

	for _, track in p.tracks do
		local sample = VfxTimeline.sample(track, v3)

		if sample == nil then
			continue
		end

		local success, result = pcall(self._write, self, p, track.target, track.property, sample)

		if success or self._warned[track.config] then
			continue
		end

		self._warned[track.config] = true
		warn(`VfxTimeline {self.timeline.name}: track {track.config:GetFullName()} failed: {result}`)
	end
end

function class:_restoreOriginals()
	for k, original in self._originals do
		for k2, v3 in original do
			local v4 = k2
			local v5 = v3
			pcall(function()
				if v4 == "Scale" then
					k:ScaleTo(v5)
				else
					k[v4] = v5
				end
			end)
		end
	end

	table.clear(self._originals)
end

function class:_own(root, data)
	if v["Client.Modules.TransientVFX"] == nil then
		local v3
		v3 = "Client.Modules.TransientVFX"
		local success, result = pcall(function()
			local moduleScript = ReplicatedStorage

			for childName in string.gmatch(v3, "[^%.]+") do
				moduleScript = moduleScript and moduleScript:FindFirstChild(childName)
			end

			if moduleScript and moduleScript:IsA("ModuleScript") then
				local module = require(moduleScript)
				return module
			end

			return nil
		end)

		if not success or result == nil then
			result = false
		end

		v["Client.Modules.TransientVFX"] = result
	end

	local clientModulesTransientVFX = v["Client.Modules.TransientVFX"] or nil

	if clientModulesTransientVFX then
		clientModulesTransientVFX.track(root, {})
	end

	local tracks = data.tracks or {}
	local fade = data.fade
	local effects = self._effects
	local v3 = {
		root = root,
		spawned = self._clock,
		expires = self._clock + math.max(data.lifetime, fade or 0),
		cframe = data.cframe,
		follow = data.follow,
		offset = data.offset or CFrame.identity,
		fadeStart = 0,
		fade = 0,
		item = 0,
		wobble = 0,
		wobbleSpeed = 0
	}
	local fadeStart

	if fade and fade > 0 then
		fadeStart = self._clock
	end

	v3.fadeStart = fadeStart
	v3.fade = fade
	local v4

	if #tracks > 0 then
		v4 = animated(root, tracks, self._clock, false)
	end

	v3.item = v4
	v3.wobble = data.wobble or 0
	v3.wobbleSpeed = data.wobbleSpeed or 0
	table.insert(effects, v3)
end

local function setFade(folder, localTransparencyModifier: number)
	local descendants = folder:GetDescendants()
	table.insert(descendants, folder)

	for _, instance in descendants do
		if instance:IsA("BasePart") or instance:IsA("Decal") then
			instance.LocalTransparencyModifier = localTransparencyModifier
		end
	end
end

function class:_spawnEffect(p, cframe: CFrame, instance, follow, offset: CFrame?, tracks)
	local v3 = spawnCopy(p, cframe, self._parent)
	local v4 = tonumber(attribute(instance, "Hold", 0)) or 0 -- inferred equivalent call

	if not self._silent then
		emit(v3, tonumber(attribute(instance, "EmitCount", 0)) or 0) -- inferred equivalent call
	end

	if v4 > 0 then
		toggleEmitters(v3, true)
		table.insert(self._timers, {
			at = self._clock + v4,
			run = function()
				toggleEmitters(v3, false)
			end
		})
	end

	local lifetime = tonumber(instance:GetAttribute("Lifetime")) or 0

	if lifetime <= 0 then
		local v5 = effectLifetime(v3, v4)
		lifetime = math.max(v5, tracksLength(tracks or {}) + 0.05) -- inferred equivalent call
	end

	self:_own(v3, {
		lifetime = lifetime,
		cframe = cframe,
		follow = follow,
		offset = offset,
		tracks = tracks,
		wobble = tonumber(instance:GetAttribute("Wobble")) or 0,
		wobbleSpeed = tonumber(instance:GetAttribute("WobbleSpeed")) or 3
	})
end

local function hiddenState(instance): (nil | string, nil | boolean | number)
	if instance:IsA("BasePart") or instance:IsA("Decal") then
		return "LocalTransparencyModifier", 1
	end

	if instance:IsA("ParticleEmitter") or instance:IsA("Beam") or instance:IsA("Trail") or instance:IsA("Light") then
		return "Enabled", false
	end

	return nil, nil
end

function class:_setVisible(folder, flag: boolean)
	local descendants = folder:GetDescendants()
	table.insert(descendants, folder)

	for _, descendant in descendants do
		local v3, v4 = hiddenState(descendant)

		if not v3 then
			continue
		end

		local v5 = self._hidden[descendant]

		if flag then
			if v5 ~= nil then
				self._hidden[descendant] = nil
				descendant[v3] = v5
			end
		else
			if v5 == nil then
				self._hidden[descendant] = descendant[v3]
			end

			descendant[v3] = v4
		end
	end
end

function class:_showHidden()
	for k, v3 in self._hidden do
		k[hiddenState(k)] = v3
	end

	table.clear(self._hidden)
end

function class:_playSound(p, volume: number, playbackSpeed: number, p2)
	if self._silent or p == nil or p == "" or p == 0 then
		return
	end

	local id = normalizeSoundId(p) or p
	local position

	if p2 then
		position = cframeOf(p2).Position
	end

	if v["Shared.Modules.EasySound"] == nil then
		local v3
		v3 = "Shared.Modules.EasySound"
		local success, result = pcall(function()
			local moduleScript = ReplicatedStorage

			for childName in string.gmatch(v3, "[^%.]+") do
				moduleScript = moduleScript and moduleScript:FindFirstChild(childName)
			end

			if moduleScript and moduleScript:IsA("ModuleScript") then
				local module = require(moduleScript)
				return module
			end

			return nil
		end)

		if not success or result == nil then
			result = false
		end

		v["Shared.Modules.EasySound"] = result
	end

	local sharedModulesEasySound = v["Shared.Modules.EasySound"] or nil

	if sharedModulesEasySound then
		sharedModulesEasySound.Play({
			id = id,
			position = position,
			volume = volume,
			playbackSpeed = playbackSpeed,
			audioGroup = "Enemies",
			destroyOnEnd = true,
			timeScaled = self._timeScaled
		})

		return
	end

	local sound = Instance.new("Sound")
	local soundId

	if type(id) == "number" then
		soundId = `rbxassetid://{id}`
	else
		soundId = tostring(id)
	end

	sound.SoundId = soundId

	sound.Volume = volume
	sound.PlaybackSpeed = playbackSpeed
	sound.PlayOnRemove = true
	sound.Parent = workspace
	sound:Destroy()
end

function class:_shake(instance, p: number?)
	if self._silent then
		return
	end

	if v["Client.Modules.Shaker"] == nil then
		local v3
		v3 = "Client.Modules.Shaker"
		local success, result = pcall(function()
			local moduleScript = ReplicatedStorage

			for childName in string.gmatch(v3, "[^%.]+") do
				moduleScript = moduleScript and moduleScript:FindFirstChild(childName)
			end

			if moduleScript and moduleScript:IsA("ModuleScript") then
				local module = require(moduleScript)
				return module
			end

			return nil
		end)

		if not success or result == nil then
			result = false
		end

		v["Client.Modules.Shaker"] = result
	end

	local clientModulesShaker = v["Client.Modules.Shaker"] or nil

	if not clientModulesShaker then
		return
	end

	local duration = instance:GetAttribute("Duration")
	local v3 = tonumber(duration == nil and 0.4 or duration) or 0.4
	local fadeOut = instance:GetAttribute("FadeOut")
	local v4 = tonumber(fadeOut == nil and 0.3 or fadeOut) or 0.3
	local radius = instance:GetAttribute("Radius")
	local radius2 = tonumber(radius == nil and 0 or radius) or 0
	local v5 = nil

	if radius2 > 0 then
		local v6 = VfxTimeline.resolve(instance:GetAttribute("At"), self._context)[1]

		if v6 then
			local instance2 = v6.instance

			if instance2 and instance2:IsA("Attachment") then
				instance2 = instance2.Parent
			end

			v5 = { position = cframeOf(v6).Position, part = 0, radius = 0 }

			if instance:GetAttribute("Follow") ~= true or not (instance2 and instance2:IsA("BasePart")) then
				instance2 = nil
			end

			v5.part = instance2

			v5.radius = radius2
		end
	end

	local strength = instance:GetAttribute("Strength")
	local strength2 = tonumber(strength == nil and 1 or strength) or 1

	local roughness = tonumber(instance:GetAttribute("Roughness"))

	if roughness and roughness <= 0 then
		roughness = nil
	end

	local positionInfluence = instance:GetAttribute("PositionInfluence")
	local rotationInfluence = instance:GetAttribute("RotationInfluence")

	local preset = instance:GetAttribute("Preset")
	local v6

	if p == nil and type(preset) == "string" and preset ~= "" then
		v6 = preset ~= "Custom"
	else
		v6 = false
	end

	local shake

	if v6 then
		shake = clientModulesShaker:ShakePreset(preset, v3, v4, v5)
	else
		local v7

		if p then
			v7 = p
		else
			local magnitude = instance:GetAttribute("Magnitude")
			v7 = tonumber(magnitude == nil and 2 or magnitude) or 2
		end

		local fadeIn = instance:GetAttribute("FadeIn")
		shake = clientModulesShaker:Shake({
			v7,
			roughness or 10,
			tonumber(fadeIn == nil and 0.05 or fadeIn) or 0.05,
			typeof(positionInfluence) ~= "Vector3" and Vector3.new(0.15, 0.15, 0.15) or positionInfluence,
			typeof(rotationInfluence) ~= "Vector3" and Vector3.new(1, 1, 1) or rotationInfluence
		}, v3, v4, v5)
	end

	local shakeInstance = shake and shake.ShakeInstance

	if not shakeInstance then
		return
	end

	if v6 then
		if roughness then
			shakeInstance.Roughness = roughness
		end

		if typeof(positionInfluence) == "Vector3" then
			shakeInstance.PositionInfluence = positionInfluence
		end

		if typeof(rotationInfluence) == "Vector3" then
			shakeInstance.RotationInfluence = rotationInfluence
		end
	end

	shakeInstance:SetScaleMagnitude(strength2)

	table.insert(self._shakes, {
		shake = shake,
		instance = shakeInstance,
		strength = strength2,
		tracks = p ~= nil and {} or VfxTimeline.tracks(instance),
		started = self._clock,
		ends = self._clock + v3 + v4
	})
end

function class:_setVignette(transparency: number?, color: Color3?, tweenInfo3)
	local v3 = self._context.vignetteStore

	if not v3 then
		if v["Client.Interfaces.Stores.Game.VignetteStore"] == nil then
			local v4
			v4 = "Client.Interfaces.Stores.Game.VignetteStore"
			local success, result = pcall(function()
				local moduleScript = ReplicatedStorage

				for childName in string.gmatch(v4, "[^%.]+") do
					moduleScript = moduleScript and moduleScript:FindFirstChild(childName)
				end

				if moduleScript and moduleScript:IsA("ModuleScript") then
					local module = require(moduleScript)
					return module
				end

				return nil
			end)

			if not success or result == nil then
				result = false
			end

			v["Client.Interfaces.Stores.Game.VignetteStore"] = result
		end

		v3 = v["Client.Interfaces.Stores.Game.VignetteStore"] or nil
	end

	if v3 then
		v3.setAnimationData({ transparency = transparency, color = color, tweenInfo = tweenInfo3 })
	end
end

local v3 = {}

function v3.Effect(object2, instance)
	local v4 = template(instance, "Effect", "EffectPath")

	if not v4 then
		return
	end

	local cframe = CFrame.new(attribute(instance, "Offset", Vector3.new(0, 0, 0))) -- inferred equivalent call
	local v5 = attribute(instance, "Follow", false) -- inferred equivalent call
	local tracks = VfxTimeline.tracks(instance)

	for _, v6 in VfxTimeline.resolve(instance:GetAttribute("At"), object2._context) do
		local v7 = cframeOf(v6) * cframe

		if not v5 then
			v6 = nil
		end

		object2:_spawnEffect(v4, v7, instance, v6, cframe, tracks)
	end
end

function v3.Projectile(data, instance)
	local v4 = tonumber(attribute(instance, "Stagger", 0)) or 0 -- inferred equivalent call
	local v5 = tonumber(attribute(instance, "Spread", 0)) or 0 -- inferred equivalent call
	local tracks = VfxTimeline.tracks(instance)

	for k in VfxTimeline.shots(instance, data._context) do
		local function launch()
			local v6 = VfxTimeline.shots(instance, data._context)[k]

			if not v6 then
				return
			end

			local to = v6.to

			if v5 > 0 then
				local number = data._random:NextNumber(0, 6.283185307179586)
				local v7 = v5 * math.sqrt((data._random:NextNumber()))
				to += Vector3.new(math.cos(number) * v7, 0, math.sin(number) * v7)
			end

			local flight = VfxTimeline.flight(instance, v6.from, to, data._context, v6.travelTime, data._random)

			local v7 = template(instance, "Effect", "EffectPath")
			local root

			if v7 then
				root = spawnCopy(v7, CFrame.lookAt(v6.from, to), data._parent)
			end

			if root then
				toggleEmitters(root, true)
			end

			local projectiles = data._projectiles
			local v8 = {
				config = instance,
				root = root,
				flight = flight,
				to = to,
				started = data._clock,
				item = 0
			}
			local v9

			if root and #tracks > 0 then
				v9 = animated(root, tracks, data._clock, false)
			end

			v8.item = v9
			table.insert(projectiles, v8)
		end

		local v6 = (k - 1) * v4

		if v6 <= 0 then
			launch()
		else
			table.insert(data._timers, {
				at = data._clock + v6,
				run = launch
			})
		end
	end
end

function v3.Sound(object2, instance)
	local sound = instance:FindFirstChildWhichIsA("Sound")
	local soundId = instance:GetAttribute("SoundId") or sound and sound.SoundId
	local v4 = tonumber(attribute(instance, "Volume", sound and sound.Volume or 0.5)) or 0.5 -- inferred equivalent call

	local v5 = tonumber(attribute(instance, "Pitch", sound and sound.PlaybackSpeed or 1)) or 1 -- inferred equivalent call

	local at = instance:GetAttribute("At")

	for _, v6 in (at == nil or at == "") and { false } or VfxTimeline.resolve(at, object2._context) do
		object2:_playSound(soundId, v4, v5, v6 or nil)
	end
end

function v3:Shake(p)
	self:_shake(p)
end

function v3:Face(instance)
	local v4 = VfxTimeline.resolve(instance:GetAttribute("Toward"), self._context)[1]

	if not v4 then
		return
	end

	local position = cframeOf(v4).Position
	local v5

	if self._silent then
		v5 = 0
	else
		v5 = tonumber(attribute(instance, "Duration", 0.15)) or 0.15 -- inferred equivalent call
	end

	local npc = self._context.npc

	if npc and type(npc.Face) == "function" then
		local v6

		if v5 > 0 then
			v6 = TweenInfo.new(v5)
		end

		npc:Face(position, v6)
	else
		local model = self._context.model

		if model then
			local pivot = model:GetPivot()
			model:PivotTo(CFrame.lookAt(pivot.Position, (Vector3.new(position.X, pivot.Position.Y, position.Z))))
		end
	end
end

function v3.Animation(p, instance)
	local name = instance:GetAttribute("Name")

	if p._silent or type(name) ~= "string" or name == "" then
		return
	end

	local v4 = tonumber(attribute(instance, "FadeTime", 0.1)) or 0.1 -- inferred equivalent call
	local v5 = tonumber(attribute(instance, "Speed", 1)) or 1 -- inferred equivalent call
	local npc = p._context.npc

	if npc and type(npc._animations) == "table" and npc._animations[name] then
		npc:PlayAnimation(name)
		return
	end

	if npc and type(npc.animations) == "table" and npc.animations[name] and type(npc.playAnimation) == "function" then
		npc:playAnimation(name, v4, v5)
		return
	end

	local model = p._context.model or npc and npc.Model
	local animation = model and model:FindFirstChild(name, true)
	local animationAnimator = npc and npc.AnimationAnimator or model and model:FindFirstChildWhichIsA("Animator", true)

	if animation and animation:IsA("Animation") and animationAnimator then
		animationAnimator:LoadAnimation(animation):Play(v4, 1, v5)
	end
end

function v3.Visibility(object2, instance)
	local part = instance:GetAttribute("Part")

	if type(part) ~= "string" or part == "" then
		return
	end

	local visible = instance:GetAttribute("Visible") == true

	for _, v4 in VfxTimeline.resolve(part, object2._context) do
		if v4.instance then
			object2:_setVisible(v4.instance, visible)
		end
	end
end

function class:_tween(instance, items)
	local tracks = VfxTimeline.tracks(instance)

	if #tracks == 0 then
		return
	end

	local restore = instance:GetAttribute("Restore") ~= false

	for _, item in items do
		local tweens = self._tweens
		local v4 = {
			item = animated(item, tracks, self._clock, restore),
			ends = self._clock + tracksLength(tracks) -- inferred equivalent call
		}
		table.insert(tweens, v4)
	end
end

function v3:Tween(instance)
	local target = instance:GetAttribute("Target")
	local v4 = {}

	if type(target) == "string" and target ~= "" then
		for _, v5 in VfxTimeline.resolve(target, self._context) do
			table.insert(v4, v5.instance)
		end
	else
		table.insert(v4, self._context.model)
	end

	self:_tween(instance, v4)
end

function v3:Camera(p)
	self:_tween(p, { self._context.camera or workspace.CurrentCamera })
end

function v3:Vignette(p)
	local tracks = VfxTimeline.tracks(p)

	if #tracks > 0 then
		local vignettes = self._vignettes
		local v4 = {
			tracks = tracks,
			started = self._clock,
			ends = self._clock + tracksLength(tracks) -- inferred equivalent call
		}
		table.insert(vignettes, v4)
	end
end

local count = 0

function v3:Indicator(instance)
	local store = self._context.areaIndicatorStore

	if not store then
		if v["Client.Interfaces.Stores.Game.AreaIndicatorStore"] == nil then
			local v4
			v4 = "Client.Interfaces.Stores.Game.AreaIndicatorStore"
			local success, result = pcall(function()
				local moduleScript = ReplicatedStorage

				for childName in string.gmatch(v4, "[^%.]+") do
					moduleScript = moduleScript and moduleScript:FindFirstChild(childName)
				end

				if moduleScript and moduleScript:IsA("ModuleScript") then
					local module = require(moduleScript)
					return module
				end

				return nil
			end)

			if not success or result == nil then
				result = false
			end

			v["Client.Interfaces.Stores.Game.AreaIndicatorStore"] = result
		end

		store = v["Client.Interfaces.Stores.Game.AreaIndicatorStore"] or nil
	end

	if not store then
		return
	end

	local v4 = math.max(tonumber(attribute(instance, "Duration", 1)) or 1, 0) -- inferred equivalent call
	local v5 = tonumber(instance:GetAttribute("FillTime")) or 0

	if v5 <= 0 then
		v5 = v4
	end

	local radius = tonumber(attribute(instance, "Radius", 6)) or 6 -- inferred equivalent call
	local color = instance:GetAttribute("Color")

	for _, v6 in VfxTimeline.resolve(instance:GetAttribute("At"), self._context) do
		count += 1
		local formatted = `VfxTimeline_{count}_{instance.Name}`
		local create = store.create
		local v7 = {
			type = "full",
			radius = radius,
			position = cframeOf(v6).Position,
			color3 = 0,
			tweenInfo = 0,
			lifeTime = 0
		}
		local color2

		if typeof(color) == "Color3" then
			color2 = color
		else
			color2 = Color3.fromRGB(255, 205, 40)
		end

		v7.color3 = color2
		local tweenInfo3

		if self._silent then
			tweenInfo3 = tweenInfo
		else
			tweenInfo3 = TweenInfo.new(v5)
		end

		v7.tweenInfo = tweenInfo3
		local lifeTime

		if not self._silent then
			lifeTime = v4
		end

		v7.lifeTime = lifeTime
		create(formatted, v7)

		table.insert(self._indicators, {
			store = store,
			id = formatted,
			ends = self._clock + v4 + 0.3
		})
	end
end

local function boneParentCFrame(bone) -- 1 equivalent call inferred from this helper
	local parent = bone.Parent

	if parent and parent:IsA("Bone") then
		return parent.TransformedWorldCFrame
	end

	if parent and parent:IsA("BasePart") then
		return parent.CFrame
	end

	return nil
end

function v3:Aim(instance)
	local bone = self._context.model
	local part = instance:GetAttribute("Part")

	if bone then
		if type(part) == "string" then
			bone = bone:FindFirstChild(part, true)
		else
			bone = false
		end
	end

	local v4 = VfxTimeline.resolve(instance:GetAttribute("Toward"), self._context)[1]

	if not (bone and bone:IsA("Bone") and v4) then
		return
	end

	local position = bone.TransformedWorldCFrame.Position
	local v5 = math.clamp(tonumber(attribute(instance, "Along", 1)) or 1, 0, 1) -- inferred equivalent call
	local v6 = position:Lerp(cframeOf(v4).Position, v5) + Vector3.new(0, 1, 0) * (tonumber(attribute(instance, "Up", 0)) or 0) - position -- inferred equivalent call
	local magnitude = Vector3.new(v6.X, 0, v6.Z).Magnitude
	local pitch = math.clamp(math.atan2(v6.Y, magnitude), -1.3089969389957472, 1.3089969389957472)

	local bones = {}
	local keep = instance:GetAttribute("Keep")

	if type(keep) == "string" then
		for _, v7 in string.split(keep, ",") do
			local bone2 = bone:FindFirstChild(string.match(v7, "^%s*(.-)%s*$"), true)

			if bone2 and bone2:IsA("Bone") then
				table.insert(bones, bone2)
			end
		end
	end

	for _, v7 in { bone, table.unpack(bones) } do
		local original = self._originals[v7]

		if not (original and original.CFrame) then
			self:_remember(v7, "CFrame", v7.CFrame)
		end
	end

	local duration = math.max(tonumber(attribute(instance, "Duration", 0.3)) or 0.3, 0) -- inferred equivalent call
	local aims = self._aims
	local v7 = {
		bone = bone,
		keep = bones,
		pitch = pitch,
		started = self._clock,
		duration = duration,
		hold = math.max(tonumber(attribute(instance, "Hold", 0)) or 0, 0), -- inferred equivalent call
		back = math.max(tonumber(instance:GetAttribute("Return")) or duration, 0)
	}
	table.insert(aims, v7)
end

function class:_stepAim(data, p: number)
	local v4 = p - data.started
	local v5 = not (data.duration > 0) and 1 or math.clamp(v4 / data.duration, 0, 1)
	local v6 = false

	if data.hold > 0 then
		local v7 = v4 - data.duration - data.hold

		if v7 > 0 then
			local v8 = not (data.back > 0) and 1 or math.clamp(v7 / data.back, 0, 1)
			v5 = math.min(v5, 1 - v8)
			v6 = v8 >= 1
		end
	end

	local ease = VfxTimeline.ease(v5, "Sine", "InOut")

	local bone = data.bone
	local model = self._context.model
	local cframe = boneParentCFrame(bone) -- inferred equivalent call
	local cframe2 = self._originals[bone] and self._originals[bone].CFrame

	if not (model and cframe and cframe2) then
		return true
	end

	local vectorToObjectSpace = cframe:VectorToObjectSpace(model:GetPivot().RightVector)
	local cframe4 = CFrame.new(cframe2.Position) * CFrame.fromAxisAngle(vectorToObjectSpace, data.pitch * ease) * cframe2.Rotation
	bone.CFrame = cframe4

	local transform = bone.Transform
	local v7 = (cframe4 * transform):Inverse() * cframe2 * transform

	for _, v8 in data.keep do
		local cframe3 = self._originals[v8] and self._originals[v8].CFrame

		if cframe3 then
			v8.CFrame = v7 * cframe3
		end
	end

	return v6
end

function class:_land(data)
	local config = data.config
	local v4 = template(config, "Impact", "ImpactPath")

	if v4 then
		self:_spawnEffect(v4, CFrame.new(data.to), config)
	end

	local impactSoundId = config:GetAttribute("ImpactSoundId")

	if impactSoundId then
		self:_playSound(impactSoundId, tonumber(attribute(config, "ImpactVolume", 0.5)) or 0.5, 1, { -- inferred equivalent call
			cframe = CFrame.new(data.to)
		})
	end

	local impactShake = tonumber(config:GetAttribute("ImpactShake"))

	if impactShake and impactShake > 0 then
		self:_shake(config, impactShake)
	end

	if data.root then
		toggleEmitters(data.root, false)
		local fade = tonumber(attribute(config, "FadeOut", 0)) or 0 -- inferred equivalent call
		self:_own(data.root, { lifetime = effectLifetime(data.root, 0), fade = fade })
	end
end

function class:_poseAt(posedAt: number)
	local poseAt = self._silent and self._context.poseAt

	if poseAt and self._posedAt ~= posedAt then
		self._posedAt = posedAt
		local success, result = pcall(poseAt, posedAt)

		if not success then
			warn(`VfxTimeline {self.timeline.name}: posing at {posedAt}s failed: {result}`)
		end
	end
end

function class:_runDue(p: number)
	local events = self.timeline.events

	while true do
		local event = events[self._next]
		local clock = not (event and event.time <= p) and 1e999 or event.time
		local v4 = 1e999
		local v5 = nil

		for k, timer in self._timers do
			if not (timer.at <= p and timer.at < v4) then
				continue
			end

			v4 = timer.at
			v5 = k
		end

		if clock == 1e999 and not v5 then
			break
		end

		self:_poseAt((math.min(clock, v4)))

		if clock <= v4 then
			self._next += 1
			self._clock = clock
			local v6 = v3[event.type]

			if v6 then
				local success, result = pcall(v6, self, event.config)

				if not success then
					self:_report(event, result)
				end
			end
		else
			local v6 = table.remove(self._timers, v5)
			self._clock = v6.at
			local success, result = pcall(v6.run)

			if not success then
				warn(`VfxTimeline {self.timeline.name}: {result}`)
			end
		end
	end
end

function class:Step(p: number)
	if self.finished then
		return
	end

	local v4 = self.elapsed + p
	self.elapsed = v4
	self:_runDue(v4)

	for i = #self._projectiles, 1, -1 do
		local projectile = self._projectiles[i]
		local flight = projectile.flight
		local v5 = math.clamp(v4 - projectile.started, 0, flight.duration)
		local v6 = flight.at(v5)

		if projectile.item then
			self:_animate(projectile.item, v4)
			v6 += projectile.item.offset
		end

		if projectile.root then
			local v7 = flight.at((math.min(v5 + flight.duration * 0.02, flight.duration)))
			local v8 = flight.at((math.max(v5 - flight.duration * 0.02, 0)))

			local root = projectile.root
			local v9

			if (v7 - v8).Magnitude > 0.001 then
				v9 = CFrame.lookAt(v6, v6 + (v7 - v8))
			else
				v9 = CFrame.new(v6)
			end

			setCFrame(root, v9) -- inferred equivalent call
		end

		if not (v4 - projectile.started >= flight.duration) then
			continue
		end

		table.remove(self._projectiles, i)
		self._clock = projectile.started + flight.duration
		local success, result = pcall(self._land, self, projectile)

		if not success then
			warn(`VfxTimeline {self.timeline.name}: impact failed: {result}`)
		end
	end

	self._clock = v4

	for i = #self._effects, 1, -1 do
		local effect = self._effects[i]

		if effect.expires <= v4 or not effect.root.Parent then
			table.remove(self._effects, i)
			effect.root:Destroy()
		else
			if effect.fadeStart then
				setFade(effect.root, math.clamp((v4 - effect.fadeStart) / effect.fade, 0, 1))
			end

			local item = effect.item

			if item then
				self:_animate(item, v4)
			end

			if effect.follow or effect.wobble > 0 or item and item.moves then
				local v5

				if effect.follow then
					v5 = cframeOf(effect.follow) * effect.offset
				else
					v5 = effect.cframe or CFrame.identity
				end

				local v6 = not item and Vector3.new(0, 0, 0) or item.offset

				if effect.wobble > 0 then
					local v7 = (v4 - effect.spawned) * effect.wobbleSpeed
					v6 += Vector3.new(0, math.sin(v7), (math.cos(v7))) * effect.wobble
				end

				setCFrame(effect.root, v5 * CFrame.new(v6)) -- inferred equivalent call
			end
		end
	end

	local v5 = false

	for i = #self._indicators, 1, -1 do
		local indicator = self._indicators[i]

		if indicator.ends <= v4 then
			table.remove(self._indicators, i)
			pcall(indicator.store.remove, indicator.id)
		else
			v5 = true
		end
	end

	for i = #self._aims, 1, -1 do
		local aim = self._aims[i]

		if self:_stepAim(aim, v4) then
			table.remove(self._aims, i)
			local original = self._originals[aim.bone]

			if original and original.CFrame then
				aim.bone.CFrame = original.CFrame
			end

			for _, v6 in aim.keep do
				local original2 = self._originals[v6]

				if original2 and original2.CFrame then
					v6.CFrame = original2.CFrame
				end
			end
		elseif aim.hold > 0 then
			v5 = true
		end
	end

	for _, tween in self._tweens do
		self:_animate(tween.item, v4)
		v5 = v5 or v4 < tween.ends
	end

	for i = #self._shakes, 1, -1 do
		local shake = self._shakes[i]

		if shake.ends <= v4 then
			table.remove(self._shakes, i)
		else
			for _, track in shake.tracks do
				local sample = VfxTimeline.sample(track, v4 - shake.started)

				if track.property == "Strength" and type(sample) == "number" then
					shake.instance:SetScaleMagnitude(shake.strength * sample)
				end
			end
		end
	end

	if #self._vignettes > 0 then
		local v6 = nil
		local v7 = nil

		for _, vignette in self._vignettes do
			v5 = v5 or v4 < vignette.ends

			for _, track in vignette.tracks do
				local sample = VfxTimeline.sample(track, v4 - vignette.started)

				if track.property == "Transparency" and type(sample) == "number" then
					v6 = sample
				elseif track.property == "Color" and typeof(sample) == "Color3" then
					v7 = sample
				end
			end
		end

		if v6 or v7 then
			self._vignetteShown = true
			self:_setVignette(v6, v7, tweenInfo)
		end
	end

	if
		self._next > #self.timeline.events
		and self.timeline.duration <= v4
		and not v5
		and #self._timers == 0
		and #self._projectiles == 0
		and #self._effects == 0
		and #self._shakes == 0
	then
		self:_finish()
	end
end

function class:_putBack(p)
	self:_showHidden()
	self:_restoreOriginals()
	table.clear(self._aims)
	table.clear(self._tweens)
	table.clear(self._vignettes)

	if self._vignetteShown then
		self._vignetteShown = false
		self:_setVignette(1, nil, p)
	end
end

function class:_finish()
	if self.finished then
		return
	end

	self.finished = true
	self:_putBack(tweenInfo2)

	if self._connection then
		self._connection:Disconnect()
		self._connection = nil
	end

	local waiting = self._waiting
	self._waiting = {}

	for _, callback in waiting do
		task.spawn(callback)
	end
end

function class:_clear(p)
	for _, effect in self._effects do
		effect.root:Destroy()
	end

	for _, projectile in self._projectiles do
		if projectile.root then
			projectile.root:Destroy()
		end
	end

	for _, shake in self._shakes do
		pcall(shake.shake.Stop, shake.shake, 0)
	end

	for _, indicator in self._indicators do
		pcall(indicator.store.remove, indicator.id)
	end

	table.clear(self._indicators)

	table.clear(self._effects)
	table.clear(self._projectiles)
	table.clear(self._timers)
	table.clear(self._shakes)
	self:_putBack(p)
end

function class:Stop()
	self:_clear(tweenInfo2)
	self._next = #self.timeline.events + 1
	self:_finish()
end

function class:Seek(p: number)
	local v4 = math.max(p, 0)

	if v4 < self.elapsed - 1e-6 or self.finished then
		self:_clear(tweenInfo)
		self.finished = false
		self.elapsed = 0
		self._clock = 0
		self._next = 1
		self._random = Random.new(self._seed)
	end

	local silent = self._silent
	self._silent = true
	self._posedAt = nil
	self:Step(v4 - self.elapsed)

	self:_poseAt(v4)
	self._silent = silent
end

function class:Wait()
	if not self.finished then
		table.insert(self._waiting, coroutine.running())
		coroutine.yield()
	end
end

local function currentTimeScale() -- 1 equivalent call inferred from this helper
	if v["Shared.Modules.GameState"] == nil then
		local v4
		v4 = "Shared.Modules.GameState"
		local success, result = pcall(function()
			local moduleScript = ReplicatedStorage

			for childName in string.gmatch(v4, "[^%.]+") do
				moduleScript = moduleScript and moduleScript:FindFirstChild(childName)
			end

			if moduleScript and moduleScript:IsA("ModuleScript") then
				local module = require(moduleScript)
				return module
			end

			return nil
		end)

		if not success or result == nil then
			result = false
		end

		v["Shared.Modules.GameState"] = result
	end

	local sharedModulesGameState = v["Shared.Modules.GameState"] or nil

	if not sharedModulesGameState then
		return 1
	end

	local state = sharedModulesGameState.State
	return state and state.TimeScale or sharedModulesGameState.TimeScale or 1
end

function VfxTimeline.play(value, options)
	local v4

	if type(value) == "string" then
		v4 = VfxTimeline.find(value)
	else
		v4 = asFolder(value)
	end

	if not v4 then
		error(`VfxTimeline: no timeline at "{value}"`, 2)
	end

	local context = options or {}

	if not context.model and context.npc then
		context.model = context.npc.Model
	end

	VfxTimeline.preload(v4)
	local timeScaled

	if context.timeScaled == false then
		timeScaled = false
	else
		timeScaled = not context.npc or context.npc.TimeScaled ~= false
	end

	local seed = context.seed or Random.new():NextInteger(1, 1073741824)

	local parsed = VfxTimeline.parse(v4)
	local duration = tonumber(context.duration)

	if duration then
		VfxTimeline.fit(parsed, duration)
	end

	local object2 = setmetatable({
		timeline = parsed,
		elapsed = 0,
		finished = false,
		_context = context,
		_parent = context.parent or workspace:FindFirstChild("Trash") or workspace.CurrentCamera,
		_timeScaled = timeScaled,
		_seed = seed,
		_random = Random.new(seed),
		_silent = context.silent == true,
		_clock = 0,
		_next = 1,
		_timers = {},
		_projectiles = {},
		_effects = {},
		_tweens = {},
		_shakes = {},
		_vignettes = {},
		_vignetteShown = false,
		_indicators = {},
		_aims = {},
		_originals = {},
		_hidden = {},
		_warned = {},
		_waiting = {}
	}, class)

	if not context.manual then
		object2._connection = RunService.Heartbeat:Connect(function(dt)
			if timeScaled then
				dt *= currentTimeScale() -- inferred equivalent call
			end

			object2:Step(dt)
		end)
	end

	object2:Step(0)
	return object2
end

return VfxTimeline