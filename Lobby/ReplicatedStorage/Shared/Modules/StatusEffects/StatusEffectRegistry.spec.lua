local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JestGlobals = require(ReplicatedStorage.DevPackages.JestGlobals)
local describe = JestGlobals.describe
local expect = JestGlobals.expect
local it = JestGlobals.it

local StatusEffectRegistry = require(script.Parent.StatusEffectRegistry)

describe("Register", function()
	it("should register a valid definition", function()
		StatusEffectRegistry.register({
			name = "Burn",
			displayName = "Burning",
			ownership = "Global",
			stacking = "Refresh",
			duration = 6
		})

		expect(StatusEffectRegistry.has("Burn")).toBe(true)
	end)

	it("should reject duplicate registrations", function()
		StatusEffectRegistry.register({
			name = "Duplicate",
			displayName = "Dupe",
			ownership = "Global",
			stacking = "Disallowed"
		})

		expect(function()
			StatusEffectRegistry.register({
				name = "Duplicate",
				displayName = "Dupe2",
				ownership = "Global",
				stacking = "Disallowed"
			})
		end).toThrow()
	end)

	it("should reject definitions without a name", function()
		expect(function()
			StatusEffectRegistry.register({
				displayName = "No Name",
				ownership = "Global",
				stacking = "Disallowed"
			})
		end).toThrow()
	end)
end)

describe("Get", function()
	it("should return a registered definition", function()
		StatusEffectRegistry.register({
			name = "GetTest",
			displayName = "Get Test",
			ownership = "Individual",
			stacking = "Stack",
			maxStacks = 10
		})

		local getTest = StatusEffectRegistry.get("GetTest")
		expect(getTest).never.toBeNil()
		expect(getTest.name).toBe("GetTest")
		expect(getTest.ownership).toBe("Individual")
		expect(getTest.maxStacks).toBe(10)
	end)

	it("should return nil for unregistered effects", function()
		expect((StatusEffectRegistry.get("NonExistent"))).toBeNil()
	end)
end)

describe("Has", function()
	it("should return false for unregistered effects", function()
		expect(StatusEffectRegistry.has("NeverRegistered")).toBe(false)
	end)
end)

describe("RegisterAll", function()
	it("should register multiple definitions at once", function()
		StatusEffectRegistry.registerAll({
			Batch1 = {
				name = "Batch1",
				displayName = "Batch 1",
				ownership = "Global",
				stacking = "Refresh"
			},
			Batch2 = {
				name = "Batch2",
				displayName = "Batch 2",
				ownership = "Individual",
				stacking = "Accumulate"
			}
		})

		expect(StatusEffectRegistry.has("Batch1")).toBe(true)
		expect(StatusEffectRegistry.has("Batch2")).toBe(true)
	end)
end)

describe("Frozen definitions", function()
	it("should freeze registered definitions", function()
		StatusEffectRegistry.register({
			name = "FrozenTest",
			displayName = "Frozen Test",
			ownership = "Global",
			stacking = "Disallowed"
		})

		local frozenTest = StatusEffectRegistry.get("FrozenTest")
		expect(function()
			frozenTest.name = "Mutated"
		end).toThrow()
	end)
end)