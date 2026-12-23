-- Migrated from ~/.tmux.conf and iTerm2.

-- tmux: the prefix is ctrl+a
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })

-- Tabs (tmux windows)
rex.bind("ctrl+a>space", "client.tab.next")
rex.bind("ctrl+a>tab", "client.tab.next")
rex.bind("ctrl+a>backspace", "client.tab.previous")
rex.bind("ctrl+a>c", "client.tab.new")
rex.bind("ctrl+a>t", "client.tab.next")
rex.bind("ctrl+a>shift+t", "client.tab.previous")

-- Panes
rex.bind("ctrl+a>v", "pane.split", { direction = "right" })
rex.bind("ctrl+a>s", "pane.split", { direction = "down" })
rex.bind("ctrl+a>enter", "pane.zoom")
rex.bind("ctrl+a>[", "pane.copy_mode.enter")
rex.bind("ctrl+a>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>l", "pane.focus", { direction = "right" })
rex.bind("ctrl+a>left", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>down", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>up", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>right", "pane.focus", { direction = "right" })

-- tmux's own default keys, which .tmux.conf doesn't list
rex.bind("ctrl+a>x", "pane.close")
rex.bind("ctrl+a>z", "pane.zoom")
rex.bind("ctrl+a>o", "pane.focus_next")
rex.bind("ctrl+a>shift+5", "pane.split", { direction = "right" }) -- %
rex.bind("ctrl+a>shift+'", "pane.split", { direction = "down" }) -- "
rex.bind("ctrl+a>shift+1", "pane.move_to_new_tab") -- !
rex.bind("ctrl+a>shift+e", "pane.balance")
rex.bind("ctrl+a>]", "pane.paste")
rex.bind("ctrl+a>n", "client.tab.next")
rex.bind("ctrl+a>p", "client.tab.previous")
rex.bind("ctrl+a>,", "client.tab.rename")
rex.bind("ctrl+a>shift+7", "client.tab.close") -- &
for i = 1, 9 do
  rex.bind("ctrl+a>" .. i, "client.tab.goto", { index = i })
end
rex.bind("ctrl+a>w", "pane.go_to")
rex.bind("ctrl+a>shift+4", "session.rename") -- $
rex.bind("ctrl+a>shift+9", "session.previous") -- (
rex.bind("ctrl+a>shift+0", "session.next") -- )

-- Resize, without the prefix
rex.bind("ctrl+up", "pane.resize", { amount = 2, direction = "up" })
rex.bind("ctrl+down", "pane.resize", { amount = 2, direction = "down" })
rex.bind("ctrl+left", "pane.resize", { amount = 8, direction = "left" })
rex.bind("ctrl+right", "pane.resize", { amount = 8, direction = "right" })

-- iTerm2: shift+enter sends a newline (0x0a, which is ctrl+j)
rex.bind("shift+enter", "pane.send_key", { key = "ctrl+j" })
