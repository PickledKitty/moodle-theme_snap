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
# Tests for the bulk editing footer's buttons: a light tint behind the button under the mouse, on the footer's brand
# colour, in light and dark mode, only when the button can be used.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: The bulk editing footer's buttons show which one is under the mouse
  In order to see which bulk action I'm about to use
  As a teacher
  I need the button under the mouse to change colour, in light and dark mode

  Background:
    Given the following config values are set as admin:
      | enablecolourmodes | 1 | theme_boost |
    And the following "courses" exist:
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
  Scenario Outline: A tint behind the hovered button in <mode> mode, once an activity is selected
    Given the following "user preferences" exist:
      | user     | preference             | value  |
      | teacher1 | theme_boost_colourmode | <mode> |
    And I am on the "C1" "Course" page logged in as "teacher1"
    And I switch edit mode in Snap
    And I click on "Bulk actions" "button"
    When I hover "[data-for='bulkaction'][data-action='cmDuplicate']" "css_element"
    Then the "background-color" style of "[data-for='bulkaction'][data-action='cmDuplicate']" should be "rgba(0, 0, 0, 0)"
    And I click on "Select activity Activity sample 1" "checkbox"
    # Off the button and back, as the browser only notices what's under the mouse when it moves.
    And I hover "[data-for='bulkaction'][data-action='moveCm']" "css_element"
    And I hover "[data-for='bulkaction'][data-action='cmDuplicate']" "css_element"
    And the "background-color" style of "[data-for='bulkaction'][data-action='cmDuplicate']" should be "<tint>"
    And the "sticky-footer" "region" should meet accessibility standards

    Examples:
      | mode  | tint                      |
      | light | rgba(255, 255, 255, 0.15) |
      | dark  | rgba(255, 255, 255, 0.15) |
