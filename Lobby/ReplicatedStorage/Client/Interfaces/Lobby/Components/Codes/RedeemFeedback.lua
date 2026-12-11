local RedeemFeedback = {}

function RedeemFeedback.isEmpty(list: string): boolean
	return #list == 0
end

function RedeemFeedback.forEmptyCode()
	return { message = "You cannot enter a empty code!", sound = "Error" }
end

function RedeemFeedback.forStatus(p)
	if p then
		return {
			message = p.Message or "Code is invalid or was entered incorrectly. Try entering code without any spaces.",
			sound = p.Result and "Twitter" or "Error"
		}
	end

	return nil
end

return RedeemFeedback