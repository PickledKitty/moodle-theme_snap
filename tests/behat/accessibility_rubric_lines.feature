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
# Tests that a rubric is drawn with one thin line between its parts, stacks when it is narrow, keeps its columns
# in line when only some criteria have a remark, isn't shown twice once a student has been graded, and marks the
# chosen level with more than colour.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax @gradingform @gradingform_rubric
Feature: A rubric has one thin line between its parts
  In order to read a rubric easily
  As a teacher or student
  I need its criteria and levels separated by single thin lines, not doubled ones

  Background:
    Given the following "courses" exist:
      | fullname | shortname | category | format |
      | Course 1 | C1        | 0        | topics |
    And the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | One      | teacher1@example.com |
      | student1 | Student   | One      | student1@example.com |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
      | student1 | C1     | student        |
    And the following "activities" exist:
      | activity | name         | course | section | idnumber |
      | assign   | Assignment 1 | C1     | 1       | assign1  |
    And I am on the "Assignment 1" "assign activity editing" page logged in as teacher1
    And I set the following fields to these values:
      | Grading method | Rubric |
    And I press "Save and return to course"
    # Core's "advanced grading definition page" step starts by clicking the activity on the course page.
    And I am on the "Assignment 1" "assign activity" page
    And I navigate to "Advanced grading" in current page administration
    And I click on "Define new grading form from scratch" "link"
    And I set the following fields to these values:
      | Name | Essay rubric |
    And I define the following rubric:
      | Argument | Unclear      | 1 | Some points made | 5 | Well supported | 10 |
      | Evidence | None given   | 1 | Some evidence    | 5 | Strong         | 10 |
      | Writing  | Hard to read | 1 | Mostly clear     | 5 | Polished       | 10 |
    And I press "Save rubric and make it ready"

  # Boost borders every part of a plain table, and the rubric is laid out with flex boxes, so the borders of
  # neighbouring parts used to sit side by side instead of collapsing into one line.
  @javascript @accessibility
  Scenario: The rubric's criteria and levels are separated by single 1px lines
    Given I am on the "Assignment 1" "assign activity" page
    And I navigate to "Advanced grading" in current page administration
    Then I should see "Ready for use"
    # The frame.
    And the "outline-width" style of ".gradingform_rubric table.criteria" should be "1px"
    # Between the description and the levels: the levels' line only.
    And the "border-right-width" style of ".gradingform_rubric .criterion > td.description" should be "0px"
    And the "border-left-width" style of ".gradingform_rubric .criterion > td.levels" should be "1px"
    # Between two levels: the second level's line only.
    And the "border-right-width" style of ".gradingform_rubric .levels td.level" should be "0px"
    And the "border-left-width" style of ".gradingform_rubric .levels td.level + td.level" should be "1px"
    # Between two criteria: the second criterion's line only.
    And the "border-bottom-width" style of ".gradingform_rubric .criterion > td.description" should be "0px"
    And the "border-top-width" style of ".gradingform_rubric .criterion + .criterion" should be "1px"
    And the "border-top-width" style of ".gradingform_rubric .criterion + .criterion > td.description" should be "0px"
    And the ".gradingform_rubric" "css_element" should meet accessibility standards

  # Squeezed into one row, a narrow rubric gave each level a few letters' width and broke words mid-word.
  @javascript @accessibility
  Scenario: A narrow rubric puts each criterion's name above its levels
    Given I change window size to "500x900"
    And I am on the "Assignment 1" "assign activity" page
    And I navigate to "Advanced grading" in current page administration
    Then I should see "Ready for use"
    And ".gradingform_rubric .criterion > td.description" should be above ".gradingform_rubric .criterion > td.levels"
    And the element ".gradingform_rubric table.criteria" should fit its width
    # The line between the name and the levels is now above the levels, and each level has a box of its own.
    And the "border-left-width" style of ".gradingform_rubric .criterion > td.levels" should be "0px"
    And the "border-top-width" style of ".gradingform_rubric .criterion > td.levels" should be "1px"
    And the "border-right-width" style of ".gradingform_rubric .levels td.level" should be "1px"
    And the ".gradingform_rubric" "css_element" should meet accessibility standards

  # Rows without a remark used to end in a thin empty strip, their levels stretched into the remark's room, so the
  # level columns didn't line up with the row that had a remark.
  @javascript @accessibility
  Scenario: A student's rubric feedback keeps its columns in line when only some criteria have a remark
    Given I am on the "Assignment 1" "assign activity" page
    And I click on "Grade" "link" in the ".tertiary-navigation" "css_element"
    And I grade by filling the rubric with:
      | Argument | 10 | Clear and well argued. |
      | Evidence | 5  |                        |
      | Writing  | 5  |                        |
    And I set the field "Notify student" to "0"
    And I press "Save changes"
    And I log out
    When I change window size to "large"
    And I am on the "Assignment 1" "assign activity" page logged in as student1
    Then I should see "Clear and well argued." in the ".gradingform_rubric.view" "css_element"
    And the left of ".gradingform_rubric.view .criterion:first-child td.remark" should line up with the left of ".gradingform_rubric.view .criterion:last-child td.remark"
    And the left of ".gradingform_rubric.view .criterion:first-child .level + .level" should line up with the left of ".gradingform_rubric.view .criterion:last-child .level + .level"
    And the ".gradingform_rubric.view" "css_element" should meet accessibility standards

  # The empty rubric shown as "Grading criteria" repeated the filled-in rubric in the feedback.
  @javascript @accessibility
  Scenario: A graded student sees the rubric once, in the feedback
    Given I log out
    And I am on the "Assignment 1" "assign activity" page logged in as student1
    And I should see "Grading criteria"
    And I should see "Well supported" in the ".submissionstatustable" "css_element"
    And I log out
    And I am on the "Assignment 1" "assign activity" page logged in as teacher1
    And I click on "Grade" "link" in the ".tertiary-navigation" "css_element"
    And I grade by filling the rubric with:
      | Argument | 10 | |
      | Evidence | 5  | |
      | Writing  | 5  | |
    And I set the field "Notify student" to "0"
    And I press "Save changes"
    And I log out
    When I am on the "Assignment 1" "assign activity" page logged in as student1
    Then I should see "Well supported" in the ".feedback" "css_element"
    And I should not see "Grading criteria"
    And I should not see "Well supported" in the ".submissionstatustable" "css_element"
    And the page should meet accessibility standards

  # The chosen level was shown by its green background alone (WCAG 1.4.1).
  @javascript @accessibility
  Scenario: The chosen level is framed, not only coloured, in the grader and in the feedback
    Given I am on the "Assignment 1" "assign activity" page
    And I click on "Grade" "link" in the ".tertiary-navigation" "css_element"
    And I grade by filling the rubric with:
      | Argument | 10 | |
      | Evidence | 5  | |
      | Writing  | 5  | |
    Then the "box-shadow" style of "[data-region='grade-panel'] .level.checked" should not be "none"
    And the "box-shadow" style of "[data-region='grade-panel'] .level:not(.checked)" should be "none"
    And I set the field "Notify student" to "0"
    And I press "Save changes"
    And I log out
    When I am on the "Assignment 1" "assign activity" page logged in as student1
    Then the "box-shadow" style of ".gradingform_rubric.view .level.checked" should not be "none"
    And the "box-shadow" style of ".gradingform_rubric.view .level:not(.checked)" should be "none"
    And the ".gradingform_rubric.view" "css_element" should meet accessibility standards
