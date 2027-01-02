local p = {
  mpvpaper = require("hyprland.plugins.mpvpaper"),
}

hl.on("config.reloaded", function()
  if p.mpvpaper.installed then
    p.mpvpaper.reload()
  end
end)

hl.on("hyprland.start", function()
  hl.exec_cmd("hyprpm reload -n")

  hl.exec_cmd("uwsm-app -s s -- lxpolkit")
  hl.exec_cmd("uwsm-app -s s -- waybar")
  hl.exec_cmd("uwsm-app -s b -- wl-paste --type text --watch cliphist store")
  hl.exec_cmd("uwsm-app -s b -- wl-paste --type image --watch cliphist store")
  hl.exec_cmd("uwsm-app -s b -- hyprpaper")
  hl.exec_cmd("uwsm-app -s b -- nm-applet")

  -- WORKSPACES
  local workspaces = {
    [1] = {
      "firefox",
    },
    [2] = {
      "Telegram",
    },
    [3] = {
      "kitty",
      "keepassxc",
      "pavucontrol",
      "blueberry",
    },
    [4] = {
      "obsidian",
    },
  }

  for workspace, apps in pairs(workspaces) do
    for index, app in ipairs(apps) do
      local function launch()
        hl.exec_cmd("uwsm-app -- " .. app, { workspace = workspace })
      end

      if index == 1 then
        launch()
      else
        hl.timer(launch, {
          timeout = (index - 1) * 1000,
          type = "oneshot",
        })
      end
    end
  end
end)
