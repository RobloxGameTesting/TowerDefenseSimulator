return function()
	local fromArray = require(script.Parent.fromArray)

	it("should create a set from an array", function()
		local v = fromArray({ "hello", "world" })

		expect(v).to.be.a("table")

		expect(v.hello).to.equal(true)
		expect(v.world).to.equal(true)
	end)
end