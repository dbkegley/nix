-- Tabs and sessions
rex.bind("alt+t", "client.tab.new")
rex.bind("alt+n", "session.new")
rex.bind("alt+w", "client.close")

-- Splits
rex.bind("alt+shift+v", "pane.split", { direction = "right" })
rex.bind("alt+shift+d", "pane.split", { direction = "down" })

-- Navigation
rex.bind("alt+shift+h", "pane.focus_previous")
rex.bind("alt+shift+l", "pane.focus_next")
rex.bind("alt+shift+j", "client.tab.next")
rex.bind("alt+shift+k", "client.tab.previous")

rex.bind("alt+shift+p", "client.palette.toggle")
