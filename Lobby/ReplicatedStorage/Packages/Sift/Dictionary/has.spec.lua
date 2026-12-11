return function()
	local has = require(script.Parent.has)

	it("should return true if the dictionary has the given key", function()
		local v = has({ hello = "roblox", goodbye = "world" }, "hello")

		expect(v).to.equal(true)
	end)

	it("should return false if the dictionary does not have the given key", function()
		local v = has({ hello = "roblox", goodbye = "world" }, "cat")

		expect(v).to.equal(false)
	end)
end