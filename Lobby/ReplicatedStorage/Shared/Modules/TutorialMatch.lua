local function TutorialMatch(flag: boolean?, p: number?, p2: string?): boolean
	return flag == true or p == 0 or p2 == "Tutorial"
end

return TutorialMatch