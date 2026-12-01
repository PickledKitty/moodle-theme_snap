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
# @package    theme_snap
# @copyright  Copyright (c) 2015 Open LMS.
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_course_section
Feature: In the Snap theme, within a course, editing teachers can create new sections, and hide or show them all, from the course index
  In order to add sections to a course quickly, and hide or show the whole course at once
  As an editing teacher
  I need to say how many sections to create, and to hide or show every section but General, from the course index

  Background:
    Given the following "courses" exist:
      | fullname               | shortname     | category | groupmode | format         | startdate  | numsections | initsections |
      | Topics course          | course_topics | 0        | 1         | topics         |            | 2           | 1            |
      | Weeks course           | course_weeks  | 0        | 1         | weeks          | 1457078400 | 2           | 0            |
      | Single activity course | course_single | 0        | 1         | singleactivity |            | 1           | 0            |
      | Social course          | course_social | 0        | 1         | social         |            | 1           | 0            |
    And the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | 1        | teacher1@example.com |
      | teacher2 | Teacher   | 2        | teacher2@example.com |
      | student1 | Student   | 1        | student1@example.com |
    And the following "course enrolments" exist:
      | user     | course        | role           |
      | teacher1 | course_topics | editingteacher |
      | teacher1 | course_weeks  | editingteacher |
      | teacher1 | course_single | editingteacher |
      | teacher1 | course_social | editingteacher |
      | teacher2 | course_topics | teacher        |
      | teacher2 | course_weeks  | teacher        |
      | teacher2 | course_single | teacher        |
      | teacher2 | course_social | teacher        |
      | student1 | course_topics | student        |
      | student1 | course_weeks  | student        |
      | student1 | course_single | student        |
      | student1 | course_social | student        |

  @javascript @accessibility
  Scenario: An editing teacher creates two sections in a topics course, and the first of them opens
    Given I log in as "teacher1"
    And I am on the course main page for "course_topics"
    When I click on "Create new sections" "button"
    Then I should see "How many sections?" in the ".modal-dialog" "css_element"
    And the ".modal-dialog" "css_element" should meet accessibility standards
    And I set the field "How many sections?" to "2"
    And I click on "Create" "button" in the ".modal-dialog" "css_element"
    And I wait until the page is ready
    And ".courseindex-section[data-number='3']" "css_element" should exist
    And ".courseindex-section[data-number='4']" "css_element" should exist
    And ".courseindex-section[data-number='5']" "css_element" should not exist
    And "li.section.main.state-visible#section-3" "css_element" should exist
    # Students see them too.
    And I log out
    And I log in as "student1"
    And I am on the course main page for "course_topics"
    And ".courseindex-section[data-number='4']" "css_element" should exist

  @javascript
  Scenario: An editing teacher creates a section in a weeks course
    Given I log in as "teacher1"
    When I create a new section in course "course_weeks"
    Then ".courseindex-section[data-number='3']" "css_element" should exist

  @javascript
  Scenario: The number of sections must be a whole number the site's maximum allows, and Cancel adds none
    Given the following config values are set as admin:
      | maxsections | 4 | moodlecourse |
    And I log in as "teacher1"
    And I am on the course main page for "course_topics"
    And I click on "Create new sections" "button"
    And I should see "You can add up to 2." in the ".modal-dialog" "css_element"
    When I set the field "How many sections?" to "3"
    And I click on "Create" "button" in the ".modal-dialog" "css_element"
    Then I should see "Enter a whole number from 1 to 2." in the ".modal-dialog" "css_element"
    And I click on "Cancel" "button" in the ".modal-dialog" "css_element"
    And ".courseindex-section[data-number='3']" "css_element" should not exist

  @javascript @accessibility
  Scenario: An editing teacher hides every section but General, then shows them again
    Given I log in as "teacher1"
    And I am on the course main page for "course_topics"
    When I click on "Hide all sections" "button"
    Then I should see "Hide every section except General?" in the ".modal-dialog" "css_element"
    And the ".modal-dialog" "css_element" should meet accessibility standards
    And I click on "Hide" "button" in the ".modal-dialog" "css_element"
    And ".courseindex-section[data-number='1'] > .courseindex-item.dimmed" "css_element" should exist
    And ".courseindex-section[data-number='2'] > .courseindex-item.dimmed" "css_element" should exist
    And ".courseindex-section[data-number='0'] > .courseindex-item.dimmed" "css_element" should not exist
    And "Show all sections" "button" should be visible
    And I click on "Show all sections" "button"
    And I should see "check it afterwards, and hide it again" in the ".modal-dialog" "css_element"
    And I click on "Show" "button" in the ".modal-dialog" "css_element"
    And ".courseindex-section > .courseindex-item.dimmed" "css_element" should not exist
    And "Hide all sections" "button" should be visible

  @javascript
  Scenario: Hiding all sections says so when course completion needs an activity in them
    Given the following "activities" exist:
      | activity | name          | intro       | course        | idnumber | section | completion |
      | page     | Required page | A must read | course_topics | reqpage  | 1       | 1          |
      | page     | General page  | Welcome     | course_topics | genpage  | 0       | 1          |
    And course completion of "course_topics" needs the activity "Required page"
    And I log in as "teacher1"
    And I am on the course main page for "course_topics"
    When I click on "Hide all sections" "button"
    Then I should see "Course completion needs an activity in these sections." in the ".modal-dialog" "css_element"
    And I should see "Learners can't complete the course while it's hidden." in the ".modal-dialog" "css_element"
    And I click on "Cancel" "button" in the ".modal-dialog" "css_element"
    # A requirement in General isn't hidden, so it isn't mentioned.
    And course completion of "course_topics" needs the activity "General page"
    And I reload the page
    And I click on "Hide all sections" "button"
    And I should see "Course completion needs an activity in these sections." in the ".modal-dialog" "css_element"

  @javascript
  Scenario: Creating sections isn't offered in single activity or social courses, or to those who can't edit the course
    Given I log in as "teacher1"
    And I am on the course main page for "course_single"
    And I should not see "Create new sections"
    And I am on the course main page for "course_social"
    And I should not see "Create new sections"
    And I log out
    And I log in as "teacher2"
    And I am on the course main page for "course_topics"
    And I should not see "Create new sections"
    And I am on the course main page for "course_weeks"
    And I should not see "Create new sections"
    And I log out
    And I log in as "student1"
    And I am on the course main page for "course_topics"
    And I should not see "Create new sections"
    And I am on the course main page for "course_weeks"
    And I should not see "Create new sections"
