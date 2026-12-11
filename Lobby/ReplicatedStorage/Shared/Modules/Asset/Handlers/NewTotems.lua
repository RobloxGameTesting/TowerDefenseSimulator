local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local ContentAssets = require(ReplicatedStorage.Shared.Modules.ContentAssets)

local content = Content("Totem")
local contentAssets = ContentAssets("Totems")

local modulesByChildName = {}

return function(childName: string)
	local v = modulesByChildName[childName]

	if v then
		return v
	end

	local module = require(content:WaitForChild(childName))
	module.Model = contentAssets:WaitForChild(childName)

	modulesByChildName[childName] = module

	return module
end