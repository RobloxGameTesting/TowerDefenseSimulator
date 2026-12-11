local function stripAnsi(value: string)
	return (string.gsub(value, "[\27\155][][()#;?%d]*[A-PRZcf-ntqry=><~]", ""))
end

return stripAnsi