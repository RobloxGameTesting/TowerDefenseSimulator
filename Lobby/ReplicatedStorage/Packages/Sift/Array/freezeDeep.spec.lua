return function()
	local freezeDeep = require(script.Parent.freezeDeep)

	it("should return a read-only copy of the given array", function()
		local v = { 1, 2, 3 }

		local v2 = freezeDeep(v)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)
		expect(#v2).to.equal(3)

		expect(v2[1]).to.equal(1)
		expect(v2[2]).to.equal(2)
		expect(v2[3]).to.equal(3)

		expect(function()
			v2[1] = 4
		end).to.throw()
	end)

	it("should return a read-only copy of nested arrays", function()
		local v = {
			1,
			2,
			{ 3, 4 }
		}

		local v2 = freezeDeep(v)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)
		expect(#v2).to.equal(3)

		expect(v2[1]).to.equal(1)
		expect(v2[2]).to.equal(2)
		expect(v2[3]).to.be.a("table")
		expect(v2[3]).never.to.equal(v[3])
		expect(#v2[3]).to.equal(2)

		expect(v2[3][1]).to.equal(3)
		expect(v2[3][2]).to.equal(4)

		expect(function()
			v2[1] = 4
		end).to.throw()

		expect(function()
			v2[3][1] = 5
		end).to.throw()
	end)
end