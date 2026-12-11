local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Content = require(ReplicatedStorage.Shared.Modules.Content)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local CrateData = {}

for _, child in pairs(Content("Crate"):GetChildren()) do
	local name = child.Name
	local asset = Asset("NewCrates", name)

	if not asset then
		continue
	end

	asset.Backup = tbl.freeze(tbl.deepClone(asset))
	asset.Name = name

	CrateData[name] = asset
end

return CrateData