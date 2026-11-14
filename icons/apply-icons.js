// Puts the icons on the Desktop launchers. Run: osascript -l JavaScript icons/apply-icons.js
ObjC.import('AppKit');
const dir = $.NSString.stringWithString($.NSProcessInfo.processInfo.environment.objectForKey('PWD')).js;
const home = $.NSHomeDirectory().js;
[['update.png', 'Mac Update.command'], ['cleanup.png', 'Mac Cleanup.command']].map(([png, file]) => {
  const img = $.NSImage.alloc.initWithContentsOfFile(dir + '/icons/' + png);
  return file + ': ' + $.NSWorkspace.sharedWorkspace.setIconForFileOptions(img, home + '/Desktop/' + file, 0);
}).join('\n');
