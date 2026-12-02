
# Cricket Pipeline — Scheduling Notes

## When changing the refresh time

1. Open com.cricket.pipeline.plist in VS Code.
2. Change Hour and Minute.
3. Save the file.
4. Run the following commands in Terminal.

```bash
# Validate
plutil -lint ~/Library/LaunchAgents/com.cricket.pipeline.plist

# Unload old schedule
launchctl bootout gui/$(id -u) ~/Library/LaunchAgents/com.cricket.pipeline.plist

# Load updated schedule
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.cricket.pipeline.plist

# Verify saved configuration
plutil -p ~/Library/LaunchAgents/com.cricket.pipeline.plist
```

Only reload if validation returns OK.
If a command fails, investigate before continuing.
