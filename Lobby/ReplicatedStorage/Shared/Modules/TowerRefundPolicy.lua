local TutorialMatch = require(script.Parent.TutorialMatch)

return {
	shouldFullyRefund = function(flag: boolean, flag2: boolean?, p: number?, p2: string?)
		return flag or TutorialMatch(flag2, p, p2)
	end
}