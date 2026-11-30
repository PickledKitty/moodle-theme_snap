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
# Tests for folding sections into the section above, and lines above sections, in the course index.
#
# @package    theme_snap
# @copyright  2026 PickledKitty
# @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later

@theme @theme_snap @theme_snap_ax
Feature: Sections folded into the section above, and lines above sections, in the contents
  In order to group a course's sections in its contents without changing the course
  As a teacher
  I need to fold a section into the one above, or put a line above it, in the contents only

  Background:
    Given the following "users" exist:
      | username | firstname | lastname | email                |
      | teacher1 | Teacher   | 1        | teacher1@example.com |
      | student1 | Student   | 1        | student1@example.com |
    And the following "courses" exist:
      | fullname | shortname | format | numsections | initsections |
      | Course 1 | C1        | topics | 3           | 1            |
    And the following "course enrolments" exist:
      | user     | course | role           |
      | teacher1 | C1     | editingteacher |
      | student1 | C1     | student        |
    And the following "activities" exist:
      | activity | name     | intro      | course | idnumber | section |
      | page     | Page one | First page | C1     | page1    | 1       |
      | page     | Page two | Other page | C1     | page2    | 2       |
    And I change window size to "large"

  @javascript @accessibility
  Scenario: A teacher folds a section into the one above, and puts a line above it, from the section's menu
    Given I log in as "teacher1"
    And I am on the course main page for "C1"
    And I switch edit mode in Snap
    And I wait until the page is ready
    And I click on "#courseindexsection2 .courseindex-link" "css_element"
    And I wait until "#extra-actions-dropdown-2" "css_element" exists
    When I click on "#extra-actions-dropdown-2" "css_element"
    And I click on "Fold into section above" "link" in the "#section-2" "css_element"
    Then ".courseindex-section.snap-toc-folded[data-number='2']" "css_element" should exist
    And "//*[@id='snap-toc-sections-status'][contains(., 'Section 2 is folded into the section above')]" "xpath_element" should exist
    # Section 1's own activities go under a row of their own.
    And "//*[contains(@class, 'snap-toc-activities')][contains(., 'In this section (1)')]" "xpath_element" should exist
    And I click on "#extra-actions-dropdown-2" "css_element"
    And I click on "Line above in contents" "link" in the "#section-2" "css_element"
    And ".courseindex-section.snap-toc-divider[data-number='2']" "css_element" should exist
    And the "#theme_boost-drawers-courseindex" "css_element" should meet accessibility standards
    # Saved: still there on the next visit, and the menu offers to undo it.
    And I reload the page
    And ".courseindex-section.snap-toc-folded.snap-toc-divider[data-number='2']" "css_element" should exist
    And I click on "#courseindexsection2 .courseindex-link" "css_element"
    And I wait until "#extra-actions-dropdown-2" "css_element" exists
    And I click on "#extra-actions-dropdown-2" "css_element"
    And I click on "Unfold from section above" "link" in the "#section-2" "css_element"
    And ".courseindex-section.snap-toc-folded[data-number='2']" "css_element" should not exist
    And ".snap-toc-activities" "css_element" should not exist

  @javascript @accessibility
  Scenario: A student sees a folded section open and close with the section above, and that section's own activities in a row of their own
    Given section "2" of "C1" is folded into the section above in the contents
    And section "2" of "C1" is lined in the contents
    And I log in as "student1"
    And I am on the course main page for "C1"
    And "#theme_boost-drawers-courseindex" "css_element" should be visible
    # Only editors get the arrows.
    And ".snap-toc-controls" "css_element" should not exist
    When I click on "Collapse all" "button" in the "#theme_boost-drawers-courseindex" "css_element"
    Then ".courseindex-section[data-number='2']" "css_element" should not be visible
    And I click on "#courseindexsection1 .courseindex-chevron" "css_element"
    And ".courseindex-section[data-number='2']" "css_element" should be visible
    And I should see "In this section (1)" in the "#theme_boost-drawers-courseindex" "css_element"
    And I should not see "Page one" in the "#theme_boost-drawers-courseindex" "css_element"
    And I click on ".snap-toc-activities" "css_element"
    And I should see "Page one" in the "#theme_boost-drawers-courseindex" "css_element"
    And the "#theme_boost-drawers-courseindex" "css_element" should meet accessibility standards
    # Expand all opens the rows too.
    And I click on "Collapse all" "button" in the "#theme_boost-drawers-courseindex" "css_element"
    And I click on "Expand all" "button" in the "#theme_boost-drawers-courseindex" "css_element"
    And I should see "Page one" in the "#theme_boost-drawers-courseindex" "css_element"
    And I should see "Section 2" in the "#theme_boost-drawers-courseindex" "css_element"
