local v = {}

for _, moduleScript in ipairs(script:GetDescendants()) do
	if not moduleScript:IsA("ModuleScript") then
		continue
	end

	local name = moduleScript.Parent.Name
	local modulesByName = v[name]

	if not modulesByName then
		modulesByName = {}
		v[name] = modulesByName
	end

	local name2 = moduleScript.Name
	local module = require(moduleScript)
	modulesByName[name2] = module
end

return function(p, p2)
	local v2 = v[p]

	if v2 then
		return v2[p2]
	end
end