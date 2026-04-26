---@class Zen: Atomic.Package
local package = current()

---@class Zen.NoclipModule: Zen.Module
local NoclipModule = package.module:new("noclip")

---@param executor Player
---@param args { target?: Player }
function NoclipModule.execute(executor, args)
  local target = args.target or executor
  target:SetMoveType(target:GetMoveType() == MOVETYPE_NOCLIP and MOVETYPE_WALK or MOVETYPE_NOCLIP)
end

---@param player Player
NoclipModule:listen(function(_, player)
  return
end, "PlayerNoClip")

NoclipModule:command("noclip")
  :argument("target", "player", true)
  :onExecute(NoclipModule.execute)