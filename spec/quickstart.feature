# Frozen spec for the teammate setup. Executable by tests/smoke_compose.sh.
# Red twin: run the script against a clean checkout of upstream main (no
# compose file); it must exit non-zero. Green: run it on this branch.

Feature: Local Temporal 101 setup with Docker Compose

  Scenario: docker compose up gives a healthy dev server and UI
    Given a fresh clone with only Docker installed
    When I run "docker compose up -d --build --wait"
    Then "temporal operator cluster health" inside the temporal container prints "SERVING"
    And the Web UI answers HTTP 200 on localhost port 8233
    And the published ports are bound to 127.0.0.1 only

  Scenario: Exercise 1 returns Hello <name>
    Given the dev server is healthy
    When I start the Exercise 1 worker inside the course container
    And I start workflow "GreetSomeone" on task queue "greeting-tasks" with input "Smoke"
    Then the workflow status is COMPLETED
    And its result is "Hello Smoke!"
