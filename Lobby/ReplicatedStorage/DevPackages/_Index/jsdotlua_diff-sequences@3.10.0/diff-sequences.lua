local luaupolyfill = require(script.Parent:WaitForChild("luau-polyfill"))
local number = luaupolyfill.Number

local function countCommonItemsF(count: number, p: number, count2: number, p2: number, callback)
	local count3 = 0

	while count < p and count2 < p2 and callback(count, count2) do
		count += 1
		count2 += 1
		count3 += 1
	end

	return count3
end

local function countCommonItemsR(p: number, p2: number, p3: number, p4: number, callback)
	local count = 0

	while p <= p2 and p3 <= p4 and callback(p2, p4) do
		p2 -= 1
		p4 -= 1
		count += 1
	end

	return count
end

local function extendPathsF(p: number, p2: number, p3: number, p4: number, callback, list, p5: number)
	local v = 0
	local v2 = -p

	local v3 = list[v + 1]

	local v4 = v + 1
	list[v4] += countCommonItemsF(v3 + 1, p2, p4 + v3 - v2 + 1, p3, callback)

	local v5 = p < p5 and p or p5

	local v6 = v + 1
	local v7 = v2 + 2

	while v6 <= v5 do
		local v8

		if v6 == p or not (v3 < list[v6 + 1]) then
			v8 = v3 + 1

			if p2 <= v8 then
				return v6 - 1
			end
		else
			v8 = list[v6 + 1]
		end

		v3 = list[v6 + 1]
		list[v6 + 1] = v8 + countCommonItemsF(v8 + 1, p2, p4 + v8 - v7 + 1, p3, callback)

		v6 += 1
		v7 += 2
	end

	return p5
end

local function extendPathsR(p: number, p2: number, p3: number, p4: number, callback, list, p5: number)
	local v = 0

	local v2 = list[v + 1]

	local v3 = v + 1
	list[v3] -= countCommonItemsR(p2, v2 - 1, p3, p4 + v2 - p - 1, callback)

	local v4 = p < p5 and p or p5

	local v5 = v + 1
	local v6 = p - 2

	while v5 <= v4 do
		local v7

		if v5 == p or not (list[v5 + 1] < v2) then
			v7 = v2 - 1

			if v7 < p2 then
				return v5 - 1
			end
		else
			v7 = list[v5 + 1]
		end

		v2 = list[v5 + 1]
		list[v5 + 1] = v7 - countCommonItemsR(p2, v7 - 1, p3, p4 + v7 - v6 - 1, callback)
		v5 += 1
		v6 -= 2
	end

	return p5
end

local function extendOverlappablePathsF(p: number, aEndPreceding: number, aStartFollowing: number, bEndPreceding: number, bStartFollowing: number, callback, list, p2: number, list2, p3: number, p4): boolean
	local v = bEndPreceding - aEndPreceding
	local v2 = aStartFollowing - aEndPreceding
	local v3 = bStartFollowing - bEndPreceding - v2

	local v4 = -v3 - (p - 1)
	local v5 = -v3 + (p - 1)

	local v6 = p < p2 and p or p2

	local v7 = -p
	local count = 0
	local v8 = 0

	while count <= v6 do
		local v9

		if count == 0 then
			v9 = true
		elseif count == p then
			v9 = false
		else
			v9 = v8 < list[count + 1]
		end

		local v10

		if v9 then
			v10 = list[count + 1] or v8
		else
			v10 = v8
		end

		local v11 = v9 and v10 or v10 + 1

		local v12 = v + v11 - v7
		local nCommonFollowing = countCommonItemsF(v11 + 1, aStartFollowing, v12 + 1, bStartFollowing, callback)
		local v13 = v11 + nCommonFollowing

		v8 = list[count + 1]
		list[count + 1] = v13

		if v4 <= v7 and v7 <= v5 then
			local v14 = (p - 1 - (v7 + v3)) / 2

			if v14 <= p3 and list2[v14 + 1] - 1 <= v13 then
				local v15 = v + v10 - (v9 and v7 + 1 or v7 - 1)

				local nCommonPreceding = countCommonItemsR(aEndPreceding, v10, bEndPreceding, v15, callback)

				local v16 = v10 - nCommonPreceding
				local v17 = v15 - nCommonPreceding

				local v18 = v16 + 1
				local v19 = v17 + 1

				p4.nChangePreceding = p - 1

				if p - 1 == v18 + v19 - aEndPreceding - bEndPreceding then
					p4.aEndPreceding = aEndPreceding
					p4.bEndPreceding = bEndPreceding
				else
					p4.aEndPreceding = v18
					p4.bEndPreceding = v19
				end

				p4.nCommonPreceding = nCommonPreceding

				if nCommonPreceding ~= 0 then
					p4.aCommonPreceding = v18
					p4.bCommonPreceding = v19
				end

				p4.nCommonFollowing = nCommonFollowing

				if nCommonFollowing ~= 0 then
					p4.aCommonFollowing = v11 + 1
					p4.bCommonFollowing = v12 + 1
				end

				local aStartFollowing2 = v13 + 1
				local bStartFollowing2 = v12 + nCommonFollowing + 1

				p4.nChangeFollowing = p - 1

				if p - 1 == aStartFollowing + bStartFollowing - aStartFollowing2 - bStartFollowing2 then
					p4.aStartFollowing = aStartFollowing
					p4.bStartFollowing = bStartFollowing
				else
					p4.aStartFollowing = aStartFollowing2
					p4.bStartFollowing = bStartFollowing2
				end

				return true
			end
		end

		count += 1
		v7 += 2
	end

	return false
end

local function extendOverlappablePathsR(nChangePreceding: number, aEndPreceding: number, aStartFollowing: number, bEndPreceding: number, bStartFollowing: number, callback, list, p: number, list2, p2: number, p3): boolean
	local v = bStartFollowing - aStartFollowing
	local v2 = aStartFollowing - aEndPreceding
	local v3 = bStartFollowing - bEndPreceding - v2

	local v4 = v3 - nChangePreceding
	local v5 = v3 + nChangePreceding

	local v6 = nChangePreceding < p2 and nChangePreceding or p2
	local v7 = nChangePreceding
	local count = 0
	local v8 = 0

	while count <= v6 do
		local v9

		if count == 0 then
			v9 = true
		elseif count == nChangePreceding then
			v9 = false
		else
			v9 = list2[count + 1] < v8
		end

		local aCommonFollowing

		if v9 then
			aCommonFollowing = list2[count + 1] or v8
		else
			aCommonFollowing = v8
		end

		local v10 = v9 and aCommonFollowing or aCommonFollowing - 1

		local v11 = v + v10 - v7
		local nCommonPreceding = countCommonItemsR(aEndPreceding, v10 - 1, bEndPreceding, v11 - 1, callback)
		local v12 = v10 - nCommonPreceding

		v8 = list2[count + 1]
		list2[count + 1] = v12

		if v4 <= v7 and v7 <= v5 then
			local midpoint = (nChangePreceding + (v7 - v3)) / 2

			if midpoint <= p and v12 - 1 <= list[midpoint + 1] then
				local v13 = v11 - nCommonPreceding

				p3.nChangePreceding = nChangePreceding

				if nChangePreceding == v12 + v13 - aEndPreceding - bEndPreceding then
					p3.aEndPreceding = aEndPreceding
					p3.bEndPreceding = bEndPreceding
				else
					p3.aEndPreceding = v12
					p3.bEndPreceding = v13
				end

				p3.nCommonPreceding = nCommonPreceding

				if nCommonPreceding ~= 0 then
					p3.aCommonPreceding = v12
					p3.bCommonPreceding = v13
				end

				p3.nChangeFollowing = nChangePreceding - 1

				if nChangePreceding == 1 then
					p3.nCommonFollowing = 0
					p3.aStartFollowing = aStartFollowing
					p3.bStartFollowing = bStartFollowing
				else
					local bCommonFollowing = v + aCommonFollowing - (v9 and v7 - 1 or v7 + 1)

					local nCommonFollowing = countCommonItemsF(
						aCommonFollowing,
						aStartFollowing,
						bCommonFollowing,
						bStartFollowing,
						callback
					)

					p3.nCommonFollowing = nCommonFollowing

					if nCommonFollowing ~= 0 then
						p3.aCommonFollowing = aCommonFollowing
						p3.bCommonFollowing = bCommonFollowing
					end

					local aStartFollowing2 = aCommonFollowing + nCommonFollowing
					local bStartFollowing2 = bCommonFollowing + nCommonFollowing

					if nChangePreceding - 1 == aStartFollowing + bStartFollowing - aStartFollowing2 - bStartFollowing2 then
						p3.aStartFollowing = aStartFollowing
						p3.bStartFollowing = bStartFollowing
					else
						p3.aStartFollowing = aStartFollowing2
						p3.bStartFollowing = bStartFollowing2
					end
				end

				return true
			end
		end

		count += 1
		v7 -= 2
	end

	return false
end

local function divide(p: number, aEndPreceding: number, aStartFollowing: number, bEndPreceding: number, bStartFollowing: number, callback, list, list2, data)
	local v = bEndPreceding - aEndPreceding
	local v2 = bStartFollowing - aStartFollowing
	local v3 = aStartFollowing - aEndPreceding
	local v4 = bStartFollowing - bEndPreceding

	local v5 = v4 - v3

	list[1] = aEndPreceding - 1
	list2[1] = aStartFollowing

	if v5 % 2 == 0 then
		v5 = p ~= 0 and p or v5
		local v6 = v5 / 2
		local v7 = v3

		for i = 1, (v3 + v4) / 2 do
			v3 = extendPathsF(i, aStartFollowing, bStartFollowing, v, callback, list, v3)

			if i < v6 then
				v7 = extendPathsR(i, aEndPreceding, bEndPreceding, v2, callback, list2, v7)
			elseif extendOverlappablePathsR(
				i,
				aEndPreceding,
				aStartFollowing,
				bEndPreceding,
				bStartFollowing,
				callback,
				list,
				v3,
				list2,
				v7,
				data
			) then
				return
			end
		end
	else
		v5 = p ~= 0 and p or v5
		local midpoint = (v5 + 1) / 2
		local midpoint2 = (v3 + v4 + 1) / 2

		local v6 = 1
		local v7 = extendPathsF(v6, aStartFollowing, bStartFollowing, v, callback, list, v3)

		local v8 = v6 + 1

		while v8 <= midpoint2 do
			v3 = extendPathsR(v8 - 1, aEndPreceding, bEndPreceding, v2, callback, list2, v3)

			if v8 < midpoint then
				v7 = extendPathsF(v8, aStartFollowing, bStartFollowing, v, callback, list, v7)
			elseif extendOverlappablePathsF(
				v8,
				aEndPreceding,
				aStartFollowing,
				bEndPreceding,
				bStartFollowing,
				callback,
				list,
				v7,
				list2,
				v3,
				data
			) then
				return
			end

			v8 += 1
		end
	end

	error(string.format(
		"%s: no overlap aStart=%i aEnd=%i bStart=%i bEnd=%i",
		"diff-sequences",
		aEndPreceding,
		aStartFollowing,
		bEndPreceding,
		bStartFollowing
	))
end

local function findSubsequences(p: number, p2: number, p3: number, p4: number, p5: number, flag: boolean, list, p6, p7, data)
	if p5 - p4 < p3 - p2 then
		flag = not flag

		if flag and #list == 1 then
			local v, v2 = unpack(list[1])
			list[2] = {
				function(p8, p9, p10)
					return v(p8, p10, p9)
				end,
				function(p8, p9)
					return v2(p9, p8)
				end
			}
			local v3 = p5
			p5 = p3
			p3 = v3
			v3 = p4
			p4 = p2
			p2 = v3
		else
			local v = p5
			p5 = p3
			p3 = v
			v = p4
			p4 = p2
			p2 = v
		end
	end

	local v, v2 = unpack(list[flag and 2 or 1])

	divide(p, p2, p3, p4, p5, v2, p6, p7, data)
	local nChangePreceding = data.nChangePreceding
	local aEndPreceding = data.aEndPreceding
	local bEndPreceding = data.bEndPreceding
	local nCommonPreceding = data.nCommonPreceding
	local aCommonPreceding = data.aCommonPreceding
	local bCommonPreceding = data.bCommonPreceding
	local nCommonFollowing = data.nCommonFollowing
	local aCommonFollowing = data.aCommonFollowing
	local bCommonFollowing = data.bCommonFollowing
	local nChangeFollowing = data.nChangeFollowing
	local aStartFollowing = data.aStartFollowing
	local bStartFollowing = data.bStartFollowing

	if p2 < aEndPreceding and p4 < bEndPreceding then
		findSubsequences(nChangePreceding, p2, aEndPreceding, p4, bEndPreceding, flag, list, p6, p7, data)
	end

	if nCommonPreceding ~= 0 then
		v(nCommonPreceding, aCommonPreceding, bCommonPreceding)
	end

	if nCommonFollowing ~= 0 then
		v(nCommonFollowing, aCommonFollowing, bCommonFollowing)
	end

	if aStartFollowing < p3 and bStartFollowing < p5 then
		findSubsequences(nChangeFollowing, aStartFollowing, p3, bStartFollowing, p5, flag, list, p6, p7, data)
	end
end

local function validateLength(p: string, value)
	if typeof(value) ~= "number" then
		error(string.format("%s: %s type %s is not a number", "diff-sequences", p, (type(value))))
	end

	if not number.isSafeInteger(value) then
		error(string.format("%s: %s type %s is not a safe integer", "diff-sequences", p, (type(value))))
	end

	if value < 0 then
		error(string.format("%s: %s type %s is a negative integer", "diff-sequences", p, (type(value))))
	end
end

local function validateCallback(p: string, callback) -- 2 equivalent calls inferred from this helper
	if typeof(callback) ~= "function" then
		error(string.format("%s: %s type %s is not a function", "diff-sequences", p, (type(callback))))
	end
end

return function(p: number, p2: number, callback, callback2)
	validateLength("aLength", p)
	validateLength("bLength", p2)
	validateCallback("isCommon", callback) -- inferred equivalent call
	validateCallback("foundSubsequence", callback2) -- inferred equivalent call
	local v = countCommonItemsF(0, p, 0, p2, callback)

	if v ~= 0 then
		callback2(v, 0, 0)
	end

	if p ~= v or p2 ~= v then
		local v2 = countCommonItemsR(v, p - 1, v, p2 - 1, callback)

		local v3 = p - v2
		local v4 = p2 - v2

		local v5 = v + v2

		if p ~= v5 and p2 ~= v5 then
			findSubsequences(0, v, v3, v, v4, false, {
				{ callback2, callback }
			}, { 0 }, { 0 }, {
				aCommonFollowing = 0,
				aCommonPreceding = 0,
				aEndPreceding = 0,
				aStartFollowing = 0,
				bCommonFollowing = 0,
				bCommonPreceding = 0,
				bEndPreceding = 0,
				bStartFollowing = 0,
				nChangeFollowing = 0,
				nChangePreceding = 0,
				nCommonFollowing = 0,
				nCommonPreceding = 0
			})
		end

		if v2 ~= 0 then
			callback2(v2, v3, v4)
		end
	end
end