local Bezier = require(script.Parent.Bezier)

local sharp = Bezier.new(0.4, 0, 0.6, 1)
local standard = Bezier.new(0.4, 0, 0.2, 1)
local acceleration = Bezier.new(0.4, 0, 1, 1)
local deceleration = Bezier.new(0, 0, 0.2, 1)

local sin = math.sin
local cos = math.cos
local abs = math.abs
local asin = math.asin

local function InElastic(p, p2, p3, p4, p5, p6)
	local v = p / p4 - 1
	local v2 = p6 or p4 * 0.3
	local v3

	if v == -1 and p2 then
		return p2
	end

	v3 = v == 0 and p2 + p3

	if not v3 then
		local v4, v5, v6, v7, v8

		if p5 and not (p5 < abs(p3)) then
			v4 = p5 * 2 ^ (10 * v)
			v5 = v * p4
			v6 = v2 / 6.283185307179586
			v7 = p3 / p5
			v8 = (v5 - v6 * asin(v7)) * 6.283185307179586 / v2
			return -(v4 * sin(v8)) + p2
		end

		v3 = -(p3 * 2 ^ (10 * v) * sin((v * p4 - v2 * 0.25) * 6.283185307179586 / v2)) + p2

		if not v3 then
			v4 = p5 * 2 ^ (10 * v)
			v5 = v * p4
			v6 = v2 / 6.283185307179586
			v7 = p3 / p5
			v8 = (v5 - v6 * asin(v7)) * 6.283185307179586 / v2
			return -(v4 * sin(v8)) + p2
		end
	end

	return v3
end

local function OutElastic(p, p2, p3, p4, p5, p6)
	p /= p4
	local v = p6 or p4 * 0.3
	local v2

	if p == 0 and p2 then
		return p2
	end

	v2 = p == 1 and p2 + p3

	if not v2 then
		local v3, v4, v5, v6, v7

		if p5 and not (p5 < abs(p3)) then
			v3 = p5 * 2 ^ (-10 * p)
			v4 = p * p4
			v5 = v / 6.283185307179586
			v6 = p3 / p5
			v7 = (v4 - v5 * asin(v6)) * 6.283185307179586 / v
			return v3 * sin(v7) + p3 + p2
		end

		v2 = p3 * 2 ^ (-10 * p) * sin((p * p4 - v * 0.25) * 6.283185307179586 / v) + p3 + p2

		if not v2 then
			v3 = p5 * 2 ^ (-10 * p)
			v4 = p * p4
			v5 = v / 6.283185307179586
			v6 = p3 / p5
			v7 = (v4 - v5 * asin(v6)) * 6.283185307179586 / v
			return v3 * sin(v7) + p3 + p2
		end
	end

	return v2
end

local function OutBounce(p, p2, p3, p4)
	p /= p4

	if p < 4 / 11 then
		return p3 * (7.5625 * p * p) + p2
	end

	if p < 8 / 11 then
		p -= 6 / 11
		return p3 * (7.5625 * p * p + 0.75) + p2
	end

	if p < 10 / 11 then
		p -= 9 / 11
		return p3 * (7.5625 * p * p + 0.9375) + p2
	end

	p -= 21 / 22
	return p3 * (7.5625 * p * p + 0.984375) + p2
end

local function InBounce(p, p2, p3, p4) -- 2 equivalent calls inferred from this helper
	return p3 - OutBounce(p4 - p, 0, p3, p4) + p2
end

local Easing = {}
Easing.Sharp = sharp
Easing.Standard = standard
Easing.Acceleration = acceleration
Easing.Deceleration = deceleration

function Easing.Linear(p, p2, p3, p4)
	return p3 * p / p4 + p2
end

function Easing.Spring(p, p2, p3, p4)
	p /= p4
	return (1 + -2.72 ^ (-6.9 * p) * cos(-20.106192982974676 * p)) * p3 + p2
end

function Easing.SoftSpring(p, p2, p3, p4)
	p /= p4
	return (1 + -2.72 ^ (-7.5 * p) * cos(-10.053096491487338 * p)) * p3 + p2
end

function Easing.RevBack(p, p2, p3, p4)
	local v = 1 - p / p4
	return p3 * (1 - (sin(v * 1.5707963267948966) + sin(v * 3.141592653589793) * (cos(v * 3.141592653589793) + 1) * 0.5)) + p2
end

function Easing.RidiculousWiggle(p, p2, p3, p4)
	return p3 * sin(sin(p / p4 * 3.141592653589793) * 1.5707963267948966) + p2
end

function Easing.Smooth(p, p2, p3, p4)
	p /= p4
	return p3 * p * p * (3 - 2 * p) + p2
end

function Easing.Smoother(p, p2, p3, p4)
	p /= p4
	return p3 * p * p * p * (p * (6 * p - 15) + 10) + p2
end

function Easing.InQuad(p, p2, p3, p4)
	p /= p4
	return p3 * p * p + p2
end

function Easing.OutQuad(p, p2, p3, p4)
	p /= p4
	return -p3 * p * (p - 2) + p2
end

function Easing.InOutQuad(p, p2, p3, p4)
	local v = p / p4 * 2
	return v < 1 and p3 * 0.5 * v * v + p2 or -p3 * 0.5 * ((v - 1) * (v - 3) - 1) + p2
end

function Easing.OutInQuad(p, p2, p3, p4)
	if p < p4 * 0.5 then
		local v = 2 * p / p4
		return -0.5 * p3 * v * (v - 2) + p2
	end

	local v = (p * 2 - p4) / p4
	p3 = 0.5 * p3
	return p3 * v * v + p2 + p3
end

function Easing.InCubic(p, p2, p3, p4)
	p /= p4
	return p3 * p * p * p + p2
end

function Easing.OutCubic(p, p2, p3, p4)
	local v = p / p4 - 1
	return p3 * (v * v * v + 1) + p2
end

function Easing.InOutCubic(p, p2, p3, p4)
	local v = p / p4 * 2

	if v < 1 then
		return p3 * 0.5 * v * v * v + p2
	end

	v -= 2
	return p3 * 0.5 * (v * v * v + 2) + p2
end

function Easing.OutInCubic(p, p2, p3, p4)
	if p < p4 * 0.5 then
		local v = p * 2 / p4 - 1
		return p3 * 0.5 * (v * v * v + 1) + p2
	end

	local v = (p * 2 - p4) / p4
	p3 *= 0.5
	return p3 * v * v * v + p2 + p3
end

function Easing.InQuart(p, p2, p3, p4)
	p /= p4
	return p3 * p * p * p * p + p2
end

function Easing.OutQuart(p, p2, p3, p4)
	local v = p / p4 - 1
	return -p3 * (v * v * v * v - 1) + p2
end

function Easing.InOutQuart(p, p2, p3, p4)
	local v = p / p4 * 2

	if v < 1 then
		return p3 * 0.5 * v * v * v * v + p2
	end

	v -= 2
	return -p3 * 0.5 * (v * v * v * v - 2) + p2
end

function Easing.OutInQuart(p, p2, p3, p4)
	if p < p4 * 0.5 then
		local v = p * 2 / p4 - 1
		return -(p3 * 0.5) * (v * v * v * v - 1) + p2
	end

	local v = (p * 2 - p4) / p4
	p3 *= 0.5
	return p3 * v * v * v * v + p2 + p3
end

function Easing.InQuint(p, p2, p3, p4)
	p /= p4
	return p3 * p * p * p * p * p + p2
end

function Easing.OutQuint(p, p2, p3, p4)
	local v = p / p4 - 1
	return p3 * (v * v * v * v * v + 1) + p2
end

function Easing.InOutQuint(p, p2, p3, p4)
	local v = p / p4 * 2

	if v < 1 then
		return p3 * 0.5 * v * v * v * v * v + p2
	end

	v -= 2
	return p3 * 0.5 * (v * v * v * v * v + 2) + p2
end

function Easing.OutInQuint(p, p2, p3, p4)
	if p < p4 * 0.5 then
		local v = p * 2 / p4 - 1
		return p3 * 0.5 * (v * v * v * v * v + 1) + p2
	end

	local v = (p * 2 - p4) / p4
	p3 *= 0.5
	return p3 * v * v * v * v * v + p2 + p3
end

function Easing.InSine(p, p2, p3, p4)
	return -p3 * cos(p / p4 * 1.5707963267948966) + p3 + p2
end

function Easing.OutSine(p, p2, p3, p4)
	return p3 * sin(p / p4 * 1.5707963267948966) + p2
end

function Easing.InOutSine(p, p2, p3, p4)
	return -p3 * 0.5 * (cos(3.141592653589793 * p / p4) - 1) + p2
end

function Easing.OutInSine(p, p2, p3, p4)
	p3 *= 0.5
	local v, v2, v3

	if p < p4 * 0.5 then
		v = p3 * sin(p * 2 / p4 * 1.5707963267948966) + p2

		if not v then
			v2 = -p3
			v3 = (p * 2 - p4) / p4 * 1.5707963267948966
			return v2 * cos(v3) + 2 * p3 + p2
		end
	else
		v2 = -p3
		v3 = (p * 2 - p4) / p4 * 1.5707963267948966
		return v2 * cos(v3) + 2 * p3 + p2
	end

	return v
end

function Easing.InExpo(p, p2, p3, p4)
	return p == 0 and p2 or p3 * 2 ^ (10 * (p / p4 - 1)) + p2 - p3 * 0.001
end

function Easing.OutExpo(p, p2, p3, p4)
	return p == p4 and p2 + p3 or p3 * 1.001 * (1 - 2 ^ (-10 * p / p4)) + p2
end

function Easing.InOutExpo(p, p2, p3, p4)
	local v = p / p4 * 2
	return v == 0 and p2
		or v == 2 and p2 + p3
		or v < 1 and p3 * 0.5 * 2 ^ (10 * (v - 1)) + p2 - p3 * 0.0005
		or p3 * 0.5 * 1.0005 * (2 - 2 ^ (-10 * (v - 1))) + p2
end

function Easing.OutInExpo(p, p2, p3, p4)
	p3 *= 0.5
	return p < p4 * 0.5 and (p * 2 == p4 and p2 + p3 or p3 * 1.001 * (1 - 2 ^ (-20 * p / p4)) + p2)
		or p * 2 - p4 == 0 and p2 + p3
		or p3 * 2 ^ (10 * ((p * 2 - p4) / p4 - 1)) + p2 + p3 - p3 * 0.001
end

function Easing.InCirc(p, p2, p3, p4)
	p /= p4
	return -p3 * ((1 - p * p) ^ 0.5 - 1) + p2
end

function Easing.OutCirc(p, p2, p3, p4)
	local v = p / p4 - 1
	return p3 * (1 - v * v) ^ 0.5 + p2
end

function Easing.InOutCirc(p, p2, p3, p4)
	local v = p / p4 * 2

	if v < 1 then
		return -p3 * 0.5 * ((1 - v * v) ^ 0.5 - 1) + p2
	end

	v -= 2
	return p3 * 0.5 * ((1 - v * v) ^ 0.5 + 1) + p2
end

function Easing.OutInCirc(p, p2, p3, p4)
	p3 *= 0.5

	if p < p4 * 0.5 then
		local v = p * 2 / p4 - 1
		return p3 * (1 - v * v) ^ 0.5 + p2
	end

	local v = (p * 2 - p4) / p4
	return -p3 * ((1 - v * v) ^ 0.5 - 1) + p2 + p3
end

Easing.InElastic = InElastic
Easing.OutElastic = OutElastic

function Easing.InOutElastic(p, p2, p3, p4, value, p5)
	if p == 0 then
		return p2
	end

	local v = p / p4 * 2 - 1

	if v == 1 then
		return p2 + p3
	end

	local v2 = p5 or p4 * 0.45
	value = value or 0
	local v3

	if value and not (value < abs(p3)) then
		v3 = v2 / 6.283185307179586 * asin(p3 / value)
	else
		v3 = v2 * 0.25
		value = p3
	end

	if v < 1 then
		return -0.5 * value * 2 ^ (10 * v) * sin((v * p4 - v3) * 6.283185307179586 / v2) + p2
	end

	return value * 2 ^ (-10 * v) * sin((v * p4 - v3) * 6.283185307179586 / v2) * 0.5 + p3 + p2
end

function Easing.OutInElastic(p, p2, p3, p4, p5, p6)
	if p < p4 * 0.5 then
		return OutElastic(p * 2, p2, p3 * 0.5, p4, p5, p6)
	end

	return InElastic(p * 2 - p4, p2 + p3 * 0.5, p3 * 0.5, p4, p5, p6)
end

function Easing.InBack(p, p2, p3, p4, value)
	value = value or 1.70158
	p /= p4
	return p3 * p * p * ((value + 1) * p - value) + p2
end

function Easing.OutBack(p, p2, p3, p4, value)
	value = value or 1.70158
	local v = p / p4 - 1
	return p3 * (v * v * ((value + 1) * v + value) + 1) + p2
end

function Easing.InOutBack(p, p2, p3, p4, value)
	local v = (value or 1.70158) * 1.525
	local v2 = p / p4 * 2

	if v2 < 1 then
		return p3 * 0.5 * (v2 * v2 * ((v + 1) * v2 - v)) + p2
	end

	v2 -= 2
	return p3 * 0.5 * (v2 * v2 * ((v + 1) * v2 + v) + 2) + p2
end

function Easing.OutInBack(p, p2, p3, p4, value)
	p3 *= 0.5
	value = value or 1.70158

	if p < p4 * 0.5 then
		local v = p * 2 / p4 - 1
		return p3 * (v * v * ((value + 1) * v + value) + 1) + p2
	end

	local v = (p * 2 - p4) / p4
	return p3 * v * v * ((value + 1) * v - value) + p2 + p3
end

Easing.InBounce = InBounce
Easing.OutBounce = OutBounce

function Easing.InOutBounce(p, p2, p3, p4)
	if p < p4 * 0.5 then
		return InBounce(p * 2, 0, p3, p4) * 0.5 + p2 -- inferred equivalent call
	end

	return OutBounce(p * 2 - p4, 0, p3, p4) * 0.5 + p3 * 0.5 + p2
end

function Easing.OutInBounce(p, p2, p3, p4)
	if p < p4 * 0.5 then
		return OutBounce(p * 2, p2, p3 * 0.5, p4)
	end

	return InBounce(p * 2 - p4, p2 + p3 * 0.5, p3 * 0.5, p4) -- inferred equivalent call
end

return Easing