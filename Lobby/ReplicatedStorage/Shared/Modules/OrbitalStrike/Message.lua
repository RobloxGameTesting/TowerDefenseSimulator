local Config = require(script.Parent.Config)

local Message = {}

function Message.isValidUserId(value): boolean
	return type(value) == "number" and value > 0 and value % 1 == 0 and value < 9007199254740992
end

function Message.decodeRequest(p)
	if type(p) == "table" and Message.isValidUserId(p.userId) then
		return p.userId
	end

	return nil
end

function Message.decodePlay(userId, position, startTime, p: number)
	if not Message.isValidUserId(userId) or typeof(position) ~= "Vector3" or type(startTime) ~= "number" then
		return nil
	end

	if position.X ~= position.X or position.Y ~= position.Y or position.Z ~= position.Z then
		return nil
	end

	if
		startTime == startTime
		and not (p - startTime > Config.LifetimeSeconds or startTime - p > Config.MaxStartDelay)
	then
		return { userId = userId, position = position, startTime = startTime }
	end

	return nil
end

return Message