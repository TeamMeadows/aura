---@class AuraAdmin: Atomic.Package
local package = current()

local MeadowsORM = package:getDependency("team.meadows.orm")
---@cast MeadowsORM MeadowsORM

local NOT_NULL = MeadowsORM.NOT_NULL

---@class AuraAdmin.BanModule: AuraAdmin.Module
local BanModule = package.module:new("ban")

BanModule.database = MeadowsORM:create("aura_bans")
  :id()
  :column("target_id", "int", NOT_NULL)
  :column("admin_id", "int") -- can be ban from a server (id == nil)
  :column("reason", "string", NOT_NULL)
  :column("expire", "datetime")
  :column("is_active", "bool", NOT_NULL, "TRUE")
  :column("unban_reason", "datetime")
  :relation(package.users.database, "id", "target_id")
  :relation(package.users.database, "id", "admin_id")
  :createdAt()
  :updatedAt()
  :build()

---@class AuraAdmin.BanModule.Ban: MeadowsORM.Entity
---@field getId fun(self): integer
---@field getTargetId fun(self): integer
---@field getAdminId fun(self): integer
---@field getReason fun(self): string
---@field setReason fun(self, reason: string)
---@field getExpire fun(self): Atomic.Time.NaiveDateTime?
---@field setExpire fun(self, date: Atomic.Time.NaiveDateTime?)
---@field getIsExpire fun(self): boolean
---@field setIsExpire fun(self, isExpire: boolean)
---@field getUnbanReason fun(self): string?
---@field setUnbanReason fun(self, reason: string?)
local Ban = BanModule.database:entity(package, "Ban")

---@private
---@param player Player
---@param adminNick string
---@param adminSteamId string
---@param reason string
---@param expireAt integer seconds
function BanModule:kick(player, adminNick, adminSteamId, reason, expireAt)
  if (not IsValid(player)) then
    return
  end

  local expireAtFormatted = expireAt == 0 and
    package:getPhrase(player, "never") or
    os.date(package:getPhrase(player, "date"), expireAt)

  player:Kick(package:getPhrase(player, "ban.kick_message", adminNick, adminSteamId, reason, expireAtFormatted))
end

local fromTimestamp = atomic.time.naiveDateTime.fromTimestamp
---@param adminSteamId string
---@param targetSteamId string
---@param reason string
---@param time integer seconds
function BanModule:saveBan(adminSteamId, targetSteamId, reason, time)
  local expireAt = time ~= 0 and fromTimestamp(os.time() + time) or nil

  async(function()
    self.database:create({
      data = {
        reason = reason,
        expire = expireAt
      },
      where = { -- TODO ДЖОИИИИИНЫЫЫ АЛООО
        -- мы не знаем короч где и какой айди крч
        -- мы лишь можем запушить steamid (без auraid то-есть короч) а значит
        -- нам надо делать джоин короч чтоб он сам admin_id и target_id подставил ну короч
        -- нашёл нужные айдишники записей в aura_users по steamid пон и подставил короч
        target_id = targetSteamId,
        admin_id = adminSteamId -- может быть nil и т.п (может быть сервером короч пон да)
      }
    })
  end)
end

---@TODO Anus sobaki
---@param executor Player
---@param args { target: Player | string, reason: string, time: integer }
function BanModule:execute(executor, args)
  ---@diagnostic disable-next-line
  local targetId = type(args.target) ~= "string" and args.target:SteamID() or args.target
  self:saveBan(executor:SteamID(), targetId, args.reason, args.time)
  self:kick(args.target, executor:Nick(), executor:SteamID(), args.reason, args.time)
end

---@private
---@param _ AuraAdmin
---@param player Player
function BanModule:checkIsPlayerBanned(_, player)
  local steamId = player:SteamID()

  async(function()
    local ban = self.database:findFirst({
      select = { -- todo <- нужно чтобы ормка поддерживала джоины
        admin_id = {
          select = {
            steamid = true,
            nickname = true
          }
        },
        reason = true,
        expire = true
      },
      where = {
        target = steamId,
        is_active = true,
      },
    })

    if (not ban or not IsValid(player)) then
      return
    end

    self:kick(player, todo())
  end)
end

BanModule:command("ban")
  :argument("target", "player")
  :argument("reason", "string")
  :argument("time", "time")
  :onExecute(function(...) BanModule:execute(...) end)

BanModule:listen(function(player) BanModule:checkIsPlayerBanned(player) end, "PlayerAuthed")