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
# Tests for the bulk editing footer on small screens: everything fits on one row, and the close button is clear of
# the sidebar's round Menu button; its buttons show a solid ring with keyboard focus.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: The bulk editing footer fits beside the sidebar on small screens
  In order to close bulk editing on a phone
  As a teacher
  I need the close button clear of the other buttons and of the sidebar's round Menu button

  Background:
    Given the following "courses" exist:
      | fullname | shortname | category | numsections | initsections |
      | Course 1 | C1        | 0        | 1           | 1            |
    And the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | One      | teacher1@example.com |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
    And the following "activities" exist:
      | activity | course | name              | section |
      | assign   | C1     | Activity sample 1 | 0       |

  @javascript @accessibility
  Scenario Outline: The close button is clear of Delete and of the round Menu button at <size>
    Given I change window size to "<size>"
    And I am on the "C1" "Course" page logged in as "teacher1"
    And I switch edit mode in Snap
    When I click on "Bulk actions" "button"
    Then "[data-for='bulkaction'][data-action='cmDelete']" should end at least 0 pixels left of "[data-for='bulkcancel']"
    And "[data-for='bulkcancel']" should end at least 8 pixels left of ".snap-sidebar-menu-trigger"
    And I click on "Select activity Activity sample 1" "checkbox"
    And I click on "[data-for='bulkcancel']" "css_element"
    And "sticky-footer" "region" should not be visible

    Examples:
      | size    |
      | 500x900 |
      | 700x900 |

  @javascript @accessibility
  Scenario: On a phone, Select all shows "All" and the checkbox is still named Select all
    Given I change window size to "500x900"
    And I am on the "C1" "Course" page logged in as "teacher1"
    And I switch edit mode in Snap
    When I click on "Bulk actions" "button"
    Then ".snap-selectall-short" "css_element" should be visible
    And the "aria-hidden" attribute of ".snap-selectall-short" "css_element" should contain "true"
    And I click on "Select activity Activity sample 1" "checkbox"
    And the "Select all" "checkbox" should be enabled
    And the "sticky-footer" "region" should meet accessibility standards

  @javascript @accessibility
  Scenario: The footer's buttons show a solid white ring with keyboard focus, on the footer's brand colour
    Given I am on the "C1" "Course" page logged in as "teacher1"
    And I switch edit mode in Snap
    And I click on "Bulk actions" "button"
    And I click on "Select activity Activity sample 1" "checkbox"
    When I set the focus on the "[data-for='bulkaction'][data-action='cmDelete']" "css_element"
    And I press the tab key
    Then the focused element is "[data-for='bulkcancel']" "css_element"
    And the "outline-style" style of "[data-for='bulkcancel']" should be "solid"
    And the "outline-width" style of "[data-for='bulkcancel']" should be "3px"
    And the "outline-color" style of "[data-for='bulkcancel']" should be "rgb(255, 255, 255)"
