local frozen = table.freeze({
	Easy = Color3.fromRGB(188, 255, 112),
	Casual = Color3.fromRGB(22, 199, 22),
	Intermediate = Color3.fromRGB(255, 124, 107),
	Molten = Color3.fromRGB(255, 223, 44),
	Fallen = Color3.fromRGB(160, 82, 255),
	Frost = Color3.fromRGB(103, 155, 240)
})
return table.freeze({
	getGameModeColor = function(_, value)
		if type(value) == "string" then
			return frozen[value]
		end

		return nil
	end,
	shouldVoteForMap = function(instance): boolean
		local kind = instance:GetAttribute("Type")
		return instance:GetAttribute("Voting") == true and type(kind) == "string" and kind:lower() == "survival"
	end
})