---@type PackageMeta
return {
  id = "team.meadows.aura",
  title = "Aura",
  description = "Admin system with CAMI compatibility",
  icon = "https://github.com/TeamMeadows/aura/raw/develop/assets/logo.png",
  homepageUrl = "https://github.com/TeamMeadows/aura",
  documentation = "https://github.com/TeamMeadows/aura/blob/master/README.md#developer-reference",
  version = "1.0.0-alpha.1+development",
  kind = "system",
  files = {
    dir = "common",
    server = {
      "core/groups/class",
      "core/groups/common",
      "core/groups/permissions",
      "core/users/class",
      "core/users/common",
      "core/commands/help",
      "core/commands/conf",
      "core/commands/class",
      "core/commands/common",
      "modules/class",
      "modules/common",
      "modules/noclip/module",
    }
  },
  dependencies = {
    server = {
      atomic = "^1.0.0-alpha.1",
      ["io.glua.cami"] = "*",
      ["team.meadows.orm"] = "^1.0.0-alpha.3",
      ["team.meadows.notification-api"] = "^1.0.0",
    }
  },
  language = {
    en = {
      ["kicked"] = "Administrator %s (%s) has been kicked you out of server for `%s`.",
      ["ban.kick_message"] = "You have been banned from the server.\n\nAdministrator: %s (%s)\nReason: %s\nUnban in: %s",
      ["never"] = "never",
      ["date"] = "%d.%m.%Y at %H:%M",

      -- Menu
      ["menu.home"] = "Homepage",
      ["menu.players"] = "Players",
      ["menu.groups"] = "Groups",
      ["menu.bans"] = "Bans",
      ["menu.logs"] = "Logs",
      ["menu.settings"] = "Settings",
    },
    ru = {
      ["kicked"] = "Администратор %s (%s) кикнул вас с сервера по причине `%s`.",
      ["ban.kick_message"] = "Вы получили блокировку на сервере.\n\nАдминистратор: %s (%s)\nПричина: %s\nРазблокировка через: %s",
      ["never"] = "никогда",
      ["date"] = "%d.%m.%Y в %H:%M",

      -- Menu
      ["menu.home"] = "Домашняя страница",
      ["menu.users"] = "Игроки",
      ["menu.groups"] = "Группы",
      ["menu.bans"] = "Блокировки",
      ["menu.logs"] = "Логи",
      ["menu.settings"] = "Настройки",
    }
  }
}