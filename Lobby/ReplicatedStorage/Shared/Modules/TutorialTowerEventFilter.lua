local TutorialTowerEventFilter = {}

function TutorialTowerEventFilter.matches(data, p, p2: string, vector3: Vector3?, value: number?): boolean
	if data == nil or data.Owner == nil or data.Owner.PlayerInstance ~= p or data.Name ~= p2 then
		return false
	end

	if vector3 == nil then
		return true
	end

	return typeof(data.Position) == "Vector3" and not ((value or 3) < (data.Position - vector3).Magnitude)
end

function TutorialTowerEventFilter.findMatching(items, p, p2: string, vector3: Vector3?, p3: number?)
	for _, item in items do
		if TutorialTowerEventFilter.matches(item, p, p2, vector3, p3) then
			return item
		end
	end

	return nil
end

return TutorialTowerEventFilter