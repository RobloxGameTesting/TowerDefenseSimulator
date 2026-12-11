local v = {
	Up = Vector2.new(0, -1),
	Down = Vector2.new(0, 1),
	Left = Vector2.new(-1, 0),
	Right = Vector2.new(1, 0)
}

local function distance(vector2: Vector3, vector3: Vector3) -- 2 equivalent calls inferred from this helper
	local x = vector2.X
	local x2 = vector3.X
	local y = vector2.Y
	local y2 = vector3.Y

	return (math.sqrt((x2 - x) ^ 2 + (y2 - y) ^ 2))
end

local Stagger = {}

function Stagger.GetPercent(instance, p: string, flag: boolean?)
	local viewportSize = workspace.CurrentCamera.ViewportSize

	local v2 = instance:GetAttribute("BaseAbsPosition")

	if not v2 then
		v2 = instance.AbsolutePosition

		if v2.X ~= 0 and v2.Y ~= 0 then
			instance:SetAttribute("BaseAbsPosition", v2)
		end
	end

	local vector2 = nil

	if flag then
		vector2 = Vector2.new(viewportSize.X / 2, viewportSize.Y / 2)
	elseif p == "Left" then
		vector2 = Vector2.new(viewportSize.X, viewportSize.Y / 2)
	elseif p == "Right" then
		vector2 = Vector2.new(0, viewportSize.Y / 2)
	elseif p == "Up" then
		vector2 = Vector2.new(viewportSize.X / 2, viewportSize.Y)
	elseif p == "Down" then
		vector2 = Vector2.new(viewportSize.X / 2, 0)
	end

	if p == "Up" or p == "Down" then
		return distance(vector2, Vector2.new(vector2.X, v2.Y)) / viewportSize.Y -- inferred equivalent call
	end

	return distance(vector2, Vector2.new(v2.X, vector2.Y)) / viewportSize.X -- inferred equivalent call
end

function Stagger.GetDirection(p: string)
	return v[p]
end

return Stagger