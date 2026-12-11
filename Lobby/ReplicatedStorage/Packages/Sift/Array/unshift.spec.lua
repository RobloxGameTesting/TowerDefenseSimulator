return function()
	local unshift = require(script.Parent.unshift)

	it("should return a new array with the given value at the beginning", function()
		local v = unshift({ 1, 2, 3 }, 4)

		expect(v).to.be.a("table")
		expect(#v).to.equal(4)

		expect(v[1]).to.equal(4)
		expect(v[2]).to.equal(1)
		expect(v[3]).to.equal(2)
		expect(v[4]).to.equal(3)
	end)

	it("should prepend multiple values to the array", function()
		local v = unshift({ 1, 2, 3 }, 4, 5, 6)

		expect(v).to.be.a("table")
		expect(#v).to.equal(6)

		expect(v[1]).to.equal(4)
		expect(v[2]).to.equal(5)
		expect(v[3]).to.equal(6)
		expect(v[4]).to.equal(1)
		expect(v[5]).to.equal(2)
		expect(v[6]).to.equal(3)
	end)

	it("should not modify the original array", function()
		local v = { 1, 2, 3 }

		unshift(v, 4)

		expect(v[1]).to.equal(1)
	end)
end