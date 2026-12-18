--!strict
-- Run headless: luau tests/capabilities/PartySquad.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Squad = require("../../src/framework/capabilities/Party/shared/Squad")

-- Default normalisation and custom config.
local defaults = Squad.normalise(nil)
Assert.equal(defaults.MaxSize, 4, "default MaxSize is 4")
Assert.equal(defaults.BonusPerMember, 0.10, "default BonusPerMember is 0.10")
Assert.equal(defaults.MaxBonus, 0.40, "default MaxBonus is 0.40")

local custom = Squad.normalise({ Party = { MaxSize = 5, BonusPerMember = 0.15, MaxBonus = 0.40 } })
Assert.equal(custom.MaxSize, 5, "custom MaxSize respected")
Assert.equal(custom.BonusPerMember, 0.15, "custom BonusPerMember respected")

-- Solo bonus before joining any party.
local reg = Squad.createRegistry()
Assert.equal(Squad.bonusMultiplier(reg, defaults, 101), 1.0, "solo bonus is 1.0")

-- Create party -> solo member still 1.0.
local partyId, createErr = Squad.createParty(reg, 101, "Alice")
Assert.isTrue(partyId ~= nil, "createParty returns partyId")
Assert.equal(createErr, nil, "createParty returns nil error")
Assert.equal(Squad.bonusMultiplier(reg, defaults, 101), 1.0, "1-member party bonus is 1.0")

-- Cannot create a second party while already in one.
local dupId, dupErr = Squad.createParty(reg, 101, "Alice")
Assert.equal(dupId, nil, "duplicate createParty returns nil")
Assert.isTrue(type(dupErr) == "string", "duplicate createParty returns error")

-- Join duo, trio, quad -> 1.1, 1.2, 1.3.
local ok2 = Squad.joinParty(reg, partyId :: string, 102, "Bob", defaults.MaxSize)
Assert.isTrue(ok2, "second member joins")
Assert.isTrue(math.abs(Squad.bonusMultiplier(reg, defaults, 101) - 1.1) < 1e-6, "duo bonus is 1.1")

local ok3 = Squad.joinParty(reg, partyId :: string, 103, "Carol", defaults.MaxSize)
Assert.isTrue(ok3, "third member joins")
Assert.isTrue(math.abs(Squad.bonusMultiplier(reg, defaults, 102) - 1.2) < 1e-6, "trio bonus is 1.2")

local ok4 = Squad.joinParty(reg, partyId :: string, 104, "Dave", defaults.MaxSize)
Assert.isTrue(ok4, "fourth member joins")
Assert.isTrue(math.abs(Squad.bonusMultiplier(reg, defaults, 104) - 1.3) < 1e-6, "quad bonus is 1.3")

-- Max size limit enforced.
local ok5, fullErr = Squad.joinParty(reg, partyId :: string, 105, "Eve", defaults.MaxSize)
Assert.isTrue(not ok5, "fifth member rejected at MaxSize 4")
Assert.equal(fullErr, "party is full", "full party error message")

-- Snapshot reflects current party, members, bonus, and party list.
local snap = Squad.snapshotFor(reg, defaults, 101)
Assert.equal(snap.PartyId, partyId, "snapshot PartyId matches")
Assert.equal(snap.LeaderId, 101, "snapshot LeaderId is creator")
Assert.equal(#snap.Members, 4, "snapshot has 4 members")
Assert.equal(snap.BonusPercent, 30, "snapshot BonusPercent is 30")
Assert.equal(#snap.Parties, 1, "snapshot lists 1 active party")

-- Leader transfer on leave.
local leftOk = Squad.leaveParty(reg, 101)
Assert.isTrue(leftOk, "leader leaves party")
Assert.equal(Squad.bonusMultiplier(reg, defaults, 101), 1.0, "former leader back to 1.0")
local afterLeave = Squad.snapshotFor(reg, defaults, 102)
Assert.equal(afterLeave.LeaderId, 102, "leadership transfers to next member")
Assert.equal(#afterLeave.Members, 3, "3 members remain")
Assert.equal(afterLeave.BonusPercent, 20, "bonus drops to 20%")

-- Party disbands when last member leaves.
Assert.isTrue(Squad.leaveParty(reg, 102), "102 leaves")
Assert.isTrue(Squad.leaveParty(reg, 103), "103 leaves")
Assert.isTrue(Squad.leaveParty(reg, 104), "104 leaves")
local emptySnap = Squad.snapshotFor(reg, defaults, 104)
Assert.equal(emptySnap.PartyId, nil, "disbanded party clears PartyId")
Assert.equal(#emptySnap.Parties, 0, "disbanded party removed from Parties")

print("Party/Squad tests passed")
