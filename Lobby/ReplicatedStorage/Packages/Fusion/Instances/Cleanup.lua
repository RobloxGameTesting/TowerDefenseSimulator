local parent = script.Parent.Parent
require(parent.PubTypes)

return {
	type = "SpecialKey",
	kind = "Cleanup",
	stage = "observer",
	apply = function(_, p, _, list)
		table.insert(list, p)
	end
}