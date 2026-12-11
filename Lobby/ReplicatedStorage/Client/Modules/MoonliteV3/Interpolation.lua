require(script.Parent.Types)

local function discrete(p) -- 1 equivalent call inferred from this helper
	return function(p2, p3, p4)
		local v

		if p == "Moon34000" then
			v = p4 == 1
		else
			v = p4 >= 1
		end

		return if v then p3 else p2
	end
end

local function scalar(p: number, p2: number, p3: number) -- 5 equivalent calls inferred from this helper
	return p + (p2 - p) * p3
end

local Interpolation = {}

function Interpolation.MotorC1(cframe: CFrame, cframe2: CFrame, p: number, cframe3: CFrame)
	return (cframe:ToObjectSpace(cframe3):Lerp(cframe2:ToObjectSpace(cframe3), p) * cframe3:Inverse()):Inverse()
end

function Interpolation.Get(p, p2)
	local typeName = typeof(p)

	if
		typeName == "nil"
		or typeName == "boolean"
		or typeName == "string"
		or typeName == "EnumItem"
		or typeName == "table"
	then
		return discrete(p2), nil -- inferred equivalent call
	end

	if typeName == "number" then
		return function(p3, p4, p5)
			return scalar(p3, p4, p5) -- inferred equivalent call
		end, nil
	end

	if
		typeName == "CFrame"
		or typeName == "Vector2"
		or typeName == "Vector3"
		or typeName == "Color3"
		or typeName == "UDim2"
	then
		return function(p3, p4, p5)
			return p3:Lerp(p4, p5)
		end, nil
	end

	if typeName == "NumberRange" then
		return function(p3, p4, p5)
			return NumberRange.new(scalar(p3.Min, p4.Min, p5)) -- inferred equivalent call
		end, nil
	elseif typeName == "NumberSequence" then
		return function(sequence, sequence2, p3)
			return NumberSequence.new(scalar(sequence.Keypoints[1].Value, sequence2.Keypoints[1].Value, p3)) -- inferred equivalent call
		end, nil
	elseif typeName == "ColorSequence" then
		return function(sequence, sequence2, p3)
			return ColorSequence.new(sequence.Keypoints[1].Value:Lerp(sequence2.Keypoints[1].Value, p3))
		end, nil
	elseif typeName == "UDim" then
		return function(p3, p4, p5)
			return UDim.new(scalar(p3.Scale, p4.Scale, p5), scalar(p3.Offset, p4.Offset, p5)) -- inferred equivalent call
		end, nil
	elseif typeName == "Rect" then
		return function(p3, p4, p5)
			return Rect.new(p3.Min:Lerp(p4.Min, p5), p3.Max:Lerp(p4.Max, p5))
		end, nil
	elseif typeName == "Ray" then
		return function(p3, p4, p5)
			return Ray.new(p3.Origin:Lerp(p4.Origin, p5), p3.Direction:Lerp(p4.Direction, p5))
		end, nil
	end

	return nil, `Unsupported animated value type "{typeName}"`
end

return Interpolation