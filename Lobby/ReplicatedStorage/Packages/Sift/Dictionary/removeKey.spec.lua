return function()
	local removeKey = require(script.Parent.removeKey)

	it("should return a new dictionary with the given key removed", function()
		local v = removeKey({ hello = "roblox", goodbye = "world" }, "goodbye")

		expect(v).to.be.a("table")

		expect(v.hello).to.equal("roblox")
		expect(v.goodbye).to.equal(nil)
	end)

	it("should not modify the original dictionary", function()
		local v = { hello = "roblox", goodbye = "world" }

		removeKey(v, "goodbye")

		expect(v).to.be.a("table")

		expect(v.hello).to.equal("roblox")
		expect(v.goodbye).to.equal("world")
	end)
end