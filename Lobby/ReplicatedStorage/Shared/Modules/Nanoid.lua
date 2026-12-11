local random = Random.new()

local v = 21
local v2 = "useandom-26T198340PX75pxJACKVERYMINDBUSHWOLF_GQZbfghjklqvwyzrict"
local function fn(p: number?)
	local now = os.time()
	local v3 = ""

	for _ = 1, p or v or 21 do
		local v4 = bit32.bxor(random:NextInteger(0, 4294967295), now) % #v2
		v3 ..= string.sub(v2, v4, v4)
	end

	return v3
end

return (setmetatable({
	nanoid = fn,
	customAlphabet = function(value: string, value2: number?)
		return function(p: number?)
			local now = os.time()
			local v3 = ""

			for _ = 1, p or value2 or 21 do
				local v4 = bit32.bxor(random:NextInteger(0, 4294967295), now) % #value
				v3 ..= string.sub(value, v4, v4)
			end

			return v3
		end
	end
}, {
	__call = function(_, p: number?)
		return fn(p)
	end
}))