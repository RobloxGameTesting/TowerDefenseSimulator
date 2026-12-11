local function getRelativePath(instance, p)
	local v = instance.Name

	while instance.Parent and instance ~= p do
		instance = instance.Parent
		v = instance.Name .. "/" .. v
	end

	if p == nil then
		return "/" .. v
	end

	return v
end

return getRelativePath