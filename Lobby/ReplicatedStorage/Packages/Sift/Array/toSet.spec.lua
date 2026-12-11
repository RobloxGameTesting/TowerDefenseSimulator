return function()
	local toSet = require(script.Parent.toSet)

	it("should return a set", function()
		local v = toSet({ 1, 2, 3 })

		expect(v).to.be.a("table")
		expect(v[1]).to.equal(true)
		expect(v[2]).to.equal(true)
		expect(v[3]).to.equal(true)
	end)

	it("should return a set of strings", function()
		local v = toSet({ "a", "b", "b", "c" })

		expect(v).to.be.a("table")
		expect(v.a).to.equal(true)
		expect(v.b).to.equal(true)
		expect(v.c).to.equal(true)
	end)

	it("should not modify the original array", function()
		local v = { 1, 2, 3 }

		toSet(v)

		expect(v).to.be.a("table")
		expect(#v).to.equal(3)

		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(2)
		expect(v[3]).to.equal(3)
	end)
end