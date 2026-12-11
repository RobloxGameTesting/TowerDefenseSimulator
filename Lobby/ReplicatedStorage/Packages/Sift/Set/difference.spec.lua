return function()
	local difference = require(script.Parent.difference)

	it("should return the difference between two sets", function()
		local v = difference({ hello = true, world = true }, { panda = true, cat = true })

		expect(v).to.be.a("table")

		expect(v.hello).to.equal(true)
		expect(v.world).to.equal(true)
		expect(v.panda).to.equal(nil)
		expect(v.cat).to.equal(nil)
	end)

	it("should accept vararg nil values", function()
		local v = difference({ hello = true, world = true }, nil, { panda = true, cat = true })

		expect(v).to.be.a("table")
		expect(v.hello).to.equal(true)
		expect(v.panda).to.equal(nil)
	end)

	it("should accept multiple sets", function()
		local v = difference({ hello = true, world = true }, { panda = true, cat = true }, {
			hello = true,
			panda = true
		})

		expect(v).to.be.a("table")

		expect(v.hello).to.equal(nil)
		expect(v.world).to.equal(true)
		expect(v.panda).to.equal(nil)
		expect(v.cat).to.equal(nil)
	end)
end