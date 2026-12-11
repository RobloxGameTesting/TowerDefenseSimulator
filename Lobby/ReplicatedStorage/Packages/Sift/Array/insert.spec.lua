return function()
	local insert = require(script.Parent.insert)

	it(
		"should insert the given values into an array at the given index, shifting all values after it to the right",
		function()
			local v = insert({ 1, 2, 3 }, 2, 4, 5)

			expect(v).to.be.a("table")
			expect(#v).to.equal(5)

			expect(v[1]).to.equal(1)
			expect(v[2]).to.equal(4)
			expect(v[3]).to.equal(5)
			expect(v[4]).to.equal(2)
			expect(v[5]).to.equal(3)
		end
	)

	it("should accept negative indices", function()
		local v = { 1, 2, 3 }

		local v2 = insert(v, 0, 4, 5)
		local v3 = insert(v, -1, 4, 5)

		expect(v2).to.be.a("table")
		expect(#v2).to.equal(5)
		expect(v2[5]).to.equal(5)

		expect(v3).to.be.a("table")
		expect(#v3).to.equal(5)
		expect(v3[3]).to.equal(4)
		expect(v3[5]).to.equal(3)
	end)

	it("should accept length+1", function()
		local v = { 1, 2, 3 }

		local v2 = insert(v, 4, 4, 5)
		local v3 = insert(v, 5, 4)
		local v4 = insert(v, 0, 4)

		expect(v2).to.be.a("table")
		expect(#v2).to.equal(5)
		expect(v2[5]).to.equal(5)

		expect(v3).to.be.a("table")
		expect(#v3).to.equal(3)
		expect(v3[3]).to.equal(3)

		expect(v4).to.be.a("table")
		expect(#v4).to.equal(4)
		expect(v4[4]).to.equal(4)
	end)
end