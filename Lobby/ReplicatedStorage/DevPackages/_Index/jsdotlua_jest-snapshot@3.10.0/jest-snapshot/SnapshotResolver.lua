local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local err = luaupolyfill.Error
local map = luaupolyfill.Map
local str = luaupolyfill.String

local promise = require(script.Parent.Parent:WaitForChild("promise"))

require(script.Parent.Parent:WaitForChild("jest-types"))

local jestrobloxshared = require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))
local getParent = jestrobloxshared.getParent
local dataModelService = jestrobloxshared.getDataModelService("CoreScriptSyncService")

local createSnapshotResolver
local createDefaultSnapshotResolver
local SnapshotResolver = {
	EXTENSION = "snap",
	DOT_EXTENSION = ".snap",
	isSnapshotPath = function(p: string)
		return str.endsWith(p, ".snap")
	end
}

local v = map.new()

function SnapshotResolver.buildSnapshotResolver(p, _)
	return promise.resolve():andThen(function()
		local rootDir = p.rootDir
		local selected = v:get(rootDir)

		if selected == nil then
			selected = createSnapshotResolver():expect()
		end

		v:set(rootDir, selected)
		return selected
	end)
end

createSnapshotResolver = function()
	return promise.resolve():andThen(function()
		return createDefaultSnapshotResolver()
	end)
end

createDefaultSnapshotResolver = function()
	return {
		resolveSnapshotPath = function(_, instance)
			return {
				getInstance = function()
					local name = instance.Name
					local instance2 = nil
					pcall(function()
						instance2 = instance.Parent.__snapshots__[name .. ".snap"]
					end)
					return instance2
				end,
				getPath = function()
					if not dataModelService then
						error(err("Attempting to save snapshots in an environment where CoreScriptSyncService is inaccessible.\nYou may need to pass in --load.asRobloxScript."))
					end

					local success, result = pcall(function()
						return dataModelService:GetScriptFilePath(instance)
					end)

					if not success then
						if string.find(result, "lacking permission 5") then
							error(err.new(string.format(
								"Could not get a snapshot path for test file '%s'. You may need to pass in --load.asRobloxScript",
								instance.Name
							)))
						else
							error(err.new(string.format(
								"Could not get a snapshot path for test file '%s' because of the following error: %s",
								instance.Name,
								result
							)))
						end
					end

					return ("%s/__snapshots__/%s"):format(getParent(result, 1), instance.Name .. ".snap.lua")
				end
			}
		end
	}
end

return SnapshotResolver