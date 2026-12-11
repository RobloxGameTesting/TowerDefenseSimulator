local LiveMessage = { MaxLength = 180 }

function LiveMessage.validate(value)
	if type(value) ~= "string" or not string.find(value, "%S") then
		return "Enter a message."
	end

	local v = utf8.len(value)

	if not v then
		return "Enter a valid text message."
	end

	if LiveMessage.MaxLength < v then
		return `Keep the message within {LiveMessage.MaxLength} characters.`
	end

	return nil
end

return LiveMessage