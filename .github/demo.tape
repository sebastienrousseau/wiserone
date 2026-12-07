# SPDX-FileCopyrightText: 2024-2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT

Output .github/demo.gif

Set Shell "bash"
Set FontSize 14
Set Width 1000
Set Height 520
Set Padding 20
Set Theme "Catppuccin Mocha"
Set TypingSpeed 35ms
Set Framerate 15

Hide
Type `rm -rf /tmp/wiserone-demo && mkdir -p /tmp/wiserone-demo && cp -R _layouts quotes /tmp/wiserone-demo/ && export PATH=$PWD/target/release:$PATH PS1='$ ' && cd /tmp/wiserone-demo && clear`
Enter
Sleep 1s
Show

Type "wiserone daily ./quotes/quotes.json"
Enter
Sleep 2s

Type "ls -1 docs"
Enter
Sleep 2s

Type "grep -o '<h1[^>]*>[^<]*</h1>' docs/index.html"
Enter
Sleep 3s
