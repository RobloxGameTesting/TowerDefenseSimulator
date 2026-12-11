return {
	Compile = function(options, p: number)
		local startTime = 0
		local result = {}

		for _, subTitle in options or {} do
			if subTitle.delay then
				startTime += subTitle.delay
			end

			local endTime = startTime + subTitle.lifetime
			table.insert(result, {
				startTime = startTime,
				endTime = endTime,
				startFrame = math.floor(startTime * p + 0.5),
				endFrameExclusive = math.floor(endTime * p + 0.5),
				subTitle = subTitle
			})
			startTime = endTime
		end

		table.sort(result, function(a, b): boolean
			return a.startTime < b.startTime
		end)

		return result
	end
}