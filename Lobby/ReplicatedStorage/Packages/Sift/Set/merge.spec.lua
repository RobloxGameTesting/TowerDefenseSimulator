return function()
	local merge = require(script.Parent.merge)

	it("should merge two sets", function()
		local v = merge({ hello = true, world = true }, { panda = true, cat = true })

		expect(v).to.be.a("table")

		expect(v.hello).to.equal(true)
		expect(v.world).to.equal(true)
		expect(v.panda).to.equal(true)
		expect(v.cat).to.equal(true)
	end)

	it("should accept nil values", function()
		local defaults = { hello = true, world = true }
		local v = { panda = true, cat = true }

		local v2 = merge(defaults, nil, v)
		local v3 = merge(nil, defaults, v)

		expect(v2).to.be.a("table")
		expect(v2.hello).to.equal(true)
		expect(v2.panda).to.equal(true)

		expect(v3).to.be.a("table")
		expect(v3.cat).to.equal(true)
		expect(v3.world).to.equal(true)
	end)
end