---@class AuraAdmin: Atomic.Package
local package = current()

---@class AuraAdmin.NoclipModule: AuraAdmin.Module
local NoclipModule = package.module:new("noclip")

---@param executor Player
---@param args { target?: Player }
function NoclipModule.execute(executor, args)
  local target = args.target or executor
  target:SetMoveType(target:GetMoveType() == MOVETYPE_NOCLIP and MOVETYPE_WALK or MOVETYPE_NOCLIP)
end

local command = NoclipModule:command("noclip")
  :argument("target", "player", true)
  :onExecute(NoclipModule.execute)

local permission = command:getPermission()

local group = package.group
local playerHasAccess = group.playerHasAccess
---@param player Player
NoclipModule:listen(function(_, player)
  return playerHasAccess(group, player, permission)
end, "PlayerNoClip")