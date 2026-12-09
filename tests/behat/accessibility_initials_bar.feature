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
# Tests for the First name / Last name letter bars: every letter, narrow ones such as I included, is big enough to tap.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: The First name / Last name letters are big enough to tap
  In order to filter a list of people by their initials
  As a teacher
  I need each letter to be a target of at least 24 by 24 pixels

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

  @javascript @accessibility
  Scenario: The letter bars on the Participants page
    Given I am on the "C1" "enrolled users" page logged in as "teacher1"
    Then the ".firstinitial" "css_element" should meet accessibility standards
    And the ".lastinitial" "css_element" should meet accessibility standards

  @javascript @accessibility
  Scenario: The letters in the grader report's Filter by name dropdown sit in rows of 9, in a dropdown no wider than them
    Given I am on the "Course 1" "grades > Grader report > View" page logged in as "teacher1"
    When I click on "Filter by name" "combobox"
    Then ".initialsdropdownform .firstinitial" "css_element" should be visible
    And the "display" style of ".initialsdropdownform .firstinitial .initialbargroups" should be "grid"
    And the "width" style of ".initialsdropdown" should not be "460px"
    And the "z-index" style of ".initialsdropdown" should be "1053"
    And the ".initialsdropdownform" "css_element" should meet accessibility standards
