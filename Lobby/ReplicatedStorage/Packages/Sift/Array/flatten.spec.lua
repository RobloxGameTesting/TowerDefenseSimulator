return function()
	local flatten = require(script.Parent.flatten)

	it("should return a flattened array", function()
		local v = flatten({
			1,
			2,
			{ 3, 4 }
		})

		expect(v).to.be.a("table")
		expect(#v).to.equal(4)

		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(2)
		expect(v[3]).to.equal(3)
		expect(v[4]).to.equal(4)
	end)

	it("should not flatten nested arrays if depth = 0", function()
		local v = {
			1,
			2,
			{ 3, 4 }
		}

		local v2 = flatten(v, 0)

		expect(v2).to.be.a("table")
		expect(#v2).to.equal(3)

		expect(v2[1]).to.equal(1)
		expect(v2[2]).to.equal(2)
		expect(v2[3]).to.equal(v[3])
	end)

	it("should flatten as deeply as possible", function()
		local v = flatten({
			1,
			2,
			{
				3,
				4,
				{
					5,
					6,
					{ 7, 8 }
				}
			}
		})

		expect(v).to.be.a("table")
		expect(#v).to.equal(8)

		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(2)
		expect(v[3]).to.equal(3)
		expect(v[4]).to.equal(4)
		expect(v[5]).to.equal(5)
		expect(v[6]).to.equal(6)
		expect(v[7]).to.equal(7)
		expect(v[8]).to.equal(8)
	end)
end