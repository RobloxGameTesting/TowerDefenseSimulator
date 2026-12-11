return function()
	local entries = require(script.Parent.entries)

	it("should return a list of entries as key-value pairs", function()
		local v = entries({ hello = "roblox", goodbye = "world" })

		expect(v).to.be.a("table")
		expect(#v).to.equal(2)

		expect(v[1]).to.be.a("table")
		expect(#v[1]).to.equal(2)
		expect(v[1][1]).to.equal("hello")
		expect(v[1][2]).to.equal("roblox")

		expect(v[2]).to.be.a("table")
		expect(#v[2]).to.equal(2)
		expect(v[2][1]).to.equal("goodbye")
		expect(v[2][2]).to.equal("world")
	end)
end