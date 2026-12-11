return function()
	local differenceSymmetric = require(script.Parent.differenceSymmetric)

	it("should return the symmetric difference between two sets", function()
		local v = differenceSymmetric({ hello = true, world = true }, { panda = true, cat = true })

		expect(v).to.be.a("table")

		expect(v.hello).to.equal(true)
		expect(v.world).to.equal(true)
		expect(v.panda).to.equal(true)
		expect(v.cat).to.equal(true)
	end)

	it("should accept vararg nil values", function()
		local v = differenceSymmetric({ hello = true, world = true }, nil, {
			panda = true,
			cat = true
		})

		expect(v).to.be.a("table")
		expect(v.hello).to.equal(true)
		expect(v.panda).to.equal(true)
	end)

	it("should accept multiple sets", function()
		local v = differenceSymmetric({ hello = true, world = true }, { panda = true, cat = true }, {
			hello = true,
			panda = true
		})

		expect(v).to.be.a("table")

		expect(v.hello).to.equal(nil)
		expect(v.world).to.equal(true)
		expect(v.panda).to.equal(nil)
		expect(v.cat).to.equal(true)
	end)
end