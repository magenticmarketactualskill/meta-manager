Feature: Expand metadata from contracted state
  As a developer
  I want to expand metadata files from the mirror directory
  So that metadata is distributed near source files

  Background:
    Given a repository with meta-manager initialized
    And the repository is in CONTRACTED state

  Scenario: Successfully expand metadata for a single file
    Given metadata exists for "README.md" in the mirror
    When I run "meta-manager expand"
    Then the command should succeed
    And the repository state should be "EXPANDED"
    And metadata for "README.md" should exist at ".meta-manager/.file__README.md/styler.json.ld"

  Scenario: Cannot expand when already expanded
    Given the repository is in EXPANDED state
    When I run "meta-manager expand"
    Then the command should fail
    And the error message should contain "already in EXPANDED state"

  Scenario: Expand multiple metadata files
    Given metadata exists for "README.md" in the mirror
    And metadata exists for "LICENSE.txt" in the mirror
    When I run "meta-manager expand"
    Then the command should succeed
    And metadata for "README.md" should exist at ".meta-manager/.file__README.md/styler.json.ld"
    And metadata for "LICENSE.txt" should exist at ".meta-manager/.file__LICENSE.txt/styler.json.ld"
