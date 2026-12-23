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

-- Resize, without the prefix
rex.bind("ctrl+up", "pane.resize", { amount = 2, direction = "up" })
rex.bind("ctrl+down", "pane.resize", { amount = 2, direction = "down" })
rex.bind("ctrl+left", "pane.resize", { amount = 8, direction = "left" })
rex.bind("ctrl+right", "pane.resize", { amount = 8, direction = "right" })

-- iTerm2: shift+enter sends a newline (0x0a, which is ctrl+j)
rex.bind("shift+enter", "pane.send_key", { key = "ctrl+j" })
