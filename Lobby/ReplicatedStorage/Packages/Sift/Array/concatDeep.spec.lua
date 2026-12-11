return function()
	local concatDeep = require(script.Parent.concatDeep)

	it("should join multiple arrays together into a single array", function()
		local v = concatDeep({ 1, 2, 3 }, { 4, 5, 6 })

		expect(v).to.be.a("table")

		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(2)
		expect(v[3]).to.equal(3)
		expect(v[4]).to.equal(4)
		expect(v[5]).to.equal(5)
		expect(v[6]).to.equal(6)
	end)

	it("should return an empty array if no arrays are given", function()
		local v = concatDeep()

		expect(v).to.be.a("table")
		expect(#v).to.equal(0)
	end)

	it("should accept nil values", function()
		local v = concatDeep(nil, { 1, 2, 3 })
		local v2 = concatDeep({ 1, 2, 3 }, nil)

		expect(v).to.be.a("table")
		expect(#v).to.equal(3)

		expect(v2).to.be.a("table")
		expect(#v2).to.equal(3)
	end)

	it("should join multiple arrays, copying nested arrays", function()
		local v = {
			1,
			2,
			{ 3, 4 }
		}
		local v2 = {
			5,
			6,
			{ 7, 8 }
		}

		local v3 = concatDeep(v, v2)

		expect(v3).to.be.a("table")

		expect(v3[1]).to.equal(1)
		expect(v3[2]).to.equal(2)
		expect(v3[3]).never.to.equal(v[3])
		expect(v3[4]).to.equal(5)
		expect(v3[5]).to.equal(6)
		expect(v3[6]).never.to.equal(v2[3])
	end)
end