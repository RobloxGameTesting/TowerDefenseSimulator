local parentSet = {}

for _, parent in ipairs({ game, script, plugin }) do
	while parent.Parent ~= nil do
		parent = parent.Parent
	end

	parentSet[parent] = true
end

local function isAccessible(descendant): boolean
	for k in pairs(parentSet) do
		if k:IsAncestorOf(descendant) then
			return true
		end
	end

	return false
end

return isAccessible