# Web TTS Debugging Guide

## Testing Text-to-Speech on Web

The app is running at: **http://localhost:62259** (or similar URL shown in terminal)

### How to Check TTS Functionality

1. **Open the app** in your browser
2. **Press F12** to open Developer Tools
3. Go to the **Console** tab
4. **Click the speaker/volume icon** on any slide to test TTS

### Expected Console Output

If TTS is working, you should see logs like:

```
Initializing TTS...
Getting voices...
Got voices: [Array] (type: Array)
Voices list length: 5
TTS initialized with 5 voices
First voice: {name: 'Google US English', locale: 'en-US'}

=== Starting TTS ===
Text: Module 4: Complete Math Study Guide Multi-Step Percent Problems...
Setting voice: {name: 'Google US English', locale: 'en-US'}
Setting speech rate to: 0.5
Setting pitch to: 1
Setting volume to: 1
Calling speak() with 234 characters
Speak result: 1
```

### Common Issues and Solutions

#### Issue: "No voices available" or Empty voices list
**Cause**: Web Speech API not initialized on first load
**Solution**: 
- Refresh the page (F5)
- Click the settings icon (⚙️) to trigger voice initialization
- Try again

#### Issue: Speak result is 0 or null
**Cause**: Web Speech API might not be supported or requires HTTPS
**Solution**:
- Use Chrome, Edge, or Firefox (Safari has limited Web Speech API support)
- If in production, ensure the site is served over HTTPS
- Some browser extensions may block Web Speech API

#### Issue: Sound doesn't play but no console error
**Cause**: Browser audio might be muted or permissions denied
**Solution**:
- Check browser volume and site permissions
- Click anywhere on the page first (some browsers require user gesture)
- Refresh and try again

#### Issue: Voice settings don't apply
**Cause**: Web Speech API has limited voice control support
**Solution**:
- Pitch and speed work on all browsers
- Voice selection works on Chrome/Edge but may be limited on other browsers
- Try a different voice from the dropdown menu

### Browser Compatibility

| Browser | Support | Notes |
|---------|---------|-------|
| Chrome | ✅ Full | Best support, all features work |
| Edge | ✅ Full | Same as Chrome |
| Firefox | ⚠️ Limited | Voices may be limited |
| Safari | ⚠️ Limited | Partial support, may need HTTPS |
| Opera | ✅ Full | Same as Chrome |

### Enabling Additional Logging

To get more detailed logs, uncomment any `print()` statements you want in:
- `lib/main.dart` - `_initializeTts()` and `_toggleReadAloud()` methods

The logs appear in the browser console (F12 → Console tab).
