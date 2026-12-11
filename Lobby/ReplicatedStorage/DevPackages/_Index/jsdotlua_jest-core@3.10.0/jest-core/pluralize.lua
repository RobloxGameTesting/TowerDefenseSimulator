local function pluralize(p: string, p2: number, p3: string)
	return ("%s %s%s"):format(tostring(p2), p, p2 == 1 and "" or p3)
end

return { default = pluralize }