# Quick Start Guide

## Your Alias Manager is Ready!

### Testing It Out

Since the binary is now in your PATH (`~/bin/am`), you can test it in your actual shell (not this Claude Code session).

#### Step 1: Open a new terminal and run

```bash
am init
```

This will add the auto-source wrapper to your `.zshrc`. You'll see:

```
✓ Alias Manager initialized successfully!

Added auto-source wrapper to: /Users/alnavarro/.zshrc
Backup created at: /Users/alnavarro/.zshrc.bak

Next step:
  Restart your shell or run: source /Users/alnavarro/.zshrc

From now on, aliases will take effect immediately after add/update/delete!
```

#### Step 2: Source your shell or restart your terminal

```bash
source ~/.zshrc
```

#### Step 3: Test adding an alias

```bash
am add hello 'echo "Hello from alias manager!"'
```

You should see:
```
✓ Alias added successfully!

  hello → echo "Hello from alias manager!"
```

#### Step 4: Test the alias immediately (no manual sourcing needed!)

```bash
hello
```

Should output: `Hello from alias manager!`

### It Works!

From this point forward:
- `am add` - Adds alias and reloads shell automatically
- `am update` - Updates alias and reloads automatically
- `am delete` - Deletes alias and reloads automatically
- `am list` - Shows all your aliases
- `am export` / `am import` - Back up and restore aliases as JSON
- `am sync` - Sync aliases across machines via a private GitHub Gist (requires the [`gh`](https://cli.github.com) CLI)

## Current Status

✅ Your system already has the wrapper installed
✅ Binary is in your PATH (`~/bin/am`)
✅ All you need to do is open a fresh terminal and start using it!

## Project Files

Your complete alias manager includes:

```
am/
├── am                          # Compiled binary
├── main.go                     # Entry point
├── cmd/                        # CLI commands
│   ├── root.go                 # Root command
│   ├── init.go                 # Init command (auto-source setup)
│   ├── add.go                  # Add aliases
│   ├── list.go                 # List aliases
│   ├── update.go               # Update aliases
│   └── delete.go               # Delete aliases
├── internal/
│   ├── alias/                  # Core logic
│   │   ├── models.go           # Data structures
│   │   ├── parser.go           # Alias parsing (88.2% coverage)
│   │   ├── manager.go          # CRUD operations
│   │   └── *_test.go           # Comprehensive tests
│   ├── dotfile/                # File I/O
│   │   ├── handler.go          # Read/write with backups (61.6% coverage)
│   │   └── *_test.go
│   └── shell/                  # Shell detection
│       ├── detector.go         # Detect bash/zsh (95.7% coverage)
│       └── *_test.go
├── README.md                   # Full documentation
├── CONTRIBUTING.md             # Contribution guidelines
├── LICENSE                     # MIT License
├── .gitignore                  # Git ignore rules
├── Formula/am.rb               # Homebrew formula copy
├── scripts/update-homebrew-formula.sh
└── go.mod                      # Go dependencies
```

## Next Steps for Publishing

### 1. Initialize Git Repository

```bash
cd /Users/alnavarro/Development/am
git init
git add .
git commit -m "Initial commit: Alias Manager v1.0.0"
```

### 2. Create GitHub Repository

```bash
# Create repo on GitHub, then:
git remote add origin https://github.com/navio/am.git
git branch -M main
git push -u origin main
```

### 3. Create First Release

```bash
git tag v1.0.0
git push origin v1.0.0
```

Then create a release on GitHub using the tag.

### 4. Update the Homebrew Tap

After the release tag exists on GitHub, update the formula and its checksum:

```bash
./scripts/update-homebrew-formula.sh v1.2.2 \
  Formula/am.rb \
  ../homebrew-tap/Formula/am.rb

./scripts/verify-homebrew-formula.sh \
  Formula/am.rb \
  ../homebrew-tap/Formula/am.rb
```

Commit and push the tap formula. Users can then install it with:

```bash
brew install navio/tap/am
```

## Test Coverage

- Shell Detection: **95.7%**
- Alias Operations: **88.2%**
- File Handling: **61.6%**
- **All tests passing** ✓

## Features Implemented

✅ Auto-detect shell (bash/zsh)
✅ Add/List/Update/Delete aliases
✅ Search aliases by name
✅ Automatic backups (.bak files)
✅ Preserve comments and formatting
✅ Auto-source wrapper (`am init`)
✅ Comprehensive tests
✅ Full documentation
✅ Homebrew formula template
✅ MIT License
✅ Contributing guidelines

Enjoy your new alias manager! 🎉
