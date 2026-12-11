return function()
	local some = require(script.Parent.some)

	it("should return true if the predicate returns true for any of the values", function()
		local v = some({ hello = "roblox", goodbye = "world" }, function(p): boolean
			return p == "roblox"
		end)

		expect(v).to.equal(true)
	end)

	it("should return false if the predicate returns false for all of the values", function()
		local v = some({ hello = "roblox", goodbye = "world" }, function(p): boolean
			return p == "hello"
		end)

		expect(v).to.equal(false)
	end)
end