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
# Tests that the PDF editor's tools in the grader are not hidden under the PDF.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax @mod_assign @assignfeedback_editpdf @javascript @_file_upload
Feature: The PDF editor's tools in the grader are not hidden under the PDF
  In order to annotate a submission
  As a teacher grading in the grader
  I need to reach every tool in the PDF editor, even when its toolbar takes more than one row

  Background:
    Given ghostscript is installed
    And the following "courses" exist:
      | fullname | shortname | category |
      | Course 1 | C1        | 0        |
    And the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | One      | teacher1@example.com |
      | student1 | Student   | One      | student1@example.com |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
      | student1 | C1     | student        |
    And the following "activity" exists:
      | activity                           | assign               |
      | course                             | C1                   |
      | name                               | Test assignment name |
      | assignsubmission_file_enabled      | 1                    |
      | assignsubmission_file_maxfiles     | 1                    |
      | assignsubmission_file_maxsizebytes | 102400               |
      | assignfeedback_editpdf_enabled     | 1                    |
      | submissiondrafts                   | 0                    |
    And the following "mod_assign > submission" exists:
      | assign | Test assignment name                                      |
      | user   | student1                                                  |
      | file   | mod/assign/feedback/editpdf/tests/fixtures/submission.pdf |

  # Core fixes the toolbar at one row tall and puts the PDF just under it, so the rows the tools wrap onto when
  # the grade panel is open were covered by the PDF.
  @accessibility
  Scenario: Every tool shows above the PDF when the toolbar wraps
    Given I change window size to "1200x800"
    And I am on the "Test assignment name" "assign activity" page logged in as teacher1
    And I click on "Grade" "link" in the ".tertiary-navigation" "css_element"
    And I wait for the complete PDF to load
    Then ".assignfeedback_editpdf_widget .pageheader" should be above ".assignfeedback_editpdf_widget .drawingregion"
    And the element ".assignfeedback_editpdf_widget .stampbutton" should not be covered by ".drawingregion"
    And the element ".assignfeedback_editpdf_widget .commentbutton" should not be covered by ".drawingregion"
    And I click on ".assignfeedback_editpdf_widget .stampbutton" "css_element"
    And the "class" attribute of ".assignfeedback_editpdf_widget .stampbutton" "css_element" should contain "assignfeedback_editpdf_selectedbutton"
    And the ".assignfeedback_editpdf_widget .pageheader" "css_element" should meet accessibility standards
