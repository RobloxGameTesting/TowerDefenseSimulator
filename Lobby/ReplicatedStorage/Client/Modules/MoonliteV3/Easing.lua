require(script.Parent.Types)

local function finite(param): boolean -- 1 equivalent call inferred from this helper
	return type(param) == "number" and param == param and math.abs(param) < 1e999
end

local v = {}

local v2 = { In = true, Out = true, InOut = true, OutIn = true }
local v3 = {}
local Easing = {}

for k, v4 in {
	Quad = 2,
	Cubic = 3,
	Quart = 4,
	Quint = 5,
	Sextic = 6
} do
	v[k] = {
		In = function(p, p2, p3)
			return p2 + p3 * p ^ v4
		end,
		Out = function(p, p2, p3)
			local v5 = p - 1

			if v4 % 2 == 0 then
				return p2 - p3 * (v5 ^ v4 - 1)
			end

			return p2 + p3 * (v5 ^ v4 + 1)
		end
	}
end

v.Sine = {
	In = function(p, p2, p3)
		return -p3 * math.cos(p * 1.5707963267948966) + p3 + p2
	end,
	Out = function(p, p2, p3)
		return p3 * math.sin(p * 1.5707963267948966) + p2
	end,
	InOut = function(p, p2, p3)
		return -p3 / 2 * (math.cos(3.141592653589793 * p) - 1) + p2
	end
}

v.Expo = {
	In = function(p, p2, p3)
		if p == 0 then
			return p2
		end

		return p3 * 2 ^ (10 * (p - 1)) + p2 - p3 * 0.001
	end,
	Out = function(p, p2, p3)
		if p == 1 then
			return p2 + p3
		end

		return p3 * 1.001 * (1 - 2 ^ (-10 * p)) + p2
	end,
	InOut = function(p, p2, p3)
		if p == 0 then
			return p2
		elseif p == 1 then
			return p2 + p3
		end

		local v4 = p * 2

		if v4 < 1 then
			return p3 / 2 * 2 ^ (10 * (v4 - 1)) + p2 - p3 * 0.0005
		end

		return p3 / 2 * 1.0005 * (2 - 2 ^ (-10 * (v4 - 1))) + p2
	end
}

v.Circ = {
	In = function(p, p2, p3)
		return -p3 * (math.sqrt(1 - p * p) - 1) + p2
	end,
	Out = function(p, p2, p3)
		return p3 * math.sqrt(1 - (p - 1) ^ 2) + p2
	end
}

v.Back = {
	In = function(p, p2, p3, value)
		local v4 = value or 1.70158
		return p3 * p * p * ((v4 + 1) * p - v4) + p2
	end,
	Out = function(p, p2, p3, value)
		local v4 = value or 1.70158
		local v5 = p - 1
		return p3 * (v5 * v5 * ((v4 + 1) * v5 + v4) + 1) + p2
	end,
	InOut = function(p, p2, p3, value)
		local v4 = (value or 1.70158) * 1.525
		local v5 = p * 2

		if v5 < 1 then
			return p3 / 2 * (v5 * v5 * ((v4 + 1) * v5 - v4)) + p2
		end

		local v6 = v5 - 2
		return p3 / 2 * (v6 * v6 * ((v4 + 1) * v6 + v4) + 2) + p2
	end
}

local function bounceOut(p: number, p2: number, p3: number)
	if p < 4 / 11 then
		return p3 * 7.5625 * p * p + p2
	end

	if p < 8 / 11 then
		local v4 = p - 6 / 11
		return p3 * (v4 * 7.5625 * v4 + 0.75) + p2
	end

	if p < 10 / 11 then
		local v4 = p - 9 / 11
		return p3 * (v4 * 7.5625 * v4 + 0.9375) + p2
	end

	local v4 = p - 21 / 22
	return p3 * (v4 * 7.5625 * v4 + 0.984375) + p2
end

v.Bounce = {
	In = function(p, p2, p3)
		return p3 - bounceOut(1 - p, 0, p3) + p2
	end,
	Out = bounceOut
}

local function elasticBlend(p: number, p2: number, p3: number, p4: number)
	if p2 == 0 then
		return 1
	end

	local v4 = p3 / math.abs(p2)
	local v5 = math.abs(p4)

	if math.abs(p) < v5 then
		local v6 = math.abs(p) / v5
		return v4 * v6 + 1 - v6
	end

	return v4
end

local function elasticPhase(p: number, p2: number, p3: number, p4: number)
	if not (p2 < math.abs(p)) then
		return p2, p3 / 6.283185307179586 * math.asin(p / p2), 1
	end

	local v4 = p3 / 4

	if p == 0 then
		return p, v4, 1
	end

	local v5 = p2 / math.abs(p)
	local v6 = math.abs(v4)

	if math.abs(p4) < v6 then
		local v7 = math.abs(p4) / v6
		v5 = v5 * v7 + 1 - v7
	end

	return p, v4, v5
end

v.Elastic = {
	In = function(p, p2, p3, value, p4)
		if p == 0 then
			return p2
		elseif p == 1 then
			return p2 + p3
		end

		local v4 = p - 1
		local v5 = (p4 == nil or p4 == 0) and 0.3 or p4
		local v6 = value or 1
		local v7, v8

		if v6 < math.abs(p3) then
			v7 = v5 / 4

			if p3 == 0 then
				v6 = p3
				v8 = 1
			else
				v8 = v6 / math.abs(p3)
				local v9 = math.abs(v7)

				if math.abs(v4) < v9 then
					local v10 = math.abs(v4) / v9
					v8 = v8 * v10 + 1 - v10
				end

				v6 = p3
			end
		else
			v7 = v5 / 6.283185307179586 * math.asin(p3 / v6)
			v8 = 1
		end

		return -v8 * v6 * 2 ^ (10 * v4) * math.sin((v4 - v7) * 6.283185307179586 / v5) + p2
	end,
	Out = function(p, p2, p3, value, p4)
		if p == 0 then
			return p2
		elseif p == 1 then
			return p2 + p3
		end

		local v4 = -p
		local v5 = (p4 == nil or p4 == 0) and 0.3 or p4
		local v6 = value or 1
		local v7, v8

		if v6 < math.abs(p3) then
			v7 = v5 / 4

			if p3 == 0 then
				v6 = p3
				v8 = 1
			else
				v8 = v6 / math.abs(p3)
				local v9 = math.abs(v7)

				if math.abs(v4) < v9 then
					local v10 = math.abs(v4) / v9
					v8 = v8 * v10 + 1 - v10
				end

				v6 = p3
			end
		else
			v7 = v5 / 6.283185307179586 * math.asin(p3 / v6)
			v8 = 1
		end

		return v8 * v6 * 2 ^ (10 * v4) * math.sin((v4 - v7) * 6.283185307179586 / v5) + p3 + p2
	end,
	InOut = function(p, p2, p3, value, p4)
		if p == 0 then
			return p2
		elseif p == 1 then
			return p2 + p3
		end

		local v4 = p * 2 - 1
		local v5 = (p4 == nil or p4 == 0) and 0.44999999999999996 or p4
		local v6 = value or 1
		local v7, v8

		if v6 < math.abs(p3) then
			v7 = v5 / 4

			if p3 == 0 then
				v6 = p3
				v8 = 1
			else
				v8 = v6 / math.abs(p3)
				local v9 = math.abs(v7)

				if math.abs(v4) < v9 then
					local v10 = math.abs(v4) / v9
					v8 = v8 * v10 + 1 - v10
				end

				v6 = p3
			end
		else
			v7 = v5 / 6.283185307179586 * math.asin(p3 / v6)
			v8 = 1
		end

		if v4 < 0 then
			return -v8 * 0.5 * v6 * 2 ^ (10 * v4) * math.sin((v4 - v7) * 6.283185307179586 / v5) + p2
		end

		local v9 = -v4
		return v8 * 0.5 * v6 * 2 ^ (10 * v9) * math.sin((v9 - v7) * 6.283185307179586 / v5) + p3 + p2
	end
}

function Easing.Get(p)
	if p ~= nil and type(p) ~= "table" then
		return nil, "Ease must be a record"
	end

	local v4 = not p and "Linear" or p.Type
	local params = p and p.Params or {}

	if type(params) ~= "table" then
		return nil, "Easing parameters must be a record"
	end

	local direction = params.Direction or "In"

	if not v2[direction] then
		return nil, `Unsupported easing direction "{direction}"`
	end

	if v4 ~= "Linear" and v4 ~= "Constant" and v[v4] == nil then
		return nil, `Unsupported easing type "{v4}"`
	end

	for k, param in params do
		if k ~= "Direction" and k ~= "Overshoot" and k ~= "Amplitude" and k ~= "Period" then
			return nil, `Unsupported easing parameter "{k}"`
		end

		if k ~= "Direction" and not finite(param) then -- inferred equivalent call
			return nil, `Easing parameter {k} must be finite`
		end
	end

	local formatted = `{v4}|{direction}|{params.Overshoot}|{params.Amplitude}|{params.Period}`

	if v3[formatted] then
		return v3[formatted], nil
	end

	local fn

	if v4 == "Linear" then
		fn = function(p2)
			return p2
		end
	elseif v4 == "Constant" then
		fn = function(p2): number
			return if p2 == 1 then 1 else 0
		end
	else
		local v5 = v[v4]
		local v6

		if v4 == "Back" then
			v6 = params.Overshoot
		else
			v6 = params.Amplitude
		end

		local v7 = params.Period

		if v4 == "Elastic" then
			v6 = v6 or 1
			v7 = v7 or 0.3
		end

		if direction == "In" then
			fn = function(p2)
				return v5.In(p2, 0, 1, v6, v7)
			end
		elseif direction == "Out" then
			fn = function(p2)
				return v5.Out(p2, 0, 1, v6, v7)
			end
		elseif direction == "InOut" then
			local inOut = v5.InOut

			if inOut then
				fn = function(p2)
					return inOut(p2, 0, 1, v6, v7)
				end
			else
				fn = function(p2)
					if p2 < 0.5 then
						return (v5.In(p2 * 2, 0, 0.5, v6, v7))
					end

					return (v5.Out(p2 * 2 - 1, 0.5, 0.5, v6, v7))
				end
			end
		else
			fn = function(p2)
				if p2 < 0.5 then
					return (v5.Out(p2 * 2, 0, 0.5, v6, v7))
				end

				return (v5.In(p2 * 2 - 1, 0.5, 0.5, v6, v7))
			end
		end
	end

	v3[formatted] = fn
	return fn, nil
end

return Easing