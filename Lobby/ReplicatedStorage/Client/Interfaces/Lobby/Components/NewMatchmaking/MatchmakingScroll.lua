local MatchmakingScroll = {}

function MatchmakingScroll.isRectVisible(vector2: Vector2, vector2_2: Vector2, vector2_3: Vector2, vector2_4: Vector2): boolean
	if vector2_2.X <= 0 or vector2_2.Y <= 0 or vector2_4.X <= 0 or vector2_4.Y <= 0 then
		return false
	end

	local v = vector2 + vector2_2
	local v2 = vector2_3 + vector2_4

	return vector2_3.X < v.X and v2.X > vector2.X and vector2_3.Y < v.Y and v2.Y > vector2.Y
end

function MatchmakingScroll.getTargetCanvasY(p: number, p2: number, p3: number, p4: number, p5: number, value: number?)
	local v = math.max(p4 - p5, 0)
	return (math.clamp(p + p3 - p2 - (value or 0), 0, v))
end

function MatchmakingScroll.getCenteredTargetCanvasY(p: number, p2: number, p3: number, p4: number, p5: number, max: number, value: number?)
	local v = math.max(p5 - max, 0)
	local v2 = math.clamp(value or 0, 0, max)
	local v3 = v2 + (max - v2) / 2
	return (math.clamp(p + p3 - p2 + p4 / 2 - v3, 0, v))
end

return MatchmakingScroll