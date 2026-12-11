require(script.Types)

local XmasGifts = {}

for _, moduleScript in script.Templates:GetDescendants() do
	if not moduleScript:IsA("ModuleScript") then
		continue
	end

	local module = require(moduleScript)
	XmasGifts[module.name or moduleScript.Name] = module
end

return XmasGifts