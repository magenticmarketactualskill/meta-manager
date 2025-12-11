# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2025-12-11

### Added
- Initial release of meta-manager gem
- `init` command to initialize meta-manager configuration
- `expand` command to distribute metadata throughout repository
- `contract` command to centralize metadata in mirror directory
- `status` command to display current repository state
- `version` command to show gem version
- JSON-LD metadata file support with @context and @id
- Comprehensive RSpec unit test suite
- Cucumber integration test suite
- Full documentation in README.md
- MIT License

### Features
- Dual-state metadata management (EXPANDED/CONTRACTED)
- File and folder metadata support
- URI-based linking with compact IRIs
- Tool integration via prefix-based contexts
- Automatic directory cleanup after state transitions
- Error handling for invalid states and missing files

### Documentation
- Complete README with usage examples
- API documentation for all classes and methods
- Cucumber feature files documenting behavior
- Configuration file format specification

## [Unreleased]

### Planned Features
- JSON-LD validation using RDF.rb library
- Metadata querying commands
- Bulk metadata operations
- Git hooks integration
- Web-based metadata editor
- Additional tool gems (linter, docs, security)

---

[1.0.0]: https://github.com/user/meta_manager/releases/tag/v1.0.0
