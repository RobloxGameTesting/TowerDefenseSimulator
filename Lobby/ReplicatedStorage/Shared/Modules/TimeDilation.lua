local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local TimeDilation = {
	["EFFECT_NAME"] = nil,
	["EFFECT_NAME"] = nil,
	["EFFECT_NAME"] = nil,
	["EFFECT_NAME"] = nil,
	["EFFECT_NAME"] = nil,
	["EFFECT_NAME"] = nil,
	["EFFECT_NAME"] = nil,
	EFFECT_NAME = Enum2.StatusEffect.TimeDilation,
	sanitizeScale = function(value)
		if type(value) ~= "number" then
			return 1
		end

		if value == value and not (value <= 0) and value ~= 1e999 then
			return value
		end

		return 1
	end
}

function TimeDilation.slows(p): boolean
	return TimeDilation.sanitizeScale(p) < 1
end

function TimeDilation.scaleCooldown(p: number, p2: number)
	return p / TimeDilation.sanitizeScale(p2)
end

function TimeDilation.scaleSpeed(p: number, p2: number)
	return p * TimeDilation.sanitizeScale(p2)
end

function TimeDilation.newClock()
	return { time = 0, unitTime = 0 }
end

function TimeDilation:stepClock(p: number, p2: number, p3: number)
	self.time += p * TimeDilation.sanitizeScale(p2)
	self.unitTime += p * TimeDilation.sanitizeScale(p3)
end

function TimeDilation.rescaleCooldown(p: number, p2: number, p3: number, p4: number, p5: number)
	return
		p + math.max(p2 - p, 0) * (TimeDilation.sanitizeScale(p4) / TimeDilation.sanitizeScale(p5)),
		TimeDilation.scaleCooldown(p3, p5)
end

function TimeDilation.rescaleLifetime(p: number, p2: number, value: number, p3: number, p4: number)
	local v = TimeDilation.sanitizeScale(p3) / TimeDilation.sanitizeScale(p4)

	if v == 1 or type(value) ~= "number" or not (value > 0) or value <= p - p2 then
		return p2, value
	end

	return p - (p - p2) * v, value * v
end

function TimeDilation.queueAnchor(p: number, p2: number, p3: number)
	return p - TimeDilation.scaleCooldown(p2, p3)
end

local function beats(item, winner): boolean -- 1 equivalent call inferred from this helper
	if item.level ~= winner.level then
		return item.level > winner.level
	end

	if item.placedAt == winner.placedAt then
		return tostring(item.id) < tostring(winner.id)
	end

	return item.placedAt < winner.placedAt
end

function TimeDilation.pickWinner(items)
	local winner = nil

	for _, item in items do
		if winner ~= nil and not beats(item, winner) then -- inferred equivalent call
			continue
		end

		winner = item
	end

	return winner
end

return TimeDilation