local color = Color3.fromRGB(255, 0, 0)

return {
	forStats = function(data, value: number?)
		local healthMarkers = {}

		if data.Phase2Threshold then
			healthMarkers.rage = { value = data.Phase2Threshold, color = color }
		end

		if data.RageModePercentage and (value or 1) >= (data.RageModePhase or 1) then
			healthMarkers.rage = { value = data.RageModePercentage, color = color }
		end

		if data.HealthMarkers then
			for k, healthMarker in data.HealthMarkers do
				if not healthMarker.shouldShow or healthMarker.shouldShow() then
					healthMarkers[k] = healthMarker
				end
			end
		end

		return healthMarkers
	end
}