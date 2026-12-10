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
# Tests that the previous and next activity bar doesn't cover pages that pin their own bar to the bottom of the window.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: The previous and next activity bar stays off pages with their own bottom bar
  In order to use the paging at the bottom of assignment submissions
  As a teacher
  I need the previous and next activity bar not to sit on top of it

  Background:
    Given the following "courses" exist:
      | fullname | shortname | category | format |
      | Course 1 | C1        | 0        | topics |
    And the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | One      | teacher1@example.com |
      | student1 | Student   | One      | student1@example.com |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
      | student1 | C1     | student        |
    And the following "activities" exist:
      | activity | course | name         | idnumber | section |
      | assign   | C1     | Assignment 1 | assign1  | 1       |
      | page     | C1     | Page 1       | page1    | 1       |
    And I change window size to "large"

  @javascript @accessibility
  Scenario: The bar is on the assignment's own page but not on its submissions, which pin their own paging bar
    Given I am on the "Assignment 1" "assign activity" page logged in as "teacher1"
    Then ".activity-navigation" "css_element" should be visible
    When I navigate to "Submissions" in current page administration
    Then "#sticky-footer" "css_element" should be visible
    And ".activity-navigation" "css_element" should not be visible
    And the "#sticky-footer" "css_element" should meet accessibility standards
