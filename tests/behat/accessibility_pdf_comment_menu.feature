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
# Tests that the PDF editor's comment menu shows quick list comments in full, and works with the keyboard.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax @mod_assign @assignfeedback_editpdf @javascript @_file_upload
Feature: The PDF editor's comment menu shows quick list comments in full
  In order to pick the right saved comment
  As a teacher annotating a submission
  I need to read each quick list comment in full, not its first few words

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

  # Core's menu is 200px wide and cut each quick list comment off after a few words.
  @accessibility
  Scenario: A long quick list comment is shown in full in a comment's menu
    Given I change window size to "large"
    And I am on the "Test assignment name" "assign activity" page logged in as teacher1
    And I click on "Grade" "link" in the ".tertiary-navigation" "css_element"
    And I wait for the complete PDF to load
    And I click on ".commentbutton" "css_element"
    And I draw on the pdf
    And I set the field with xpath "//div[@class='commentdrawable']//textarea" to "Consider restructuring this section so the main claim comes first."
    And I click on ".commentdrawable a" "css_element"
    And I click on "Add to quicklist" "link"
    When I click on ".commentdrawable a" "css_element"
    Then I should see "Consider restructuring this section so the main claim comes first." in the ".quicklist_comment" "css_element"
    And the element ".quicklist_comment a" should fit its width
    And the "//ul[contains(@class, 'assignfeedback_editpdf_menu')][li[contains(@class, 'quicklist_comment')]]" "xpath_element" should meet accessibility standards

  # Core's comment menu items couldn't take focus: the menu opened, but nothing in it could be reached.
  @accessibility
  Scenario: A comment's menu works with the keyboard
    Given I change window size to "large"
    And I am on the "Test assignment name" "assign activity" page logged in as teacher1
    And I click on "Grade" "link" in the ".tertiary-navigation" "css_element"
    And I wait for the complete PDF to load
    And I click on ".commentbutton" "css_element"
    And I draw on the pdf
    And I set the field with xpath "//div[@class='commentdrawable']//textarea" to "Needs a reference."
    And I click on ".commentdrawable a" "css_element"
    And I click on "Add to quicklist" "link"
    When I set the focus on the ".commentdrawable a" "css_element"
    And I press the enter key
    Then the focused element is "Add to quicklist" "link"
    And I press the down key
    And the focused element is "Delete comment" "link"
    And I press the down key
    And the focused element is ".quicklist_comment a:not(.delete_quicklist_comment)" "css_element"
    And I press the down key
    And the focused element is ".quicklist_comment a.delete_quicklist_comment" "css_element"
    And the "aria-label" attribute of ".quicklist_comment a.delete_quicklist_comment" "css_element" should contain "Remove from quick list: Needs a reference."
    And I press the home key
    And the focused element is "Add to quicklist" "link"
    And I press the up key
    And the focused element is ".quicklist_comment a.delete_quicklist_comment" "css_element"
    And I press the escape key
    And the focused element is ".commentdrawable a" "css_element"
    And ".assignfeedback_editpdf_dropdown .quicklist_comment" "css_element" should not be visible
