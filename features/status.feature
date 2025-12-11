Feature: Show repository status
  As a developer
  I want to check the current state of my repository
  So that I know whether metadata is expanded or contracted

  Background:
    Given a repository with meta-manager initialized

  Scenario: Check status in EXPANDED state
    Given the repository is in EXPANDED state
    When I run "meta-manager status"
    Then the command should succeed
    And the output should contain "Current state: EXPANDED"
    And the output should contain "Source URI: https://github.com/user/repo.git"
    And the output should contain "Tool prefixes: style"

  Scenario: Check status in CONTRACTED state
    Given the repository is in CONTRACTED state
    When I run "meta-manager status"
    Then the command should succeed
    And the output should contain "Current state: CONTRACTED"
