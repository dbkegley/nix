-- Tabs and sessions
rex.bind("alt+t", "client.tab.new")
rex.bind("alt+n", "session.new")
rex.bind("alt+w", "client.close")

-- Splits
rex.bind("alt+v", "pane.split", { direction = "right" })
rex.bind("alt+d", "pane.split", { direction = "down" })

-- Navigation
rex.bind("alt+h", "pane.focus.left")
rex.bind("alt+j", "pane.focus.down")
rex.bind("alt+k", "pane.focus.up")
rex.bind("alt+l", "pane.focus.right")
rex.bind("alt+shift+j", "client.tab.next")
rex.bind("alt+shift+k", "client.tab.previous")

rex.bind("alt+p", "client.palette.toggle")

-- Claude Code block picker
require("claude_picker")
rex.bind("alt+c", "claude_blocks")
