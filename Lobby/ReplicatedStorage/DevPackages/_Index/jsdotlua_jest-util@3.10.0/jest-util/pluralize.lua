local function pluralize(p: string, p2: number)
	return ("%s %s%s"):format(tostring(p2), p, p2 == 1 and "" or "s")
end

return { default = pluralize }