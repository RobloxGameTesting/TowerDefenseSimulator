local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)

local CrateDisplayName = {}

local function getExplicitDisplayName(p) -- 3 equivalent calls inferred from this helper
	if not p then
		return nil
	end

	local displayName = p.DisplayName

	if type(displayName) == "string" and displayName ~= "" then
		return displayName
	end

	return nil
end

function CrateDisplayName.text(value: string?, p)
	local explicitDisplayName = getExplicitDisplayName(p) -- inferred equivalent call

	if explicitDisplayName then
		return explicitDisplayName
	end

	if value then
		local explicitDisplayName2 = getExplicitDisplayName(Asset("NewCrates", value)) -- inferred equivalent call

		if explicitDisplayName2 then
			return explicitDisplayName2
		end
	end

	return value or "Crate"
end

function CrateDisplayName.withSuffix(p: string?, p2)
	local explicitDisplayName = getExplicitDisplayName(p2) -- inferred equivalent call

	if explicitDisplayName then
		return explicitDisplayName
	end

	local text = CrateDisplayName.text(p, p2)

	if string.find(text, "Crate", 1, true) then
		return text
	end

	return `{text} Crate`
end

return CrateDisplayName