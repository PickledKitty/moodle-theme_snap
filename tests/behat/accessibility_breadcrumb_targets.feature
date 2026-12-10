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
# Tests for the breadcrumbs under the page title: each link, and Exit activity, is big enough to tap.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: The breadcrumb links are big enough to tap
  In order to go back up the course from an activity on a phone
  As a student
  I need each breadcrumb link and Exit activity to be at least 24 pixels tall

  Background:
    Given the following "courses" exist:
      | fullname | shortname | category | numsections |
      | Course 1 | C1        | 0        | 1           |
    And the following "users" exist:
      | username | firstname | lastname | email                |
      | student1 | Student   | One      | student1@example.com |
    And the following "course enrolments" exist:
      | user     | course | role    |
      | student1 | C1     | student |
    And the following "activities" exist:
      | activity | course | name            | section |
      | assign   | C1     | Test assignment | 1       |

  @javascript @accessibility
  Scenario: On a narrow screen
    Given I change window size to "640x900"
    When I am on the "Test assignment" "assign activity" page logged in as "student1"
    Then every ".breadcrumb-nav .breadcrumb a" should be at least 24 pixels tall
    And every ".breadcrumb-nav .snap-exit-activity" should be at least 24 pixels tall
    And the ".breadcrumb-nav" "css_element" should meet accessibility standards

  @javascript @accessibility
  Scenario: On a wide screen, with My Courses and the course in the breadcrumbs
    Given I change window size to "large"
    When I am on the "Test assignment" "assign activity" page logged in as "student1"
    Then every ".breadcrumb-nav .breadcrumb a" should be at least 24 pixels tall
    And every ".breadcrumb-nav .snap-exit-activity" should be at least 24 pixels tall
    And the ".breadcrumb-nav" "css_element" should meet accessibility standards
