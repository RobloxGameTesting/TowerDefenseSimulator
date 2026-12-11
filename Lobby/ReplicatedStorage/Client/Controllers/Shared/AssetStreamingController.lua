local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InstanceUtil = require(ReplicatedStorage.Shared.Modules.InstanceUtil)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local Promise = require(ReplicatedStorage.Shared.Modules.Typescript.Promise)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local channel = NewNetwork.Channel("AssetStreaming", {
	events = { "requestAsset", "requestAssets", "removeAsset", "removeAssets" }
})

local v = {}
local v2 = {}

local function getStreamingFolder() -- 1 equivalent call inferred from this helper
	return Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Streaming")
end

local function resolveAsset(p: string, flag: boolean?) -- 5 equivalent calls inferred from this helper
	if v[p] then
		return v[p]
	end

	local streamingFolder = getStreamingFolder() -- inferred equivalent call
	local path = InstanceUtil.resolvePath(streamingFolder, p, flag)

	if path then
		v[p] = path
	end

	return path
end

local function trackAsset(p: string, asset, p2: string?) -- 1 equivalent call inferred from this helper
	v[p] = asset
	v2[p] = v2[p] or {}

	if p2 then
		v2[p][p2] = true
	end

	asset.Destroying:Connect(function()
		v[p] = nil
		v2[p] = nil
	end)
end

local function getAsset(p: string, value: string?)
	local v3 = value or "global"
	local v4 = v[p]

	if not v2[p] then
		v2[p] = {}
	end

	v2[p][v3] = true

	if v4 then
		return v4
	end

	channel:fireServer("requestAsset", p)
	local asset = resolveAsset(p, true) -- inferred equivalent call

	if v[p] then
		asset:Destroy()
		return v[p]
	end

	trackAsset(p, asset, v3)

	return asset
end

local function getAssets(items)
	local assets = {}
	local paths = {}
	local v3 = {}

	for k, item in items do
		local path = item.path
		local context = item.context or "global"
		local asset = resolveAsset(path, false) -- inferred equivalent call

		if not v2[path] then
			v2[path] = {}
			v2[path][context] = true
		end

		if asset then
			assets[k] = asset
		else
			if not table.find(paths, path) then
				table.insert(paths, path)
			end

			table.insert(v3, (Promise.new(function(callback)
				local asset2 = resolveAsset(path, true) -- inferred equivalent call
				trackAsset(path, asset2) -- inferred equivalent call
				assets[k] = asset2

				callback(asset2)
			end)))
		end
	end

	if paths[1] then
		channel:fireServer("requestAssets", paths)
	end

	if next(v3) then
		TypedPromise.all(v3):expect()
	end

	return assets
end

local AssetStreamingController = {}
AssetStreamingController.getAsset = getAsset
AssetStreamingController.getAssetAsync = TypedPromise.promisify(getAsset)
AssetStreamingController.getAssets = getAssets
AssetStreamingController.getAssetsAsync = TypedPromise.promisify(getAssets)

function AssetStreamingController.removeAsset(p: string, value: string?)
	local v3 = value or "global"
	local asset = resolveAsset(p, false) -- inferred equivalent call

	if v2[p] then
		v2[p][v3] = nil

		if next(v2[p]) then
			return
		end
	end

	if asset then
		asset:Destroy()
		channel:fireServer("removeAsset", p)
	end
end

function AssetStreamingController.removeAssets(items)
	for _, item in items do
		local path = item.path
		local context = item.context or "global"
		local asset = resolveAsset(path, false) -- inferred equivalent call

		if v2[path] then
			v2[path][context] = nil

			if next(v2[path]) then
				continue
			end
		end

		if asset then
			asset:Destroy()
		end
	end

	channel:fireServer("removeAssets", {})
end

return AssetStreamingController