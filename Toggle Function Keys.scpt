-- Apple Script to Toggle Function Keys / Media keys on/off
-- Tested on macOS Sonoma (14.2.1) Jan 2024, macOS Monterey (12.6.2) July 2023, macOS Ventura (13.4.1) July 2023
-- Project Path: https://github.com/MrSimonC/Toggle-Mac-Function-Keys

set osver to system version of (system info)

if osver ≥ 13.0 then
	open location "x-apple.systempreferences:com.apple.Keyboard-Settings.extension"
	
	if osver ≥ 14.0 then
		tell application "System Settings"
			reveal anchor "FunctionKeys" of pane id "com.apple.Keyboard-Settings.extension"
		end tell
	else
		tell application "System Events" to tell process "System Settings"
			-- Wait for the Keyboard window to appear
			repeat until (exists window whose name begins with "Keyboard")
				delay 0.5
			end repeat
			
			-- Wait until the group is displayed
			repeat until exists group 1 of group 2 of splitter group 1 of group 1 of window 1
				delay 0.5
			end repeat
			
			-- Click the appropriate button
			set keyboardButton to 3
			try
				click button keyboardButton of group 2 of scroll area 1 of group 1 of group 2 of splitter group 1 of group 1 of window 1
			on error errorMessage number errorNumber
				if errorNumber is -1719 then
					set keyboardButton to 1
					click button keyboardButton of group 2 of scroll area 1 of group 1 of group 2 of splitter group 1 of group 1 of window 1
				end if
			end try
			
			-- Wait for the sheet to appear
			repeat until sheet 1 of window 1 exists
				delay 0.5
			end repeat
			
			-- Click Function Keys
			keystroke "f"
		end tell
	end if

	tell application "System Events" to tell process "System Settings"
		-- Wait for the checkbox to appear
		repeat until exists checkbox "Use F1, F2, etc. keys as standard function keys" of group 1 of scroll area 1 of group 2 of splitter group 1 of group 1 of sheet 1 of window 1
			delay 0.5
		end repeat
		
		-- Click the checkbox
		click checkbox "Use F1, F2, etc. keys as standard function keys" of group 1 of scroll area 1 of group 2 of splitter group 1 of group 1 of sheet 1 of window 1
		
		-- Click the "Done" button
		click button 1 of group 2 of splitter group 1 of group 1 of sheet 1 of window 1
		
		-- Wait for the sheet to close
		repeat
			try
				repeat while sheet 1 of window 1 exists
					delay 0.5
				end repeat
				exit repeat
			end try
		end repeat
	end tell
	
	tell application "System Settings" to quit
else
	-- For macOS Monterey and below
	tell application "System Preferences"
		set current pane to pane "com.apple.preference.keyboard"
	end tell
	
	tell application "System Events"
		if UI elements enabled then
			tell application process "System Preferences"
				repeat until exists tab group 1 of window "Keyboard"
					delay 0.5
				end repeat
				click radio button "Keyboard" of tab group 1 of window "Keyboard"
				try
					click checkbox "Use F1, F2, etc. keys as standard function keys on external keyboards" of tab group 1 of window "Keyboard"
				end try
				try
					click checkbox "Use F1, F2, etc. keys as standard function keys" of tab group 1 of window "Keyboard"
				end try
			end tell
			tell application "System Preferences" to quit
		else
			-- GUI scripting not enabled. Display an alert
			tell application "System Preferences"
				activate
				set current pane to pane "com.apple.preference.security"
				display dialog "UI element scripting is not enabled. Please activate this app under Privacy -> Accessibility so it can access the settings it needs."
			end tell
		end if
	end tell
end if