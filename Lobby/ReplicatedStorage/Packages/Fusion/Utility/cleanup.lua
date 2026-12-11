local function cleanup(connection)
	local typeName = typeof(connection)

	if typeName == "Instance" then
		connection:Destroy()
	elseif typeName == "RBXScriptConnection" then
		connection:Disconnect()
	elseif typeName == "function" then
		connection()
	elseif typeName == "table" then
		if typeof(connection.destroy) == "function" then
			connection:destroy()
		elseif typeof(connection.Destroy) == "function" then
			connection:Destroy()
		elseif connection[1] ~= nil then
			for _, v in ipairs(connection) do
				cleanup(v)
			end
		end
	end
end

return cleanup