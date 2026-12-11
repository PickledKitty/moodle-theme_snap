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
# Tests for lesson question pages: answers without a label line up with the question instead of sitting right of an
# empty label column; answers with a label keep it.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: Lesson answers line up with the question
  In order to read a lesson question and its answers together
  As a student
  I need answers without a label to start under the question, not a quarter of the page to the right

  Background:
    Given the following "courses" exist:
      | fullname | shortname | category |
      | Course 1 | C1        | 0        |
    And the following "users" exist:
      | username | firstname | lastname | email                |
      | student1 | Student   | One      | student1@example.com |
    And the following "course enrolments" exist:
      | user     | course | role    |
      | student1 | C1     | student |
    And I change window size to "large"

  @javascript @accessibility
  Scenario: Multiple choice answers and Submit have no empty label column before them
    Given the following "activities" exist:
      | activity | course | name          |
      | lesson   | C1     | Choice lesson |
    And the following "mod_lesson > pages" exist:
      | lesson        | qtype       | title           | content                  |
      | Choice lesson | multichoice | Choice question | Which colour is the sky? |
    And the following "mod_lesson > answers" exist:
      | page            | answer | response | jumpto    | score |
      | Choice question | Blue   | Right    | Next page | 1     |
      | Choice question | Pink   | Wrong    | This page | 0     |
    When I am on the "Choice lesson" "lesson activity" page logged in as "student1"
    Then I should see "Which colour is the sky?"
    And the "display" style of "#region-main .mform .fitem.row:has(input[type='radio']) > .col-md-3" should be "none"
    And the "display" style of "#fitem_id_submitbutton > .col-md-3" should be "none"
    And the "#region-main .mform" "css_element" should meet accessibility standards

  @javascript @accessibility
  Scenario: A short answer keeps its Your answer label beside the box
    Given the following "activities" exist:
      | activity | course | name         |
      | lesson   | C1     | Typed lesson |
    And the following "mod_lesson > pages" exist:
      | lesson       | qtype       | title          | content                   |
      | Typed lesson | shortanswer | Typed question | Name the colour of grass. |
    And the following "mod_lesson > answers" exist:
      | page           | answer | response | jumpto    | score |
      | Typed question | Green  | Right    | Next page | 1     |
    When I am on the "Typed lesson" "lesson activity" page logged in as "student1"
    Then I should see "Name the colour of grass."
    And the "display" style of "#region-main .mform .fitem.row:has(input[name='answer']) > .col-md-3" should not be "none"
    And the "#region-main .mform" "css_element" should meet accessibility standards

  @javascript @accessibility
  Scenario: True/false answers sit one above the other, not side by side
    Given the following "activities" exist:
      | activity | course | name        |
      | lesson   | C1     | True lesson |
    And the following "mod_lesson > pages" exist:
      | lesson      | qtype     | title         | content                   |
      | True lesson | truefalse | True question | Paper is made from trees. |
    And the following "mod_lesson > answers" exist:
      | page          | answer | response | jumpto    | score |
      | True question | True   | Right    | Next page | 1     |
      | True question | False  | Wrong    | This page | 0     |
    When I am on the "True lesson" "lesson activity" page logged in as "student1"
    Then I should see "Paper is made from trees."
    And ".answeroptiongroup label.form-check-inline:nth-of-type(1)" should be above ".answeroptiongroup label.form-check-inline:nth-of-type(2)"
    And the "#region-main .mform" "css_element" should meet accessibility standards
