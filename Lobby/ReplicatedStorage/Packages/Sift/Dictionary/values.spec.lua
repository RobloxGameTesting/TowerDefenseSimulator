return function()
	local values = require(script.Parent.values)

	it("should return a list of the values in the dictionary", function()
		local v = values({ hello = "roblox", goodbye = "world" })

		expect(v).to.be.a("table")
		expect(#v).to.equal(2)

		expect(v[1]).to.equal("roblox")
		expect(v[2]).to.equal("world")
	end)
end