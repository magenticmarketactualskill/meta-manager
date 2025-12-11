# frozen_string_literal: true

require_relative 'lib/meta_manager/version'

Gem::Specification.new do |spec|
  spec.name          = "meta_manager"
  spec.version       = MetaManager::VERSION
  spec.authors       = ["Meta Manager Team"]
  spec.email         = ["team@metamanager.dev"]

  spec.summary       = "Manage JSON-LD metadata files in source code repositories"
  spec.description   = "meta-manager provides commands to expand and contract metadata files between distributed and centralized states, using JSON-LD for semantic interoperability."
  spec.homepage      = "https://github.com/magenticmarketactualskill/meta_manager"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 3.3.6"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"

  spec.files = Dir[
    'lib/**/*.rb',
    'bin/*',
    'README.md',
    'LICENSE.txt',
    'CHANGELOG.md'
  ]
  
  spec.bindir        = "bin"
  spec.executables   = ["meta-manager"]
  spec.require_paths = ["lib"]

  spec.add_dependency "thor", "~> 1.3"
  
  spec.add_development_dependency "rspec", "~> 3.12"
  spec.add_development_dependency "cucumber", "~> 9.0"
  spec.add_development_dependency "rake", "~> 13.0"
end
