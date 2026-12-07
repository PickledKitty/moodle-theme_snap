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
# The course footer's contacts and recent activity are lists a screen reader can follow.
#
# @package   theme_snap
# @copyright Copyright (c) 2026 Open LMS (https://www.openlms.net)
# @license   http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax @theme_snap_course
Feature: The course footer's contacts and recent activity are lists with clear names.

  Background:
    Given the following "courses" exist:
      | fullname | shortname | category | initsections |
      | Course 1 | C1        | 0        | 1            |
    And the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | One      | teacher1@example.com |
      | teacher2 | Teacher   | Two      | teacher2@example.com |
      | student1 | Student   | 1        | student1@example.com |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
      | teacher2 | C1     | editingteacher |
      | student1 | C1     | student        |
    And the following "activities" exist:
      | activity | name   | course | idnumber | section |
      | forum    | forum1 | C1     | forum1   | 1       |
    And the following forum discussions exist in course "Course 1":
      | user     | forum  | name        | message      |
      | student1 | forum1 | discussion1 | A first post |

  @javascript @accessibility
  Scenario: Each contact's message link names the teacher, and recent activity shows as a list
    Given I am on the "C1" "Course" page logged in as "student1"
    # The two message links say whose they are.
    Then "Message Teacher One" "link" should exist in the "#snap-course-footer-contacts" "css_element"
    And "Message Teacher Two" "link" should exist in the "#snap-course-footer-contacts" "css_element"
    And "#snap-course-footer [role='group']" "css_element" should not exist
    # Recent activity is a list of cards, one per activity type, and can be seen.
    And "#snap-course-footer-recent-activity ul.snap-recent-activity > li.forum" "css_element" should be visible
    And I should see "discussion1" in the "#snap-course-footer-recent-activity" "css_element"
    And "#snap-course-footer-recent-activity h6" "css_element" should not exist
    And the "#snap-course-footer" "css_element" should meet accessibility standards
