Feature: Contract metadata to centralized state
  As a developer
  I want to contract metadata files to the mirror directory
  So that metadata is centralized and repository is cleaner

  Background:
    Given a repository with meta-manager initialized
    And the repository is in EXPANDED state

  Scenario: Successfully contract metadata for a single file
    Given metadata exists for "src/main.rb" at "src/.meta-manager/.file__main.rb/styler.json.ld"
    When I run "meta-manager contract"
    Then the command should succeed
    And the repository state should be "CONTRACTED"
    And metadata for "src/main.rb" should exist at ".meta-manager/mirror/.folder__src/.file__main.rb/styler.json.ld"
    And the directory "src/.meta-manager" should not exist

  Scenario: Cannot contract when already contracted
    Given the repository is in CONTRACTED state
    When I run "meta-manager contract"
    Then the command should fail
    And the error message should contain "already in CONTRACTED state"

  Scenario: Contract multiple metadata files from different directories
    Given metadata exists for "README.md" at ".meta-manager/.file__README.md/styler.json.ld"
    And metadata exists for "src/main.rb" at "src/.meta-manager/.file__main.rb/styler.json.ld"
    When I run "meta-manager contract"
    Then the command should succeed
    And metadata for "README.md" should exist at ".meta-manager/mirror/.file__README.md/styler.json.ld"
    And metadata for "src/main.rb" should exist at ".meta-manager/mirror/.folder__src/.file__main.rb/styler.json.ld"
