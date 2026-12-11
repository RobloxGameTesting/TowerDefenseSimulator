local AssetService = game:GetService("AssetService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local UILabs = require(ReplicatedStorage.Shared.Modules.UILabs)

local isRunning = RunService:IsRunning()
local isServer = RunService:IsServer()

local v = { Troops = true, Enemies = true, LegacyEnemies = true, Units = true }

local guid = HttpService:GenerateGUID(false)

local v2 = false
local v3 = {}

local function getPluginStorage() -- 1 equivalent call inferred from this helper
	local TDS_PLUGIN_PACKAGES = CoreGui:FindFirstChild("TDS_PLUGIN_PACKAGES")

	if not TDS_PLUGIN_PACKAGES then
		TDS_PLUGIN_PACKAGES = Instance.new("Folder")
		TDS_PLUGIN_PACKAGES.Name = "TDS_PLUGIN_PACKAGES"
		TDS_PLUGIN_PACKAGES.Parent = CoreGui
	end

	return TDS_PLUGIN_PACKAGES
end

local function fetchPluginPackage(name: string)
	local storyJanitor = UILabs.getStoryJanitor()
	local pluginStorage = getPluginStorage() -- inferred equivalent call
	pluginStorage:SetAttribute("RunnerID", guid)

	if not v2 then
		v2 = true
		storyJanitor:Add(function()
			task.delay(600, function()
				if pluginStorage:GetAttribute("RunnerID") == guid then
					pluginStorage:Destroy()
				end
			end)
		end)
	end

	if pluginStorage:FindFirstChild(name) then
		return (pluginStorage:FindFirstChild(name))
	end

	if v3[name] then
		return v3[name]:expect()
	end

	local AssetPackages = require(ServerStorage.Server.Data.AssetPackages)
	local assetPackage = AssetPackages[name]

	assert(assetPackage, `Asset Package '{name}' not found`)

	local v4 = TypedPromise.new(function(callback, _, callback2)
		local flag = false
		callback2(function()
			flag = true
		end)

		print(`[DEV PLUGIN ASSET] Downloading asset package '{name}' ({assetPackage.id})`)
		local v4 = AssetService:LoadAssetAsync(assetPackage.id):GetChildren()[1]

		if flag then
			print(`[DEV PLUGIN ASSET] Download of asset package '{name}' was cancelled`)
			v4:Destroy()
		else
			v4.Name = name
			v4.Parent = pluginStorage

			v3[name] = nil
			print(`[DEV PLUGIN ASSET] Finished downloading asset package '{name}'`)
			callback(v4)
		end
	end)

	storyJanitor:Add(function()
		v4:cancel()
	end)

	v3[name] = v4

	return v4:expect()
end

local function fetchFromFolderOrPlugin(assets, childName: string) -- 2 equivalent calls inferred from this helper
	if not isRunning then
		return fetchPluginPackage(childName)
	end

	if assets:WaitForChild(childName) then
		return (assets:WaitForChild(childName))
	end

	return nil
end

local function getAssetFolder(childName: string)
	if isServer and v[childName] then
		return assert(fetchFromFolderOrPlugin(ServerStorage.Assets, childName), `Asset folder '{childName}' not found`) -- inferred equivalent call
	end

	return assert(fetchFromFolderOrPlugin(ReplicatedStorage.Assets, childName), `Asset folder '{childName}' not found`) -- inferred equivalent call
end

return getAssetFolder