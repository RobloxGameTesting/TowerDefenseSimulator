return {
	escapePatternCharacters = function(value: string)
		return string.gsub(value, "([%(%)%.%%%+%-%*%?%[%^%$])", "%%%1")
	end
}