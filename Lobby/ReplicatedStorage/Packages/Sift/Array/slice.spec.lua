return function()
	local slice = require(script.Parent.slice)

	it("should return a slice of the given array", function()
		local v = slice({ 1, 2, 3 }, 2, 3)

		expect(v).to.be.a("table")
		expect(#v).to.equal(2)
		expect(v[1]).to.equal(2)
		expect(v[2]).to.equal(3)
	end)

	it("should return a slice of the given array with a negative start index", function()
		local v = slice({ 1, 2, 3 }, -1, 3)

		expect(v).to.be.a("table")
		expect(#v).to.equal(2)
		expect(v[1]).to.equal(2)
		expect(v[2]).to.equal(3)
	end)

	it("should return a slice of the given array with a negative end index", function()
		local v = slice({ 1, 2, 3 }, 1, -1)

		expect(v).to.be.a("table")
		expect(#v).to.equal(2)
		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(2)
	end)

	it("should return a slice of the given array with a negative start and end index", function()
		local v = slice({ 1, 2, 3 }, -2, -1)

		expect(v).to.be.a("table")
		expect(#v).to.equal(2)
		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(2)
	end)
end