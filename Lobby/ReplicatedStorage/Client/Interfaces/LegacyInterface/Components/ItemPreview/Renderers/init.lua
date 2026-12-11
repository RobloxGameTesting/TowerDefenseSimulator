local modulesByName = {}

for _, moduleScript in ipairs(script:GetChildren()) do
	local name = moduleScript.Name
	local module = require(moduleScript)
	modulesByName[name] = module
end

return function(p)
	return modulesByName[p]
end