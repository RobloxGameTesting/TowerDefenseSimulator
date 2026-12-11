return function()
	local keys = require(script.Parent.keys)

	it("should return an array of the keys in the dictionary", function()
		local v = keys({ hello = "roblox", goodbye = "world" })

		expect(v).to.be.a("table")
		expect(#v).to.equal(2)

		expect(v[1]).to.equal("hello")
		expect(v[2]).to.equal("goodbye")
	end)
end