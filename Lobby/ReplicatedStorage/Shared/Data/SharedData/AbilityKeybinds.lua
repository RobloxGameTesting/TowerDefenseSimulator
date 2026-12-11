local frozen = table.freeze({
	Enum.KeyCode.F.Name,
	Enum.KeyCode.B.Name,
	Enum.KeyCode.H.Name,
	Enum.KeyCode.J.Name,
	Enum.KeyCode.K.Name,
	Enum.KeyCode.L.Name,
	Enum.KeyCode.O.Name,
	Enum.KeyCode.P.Name,
	Enum.KeyCode.U.Name,
	Enum.KeyCode.M.Name
})

local v = {
	AutomaticPriority = "Automatic",
	["Count"] = #frozen,
	getHotkeySetting = function(p: number)
		return `Ability {p}`
	end,
	getPrioritySetting = function(p: number)
		return `Ability {p} Priority`
	end,
	getDefaultKey = function(p: number)
		return frozen[p]
	end
}

return table.freeze(v)