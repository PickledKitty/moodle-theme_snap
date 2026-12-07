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
# Past due dates on the course page say what they mean in words, not only in colour.
#
# @package   theme_snap
# @copyright Copyright (c) 2026 Open LMS (https://www.openlms.net)
# @license   http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax @theme_snap_course
Feature: A past due date says Overdue only to students who still have to hand in.

  Background:
    Given the following "courses" exist:
      | fullname | shortname | category | initsections |
      | Course 1 | C1        | 0        | 1            |
    And the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | 1        | teacher1@example.com |
      | student1 | Student   | 1        | student1@example.com |
      | student2 | Student   | 2        | student2@example.com |
      | student3 | Student   | 3        | student3@example.com |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
      | student1 | C1     | student        |
      | student2 | C1     | student        |
      | student3 | C1     | student        |
    And the following "activities" exist:
      | activity | course | idnumber | name        | assignsubmission_onlinetext_enabled | submissiondrafts | section | duedate       |
      | assign   | C1     | assign1  | Late essay  | 1                                   | 0                | 0       | ##yesterday## |
      | assign   | C1     | assign2  | Next essay  | 1                                   | 0                | 0       | ##next week## |
    And the following "mod_assign > submissions" exist:
      | assign     | user     | onlinetext       |
      | Late essay | student2 | My essay, on time |
    And deadline for assignment "Late essay" in course "C1" is extended to "##next week##" for "student3"

  @javascript @accessibility
  Scenario: A student who hasn't handed in sees Overdue in words, and the page meets accessibility standards
    Given I am on the "C1" "Course" page logged in as "student1"
    Then assignment entitled "Late essay" is overdue in metadata
    And assignment entitled "Next essay" is not overdue in metadata
    And the "#section-0" "css_element" should meet accessibility standards

  @javascript
  Scenario: A student who has handed in, and the teacher, see Was due rather than Overdue
    Given I am on the "C1" "Course" page logged in as "student2"
    Then assignment entitled "Late essay" shows as was due in metadata
    And I am on the "C1" "Course" page logged in as "teacher1"
    And assignment entitled "Late essay" shows as was due in metadata

  @javascript
  Scenario: A student with an extension isn't overdue until the extension ends
    Given I am on the "C1" "Course" page logged in as "student3"
    Then assignment entitled "Late essay" is not overdue in metadata
