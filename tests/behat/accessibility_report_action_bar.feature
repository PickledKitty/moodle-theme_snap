# This file is part of Moodle - http://moodle.org/
#
# Moodle is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# Moodle is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with Moodle.  If not, see <http://www.gnu.org/licenses/>.
#
# Tests for the bar above the grader report and assignment submissions (Search users, Filter by name...) on narrow
# screens: it wraps instead of running off the screen, with Search users on a line of its own.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: The search and filter bar above reports fits narrow screens
  In order to search and filter a report on a phone
  As a teacher
  I need the bar above it to fit the screen, with a search box I can read

  Background:
    Given the following "courses" exist:
      | fullname | shortname | category |
      | Course 1 | C1        | 0        |
    And the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | One      | teacher1@example.com |
      | student1 | Student   | One      | student1@example.com |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
      | student1 | C1     | student        |
    And the following "activities" exist:
      | activity | course | name         | idnumber |
      | assign   | C1     | Assignment 1 | assign1  |
    And I change window size to "640x900"

  @javascript @accessibility
  Scenario: On the grader report, Search users has its own line and nothing runs past the window
    Given I am on the "Course 1" "grades > Grader report > View" page logged in as "teacher1"
    Then the "flex-basis" style of ".tertiary-navigation .navitem:has(> .user-search)" should be "100%"
    And the right edge of ".tertiary-navigation .initialswidget" should be inside the window
    And the right edge of ".secondary-navigation" should be inside the window
    And the ".tertiary-navigation" "css_element" should meet accessibility standards

  @javascript @accessibility
  Scenario: On assignment submissions, Search users has its own line, and the rest wraps to fit
    Given I am on the "Assignment 1" "assign activity" page logged in as "teacher1"
    And I navigate to "Submissions" in current page administration
    Then the "flex-basis" style of ".tertiary-navigation .navitem:has(> .user-search)" should be "100%"
    And the right edge of ".tertiary-navigation .initialswidget" should be inside the window
    And the right edge of ".tertiary-navigation .btn-primary" should be inside the window
    And the ".tertiary-navigation" "css_element" should meet accessibility standards

  @javascript
  Scenario: The grader report has no blank space after its last column
    Given I change window size to "large"
    When I am on the "Course 1" "grades > Grader report > View" page logged in as "teacher1"
    Then the "padding-right" style of ".gradeparent table" should be "0px"
