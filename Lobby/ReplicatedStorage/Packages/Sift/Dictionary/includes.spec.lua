return function()
	local includes = require(script.Parent.includes)

	it("should return true if the dictionary includes the given value", function()
		local v = includes({ hello = "roblox", goodbye = "world" }, "roblox")

		expect(v).to.equal(true)
	end)

	it("should return false if the dictionary does not include the given value", function()
		local v = includes({ hello = "roblox", goodbye = "world" }, "cat")

		expect(v).to.equal(false)
	end)
end