return function()
	local fromEntries = require(script.Parent.fromEntries)

	it("should create a new dictionary from the given key-value pairs", function()
		local v = fromEntries({
			{ "hello", "roblox" },
			{ "goodbye", "world" }
		})

		expect(v).to.be.a("table")

		expect(v.hello).to.equal("roblox")
		expect(v.goodbye).to.equal("world")
	end)
end