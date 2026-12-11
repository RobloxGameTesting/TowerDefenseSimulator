local function escapeHTML(value: string)
	return value:gsub("<", "&lt;"):gsub(">", "&gt;")
end

return { default = escapeHTML }