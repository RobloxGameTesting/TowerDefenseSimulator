return function()
	local removeValue = require(script.Parent.removeValue)

	it("should return a new dictionary with the given value removed", function()
		local v = removeValue({ hello = "roblox", goodbye = "world" }, "world")

		expect(v).to.be.a("table")

		expect(v.hello).to.equal("roblox")
		expect(v.goodbye).to.equal(nil)
	end)

	it("should not modify the original dictionary", function()
		local v = { hello = "roblox", goodbye = "world" }

		removeValue(v, "world")

		expect(v).to.be.a("table")

		expect(v.hello).to.equal("roblox")
		expect(v.goodbye).to.equal("world")
	end)
end