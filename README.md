# meta-manager

[![Ruby Version](https://img.shields.io/badge/ruby-%3E%3D%203.3.6-red.svg)](https://www.ruby-lang.org/)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE.txt)

**meta-manager** is a Ruby gem that manages JSON-LD metadata files in source code repositories. It provides commands to seamlessly transition between two organizational states: **EXPANDED** (distributed metadata near source files) and **CONTRACTED** (centralized metadata in a mirror directory).

## Features

- 🔄 **Dual-State Management**: Switch between expanded and contracted metadata organization
- 📋 **JSON-LD Support**: Use standard JSON-LD format for semantic metadata
- 🎯 **File and Folder Metadata**: Attach metadata to both files and directories
- 🔗 **URI-Based Linking**: Link metadata to source files using standardized URIs
- 🛠️ **Tool Integration**: Support multiple metadata tools with prefix-based contexts
- ✅ **Comprehensive Testing**: Full RSpec and Cucumber test coverage

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'meta_manager'
```

And then execute:

```bash
$ bundle install
```

Or install it yourself as:

```bash
$ gem install meta_manager
```

## Quick Start

### 1. Initialize meta-manager in your repository

```bash
$ cd /path/to/your/repository
$ meta-manager init \
    --sc-uri "https://github.com/user/repo.git" \
    --tool-prefix "style" \
    --tool-uri "https://github.com/user/meta_manager-tool-styler.git"
```

This creates `.meta-manager/config.json` with your configuration.

### 2. Create metadata files

Create metadata for a file:

```bash
$ mkdir -p .meta-manager/.file__README.md
$ cat > .meta-manager/.file__README.md/styler.json.ld << EOF
{
  "color": "blue",
  "fontWeight": "bold",
  "@context": "style:default",
  "@id": "sc:README.md"
}
EOF
```

### 3. Contract metadata before committing

```bash
$ meta-manager contract
✓ Repository contracted successfully
Contracted 1 metadata file(s)

$ git add .meta-manager/
$ git commit -m "Add metadata for README.md"
```

### 4. Expand metadata for local development

```bash
$ git pull
$ meta-manager expand
✓ Repository expanded successfully
Expanded 1 metadata file(s)
```

## Usage

### Commands

#### `meta-manager init`

Initialize meta-manager configuration in a repository.

```bash
$ meta-manager init \
    --sc-uri "https://github.com/user/repo.git" \
    --tool-prefix "style" \
    --tool-uri "https://github.com/user/tool.git"
```

**Options:**
- `--sc-uri`: Source code repository URI
- `--tool-prefix`: Short prefix for the tool (e.g., "style", "lint")
- `--tool-uri`: URI of the tool's schema repository

#### `meta-manager expand`

Expand metadata from contracted to distributed state.

```bash
$ meta-manager expand
✓ Repository expanded successfully
Expanded 5 metadata file(s)
```

**Precondition:** Repository must be in CONTRACTED state.

#### `meta-manager contract`

Contract metadata from distributed to centralized state.

```bash
$ meta-manager contract
✓ Repository contracted successfully
Contracted 5 metadata file(s)
```

**Precondition:** Repository must be in EXPANDED state.

#### `meta-manager status`

Display current repository state and configuration.

```bash
$ meta-manager status
Current state: EXPANDED
Source URI: https://github.com/user/repo.git
Tool prefixes: style
```

#### `meta-manager version`

Show the installed version of meta-manager.

```bash
$ meta-manager version
meta-manager version 1.0.0
```

## File Structure

### EXPANDED State

In the EXPANDED state, metadata files are distributed throughout the repository:

```
repository/
├── .meta-manager/
│   ├── config.json
│   └── .file__README.md/
│       └── styler.json.ld
├── README.md
└── src/
    ├── .meta-manager/
    │   ├── .file__main.rb/
    │   │   └── styler.json.ld
    │   └── .folder__lib/
    │       └── styler.json.ld
    ├── main.rb
    └── lib/
```

### CONTRACTED State

In the CONTRACTED state, all metadata is centralized in the mirror directory:

```
repository/
├── .meta-manager/
│   ├── config.json
│   └── mirror/
│       ├── .file__README.md/
│       │   └── styler.json.ld
│       └── .folder__src/
│           ├── .file__main.rb/
│           │   └── styler.json.ld
│           └── .folder__lib/
│               └── styler.json.ld
├── README.md
└── src/
    ├── main.rb
    └── lib/
```

## JSON-LD Metadata Format

Metadata files use JSON-LD format with the following structure:

```json
{
  "color": "red",
  "fontWeight": "bold",
  "@context": "style:default",
  "@id": "sc:path/to/file.ext"
}
```

### Key Properties

- **`@context`**: References the schema/vocabulary (uses tool prefix)
- **`@id`**: Unique identifier for the target file/folder (uses `sc:` prefix)
- **Custom properties**: Tool-specific metadata (e.g., `color`, `fontWeight`)

### Compact IRIs

meta-manager uses compact IRIs for readability:

- `sc:` prefix → Expands to source code repository URI
- `style:` prefix → Expands to tool repository URI

Example expansion:
- `sc:README.md` → `https://github.com/user/repo.git/README.md`
- `style:default` → `https://github.com/user/tool.git/default`

## Configuration

The `.meta-manager/config.json` file stores repository configuration:

```json
{
  "metalabels": [],
  "state": "EXPANDED",
  "sc_uri": "https://github.com/user/repo.git",
  "tool_uris": {
    "prefix": "style",
    "uri": "https://github.com/user/tool.git"
  }
}
```

### Configuration Properties

| Property | Type | Description |
|----------|------|-------------|
| `metalabels` | Array | Labels for categorizing metadata |
| `state` | String | Current state: `EXPANDED` or `CONTRACTED` |
| `sc_uri` | String | Source code repository URI |
| `tool_uris` | Object/Array | Tool prefix and URI mappings |

## Development

### Setup

```bash
$ git clone https://github.com/user/meta_manager.git
$ cd meta_manager
$ bundle install
```

### Running Tests

Run RSpec unit tests:

```bash
$ bundle exec rspec
```

Run Cucumber integration tests:

```bash
$ bundle exec cucumber
```

Run all tests:

```bash
$ bundle exec rake
```

### Building the Gem

```bash
$ gem build meta_manager.gemspec
```

### Installing Locally

```bash
$ gem install ./meta_manager-1.0.0.gem
```

## Use Cases

### Version Control Workflow

**Recommended approach**: Keep metadata in CONTRACTED state in version control.

```bash
# Before committing
$ meta-manager contract
$ git add .meta-manager/
$ git commit -m "Update metadata"

# After pulling
$ git pull
$ meta-manager expand
```

### Continuous Integration

Add to your CI pipeline:

```bash
# Expand metadata for testing
$ meta-manager expand

# Run tests with metadata available
$ bundle exec rspec

# Contract before deployment (optional)
$ meta-manager contract
```

### Tool Integration

External tools can read metadata in either state:

```ruby
# Tool reads metadata
config = JSON.parse(File.read('.meta-manager/config.json'))
if config['state'] == 'EXPANDED'
  # Read from distributed locations
  metadata = JSON.parse(File.read('src/.meta-manager/.file__main.rb/styler.json.ld'))
else
  # Read from mirror
  metadata = JSON.parse(File.read('.meta-manager/mirror/.folder__src/.file__main.rb/styler.json.ld'))
end
```

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/user/meta_manager.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

The gem is available as open source under the terms of the [MIT License](LICENSE.txt).

## Credits

Developed with ❤️ by the Meta Manager Team.

Special thanks to:
- [JSON-LD Community](https://json-ld.org/) for the linked data specification
- [Thor](https://github.com/rails/thor) for the excellent CLI framework
- [RSpec](https://rspec.info/) and [Cucumber](https://cucumber.io/) for testing frameworks
