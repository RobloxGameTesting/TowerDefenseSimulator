local v = newproxy(true)
getmetatable(v).__tostring = function(): string
	return "nil"
end

return v