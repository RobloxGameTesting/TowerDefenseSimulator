require(script.Parent.Parent:WaitForChild("luau-polyfill"))

local v = { "red", "green", "yellow", "blue", "magenta", "cyan", "white" }
return {
	getDisplayNameColor = function(p: string?)
		if p == nil then
			return "white"
		end

		return v[math.random(#v)]
	end
}