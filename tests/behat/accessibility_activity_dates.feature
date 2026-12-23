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
# Tests that an activity's dates fit beside the sidebar strip at every width.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: An activity's dates fit the page at every width
  In order to read when an activity opens and is due
  As a user
  I need the dates to wrap onto their own lines when they don't fit side by side

  Background:
    Given the following "courses" exist:
      | fullname | shortname | category | format |
      | Course 1 | C1        | 0        | topics |
    And the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | One      | teacher1@example.com |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
    # Long dates (Wednesday, September), as wide as dates get in English.
    And the following "activities" exist:
      | activity | course | name         | idnumber | section | allowsubmissionsfromdate     | duedate                       |
      | assign   | C1     | Assignment 1 | assign1  | 1       | ##30 September 2026 10:00## | ##29 September 2027 17:00##   |

  @javascript @accessibility
  Scenario Outline: The Opened and Due dates fit the page at <size>
    Given I change window size to "<size>"
    And I am on the "Assignment 1" "assign activity" page logged in as "teacher1"
    Then I should see "Due:" in the ".activity-dates" "css_element"
    And the element ".activity-dates" should fit its width
    And the "body" "css_element" should meet accessibility standards

    Examples:
      | size     |
      | 1400x900 |
      | 900x900  |
      | 768x900  |
      | 500x800  |
