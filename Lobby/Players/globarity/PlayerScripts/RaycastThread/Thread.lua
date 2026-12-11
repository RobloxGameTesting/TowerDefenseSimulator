local SharedTableRegistry = game:GetService("SharedTableRegistry")

script.Parent:BindToMessageParallel("Raycast", function(p: string, p2: string, raycastParams)
	local sharedTable = SharedTableRegistry:GetSharedTable(p)

	if not sharedTable[p2] then
		return
	end

	local startPosition = sharedTable[p2].startPosition
	local direction = sharedTable[p2].direction

	local raycastResult = workspace:Raycast(startPosition, direction, raycastParams)

	SharedTable.update(sharedTable, p2, function(p3)
		p3.hitPosition = raycastResult and raycastResult.Position or nil

		return p3
	end)
end)