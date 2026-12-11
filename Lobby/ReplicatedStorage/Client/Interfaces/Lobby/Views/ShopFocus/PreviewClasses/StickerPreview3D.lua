local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage.Shared.Modules
local Packages = ReplicatedStorage.Packages

require(Modules.Animation)
require(Modules.Maid)
local PreviewBase = require(script.Parent.PreviewBase)
local Promise = require(Packages.Promise)
local Sift = require(Packages.Sift)

local object = setmetatable({}, PreviewBase)
object.__index = object

function object.new(p)
	return (setmetatable(Sift.Dictionary.join(PreviewBase.new(p), { Spawn = object.Spawn }), object))
end

function object.Spawn(object2)
	return Promise.new(function(callback, callback2)
		local v = object2:InitializeHumanoidModel():timeout(3):catch(warn)

		if not v then
			callback2("Failed to initialize humanoid model for StickerPreview3D")
			return
		end

		PreviewBase.TurnTowardsCamera(object2)

		callback(v)
	end)
end

function object.Destroy(p)
	PreviewBase.Destroy(p)
end

return object