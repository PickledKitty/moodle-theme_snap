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
# The activities in backup, import and restore settings, with their icons in their purpose colours.
#
# @package   theme_snap
# @copyright Copyright (c) 2026 Open LMS (https://www.openlms.net)
# @license   http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax @theme_snap_course
Feature: A course import's settings show each activity's type clearly.

  Background:
    Given the following "courses" exist:
      | fullname | shortname | category | initsections |
      | Course 1 | C1        | 0        | 1            |
      | Course 2 | C2        | 0        | 1            |
    And the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | 1        | teacher1@example.com |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
      | teacher1 | C2     | editingteacher |
    And the following "activities" exist:
      | activity | course | name       | intro         | section |
      | forum    | C2     | Chat forum | A forum       | 1       |
      | assign   | C2     | Essay      | An assignment | 1       |

  @javascript @accessibility
  Scenario: Each activity in the import settings has its icon in its purpose colour
    Given I am on the "Course 1" "import" page logged in as "teacher1"
    And I set the field with xpath "//div[contains(concat(' ', normalize-space(@class), ' '), ' ics-results ')]/descendant::tr[contains(., 'Course 2')]/descendant::input[@type='radio']" to "1"
    And I press "Continue"
    And I press "Next"
    Then ".grouped_settings.activity_level label.activity-collaboration > img.icon" "css_element" should exist
    And ".grouped_settings.activity_level label.activity-assessment > img.icon" "css_element" should exist
    And the "#region-main .mform" "css_element" should meet accessibility standards
