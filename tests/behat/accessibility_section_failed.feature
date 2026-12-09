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
# Tests for the not-passed mark on a section in the Contents panel, when everything in it is done but not all passed.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax @theme_snap_course_index
Feature: A finished section with an activity that was not passed shows a mark in the Contents panel
  In order to see where I need to try again
  As a student
  I need a finished section to show, and say, that something in it was not passed

  Background:
    Given the following "users" exist:
      | username | firstname | lastname | email                |
      | student1 | Student   | 1        | student1@example.com |
    And the following "courses" exist:
      | fullname | shortname | format | enablecompletion | initsections |
      | Course 1 | C1        | topics | 1                | 2            |
    And the following "course enrolments" exist:
      | user     | course | role    |
      | student1 | C1     | student |
    And the following "question categories" exist:
      | contextlevel | reference | name           |
      | Course       | C1        | Test questions |
    And the following "questions" exist:
      | questioncategory | qtype     | name | questiontext   |
      | Test questions   | truefalse | TF1  | Is this true?  |
    And the following "activities" exist:
      | activity | name   | course | section | gradepass | completion | completionusegrade | completionpassgrade |
      | quiz     | Quiz 1 | C1     | 1       | 1.00      | 2          | 1                  | 1                   |
    And quiz "Quiz 1" contains the following questions:
      | question | page |
      | TF1      | 1    |

  @javascript @accessibility
  Scenario: A failed quiz puts the mark and its text on the finished section and on the quiz
    Given user "student1" has attempted "Quiz 1" with responses:
      | slot | response |
      | 1    | False    |
    When I am on the "C1" "Course" page logged in as "student1"
    And I go to section 1 of course "C1"
    Then ".snap-section-progress-failed-icon:not([hidden])" "css_element" should exist in the "#course-index" "css_element"
    # The text is for screen readers only, so it is checked in the page rather than on screen.
    And "//*[@id='course-index']//span[contains(@class, 'snap-section-progress-failed-text')][contains(., '1 not passed')]" "xpath_element" should exist
    And the "title" attribute of "#course-index .snap-section-progress-failed-icon:not([hidden])" "css_element" should contain "1 not passed"
    And ".completion_fail .fa-asterisk" "css_element" should exist in the "#course-index" "css_element"
    And the page should meet accessibility standards

  @javascript
  Scenario: A failed quiz in a section with something still to do leaves the section without the mark
    Given the following "activities" exist:
      | activity | name         | course | section | completion |
      | page     | Reading page | C1     | 1       | 1          |
    And user "student1" has attempted "Quiz 1" with responses:
      | slot | response |
      | 1    | False    |
    When I am on the "C1" "Course" page logged in as "student1"
    And I go to section 1 of course "C1"
    Then ".snap-section-progress-failed-icon[hidden]" "css_element" should exist in the "#course-index" "css_element"
    And ".snap-section-progress-failed-icon:not([hidden])" "css_element" should not exist in the "#course-index" "css_element"
    And "//*[@id='course-index']//span[contains(@class, 'snap-section-progress-failed-text')][contains(., 'not passed')]" "xpath_element" should not exist

  @javascript
  Scenario: A passed quiz leaves the section with the tick and without the mark
    Given user "student1" has attempted "Quiz 1" with responses:
      | slot | response |
      | 1    | True     |
    When I am on the "C1" "Course" page logged in as "student1"
    And I go to section 1 of course "C1"
    Then ".snap-section-progress-failed-icon[hidden]" "css_element" should exist in the "#course-index" "css_element"
    And ".snap-section-progress-failed-icon:not([hidden])" "css_element" should not exist in the "#course-index" "css_element"
    And ".completion_complete .fa-circle-check" "css_element" should exist in the "#course-index" "css_element"
