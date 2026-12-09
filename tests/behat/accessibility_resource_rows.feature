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
# Files, folders and URLs next to each other on the course page share a row.
#
# @package   theme_snap
# @copyright Copyright (c) 2026 Open LMS (https://www.openlms.net)
# @license   http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax @theme_snap_course
Feature: Files, folders and URLs next to each other share a row, and one on its own fills it.

  Background:
    Given the following config values are set as admin:
      | resourcedisplay | card | theme_snap |
    And the following "courses" exist:
      | fullname | shortname | category | initsections |
      | Course 1 | C1        | 0        | 1            |
    And the following "users" exist:
      | username | firstname | lastname | email                |
      | student1 | Student   | 1        | student1@example.com |
      | teacher1 | Teacher   | 1        | teacher1@example.com |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | student1 | C1     | student        |
      | teacher1 | C1     | editingteacher |
    And the following "activities" exist:
      | activity | course | name          | intro              | section | externalurl          |
      | page     | C1     | Welcome page  | Start here.        | 1       |                      |
      | resource | C1     | Reading list  | The reading list.  | 1       |                      |
      | resource | C1     | Week 1 slides | The slides.        | 1       |                      |
      | url      | C1     | Library guide | The library guide. | 1       | https://example.com/ |
      | page     | C1     | Week 1 notes  | Notes.             | 1       |                      |
      | resource | C1     | Handbook      | The handbook.      | 1       |                      |
      | page     | C1     | Week 2 notes  | Notes.             | 1       |                      |
      | resource | C1     | Essay guide   | How to write it.   | 1       |                      |
      | url      | C1     | Referencing   | How to reference.  | 1       | https://example.com/ |

  @javascript @accessibility
  Scenario: Three in a row take a third each, two take half each, and one on its own fills its row
    Given I change window size to "1600x1000"
    And I am on the "C1" "Course" page logged in as "student1"
    When I follow "Section 1"
    Then the activities "Reading list, Week 1 slides, Library guide" should share a row equally
    And the activities "Essay guide, Referencing" should share a row equally
    And the activity "Handbook" should fill its row
    And the activity "Welcome page" should fill its row
    And the "#region-main .course-content" "css_element" should meet accessibility standards

  @javascript @accessibility
  Scenario: In editing mode a file in a row of three shows its whole name
    Given I change window size to "1600x1000"
    And I am on the "C1" "Course" page logged in as "teacher1"
    And I turn editing mode on
    When I follow "Section 1"
    Then the activities "Reading list, Week 1 slides, Library guide" should share a row equally
    And the element "li.activity.modtype_resource .activityname span.instancename" should fit its width
    And the "li.activity.modtype_resource" "css_element" should meet accessibility standards
