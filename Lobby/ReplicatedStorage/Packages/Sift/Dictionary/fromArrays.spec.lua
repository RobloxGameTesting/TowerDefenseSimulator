return function()
	local fromArrays = require(script.Parent.fromArrays)

	it("should return a dictionary composed of the given keys and values", function()
		local v = fromArrays({ "hello", "goodbye" }, { "roblox", "world" })

		expect(v).to.be.a("table")

		expect(v.hello).to.equal("roblox")
		expect(v.goodbye).to.equal("world")
	end)
end