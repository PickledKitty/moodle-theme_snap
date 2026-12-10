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
# Tests for the column headings of Moodle's sortable tables: the sort links and the hide/show column buttons
# are big enough to tap.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: The sort links and hide buttons in table column headings are big enough to tap
  In order to sort a table or hide its columns on a phone
  As a teacher
  I need each sort link to be at least 24 pixels tall and each hide or show button at least 24 by 24 pixels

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
      | activity | course | name            | assignsubmission_onlinetext_enabled |
      | assign   | C1     | Test assignment | 1                                   |
    And I change window size to "640x900"

  @javascript @accessibility
  Scenario: The assignment submissions table's sort links and hide buttons
    Given I am on the "Test assignment" "assign activity" page logged in as "teacher1"
    When I navigate to "Submissions" in current page administration
    Then the "min-height" style of "th a[data-sortby='firstname']" should be "24px"
    And the "min-height" style of "th a[data-sortby='email']" should be "24px"
    And the "min-height" style of "th a[data-action='hide'][data-column='email']" should be "24px"
    And the "min-width" style of "th a[data-action='hide'][data-column='email']" should be "24px"
    And the "thead" "css_element" should meet accessibility standards

  @javascript @accessibility
  Scenario: A hidden column's show button is as big as the hide button was
    Given I am on the "Test assignment" "assign activity" page logged in as "teacher1"
    And I navigate to "Submissions" in current page administration
    When I click on "th a[data-action='hide'][data-column='email']" "css_element"
    Then "th a[data-action='show'][data-column='email']" "css_element" should be visible
    And the "min-height" style of "th a[data-action='show'][data-column='email']" should be "24px"
    And the "min-width" style of "th a[data-action='show'][data-column='email']" should be "24px"
    And the "thead" "css_element" should meet accessibility standards

  @javascript @accessibility
  Scenario: The Participants table's sort links
    When I am on the "C1" "enrolled users" page logged in as "teacher1"
    Then the "min-height" style of "th a[data-sortby='firstname']" should be "24px"
    And the "min-height" style of "th a[data-sortby='lastname']" should be "24px"
    And the "thead" "css_element" should meet accessibility standards
