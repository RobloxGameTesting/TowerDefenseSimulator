local LinearValue = {}

local function UDim2Rounded(p, p2, p3, p4)
	return UDim2.new(p, math.round(p2), p3, (math.round(p4)))
end

local function UDimRounded(p, p2)
	return UDim.new(p, (math.round(p2)))
end

function LinearValue.fromValue(object)
	local typeName = typeof(object)

	if typeName == "number" then
		return LinearValue.new(nil, object)
	elseif typeName == "UDim2" then
		return LinearValue.new(UDim2Rounded, object.X.Scale, object.X.Offset, object.Y.Scale, object.Y.Offset)
	elseif typeName == "UDim" then
		return LinearValue.new(UDimRounded, object.Scale, object.Offset)
	elseif typeName == "Vector2" then
		return LinearValue.new(Vector2.new, object.X, object.Y)
	elseif typeName == "Vector3" then
		return LinearValue.new(Vector3.new, object.X, object.Y, object.Z)
	elseif typeName == "Color3" then
		return LinearValue.new(Color3.new, object.R, object.G, object.B)
	elseif typeName == "ColorSequenceKeypoint" then
		return LinearValue.new(ColorSequenceKeypoint.new, object.Time, object.Value)
	elseif typeName == "NumberSequenceKeypoint" then
		return LinearValue.new(NumberSequenceKeypoint.new, object.Time, object.Value, object.Envelope)
	elseif typeName == "NumberRange" then
		return LinearValue.new(NumberRange.new, object.Min, object.Max)
	elseif typeName == "PhysicalProperties" then
		return LinearValue.new(PhysicalProperties.new, object.Density, object.Friction, object.Elasticity)
	elseif typeName == "BrickColor" then
		return LinearValue.new(Color3.new, object.Color.R, object.Color.G, object.Color.B)
	end

	if typeName == "CFrame" then
		local components, v, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11 = object:components()
		return LinearValue.new(CFrame.new, components, v, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11)
	end

	assert(false, "Unsupported type: " .. typeName)
end

function LinearValue.new(ccstr, ...)
	return table.freeze({
		_ccstr = ccstr,
		_value = { ... },
		ToValue = LinearValue.ToValue,
		Lerp = LinearValue.Lerp
	})
end

function LinearValue:ToValue()
	if self._ccstr then
		return self._ccstr(unpack(self._value))
	end

	return unpack(self._value)
end

function LinearValue:Lerp(p, p2)
	local v = {}

	for i = 1, #self._value do
		v[i] = self._value[i] + (p._value[i] - self._value[i]) * p2
	end

	return LinearValue.new(self._ccstr, unpack(v))
end

return LinearValue