local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Enum)
return {
	Description = "The Null Sentry was created using the schematics stolen from Engineer. After the Nil Zone tore through the realm, it replicated her and created Null Engineer. Unlike traditional materials, Null Sentries are created out of condensed energy, which can be materialized by its creator.",
	DisplayName = "Null Sentry",
	Speed = 0,
	Health = 500,
	Defense = 100,
	Range = 20,
	CooldownDebuff = -40,
	Attributes = {}
}