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
# Tests that a form's Save bar grows to fit its buttons when they wrap onto more rows.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: A form's Save bar fits all its buttons on narrow screens
  In order to save a form on a phone
  As a teacher
  I need every button in the bar at the bottom of the window to be whole, also when they wrap onto two rows

  Background:
    Given the following "courses" exist:
      | fullname | shortname | category |
      | Course 1 | C1        | 0        |
    And the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | One      | teacher1@example.com |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
    And the following "activities" exist:
      | activity | course | name         | idnumber |
      | assign   | C1     | Assignment 1 | assign1  |
    # Long enough to wrap the buttons onto two rows in Behat's narrowest window, as the usual labels do on phones.
    And the following "language customisations" exist:
      | component | stringid              | value                                     |
      | core      | savechangesanddisplay | Save the changes and display the activity |

  @javascript @accessibility
  Scenario: The Save bar grows to fit its buttons when they wrap onto two rows
    Given I change window size to "500x800"
    And I am on the "Assignment 1" "assign activity editing" page logged in as "teacher1"
    Then "#sticky-footer #id_cancel" "css_element" should be visible
    # Moodle's Behat styles put the bar in the page's flow, so the buttons are checked against the bar, not the window.
    And the top and bottom of "#id_submitbutton2" should be inside "#sticky-footer"
    And the top and bottom of "#id_cancel" should be inside "#sticky-footer"
    And the "sticky-footer" "region" should meet accessibility standards
