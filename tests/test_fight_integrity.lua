package.path = "./tests/?.lua;" .. package.path
local M=require("mock_wow")
M.install()
local name, class, cast, spellField, splitField, shareField = "ShadowCount", "WARLOCK", 11661, "sb", "split", "share"
M.class=class
M.loadAddon(".",name)
local A = KennyShadowCount
M.fire("PLAYER_LOGIN")
M.holdMeterSession = true
local function proc(id)
  M.fire("UNIT_SPELLCAST_SUCCEEDED","player",id,cast)
end
local function pull()
  M.fire("PLAYER_REGEN_DISABLED")
  M.combat=true
end
local function finish()
  M.combat=false
  M.fire("PLAYER_REGEN_ENABLED")
  M.advance(5)
end
-- Repro 1: two new session IDs in the same poll; no identity is established.
local meterSessions={{sessionID=40}}
local sourceIDs={}
C_DamageMeter.GetAvailableCombatSessions=function() return meterSessions end
C_DamageMeter.GetCombatSessionSourceFromID=function(id)
  sourceIDs[#sourceIDs+1]=id
  return {totalAmount=200,combatSpells={{spellID=cast,totalAmount=100}}}
end
pull()
proc("ambig")
meterSessions={{sessionID=40},{sessionID=41},{sessionID=42}}
M.fire("DAMAGE_METER_COMBAT_SESSION_UPDATED", Enum.DamageMeterSessionType.Expired, 41)
finish()
M.check(A.lastFight and A.lastFight.total==nil,"ambiguous newly listed meter sessions must leave total unknown")
-- Repro 2: one new ID, no session update proving it belongs to this pull.
pull()
proc("unverified")
meterSessions={{sessionID=40},{sessionID=41},{sessionID=42},{sessionID=43}}
finish()
M.check(A.lastFight and A.lastFight.total==nil,"unverified new session must leave total unknown")
-- The event may follow combat end; a uniquely identified session can be read.
pull()
proc("unique")
M.combat = false
M.fire("PLAYER_REGEN_ENABLED")
meterSessions = { { sessionID = 43 }, { sessionID = 44 } }
M.fire("DAMAGE_METER_COMBAT_SESSION_UPDATED", Enum.DamageMeterSessionType.Expired, 44)
M.advance(5)
M.check(A.lastFight.total == 200 and sourceIDs[#sourceIDs] == 44, "read the uniquely identified fight session by ID")
-- Repro 3: mixed coverage, a split is unavailable for fight 2.
A.ResetSession()
pull()
proc("share1")
local f=A.fight
local first={total=1000,rows={}}
first[spellField]=500
first[splitField]=true
A.FinishFight(f,first)
pull()
proc("share2")
local second={total=1000,rows={}}
second[spellField]=0
second[splitField]=false
A.FinishFight(A.fight,second)
local share=A.SessionStats()[shareField]
M.check(share==0.5,"session share must use paired totals or be unavailable when coverage is incomplete")
-- Repro 4: resetting while combat is active mixes pre-reset fight counts and damage with post-reset totals.
A.ResetSession()
pull()
proc("reset-before")
A.ResetSession()
proc("reset-after")
local third={total=2000,rows={}}
third[spellField]=1000
third[splitField]=true
A.FinishFight(A.fight,third)
local st=A.SessionStats()
local count = name=="GaleCount" and st.procs or name=="ShadowCount" and st.bolts or st.command
local matched = name=="ReckoningCheckoning" and A.Session().cmdMatchedCount or A.Session().matchedCount
M.check(count == 1 and matched == nil and st.total == 0, "exclude the full pre-reset fight from new session meter totals")
M.check(A.DB().history[#A.DB().history].total == 2000, "keep the full reset-spanning fight in history")
-- Repro 5: immediately exiting after combat leaves the observed fight unsaved.
A.ResetSession()
pull()
proc("logout-before")
local historyCount=#A.DB().history
M.combat=false
M.fire("PLAYER_REGEN_ENABLED")
M.fire("PLAYER_LOGOUT")
M.check(#A.DB().history == historyCount + 1, "ended fight observations must survive logout")
M.advance(5)
M.check(#A.DB().history == historyCount + 1, "delayed callback must not save the same fight twice")
M.done(name.." maintenance audit")
