// Gives a file a custom Finder icon.
//
//   xcrun swift set-file-icon.swift <icon.icns> <file>
//
// Used by build-dmg.sh so the .dmg itself shows Origami's icon. Finder keeps
// the icon in the file's resource fork, which is lost over HTTP downloads.

import AppKit

let arguments = CommandLine.arguments
guard arguments.count == 3 else {
    FileHandle.standardError.write(Data("usage: set-file-icon.swift <icon.icns> <file>\n".utf8))
    exit(64)
}
guard let icon = NSImage(contentsOfFile: arguments[1]) else {
    FileHandle.standardError.write(Data("cannot read icon at \(arguments[1])\n".utf8))
    exit(66)
}
exit(NSWorkspace.shared.setIcon(icon, forFile: arguments[2], options: []) ? 0 : 1)
