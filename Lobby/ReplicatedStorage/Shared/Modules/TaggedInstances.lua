return {
	getTaggedInstances = function(folder)
		local descendants = folder:GetDescendants()

		table.insert(descendants, 1, folder)
		local taggedInstances = {}

		for _, descendant in descendants do
			for _, v in descendant:GetTags() do
				if not taggedInstances[v] then
					taggedInstances[v] = {}
				end

				table.insert(taggedInstances[v], descendant)
			end
		end

		return taggedInstances
	end
}