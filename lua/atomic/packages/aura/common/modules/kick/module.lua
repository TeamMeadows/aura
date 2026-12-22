---@class AuraAdmin: Atomic.Package
local package = current()

---@class AuraAdmin.KickModule: AuraAdmin.Module
local KickModule = package.module:new("kick")

---@param executor Player
---@param args { target: Player, reason: string }
function KickModule.execute(executor, args)
  args.target:Kick(package:getPhrase(player, "kicked"))
end

KickModule:command("kick", 3)
  :argument("target", "player")
  :argument("reason", "string")
  :onExecute(KickModule.execute)