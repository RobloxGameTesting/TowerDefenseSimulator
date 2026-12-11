return function()
	local set = require(script.Parent.set)

	it("should return a new dictionary with the given key/value set", function()
		local v = set({ hello = "roblox", goodbye = "world" }, "cat", "meow")

		expect(v).to.be.a("table")

		expect(v.hello).to.equal("roblox")
		expect(v.goodbye).to.equal("world")
		expect(v.cat).to.equal("meow")
	end)

	it("should not modify the original dictionary", function()
		local v = { hello = "roblox", goodbye = "world" }

		set(v, "cat", "woof")

		expect(v).to.be.a("table")

		expect(v.cat).to.equal(nil)
	end)
end