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
# Tests that the grader report's pinned rows don't cover its paging bar at the bottom of the window.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: The grader report's table stays under its paging bar
  In order to change how many students the grader report shows
  As a teacher
  I need the bar at the bottom of the window on top of the table, whose heading and average rows are pinned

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

  @javascript @accessibility
  Scenario Outline: The table's pinned rows stack within the report, below the paging bar, at <size>
    Given I change window size to "<size>"
    And I am on the "Course 1" "grades > Grader report > View" page logged in as "teacher1"
    Then "#sticky-footer" "css_element" should be visible
    # Moodle gives the pinned rows z-index 4, over the bar's 3; isolated, they only count within the report.
    And the "isolation" style of ".gradeparent" should be "isolate"
    And the "z-index" style of ".gradeparent tr.heading" should be "4"
    And the "sticky-footer" "region" should meet accessibility standards

    Examples:
      | size     |
      | large    |
      | 500x800  |
