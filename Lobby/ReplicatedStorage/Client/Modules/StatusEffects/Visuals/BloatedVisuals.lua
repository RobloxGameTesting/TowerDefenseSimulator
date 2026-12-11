local BloatedVisuals = {}

function BloatedVisuals.onAdded(object, _)
	local bloatedScale = object.Replicator and object.Replicator:WaitForState("BloatedScale")

	if not bloatedScale then
		return nil
	end

	if object.ScaleBy then
		object:ScaleBy(bloatedScale)
	end

	return { scale = bloatedScale }
end

function BloatedVisuals.onRemoved(object, _, _)
	if object.ScaleBy then
		object:ScaleBy(1)
	end
end

return BloatedVisuals