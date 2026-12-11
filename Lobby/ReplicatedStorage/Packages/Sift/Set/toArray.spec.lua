return function()
	local toArray = require(script.Parent.toArray)

	it("should convert a set to an array", function()
		local v = { hello = true, world = true }

		local v2 = toArray(v)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)

		expect(v2[1]).to.equal("hello")
		expect(v2[2]).to.equal("world")
	end)

	it("should not modify the original set", function()
		local v = { hello = true }

		toArray(v)

		expect(v).to.be.a("table")

		expect(v.hello).to.equal(true)
	end)
end