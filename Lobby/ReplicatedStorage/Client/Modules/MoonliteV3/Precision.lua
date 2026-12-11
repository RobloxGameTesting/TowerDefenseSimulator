local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local Container = require(script.Parent.Container)
local PrecisionState = require(script.Parent.PrecisionState)

local VALUE_ATTRIBUTE = PrecisionState.VALUE_ATTRIBUTE
local Precision = {
	["IsReady"] = nil,
	IsReady = PrecisionState.IsReady,
	WaitForReady = function(p, p2: number?): boolean
		local v = p2 == nil and 30 or p2

		local v2 = type(v) == "number" and v == v and v >= 0 and v < 1e999
		assert(v2, "Precision readiness timeout must be finite and nonnegative")

		local v3 = os.clock() + v

		while not PrecisionState.IsReady(p) do
			if p.Parent == nil or v3 <= os.clock() then
				return false
			end

			task.wait()
		end

		return true
	end
}

local function stringArray(list): boolean
	if type(list) ~= "table" or #list == 0 then
		return false
	end

	for _, item in list do
		if type(item) ~= "string" or item == "" then
			return false
		end
	end

	return true
end

local function validMetadata(result): boolean
	if type(result) ~= "table" or type(result.Items) ~= "table" or type(result.Information) ~= "table" then
		return false
	end

	local length = result.Information.Length

	if type(length) ~= "number" or length ~= length or length < 0 or length >= 1e999 then
		return false
	end

	for _, item in result.Items do
		local path

		if type(item) == "table" then
			path = item.Path
		end

		if
			type(path) ~= "table"
			or type(path.ItemType) ~= "string"
			or path.ItemType == ""
			or not (stringArray(path.InstanceNames) and stringArray(path.InstanceTypes))
		then
			return false
		end
	end

	return true
end

local function resolveAssetPath(asset, list)
	for i = 1, #list do
		local v = asset

		for j = i, #list do
			v = v and v:FindFirstChild(list[j])
		end

		if v then
			return v
		end
	end

	return nil
end

local function isFrameName(name: string): boolean -- 2 equivalent calls inferred from this helper
	local v = tonumber(name)
	return v ~= nil and v >= 0 and v < 1e999 and v % 1 == 0
end

local function hasNamedJointKeys(folder): boolean
	if not folder:IsA("Folder") or folder.Name == "" or folder.Name:find(".", 1, true) then
		return false
	end

	for _, folder2 in folder:GetChildren() do
		if not (folder2:IsA("Folder") and isFrameName(folder2.Name)) then -- inferred equivalent call
			continue
		end

		local values = folder2:FindFirstChild("Values")

		if not (values and values:IsA("Folder")) then
			continue
		end

		for _, cframeValue in values:GetChildren() do
			if cframeValue:IsA("CFrameValue") and isFrameName(cframeValue.Name) then -- inferred equivalent call
				return true
			end
		end
	end

	return false
end

local function preparedReference(parent, name: string, p) -- 2 equivalent calls inferred from this helper
	local v = parent:FindFirstChild(name)
	assert(v == nil or v:IsA("ObjectValue"), "Invalid Moonlite preparation identity marker")

	if not v then
		v = Instance.new("ObjectValue")
		v.Name = name
		v.Parent = parent
	end

	v.Value = p
end

function Precision.Prepare(instance)
	assert(
		not RunService:IsRunning() or RunService:IsServer(),
		"Prepare camera precision on the server before replication, or in Studio edit mode"
	)

	instance:SetAttribute(PrecisionState.VERSION_ATTRIBUTE, nil)
	instance:SetAttribute(PrecisionState.COUNT_ATTRIBUTE, nil)
	local guid = HttpService:GenerateGUID(false)
	instance:SetAttribute(PrecisionState.GENERATION_ATTRIBUTE, guid)
	local scene = instance:FindFirstChild("Scene")
	local asset = instance:FindFirstChild("Asset")

	if not (scene and scene:IsA("StringValue")) then
		return 0
	end

	local value = scene.Value
	local function current(): boolean -- 2 equivalent calls inferred from this helper
		return instance:GetAttribute(PrecisionState.GENERATION_ATTRIBUTE) == guid
			and instance:FindFirstChild("Scene") == scene
			and instance:FindFirstChild("Asset") == asset
			and scene.Value == value
	end

	if Container.IsContainer(scene) then
		Container.Read(scene)

		if not current() then -- inferred equivalent call
			return 0
		end

		preparedReference(instance, PrecisionState.SCENE_REFERENCE_NAME, scene) -- inferred equivalent call
		preparedReference(instance, PrecisionState.ASSET_REFERENCE_NAME, asset) -- inferred equivalent call
		scene:SetAttribute(PrecisionState.HEADER_ATTRIBUTE, value)
		scene:SetAttribute(PrecisionState.GENERATION_ATTRIBUTE, guid)
		instance:SetAttribute(PrecisionState.ASSET_REQUIRED_ATTRIBUTE, asset ~= nil)
		instance:SetAttribute(PrecisionState.COUNT_ATTRIBUTE, 0)
		instance:SetAttribute(PrecisionState.VERSION_ATTRIBUTE, PrecisionState.Version)
		return 0
	else
		if not asset then
			return 0
		end

		local success, result = pcall(HttpService.JSONDecode, HttpService, value)

		if not (success and validMetadata(result)) then
			return 0
		end

		local set = {}
		local set2 = {}

		for k, item in result.Items do
			local path = item.Path
			local instanceTypes = path and path.InstanceTypes
			local child = scene:FindFirstChild((tostring(k)))

			if not (child and instanceTypes and instanceTypes[#instanceTypes] == "Camera") then
				continue
			end

			set[child] = true

			for _, childName in { "AttachToPart", "LookAtPart" } do
				local folder = child:FindFirstChild(childName)

				for _, objectValue in not folder and {} or folder:GetDescendants() do
					if not objectValue:IsA("ObjectValue") then
						continue
					end

					local v = objectValue.Value
					local moonliteReferencePath = objectValue:GetAttribute("MoonliteReferencePath")

					if typeof(moonliteReferencePath) == "string" then
						local success2, result2 = pcall(HttpService.JSONDecode, HttpService, moonliteReferencePath)
						v = success2 and type(result2) == "table" and resolveAssetPath(asset, result2) or v
					end

					if v then
						set2[v] = true
					end
				end
			end
		end

		for k, item in result.Items do
			local path = item.Path
			local instanceNames = path and path.InstanceNames
			local child = scene:FindFirstChild((tostring(k)))

			if not (child and instanceNames) then
				continue
			end

			local assetPath = resolveAssetPath(asset, instanceNames)
			local v

			if path.ItemType == "Rig" then
				v = instanceNames[#instanceNames]:upper():find("CAMERA", 1, true) ~= nil
			else
				v = false
			end

			for k2 in set2 do
				if assetPath and (k2 == assetPath or k2:IsDescendantOf(assetPath)) then
					v = true
					break
				end
			end

			if v then
				set[child] = true
			elseif path.ItemType == "Rig" then
				local rig = child:FindFirstChild("Rig")
				local v2 = rig and rig:FindFirstChild("_joint") == nil

				for _, v3 in not rig and {} or rig:GetChildren() do
					local hier = v3:FindFirstChild("_hier")
					local v4

					if v3.Name == "_joint" then
						v4 = hier and hier:IsA("StringValue")

						if v4 then
							if hier.Value == "" then
								v4 = false
							else
								v4 = not hier.Value:find(".", 1, true)
							end
						end
					else
						v4 = false
					end

					if v4 or v2 and hasNamedJointKeys(v3) then
						set[v3] = true
					end
				end
			end
		end

		local v = os.clock() + 0.008
		local count = 0

		for folder in set do
			for _, cframeValue in folder:GetDescendants() do
				if cframeValue:IsA("CFrameValue") then
					cframeValue:SetAttribute(
						VALUE_ATTRIBUTE,
						HttpService:JSONEncode({ cframeValue.Value:GetComponents() })
					)

					count += 1
				end

				if not (v <= os.clock()) then
					continue
				end

				task.wait()
				v = os.clock() + 0.008
			end
		end

		if not current() then -- inferred equivalent call
			return 0
		end

		instance:SetAttribute(PrecisionState.COUNT_ATTRIBUTE, count)
		instance:SetAttribute(PrecisionState.VERSION_ATTRIBUTE, PrecisionState.Version)
		return count
	end
end

return Precision