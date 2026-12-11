local ScaleVisuals = {}

function ScaleVisuals.onAdded(object, p)
	local parameters = p.parameters
	local sizeModifier = parameters and parameters.SizeModifier or 1.5

	if object.ScaleBy then
		object:ScaleBy(sizeModifier, 20, 0.5)
	end

	return { sizeModifier = sizeModifier }
end

function ScaleVisuals.onRemoved(object, _, _)
	if object.ScaleBy then
		object:ScaleBy(1, 20, 0.5)
	end
end

return ScaleVisuals