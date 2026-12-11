local AdidasEventConfig = {}
AdidasEventConfig.PromptSeenFlag = "AdidasEventPromptSeen"
AdidasEventConfig.CompletionBadgeIds = {
	2738733646415102,
	1688639168144603,
	2470832434484980,
	1046112820155060,
	4145342019657586,
	551823813875402
}

function AdidasEventConfig.hasCompleted(p): boolean
	if not p then
		return false
	end

	for _, completionBadgeId in AdidasEventConfig.CompletionBadgeIds do
		if not p[completionBadgeId] then
			return false
		end
	end

	return true
end

return AdidasEventConfig