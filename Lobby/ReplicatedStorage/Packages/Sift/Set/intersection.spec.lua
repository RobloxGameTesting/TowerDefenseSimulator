return function()
	local intersection = require(script.Parent.intersection)

	it("should return the intersection of two sets", function()
		local v = intersection({ hello = true, world = true }, { world = true, cat = true })

		expect(v).to.be.a("table")

		expect(v.hello).to.equal(nil)
		expect(v.world).to.equal(true)
		expect(v.cat).to.equal(nil)
	end)
end