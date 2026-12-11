local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Maid = require(ReplicatedStorage.Shared.Modules.GuiLib.Utilities.Maid)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)

local v = {
	Ambient = true,
	Brightness = true,
	ColorShift_Bottom = true,
	ColorShift_Top = true,
	GlobalShadows = true,
	OutdoorAmbient = true,
	TimeOfDay = true,
	GeographicLatitude = true,
	ClockTime = true,
	FogColor = true,
	FogEnd = true,
	FogStart = true,
	ExposureCompensation = true,
	Outlines = true,
	ShadowSoftness = true,
	EnvironmentDiffuseScale = true,
	EnvironmentSpecularScale = true
}

local value = workspace.Type.Value
local v2 = Maid.new()

local LightingController = {}
LightingController.CurrentProfile = "Default"
LightingController.Profiles = {}

local function awaitMapLoad()
	return Promise.new(function(callback, callback2, callback3)
		local map = workspace:GetAttribute("Map")
		local mapLoadedChangedConnection = nil

		local function resolveIfLoaded(): boolean
			local mapLoaded = workspace:GetAttribute("MapLoaded") == true
			local map2 = workspace:GetAttribute("Map")

			if not mapLoaded then
				return false
			end

			if mapLoadedChangedConnection then
				mapLoadedChangedConnection:Disconnect()
				mapLoadedChangedConnection = nil
			end

			if mapLoaded then
				if map2 == map then
					callback()
				else
					callback2("Map failed to load")
				end
			end

			return true
		end

		if resolveIfLoaded() then
			return
		end

		mapLoadedChangedConnection = workspace:GetAttributeChangedSignal("MapLoaded"):Connect(function()
			resolveIfLoaded()
		end)

		callback3(function()
			if mapLoadedChangedConnection then
				mapLoadedChangedConnection:Disconnect()
				mapLoadedChangedConnection = nil
			end
		end)
	end)
end

local function serializeCurrentProfile()
	local result = {}
	result.Custom = {}

	for k in v do
		result[k] = Lighting[k]
	end

	for _, child in Lighting:GetChildren() do
		if not child:HasTag("DONT_TOUCH") then
			table.insert(result.Custom, child:Clone())
		end
	end

	return result
end

local function serializeProfile(moduleScript)
	local module = require(moduleScript)
	module.Custom = {}

	for _, child in moduleScript:GetChildren() do
		table.insert(module.Custom, child)
	end

	return module
end

local v3 = false
function LightingController.init()
	assert(not v3, "Lighting has already been initialized!")
	v3 = true

	LightingController.Profiles.Default = serializeCurrentProfile()

	Lighting:SetAttribute("Profile", "Default")
	Lighting:GetAttributeChangedSignal("Profile"):Connect(function()
		local profile = Lighting:GetAttribute("Profile")

		if profile == LightingController.CurrentProfile then
			return
		end

		LightingController.ApplyProfile(profile)
	end)

	workspace:GetAttributeChangedSignal("Map"):Connect(function()
		Promise.new(function(callback, callback2, callback3)
			local map = workspace:GetAttribute("Map")
			local mapLoadedChangedConnection = nil

			local function resolveIfLoaded(): boolean
				local mapLoaded = workspace:GetAttribute("MapLoaded") == true
				local map2 = workspace:GetAttribute("Map")

				if not mapLoaded then
					return false
				end

				if mapLoadedChangedConnection then
					mapLoadedChangedConnection:Disconnect()
					mapLoadedChangedConnection = nil
				end

				if mapLoaded then
					if map2 == map then
						callback()
					else
						callback2("Map failed to load")
					end
				end

				return true
			end

			if resolveIfLoaded() then
				return
			end

			mapLoadedChangedConnection = workspace:GetAttributeChangedSignal("MapLoaded"):Connect(function()
				resolveIfLoaded()
			end)

			callback3(function()
				if mapLoadedChangedConnection then
					mapLoadedChangedConnection:Disconnect()
					mapLoadedChangedConnection = nil
				end
			end)
		end):andThen(function()
			LightingController.UpdateDefaultProfile()
		end)
	end)

	if value == "Game" then
		return
	end

	Players.LocalPlayer.CharacterAdded:Connect(function()
		if not LightingController.Profiles.Default or LightingController.CurrentProfile == "Default" then
			return
		end

		LightingController.ApplyProfile("Default")
	end)

	if not ReplicatedStorage.Assets:FindFirstChild("Lighting") then
		return
	end

	local nameSet = {}

	for _, moduleScript in ReplicatedStorage.Assets.Lighting:GetChildren() do
		if moduleScript:IsA("ModuleScript") then
			if LightingController.Profiles[moduleScript.Name] then
				if not nameSet[moduleScript.Name] then
					warn(`WARNING: Profile "{moduleScript.Name}" already exists, others will be ignored.`)
				end

				nameSet[moduleScript.Name] = true
			else
				LightingController.Profiles[moduleScript.Name] = serializeProfile(moduleScript)
			end
		else
			warn(`WARNING: Profile "{moduleScript.Name}" is invalid, it should be a lighting configuration module`)
		end
	end
end

function LightingController.UpdateDefaultProfile()
	local default = LightingController.Profiles.Default

	if default and default.Custom then
		for _, v4 in default.Custom do
			v4:Destroy()
		end

		table.clear(default.Custom)
		default.Custom = nil
	end

	table.clear(default)

	LightingController.Profiles.Default = serializeCurrentProfile()
end

function LightingController.GetCurrentProfile()
	return LightingController.Profiles[LightingController.CurrentProfile]
end

function LightingController.GetProfile(p: string)
	return LightingController.Profiles[p]
end

function LightingController.Apply(currentProfile: string, p, flag: boolean?)
	v2:Sweep()

	local v4 = {}

	for k, v5 in p do
		if not v[k] then
			continue
		end

		v4[k] = Lighting[k]
		Lighting[k] = v5
	end

	local formatted = `{currentProfile:upper()}_LIGHTING`

	if flag then
		local formatted2 = `{(LightingController.CurrentProfile or "DEFAULT"):upper()}_LIGHTING`

		for _, child in Lighting:GetChildren() do
			if child:HasTag(formatted2) then
				child:Destroy()
			end
		end
	end

	v2:Mark(function()
		for k, v5 in v4 do
			Lighting[k] = v5
		end
	end)

	for _, v5 in p.Custom do
		local className = v5.ClassName

		if not (className ~= "BlurEffect" and className ~= "DepthOfFieldEffect" or flag) then
			continue
		end

		for _, child in Lighting:GetChildren() do
			if child:HasTag("DONT_TOUCH") or child.ClassName ~= className or child:HasTag(formatted) then
				continue
			end

			child:Destroy()
		end

		local clone = v5:Clone()
		clone:AddTag(formatted)
		clone.Parent = Lighting
		v2:Mark(clone)
	end

	local currentProfile2 = LightingController.CurrentProfile

	LightingController.CurrentProfile = currentProfile
	Lighting:SetAttribute("Profile", currentProfile)

	return function()
		LightingController.ApplyProfile(currentProfile2, flag)
	end
end

function LightingController.ApplyProfile(p: string, flag: boolean?)
	local profile = LightingController.GetProfile(p)
	assert(profile, `Profile with name "{p}" does not exist`)

	return LightingController.Apply(p, profile, flag)
end

LightingController.SerializeProfile = serializeProfile
LightingController.init()

return LightingController