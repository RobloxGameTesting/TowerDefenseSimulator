return function(serviceName: string)
	local success, result = pcall(function()
		local service = game:GetService(serviceName)
		local _name = service.Name
		return service
	end)

	return success and result or nil
end