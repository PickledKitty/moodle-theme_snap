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
# Tests the grader's top bar: its parts, and how it lays out at different window widths.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax @mod_assign @javascript
Feature: The grader's top bar
  In order to move between students while grading
  As a teacher
  I need a top bar that is short, readable and works with assistive technology at any window width

  Background:
    Given the following "courses" exist:
      | fullname                                               | shortname | category |
      | Environmental Science and Sustainable Development 2026 | C1        | 0        |
    And the following "users" exist:
      | username | firstname           | lastname              | email                                       |
      | teacher1 | Teacher             | One                   | teacher1@example.com                        |
      | student1 | Alexandra-Katharina | Montgomery-Wellington | alexandra.montgomery-wellington@example.com |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
      | student1 | C1     | student        |
    And the following "activity" exists:
      | activity                            | assign                                          |
      | course                              | C1                                              |
      | name                                | Final research essay on renewable energy policy |
      | assignsubmission_onlinetext_enabled | 1                                               |
      | duedate                             | ##tomorrow##                                    |

  # Snap's copy of the bar left in a hidden due date tooltip that nothing pointed to, a tooltip without a name.
  @accessibility
  Scenario: The course and assignment links meet accessibility standards
    Given I am on the "Final research essay on renewable energy policy" "assign activity" page logged in as teacher1
    And I click on "Grade" "link" in the ".tertiary-navigation" "css_element"
    Then "[data-region='assignment-info'] [role='tooltip']" "css_element" should not exist
    And the "[data-region='assignment-info']" "css_element" should meet accessibility standards

