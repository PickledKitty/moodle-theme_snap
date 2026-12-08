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
# Activity cards and labels (text and media areas) on the course page: no empty space around their content.
#
# @package   theme_snap
# @copyright Copyright (c) 2026 Open LMS (https://www.openlms.net)
# @license   http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax @theme_snap_course
Feature: Activity cards and labels hold their content without empty space around it.

  Background:
    Given the following "courses" exist:
      | fullname | shortname | category | initsections |
      | Course 1 | C1        | 0        | 1            |
    And the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | 1        | teacher1@example.com |
      | student1 | Student   | 1        | student1@example.com |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
      | student1 | C1     | student        |
    And the following "activities" exist:
      | activity | course | name        | intro                                                        | section |
      | label    | C1     | Alert label | <div class="alert alert-info">Read this before Week 1.</div> | 1       |
      | workshop | C1     | Peer review | Review two essays.                                           | 1       |
      | forum    | C1     | Class forum | Say hello.                                                   | 1       |

  @javascript @accessibility
  Scenario: A label's content sits straight in its card
    Given I am on the "C1" "Course" page logged in as "teacher1"
    When I follow "Section 1"
    Then I should see "Read this before Week 1."
    And the "li.activity.modtype_label" "css_element" should meet accessibility standards

  @javascript @accessibility
  Scenario: An activity with no submission status has no empty link under its description
    Given I am on the "C1" "Course" page logged in as "student1"
    When I follow "Section 1"
    Then I should see "Peer review"
    And "li.modtype_workshop .snap-completion-meta" "css_element" should not exist
    And "li.modtype_forum .snap-completion-meta" "css_element" should not exist
    And the "li.modtype_workshop" "css_element" should meet accessibility standards
    And the "li.modtype_forum" "css_element" should meet accessibility standards
