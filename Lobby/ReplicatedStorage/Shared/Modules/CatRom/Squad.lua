--!native
local function InverseLogProduct(p, p2, p3, p4, p5, p6, p7, p8)
	local v = p * p5 + p2 * p6 + p3 * p7 + p4 * p8
	local v2 = p * p6 - p2 * p5 + p3 * p8 - p4 * p7
	local v3 = p * p7 - p2 * p8 - p3 * p5 + p4 * p6
	local v4 = p * p8 + p2 * p7 - p3 * p6 - p4 * p5

	local v5 = math.sqrt(v2 ^ 2 + v3 ^ 2 + v4 ^ 2)
	local v6 = v5 > 0.0001 and math.atan2(v5, v) / (v5 * 4) or 8 / 21 + v * (-27 / 140 + v * (8 / 105 - v / 70))
	return v2 * v6, v3 * v6, v4 * v6
end

local function GetControlRotation(p, p2, p3, p4, item, item2, item3, item4, p5, p6, p7, p8)
	if p * item + p2 * item2 + p3 * item3 + p4 * item4 < 0 then
		p = -p
		p2 = -p2
		p3 = -p3
		p4 = -p4
	end

	if p5 * item + p6 * item2 + p7 * item3 + p8 * item4 < 0 then
		p5 = -p5
		p6 = -p6
		p7 = -p7
		p8 = -p8
	end

	local v, v2, v3 = InverseLogProduct(p, p2, p3, p4, item, item2, item3, item4)
	local v4, v5, v6 = InverseLogProduct(p5, p6, p7, p8, item, item2, item3, item4)

	local v7 = v + v4
	local v8 = v2 + v5
	local v9 = v3 + v6

	local v10 = math.sqrt(v7 * v7 + v8 * v8 + v9 * v9)
	local v11 = v10 > 0.0001 and math.sin(v10) / v10 or v10 * v10 * (v10 * v10 / 120 - 1 / 6) + 1

	v10 = math.cos(v10)
	local v12 = v11 * v7
	local v13 = v11 * v8
	local v14 = v11 * v9

	return
		v10 * item - v12 * item2 - v13 * item3 - v14 * item4,
		v12 * item + v10 * item2 - v14 * item3 + v13 * item4,
		v13 * item + v14 * item2 + v10 * item3 - v12 * item4,
		v14 * item - v13 * item2 + v12 * item3 + v10 * item4
end

local function Slerp(p, p2, p3, p4, p5, p6, p7, p8, p9, p10)
	local v

	if p10 < 0.9999 then
		local v2 = p4 * p7 + p2 * p9 - p3 * p8 - p5 * p6
		local v3 = p4 * p6 - p2 * p8 + p5 * p7 - p3 * p9
		local v4 = p4 * p9 - p2 * p7 - p5 * p8 + p3 * p6
		local v5 = math.atan2(math.sqrt(v2 ^ 2 + v3 ^ 2 + v4 ^ 2), p10)
		local v6 = math.sqrt(1 - p10 * p10)
		v = math.sin((1 - p) * v5) / v6
		p = math.sin(p * v5) / v6
	else
		v = 1 - p
	end

	return p2 * v + p6 * p, p3 * v + p7 * p, p4 * v + p8 * p, p5 * v + p9 * p
end

local function Squad(list, list2, list3, list4, p)
	local item = list2[1]
	local item2 = list2[2]
	local item3 = list2[3]
	local item4 = list2[4]
	local item5 = list3[1]
	local item6 = list3[2]
	local item7 = list3[3]
	local item8 = list3[4]

	local v, v2, v3, v4 = GetControlRotation(
		list[1],
		list[2],
		list[3],
		list[4],
		item,
		item2,
		item3,
		item4,
		item5,
		item6,
		item7,
		item8
	)

	local v5, v6, v7, v8 = GetControlRotation(
		item,
		item2,
		item3,
		item4,
		item5,
		item6,
		item7,
		item8,
		list4[1],
		list4[2],
		list4[3],
		list4[4]
	)

	local v9 = item * item5 + item2 * item6 + item3 * item7 + item4 * item8
	local v10 = math.abs(v * v5 + v2 * v6 + v3 * v7 + v4 * v8)

	if v9 < 0 then
		v5 = -v5
		v6 = -v6
		v7 = -v7
		v8 = -v8
		item5 = -item5
		item6 = -item6
		item7 = -item7
		item8 = -item8
		v9 = -v9
	end

	local v11, v12, v13, v14 = Slerp(p, item, item2, item3, item4, item5, item6, item7, item8, v9)
	local v15, v16, v17, v18 = Slerp(p, v, v2, v3, v4, v5, v6, v7, v8, v10)
	return Slerp(2 * p * (1 - p), v11, v12, v13, v14, v15, v16, v17, v18, v11 * v15 + v12 * v16 + v13 * v17 + v14 * v18)
end

return Squad