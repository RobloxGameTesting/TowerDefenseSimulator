return function()
	local splice = require(script.Parent.splice)

	it("should insert the given values into the given array", function()
		local v = splice({ 1, 2, 3 }, 2, 0, 4, 5)

		expect(v).to.be.a("table")
		expect(#v).to.equal(3)
		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(4)
		expect(v[3]).to.equal(5)
	end)

	it("should insert the given values into the given array with a negative index", function()
		local v = splice({ 1, 2, 3 }, -2, 0, 4, 5)

		expect(v).to.be.a("table")
		expect(#v).to.equal(2)
		expect(v[1]).to.equal(4)
		expect(v[2]).to.equal(5)
		expect(v[3]).never.to.be.ok()
	end)
end