return function()
	local add = require(script.Parent.add)

	it("should add values to a set", function()
		local v = add({ hello = true }, "world")

		expect(v).to.be.a("table")

		expect(v.hello).to.equal(true)
		expect(v.world).to.equal(true)
	end)

	it("should not modify the original set", function()
		local v = { hello = true }

		add(v, "world")

		expect(v).to.be.a("table")

		expect(v.hello).to.equal(true)
		expect(v.world).to.equal(nil)
	end)
end