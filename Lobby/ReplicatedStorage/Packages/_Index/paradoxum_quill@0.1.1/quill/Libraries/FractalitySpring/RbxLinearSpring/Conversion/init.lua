local Color3Luv = require(script.Color3Luv)

return {
	boolean = {
		serialize = function(p)
			if p then
				return { 1 }
			end

			return { 0 }
		end,
		deserialize = function(list): boolean
			return list[1] >= 0.5
		end
	},
	number = {
		serialize = function(p)
			return { p }
		end,
		deserialize = function(list)
			return list[1]
		end
	},
	NumberRange = {
		serialize = function(p)
			return { p.Min, p.Max }
		end,
		deserialize = function(list)
			return NumberRange.new(list[1], list[2])
		end
	},
	UDim = {
		serialize = function(p)
			return { p.Scale, p.Offset }
		end,
		deserialize = function(list)
			return UDim.new(list[1], list[2])
		end
	},
	UDim2 = {
		serialize = function(p)
			return { p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset }
		end,
		deserialize = function(list)
			return UDim2.new(list[1], list[2], list[3], list[4])
		end
	},
	Vector2 = {
		serialize = function(p)
			return { p.X, p.Y }
		end,
		deserialize = function(list)
			return Vector2.new(list[1], list[2])
		end
	},
	Vector3 = {
		serialize = function(data)
			return { data.X, data.Y, data.Z }
		end,
		deserialize = function(list)
			return (Vector3.new(list[1], list[2], list[3]))
		end
	},
	Color3 = { serialize = Color3Luv.rgbToLuv, deserialize = Color3Luv.luvToRgb }
}