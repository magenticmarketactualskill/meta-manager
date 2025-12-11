# Installation and Testing Guide

This document provides detailed instructions for installing, testing, and using the meta-manager gem.

## Prerequisites

The meta-manager gem requires **Ruby 3.3.6 or higher**. Ensure Ruby is installed on your system before proceeding.

### Check Ruby Version

```bash
$ ruby --version
ruby 3.3.6 (2024-11-05 revision 75015d4c1f) [x86_64-linux]
```

If Ruby is not installed or the version is too old, install Ruby 3.3.6:

### Installing Ruby 3.3.6

**Using rbenv (recommended):**

```bash
$ rbenv install 3.3.6
$ rbenv global 3.3.6
```

**Using RVM:**

```bash
$ rvm install 3.3.6
$ rvm use 3.3.6 --default
```

**Using system package manager (Ubuntu/Debian):**

```bash
$ sudo apt-get update
$ sudo apt-get install ruby-full
```

## Installation from Source

### 1. Clone or Extract the Repository

If you have the gem source code:

```bash
$ cd /path/to/meta_manager
```

### 2. Install Bundler

```bash
$ gem install bundler
```

### 3. Install Dependencies

```bash
$ bundle install
```

This will install:
- thor (~> 1.3) - CLI framework
- rspec (~> 3.12) - Testing framework
- cucumber (~> 9.0) - BDD testing framework
- rake (~> 13.0) - Build tool

### 4. Build the Gem

```bash
$ gem build meta_manager.gemspec
```

This creates `meta_manager-1.0.0.gem` in the current directory.

### 5. Install the Gem Locally

```bash
$ gem install ./meta_manager-1.0.0.gem
```

### 6. Verify Installation

```bash
$ meta-manager version
meta-manager version 1.0.0
```

## Running Tests

### RSpec Unit Tests

Run all unit tests:

```bash
$ bundle exec rspec
```

Run specific test file:

```bash
$ bundle exec rspec spec/config_spec.rb
```

Run tests with verbose output:

```bash
$ bundle exec rspec --format documentation
```

### Cucumber Integration Tests

Run all feature tests:

```bash
$ bundle exec cucumber
```

Run specific feature:

```bash
$ bundle exec cucumber features/expand.feature
```

### Run All Tests

```bash
$ bundle exec rake
```

This runs both RSpec and Cucumber tests.

## Quick Start Example

### 1. Create a Test Repository

```bash
$ mkdir test_repo
$ cd test_repo
$ git init
```

### 2. Initialize meta-manager

```bash
$ meta-manager init \
    --sc-uri "https://github.com/test/repo.git" \
    --tool-prefix "style" \
    --tool-uri "https://github.com/test/tool.git"
✓ meta-manager initialized successfully
  Configuration created at .meta-manager/config.json
  Initial state: EXPANDED
```

### 3. Create a Source File

```bash
$ echo "# Test Project" > README.md
```

### 4. Add Metadata for the File

```bash
$ mkdir -p .meta-manager/.file__README.md
$ cat > .meta-manager/.file__README.md/styler.json.ld << 'EOF'
{
  "color": "blue",
  "fontWeight": "bold",
  "@context": "style:default",
  "@id": "sc:README.md"
}
EOF
```

### 5. Check Status

```bash
$ meta-manager status
Current state: EXPANDED
Source URI: https://github.com/test/repo.git
Tool prefixes: style
```

### 6. Contract Metadata

```bash
$ meta-manager contract
Contracted 1 metadata file(s)
✓ Repository contracted successfully
```

### 7. Verify Contracted Structure

```bash
$ tree .meta-manager
.meta-manager
├── config.json
└── mirror
    └── .file__README.md
        └── styler.json.ld
```

### 8. Expand Metadata

```bash
$ meta-manager expand
Expanded 1 metadata file(s)
✓ Repository expanded successfully
```

### 9. Verify Expanded Structure

```bash
$ tree .meta-manager
.meta-manager
├── config.json
└── .file__README.md
    └── styler.json.ld
```

## Development Workflow

### Making Changes

1. Create a feature branch:
   ```bash
   $ git checkout -b feature/my-feature
   ```

2. Make your changes to the code

3. Run tests to ensure nothing broke:
   ```bash
   $ bundle exec rake
   ```

4. Commit your changes:
   ```bash
   $ git add .
   $ git commit -m "Add my feature"
   ```

### Adding New Tests

**RSpec Test Example:**

Create a new file in `spec/`:

```ruby
# spec/my_feature_spec.rb
require 'spec_helper'

RSpec.describe MetaManager::MyFeature do
  describe '#my_method' do
    it 'does something' do
      expect(subject.my_method).to eq('expected result')
    end
  end
end
```

**Cucumber Feature Example:**

Create a new file in `features/`:

```gherkin
# features/my_feature.feature
Feature: My Feature
  As a user
  I want to use my feature
  So that I can accomplish something

  Scenario: Using my feature
    Given I have initialized meta-manager
    When I use my feature
    Then I should see the expected result
```

### Rebuilding the Gem

After making changes:

```bash
$ gem build meta_manager.gemspec
$ gem install ./meta_manager-1.0.0.gem --force
```

## Troubleshooting

### "Configuration file not found" Error

**Problem:** Running meta-manager commands outside an initialized repository.

**Solution:** Run `meta-manager init` first or navigate to a repository with `.meta-manager/config.json`.

### "Repository is already in EXPANDED state" Error

**Problem:** Trying to expand when already expanded.

**Solution:** Check current state with `meta-manager status` and use the appropriate command.

### Permission Denied Errors

**Problem:** Insufficient permissions to move files.

**Solution:** Ensure you have write permissions to the repository directory:

```bash
$ chmod -R u+w .meta-manager
```

### Tests Failing

**Problem:** Tests fail after making changes.

**Solution:**

1. Check Ruby version: `ruby --version`
2. Update dependencies: `bundle update`
3. Review error messages carefully
4. Run individual tests to isolate issues:
   ```bash
   $ bundle exec rspec spec/config_spec.rb
   ```

## Uninstallation

To remove the gem:

```bash
$ gem uninstall meta_manager
```

To remove all configuration from a repository:

```bash
$ rm -rf .meta-manager
```

## Additional Resources

- **README.md** - Complete usage documentation
- **CHANGELOG.md** - Version history and changes
- **examples/** - Example configuration and metadata files
- **spec/** - Unit test examples
- **features/** - Integration test examples

## Support

For issues, questions, or contributions:

- GitHub Issues: https://github.com/user/meta_manager/issues
- Documentation: https://github.com/user/meta_manager/wiki
- Email: team@metamanager.dev
