local Effects = {}

for _, moduleScript in ipairs(script:GetDescendants()) do
	if moduleScript:IsA("ModuleScript") then
		rawset(Effects, moduleScript.Name:lower(), require(moduleScript))
	end
end

return Effects