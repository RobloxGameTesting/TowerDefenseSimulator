local function isSimilar(p, p2): boolean
	return typeof(p) ~= "table" and p == p2
end

return isSimilar