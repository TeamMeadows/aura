---@class Zen: Atomic.Package
local package = current()

local CAMI = package:getDependency("io.glua.cami")
---@cast CAMI CAMI

local PlayerTimerAPI = package:getDependency("team.meadows.playertimer-api")
---@cast PlayerTimerAPI PlayerTimerAPI

---@type Zen.Group
local Group = package:getClass("Group")

---@private
function package.group:load()
  if (self:isLoading()) then
    return
  end

  package:setState("IsGroupsLoading", true)
  package.logger:debug("loading usergroups from database")

  async(function()
    local groups = self.database:findMany()

    if (not groups) then
      return package.logger:debug("no usergroups found")
    end

    for _, group in ipairs(groups) do
      self:register(group)
    end

    package.logger:info("loaded %s usergroups", #groups)
    package:setState("IsGroupsLoading", false)
  end)
end

---@return boolean
function package.group.isLoading()
  return package:getState("IsGroupsLoading") or false
end

---@param group Zen.Group
---@param notifyCami? boolean @Default = `true`
function package.group:register(group, notifyCami)
  local name = group:getName()
  self._storage[name] = group
  self._storageMap[group:getId()] = name

  if (notifyCami ~= false) then
    CAMI:registerUsergroup({
      Name = name,
      Inherits = self:getNameById(group:getInherits()) or "user",
      CAMI_Source = "Zen"
    })
  end
end

---@param group Zen.Group
---@param notifyCami? boolean @Default = `true`
function package.group:unregister(group, notifyCami)
  if (group:isDefault()) then
    return
  end

  local name = group:getName()
  self._storage[name] = nil

  if (notifyCami ~= false) then
    CAMI:unregisterUsergroup(name, "Zen")
  end
end

---@param name string
---@return Zen.Group?
function package.group:get(name)
  return self._storage[name]
end

---@param id integer
---@return Zen.Group?
function package.group:getById(id)
  local name = self._storageMap[id]
  return name and self._storage[name] or nil
end

---@param id integer
---@return string?
function package.group:getNameById(id)
  return self._storageMap[id]
end

---@param player Player
---@param usergroup string
---@param expiresAt? Atomic.Time.NaiveDateTime
---@param isInitial? boolean @Default = false (is this method called from PlayerInitialSpawn hook)
---@return boolean
function package.group:setUsergroup(player, usergroup, expiresAt, isInitial)
  local old = player:GetUserGroup()

  local group = self:get(usergroup)

  if (not group) then
    package.logger:err("trying to set unknown usergroup `%s` to %s", usergroup, player)
    return false
  end

  -- 1. notify cami about usergroup changes
  -- 2. update database
  --  2.1 set expire at == NULL (if expireAt = nil)
  if (not isInitial) then
    CAMI:signalUserGroupChanged(player, old, usergroup, "Zen")

    local zenUserId = player:getZenUserId()
    local user = package.users:get(zenUserId)

    if (user) then
      user:setGroupId(group:getId())

      if (expiresAt) then
        user:setExpiresAt(expiresAt)
      end
    elseif (zenUserId ~= 0) then
      package.logger:err("user `%s` (zenUserId %s) not found", player:SteamID(), zenUserId)
    end
  end

  -- todo use PlayerTimerAPI for expireAt

  player:SetUserGroupInternal(usergroup)

  return true
end

---@param player Player
---@param permission? string
---@return boolean
function package.group:playerHasAccess(player, permission)
  if (not permission) then
    return true
  end

  local groupName = player:GetUserGroup()
  local groupTable = self:get(groupName)

  if (not groupTable) then
    return false
  end

  return groupTable:hasPermission(permission)
end

--
---@class Player
local Player = FindMetaTable("Player")

if (not Player.SetUserGroupInternal) then
  Player.SetUserGroupInternal = Player.SetUserGroup
end

---@param usergroup string
---@diagnostic disable-next-line
function Player:SetUserGroup(usergroup)
  package.group:setUsergroup(self, usergroup)
end

-- other logic
-- should be after methods/functions define

do
  -- negative ids for avoid collisions in database
  local groups = { -- id, permissions
    user = { 0, {} },
    admin = { -1, {}, 100 }, -- todo why 100?
    superadmin = { -2, {"*"}, math.huge }
  }

  for name, usergroup in pairs(CAMI:getUsergroups()) do
    local defaultGroup = groups[name]
    local id = defaultGroup[1]
    local permissions = defaultGroup[2]
    local weight = defaultGroup[3]

    local group = new(Group, {
      id = id,
      name = name,
      inherits = usergroup.Inherits,
      permissions = permissions,
      weight = weight or id,
      default = true
    })

    package.group:register(group, false) -- not notify cami because its we literally take these usergroups from it
  end
end

---@param player Player
---@param user Zen.User
package:listen(function(self, player, user)
  player:setZenUserId(user:getId())

  local groupName = self.group:getNameById(user:getGroupId())

  if (groupName) then
    self.group:setUsergroup(player, groupName, user:getExpiresAt(), true)
  end
end, "Zen.OnUserLoaded")